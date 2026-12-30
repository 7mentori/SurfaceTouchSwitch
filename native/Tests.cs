using System;
using System.Collections.Generic;
using System.Linq;
using System.IO;
using System.Drawing;
using System.Reflection;

class Fake : IBus {
    Device parent=new Device{Id="P", Controller=true}, hid=new Device{Id="H"};
    public Dictionary<string,string> states=new Dictionary<string,string>{{"P","on"},{"H","on"}};
    public string log="", fail="";
    public Device[] Scan() { return states["P"]=="off"?new[]{parent}:new[]{parent,hid}; }
    public string State(Device d) { return d==hid && states["P"]=="off"?"missing":states[d.Id]; }
    public void Set(Device d,bool on) {
        log+=d.Id+(on?"+":"-");
        states[d.Id]=on?"on":"off";
        if(fail==d.Id) { fail=""; throw new Exception("driver"); }
    }
}
class Tests {
    static void Check(bool ok,string name) {
        if(!ok) throw new Exception(name);
        Console.WriteLine("PASS "+name);
    }
    [STAThread]
    static int Main(string[] args) {
        try { Run(args); return 0; }
        catch(Exception e) {
            for(;e!=null;e=e.InnerException) Console.WriteLine(e.GetType().Name+" "+e.Message+" "+e.StackTrace);
            return 1;
        }
    }
    static void Run(string[] args) {
        if(args.Contains("probe")) {
            var live=new WindowsBus();
            var targets=live.Scan();
            Console.WriteLine("Targets: "+targets.Length);
            foreach(var d in targets) Console.WriteLine(d.Name+" "+live.State(d));
            foreach(var d in live.Enumerate(true).Where(x=>!targets.Any(t=>t.Id==x.Id)))
                Console.WriteLine("Offline (diagnostics only): "+d.Name);
            return;
        }
        if(args.Contains("verify")) {
            var setup=Assembly.LoadFile(Path.GetFullPath(@"bin\tools\Setup.exe"));
            var setupApp=setup.GetType("App");
            setupApp.GetMethod("Localize").Invoke(null,new object[]{"zh-TW"});
            using(var form=(System.Windows.Forms.Form)Activator.CreateInstance(setup.GetType("Manager"),new object[]{"zh-TW"}))
                Check(form.Text==App.Load("zh-TW")["manager_title"],"setup construction");
            using(var s=setup.GetManifestResourceStream("payload"))
            using(var buffer=new MemoryStream()) {
                s.CopyTo(buffer);
                Check(buffer.ToArray().SequenceEqual(File.ReadAllBytes(@"bin\release\SurfaceTouchSwitch.exe")),"setup payload");
            }
            return;
        }
        App.Localize("zh-TW");
        var messages=new List<string>();
        var simulated=new Fake();
        var device=new Touch(simulated);
        Tray.SwitchAndNotify(device,false,messages.Add).GetAwaiter().GetResult();
        Tray.SwitchAndNotify(device,true,messages.Add).GetAwaiter().GetResult();
        Check(messages.SequenceEqual(new[]{"觸控螢幕關閉","觸控螢幕開啟"}),"one notification per switch");
        simulated.fail="H";
        try { Tray.SwitchAndNotify(device,false,messages.Add).GetAwaiter().GetResult(); }
        catch(Exception e) { if(e.Message!="driver") throw; }
        Check(messages.Count==2,"no success notification on failure");
        App.Localize("en-US");
        foreach(var lang in App.Languages)
            Check(App.Load("en-US").Keys.All(k=>!String.IsNullOrWhiteSpace(App.Load(lang)[k])),lang);
        foreach(string lang in App.Languages) {
            App.Localize(lang);
            bool startup=false,quit=false;
            string sequence="";
            using(var menu=Tray.MakeMenu(on=>sequence+=on?"+":"-",()=>startup,on=>startup=on,()=>quit=true)) {
                var auto=(System.Windows.Forms.ToolStripMenuItem)menu.Items[2];
                menu.Items[0].PerformClick();
                menu.Items[1].PerformClick();
                auto.PerformClick();
                Check(startup && auto.Checked && sequence=="+-" && menu.Items.Count==4,lang+" actions");
                auto.PerformClick();
                menu.Items[3].PerformClick();
                Check(!startup && !auto.Checked && quit,lang+" uncheck and exit");
                if(lang=="zh-TW") Check(String.Join("|",menu.Items.Cast<System.Windows.Forms.ToolStripItem>().Select(x=>x.Text))=="啟用|禁用|跟隨開機啟動|離開" &&
                    App.T("notice_on")=="觸控螢幕開啟" && App.T("notice_off")=="觸控螢幕關閉","zh-TW text");
            }
        }
        App.Localize("en-US");
        foreach(var name in new[]{"enabled","disabled","mixed"})
            using(var stream=App.Resource("touch-"+name+".ico"))
            using(var icon=new Icon(stream,16,16)) Check(icon.Width>0,name);
        bool controller;
        Check(!WindowsBus.Match("HID-compliant touch pad","HIDClass",new string[0],out controller) &&
              !WindowsBus.Match("Touchscreen","Mouse",new string[0],out controller) &&
              WindowsBus.Match("HID-compliant touch screen (2)","HIDClass",new string[0],out controller) &&
              WindowsBus.Match("Intel(R) Precise Touch Device","System",new string[0],out controller) && controller,"allowlist");
        Check(WindowsBus.Match("符合 HID 標準的觸控式螢幕","HIDClass",new string[0],out controller) && !controller,"SP7 zh-TW display name");
        Check(WindowsBus.Match("Localized device","HIDClass",new[]{"HID_DEVICE","HID_DEVICE_UP:000D_U:0004"},out controller) && !controller,"touchscreen usage");
        Check(!WindowsBus.Match("Touch pad","HIDClass",new[]{"HID_DEVICE_UP:000D_U:0005"},out controller) &&
              !WindowsBus.Match("Pen","HIDClass",new[]{"HID_DEVICE_UP:000D_U:0002"},out controller) &&
              !WindowsBus.Match("Other","Mouse",new[]{"HID_DEVICE_UP:000D_U:0004"},out controller),"exclude touchpad, pen and non-HID");
        using(var form=new Manager("en-US")) Check(form.Controls.Count>0,"manager construction");
        var bus=new Fake();
        var touch=new Touch(bus);
        touch.Switch(false);
        Check(touch.Read()=="off" && bus.log=="H-P-","disable order");
        touch=new Touch(bus);
        touch.Switch(true);
        Check(touch.Read()=="on" && bus.log=="H-P-P+H+","rediscovery on restart");
        bus.log="";
        bus.fail="P";
        try { touch.Switch(false); } catch(Exception e) { Check(e.Message=="driver","driver error"); }
        Check(bus.log=="H-P-P+H+" && touch.Read()=="on","rollback");
        bus.log="";
        touch.Switch(false);
        bus.fail="H";
        bus.log="";
        try { touch.Switch(true); } catch(Exception e) { Check(e.Message=="driver","enable failed"); }
        Check(bus.log=="P+H+H-P-" && touch.Read()=="off","enable rollback");
        bus.fail="";
        touch.Switch(true);
        bus.states["H"]="unknown";
        bus.log="";
        try { touch.Switch(false); } catch {}
        Check(bus.log=="" && touch.Read()=="mixed","unknown blocked");
    }
}
