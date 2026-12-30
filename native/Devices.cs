using System;
using System.Collections.Generic;
using System.Linq;

using System.Runtime.InteropServices;
using System.Text.RegularExpressions;
using System.Threading;

class Device {
    public string Id, Name;
    public bool Controller;
}

interface IBus {
    Device[] Scan();
    string State(Device d);
    void Set(Device d, bool enable);
}

class WindowsBus : IBus {
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode)]
    static extern uint CM_Locate_DevNodeW(out uint node, string id, uint flags);
    [DllImport("cfgmgr32.dll")]
    static extern uint CM_Get_DevNode_Status(out uint flags, out uint problem, uint node, uint options);
    public static bool Match(string name, string cls, string[] hardwareIds, out bool controller) {
        controller = Regex.IsMatch(name, @"^Intel\(R\)\s+Precise\s+Touch\s+Device$", RegexOptions.IgnoreCase);
        return controller || (String.Equals(cls,"HIDClass",StringComparison.OrdinalIgnoreCase)
            && (hardwareIds.Contains("HID_DEVICE_UP:000D_U:0004",StringComparer.OrdinalIgnoreCase)
                || Regex.IsMatch(name, @"^(HID[- ]compliant touch screen|Surface touch screen device|Touchscreen|觸控螢幕|觸控屏|符合 HID 標準的觸控式螢幕)(?:\s*\(\d+\))?$", RegexOptions.IgnoreCase)));
    }

    [DllImport("cfgmgr32.dll",CharSet=CharSet.Unicode)]
    static extern uint CM_Get_Device_ID_List_SizeW(out uint count,string filter,uint flags);
    [DllImport("cfgmgr32.dll",CharSet=CharSet.Unicode)]
    static extern uint CM_Get_Device_ID_ListW(string filter,[Out] char[] buffer,uint count,uint flags);
    [DllImport("cfgmgr32.dll",CharSet=CharSet.Unicode)]
    static extern uint CM_Get_DevNode_Registry_PropertyW(uint node,uint key,out uint type,
        [Out] byte[] buffer,ref uint length,uint flags);

    static string Property(uint node,uint key) {
        uint type, length=2048;
        var data=new byte[length];
        if(CM_Get_DevNode_Registry_PropertyW(node,key,out type,data,ref length,0)!=0 || type!=1) return "";
        return System.Text.Encoding.Unicode.GetString(data,0,(int)length).TrimEnd('\0');
    }
    static string[] HardwareIds(uint node) {
        uint type, length=8192;
        var data=new byte[length];
        // CM_DRP_HARDWAREID is REG_MULTI_SZ. Digitizers usage 04 is a touch screen.
        if(CM_Get_DevNode_Registry_PropertyW(node,2,out type,data,ref length,0)!=0 || type!=7)
            return new string[0];
        return System.Text.Encoding.Unicode.GetString(data,0,(int)length)
            .Split(new[]{'\0'},StringSplitOptions.RemoveEmptyEntries);
    }

    public Device[] Scan() { return Enumerate(false); }
    internal Device[] Enumerate(bool includeDisconnected) {
        uint present=includeDisconnected?0u:0x100u;
        uint count,rc;
        char[] data=null;
        for(int attempt=0;attempt<3;attempt++) {
            rc=CM_Get_Device_ID_List_SizeW(out count,null,present);
            if(rc!=0) throw new Exception("CM_Get_Device_ID_List_Size: "+rc);
            data=new char[count];
            rc=CM_Get_Device_ID_ListW(null,data,count,present);
            if(rc==0) break;
            if(rc!=26 || attempt==2) throw new Exception("CM_Get_Device_ID_List: "+rc);
        }
        var devices=new List<Device>();
        foreach(string id in new string(data).Split(new[]{'\0'},StringSplitOptions.RemoveEmptyEntries)) {
            uint node;
            if(CM_Locate_DevNodeW(out node,id,includeDisconnected?1u:0u)!=0) continue;
            string name=Property(node,13); // CM_DRP_FRIENDLYNAME
            if(name.Length==0) name=Property(node,1); // CM_DRP_DEVICEDESC
            bool controller;
            string cls=Property(node,8);
            var ids=id.StartsWith(@"HID\",StringComparison.OrdinalIgnoreCase)?HardwareIds(node):new string[0];
            if(Match(name,cls,ids,out controller))
                devices.Add(new Device {Id=id, Name=name, Controller=controller});
        }
        return devices.ToArray();
    }
    public string State(Device d) {
        uint node, flags, problem;
        if (CM_Locate_DevNodeW(out node,d.Id,0)!=0) return "missing";
        if (CM_Get_DevNode_Status(out flags,out problem,node,0)!=0) return "unknown";
        if (problem==22) return "off";
        return problem==0 && (flags & 8)!=0 ? "on" : "unknown";
    }

    public void Set(Device d, bool enable) {
        if(d.Id.Contains("\"")) throw new ArgumentException(d.Name);
        var start=new System.Diagnostics.ProcessStartInfo {
            FileName=System.IO.Path.Combine(Environment.SystemDirectory,"pnputil.exe"),
            Arguments=(enable?"/enable-device ":"/disable-device ")+"\""+d.Id+"\"",
            UseShellExecute=false, CreateNoWindow=true
        };
        using(var p=System.Diagnostics.Process.Start(start)) {
            p.WaitForExit();
            if(p.ExitCode!=0) throw new Exception(d.Name+" (PnPUtil "+p.ExitCode+")");
        }
    }
}
class Touch {
    readonly IBus bus;
    public Device[] Targets;
    public Touch(IBus bus) { this.bus=bus; Targets=bus.Scan(); }

    public string Read() {
        var states=Targets.Select(bus.State).ToArray();
        if (states.Length==0) return "error";
        if (states.All(s=>s=="on")) return "on";
        bool parentOff=Targets.Where(d=>d.Controller).Any(d=>bus.State(d)=="off");
        return Targets.Select((d,i)=>states[i]=="off" ||
            (parentOff && !d.Controller && states[i]=="missing")).All(x=>x) ? "off" : "mixed";
    }

    void Change(Device d, bool on) {
        bus.Set(d,on);
        for(int i=0;i<40;i++) {
            if(bus.State(d)==(on?"on":"off")) return;
            Thread.Sleep(150);
        }
        throw new Exception(App.T(on?"device_enable_failed":"device_disable_failed")+" "+d.Name);
    }

    public void Switch(bool on) {
        if(Targets.Length==0) throw new Exception(App.T("no_devices"));
        var undo=new Stack<Device>();
        try {
            // Enable the parent first. A disabled parent can hide all HID children.
            if(on) {
                foreach(var d in Targets.Where(x=>x.Controller)) Apply(d,true,undo);
                if(Targets.Any(x=>x.Controller)) {
                    Device[] found=null;
                    for(int i=0;i<25;i++) {
                        found=bus.Scan().Where(x=>!x.Controller).ToArray();
                        if(found.Length>0 && found.All(d=>bus.State(d)=="on" || bus.State(d)=="off") && Targets.Where(x=>!x.Controller).All(x=>found.Any(y=>y.Id==x.Id))) break;
                        found=null;
                        Thread.Sleep(400);
                    }
                    if(found==null) throw new Exception(App.T("reenumerate_failed")+" HID (10 s)");
                    Targets=Targets.Where(x=>x.Controller).Concat(found).ToArray();
                }
            }
            foreach(var d in Targets.Where(x=>!x.Controller)) Apply(d,on,undo);
            if(!on) foreach(var d in Targets.Where(x=>x.Controller)) Apply(d,false,undo);
            if(Read()!=(on?"on":"off")) throw new Exception(App.T("state_mixed"));
        } catch(Exception e) {
            string message=e.Message;
            foreach(var d in undo) {
                try {
                    for(int i=0;i<30 && bus.State(d)=="missing";i++) Thread.Sleep(150);
                    if(bus.State(d)!=(on?"off":"on")) Change(d,!on);
                } catch(Exception err) { message+="\nRollback: "+err.Message; }
            }
            throw new Exception(message,e);
        }
    }

    void Apply(Device d,bool on,Stack<Device> undo) {
        string old=bus.State(d);
        if(old==(on?"on":"off")) return;
        if(old!="on" && old!="off") throw new Exception(App.T("state_mixed")+" "+d.Name);
        undo.Push(d);
        Change(d,on);
    }
}
