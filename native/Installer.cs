using System;
using System.IO;
using System.Drawing;
using System.Diagnostics;
using System.Threading;
using System.Windows.Forms;
using System.Security.Principal;
using System.Runtime.InteropServices;
using Microsoft.Win32;

static class Installer {
    static readonly string Sid=WindowsIdentity.GetCurrent().User.Value;
    static readonly string TaskName="SurfaceTouchSwitch3-"+Sid;
    public static readonly string Folder=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),TaskName);
    public static readonly string Exe=Path.Combine(Folder,"SurfaceTouchSwitch.exe");
    static readonly string Link=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs),App.Title+" 3.lnk");
    const string Entry=@"Software\Microsoft\Windows\CurrentVersion\Uninstall\SurfaceTouchSwitch3";
    [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)]
    static extern bool MoveFileEx(string from,string to,int flags);
    public static void Start(string args) {
        Process.Start(new ProcessStartInfo(Exe,args){UseShellExecute=true});
    }
    public static bool Stop() {
        EventWaitHandle signal;
        if(!EventWaitHandle.TryOpenExisting(App.StopName,out signal)) return false;
        using(signal) signal.Set();
        using(var mutex=new Mutex(false,@"Local\SurfaceTouchSwitch.PnP.Singleton")) {
            try { if(!mutex.WaitOne(8000)) throw new TimeoutException(App.T("busy")); }
            catch(AbandonedMutexException) {}
            mutex.ReleaseMutex();
        }
        return true;
    }
    static dynamic Scheduler() {
        dynamic service=Activator.CreateInstance(Type.GetTypeFromProgID("Schedule.Service"));
        service.Connect();
        return service;
    }
    static dynamic FindTask(dynamic folder,string name) {
        try { return folder.GetTask(name); }
        catch(FileNotFoundException) { return null; }
        catch(COMException e) { if(e.ErrorCode==unchecked((int)0x80070002)) return null; throw; }
    }

    // Keep the elevated login action out of writable download directories.
    static readonly string LoginExe=Path.Combine(Folder,"Startup","SurfaceTouchSwitch.exe");
    static bool Same(string a,string b) { return String.Equals(a,b,StringComparison.OrdinalIgnoreCase); }
    static bool Active(dynamic task) {
        if(task==null || !task.Enabled) return false;
        dynamic def=task.Definition;
        if(def.Actions.Count!=1 || def.Actions[1].Type!=0) return false;
        string path=def.Actions[1].Path;
        if(!(Same(path,Exe) || Same(path,LoginExe)) || !File.Exists(path)) return false;
        for(int i=1;i<=def.Triggers.Count;i++)
            if(def.Triggers[i].Type==9 && def.Triggers[i].Enabled) return true;
        return false;
    }
    public static bool StartsAtLogin() {
        return Active(FindTask(Scheduler().GetFolder("\\"),TaskName));
    }

    static void EnsureDirectory(string path) {
        Directory.CreateDirectory(path);
        if((File.GetAttributes(path)&FileAttributes.ReparsePoint)!=0) throw new IOException(path);
    }
    public static void SetStartup(bool enable) {
        dynamic service=Scheduler();
        dynamic root=service.GetFolder("\\");
        if(!enable) {
            if(Active(FindTask(root,TaskName))) root.DeleteTask(TaskName,0);
            if(StartsAtLogin()) throw new IOException(App.T("menu_start"));
            return;
        }
        dynamic old=FindTask(root,"SurfaceTouchSwitch");
        string previous=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            @"Programs\SurfaceTouchSwitch\TouchSwitch.ps1");
        bool replace=old!=null && old.Enabled && old.Definition.Actions.Count==1 &&
            old.Definition.Actions[1].Type==0 &&
            ((string)old.Definition.Actions[1].Arguments??"").IndexOf(previous,StringComparison.OrdinalIgnoreCase)>=0;
        if(replace && MessageBox.Show(App.T("replace_start"),App.Title,MessageBoxButtons.YesNo,
            MessageBoxIcon.Question,MessageBoxDefaultButton.Button2)!=DialogResult.Yes) return;

        string current=Application.ExecutablePath;
        string target=Same(current,Exe)?Exe:LoginExe;
        if(!Same(current,target)) {
            EnsureDirectory(Folder);
            EnsureDirectory(Path.GetDirectoryName(target));
            string temp=target+"."+Guid.NewGuid();
            try {
                File.Copy(current,temp);
                if(File.Exists(target)) File.Replace(temp,target,null);
                else File.Move(temp,target);
            } finally { File.Delete(temp); }
        }
        Register(service,target);
        if(!StartsAtLogin()) throw new IOException(App.T("menu_start"));
        if(replace) {
            try { old.Enabled=false; }
            catch { root.DeleteTask(TaskName,0); throw; }
        }
    }

    static void Register(dynamic service,string path) {
        dynamic task=service.NewTask(0);
        task.Principal.UserId=Sid;
        task.Principal.LogonType=3;
        task.Principal.RunLevel=1;
        task.Settings.DisallowStartIfOnBatteries=false;
        task.Settings.StopIfGoingOnBatteries=false;
        task.Settings.StartWhenAvailable=true;
        task.Settings.ExecutionTimeLimit="PT0S";
        task.Triggers.Create(9).UserId=Sid;
        dynamic action=task.Actions.Create(0);
        action.Path=path;
        action.Arguments="/login";
        service.GetFolder("\\").RegisterTaskDefinition(TaskName,task,6,Sid,null,3);
    }
    static void Unregister(dynamic service) {
        try { service.GetFolder("\\").DeleteTask(TaskName,0); }
        catch(FileNotFoundException) {}
        catch(COMException e) { if(e.ErrorCode!=unchecked((int)0x80070002)) throw; }
        File.Delete(Link);
        Registry.CurrentUser.DeleteSubKeyTree(Entry,false);
    }
#if SETUP
    public static bool Install(string language) {
        dynamic scheduler=Scheduler();
        string legacy=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            @"Programs\SurfaceTouchSwitch\SurfaceTouchSwitch-Manager.vbs");
        if(File.Exists(legacy)) {
            MessageBox.Show("v2.x  →  "+App.T("uninstall")+"\n"+legacy,App.Title,MessageBoxButtons.OK,MessageBoxIcon.Information);
            return false;
        }
        App.Language=language;
        bool update=File.Exists(Exe);
        bool running=Stop();
        Directory.CreateDirectory(Folder);
        if((File.GetAttributes(Folder)&FileAttributes.ReparsePoint)!=0) throw new IOException(Folder);
        string tmp=Path.Combine(Folder,Guid.NewGuid()+".tmp"), backup=tmp+".bak";
        bool copied=false;
        try {
            using(var input=App.Resource("payload"))
            using(var output=File.Open(tmp,FileMode.CreateNew,FileAccess.Write)) input.CopyTo(output);
            if(update) File.Replace(tmp,Exe,backup);
            else File.Move(tmp,Exe);
            copied=true;
            Register(scheduler,Exe);
            dynamic shell=Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell"));
            dynamic shortcut=shell.CreateShortcut(Link);
            shortcut.TargetPath=Exe;
            shortcut.Arguments="/manage";
            shortcut.IconLocation=Exe+",0";
            shortcut.Save();
            using(var key=Registry.CurrentUser.CreateSubKey(Entry)) {
                key.SetValue("DisplayName",App.Title+" 3");
                key.SetValue("DisplayVersion","3.0.0-beta.3");
                key.SetValue("DisplayIcon",Exe);
                key.SetValue("InstallLocation",Folder);
                key.SetValue("UninstallString","\""+Exe+"\" /uninstall");
                key.SetValue("NoModify",1);
                key.SetValue("NoRepair",1);
            }
            File.Delete(backup);
        } catch {
            if(copied && update) File.Replace(backup,Exe,null);
            if(copied && !update) { Unregister(scheduler); File.Delete(Exe); }
            if(running && update) Start("");
            throw;
        } finally { File.Delete(tmp); }
        Start("");
        return true;
    }
#endif
    public static void Remove() {
        if(!File.Exists(Exe) || MessageBox.Show(App.T("confirm_remove"),App.Title,
            MessageBoxButtons.YesNo,MessageBoxIcon.Question,MessageBoxDefaultButton.Button2)!=DialogResult.Yes) return;
        Stop();
        Unregister(Scheduler());
        // Windows locks a running image. Rename it first so reinstall is possible immediately.
        string old=Path.Combine(Folder,Guid.NewGuid()+".old");
        File.Move(Exe,old);
        try { File.Delete(old); }
        catch(UnauthorizedAccessException) { DelayDelete(old); }
        catch(IOException) { DelayDelete(old); }
        if(Directory.GetFileSystemEntries(Folder).Length==0) Directory.Delete(Folder);
        else MoveFileEx(Folder,null,4);
        MessageBox.Show(App.T("status_missing"),App.Title);
    }
    static void DelayDelete(string file) {
        if(!MoveFileEx(file,null,4)) throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
    }
}

class Manager : Form {
    readonly ComboBox language=new ComboBox { DropDownStyle=ComboBoxStyle.DropDownList,Width=455 };
    readonly FlowLayoutPanel panel=new FlowLayoutPanel {
        AutoSize=true, FlowDirection=FlowDirection.TopDown, WrapContents=false, Padding=new Padding(20)
    };
    readonly FlowLayoutPanel actions=new FlowLayoutPanel {AutoSize=true,FlowDirection=FlowDirection.TopDown,WrapContents=false};
    public Manager() : this(App.Language) {}
    public Manager(string initialLanguage) {
        Text=App.T("manager_title");
        Icon=Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        Font=new Font("Segoe UI",10);
        StartPosition=FormStartPosition.CenterScreen;
        AutoScaleMode=AutoScaleMode.Dpi;
        FormBorderStyle=FormBorderStyle.FixedDialog;
        MaximizeBox=false;
        AutoSize=true;
        AutoSizeMode=AutoSizeMode.GrowAndShrink;
        BackColor=Color.White;
        Controls.Add(panel);
        panel.Controls.Add(new Label {Text=App.Title,Font=new Font(Font.FontFamily,17,FontStyle.Bold),AutoSize=true});
        Label status=new Label {AutoSize=true,MaximumSize=new Size(490,0)};
        panel.Controls.Add(status);
        var label=new Label {Text=App.T("language"),AutoSize=true,Margin=new Padding(3,15,3,3)};
        panel.Controls.Add(label);
        language.Items.Add(App.T("auto"));
        foreach(var lang in App.Languages) language.Items.Add(App.Load(lang)["name"]);
        language.SelectedIndex=Array.IndexOf(App.Languages,initialLanguage)+1;
        panel.Controls.Add(language);
        panel.Controls.Add(actions);
        Action render=()=>{
            status.Text="v3.0.0-beta.3   ·   "+App.T(File.Exists(Installer.Exe)?"installed_short":"status_missing");
            actions.Controls.Clear();
#if SETUP
            Add("install_update",()=>{ if(Installer.Install(Selected)) Close(); });
#else
            Add("save_language",()=>{ Save(); if(Installer.Stop()) Installer.Start(""); Close(); });
            Add("run",()=>{ Installer.Start(""); Close(); });
            Add("stop",()=>{ Installer.Stop(); Close(); });
            Add("uninstall",()=>{ Installer.Remove(); if(!File.Exists(Installer.Exe)) Close(); });
#endif
        };
        language.SelectedIndexChanged+=(s,e)=>{ App.Localize(Selected); label.Text=App.T("language"); Text=App.T("manager_title"); render(); };
        render();
    }
    string Selected {get { return language.SelectedIndex==0?"auto":App.Languages[language.SelectedIndex-1]; }}
    void Save() { App.Language=Selected; }
    void Add(string key,Action action) {
        var b=new Button {Text=App.T(key),AutoSize=true,MinimumSize=new Size(450,38),UseVisualStyleBackColor=true};
        b.Click+=(s,e)=>{ Enabled=false; try { action(); } catch(Exception err) { App.Error(err); } finally { if(!IsDisposed) Enabled=true; } };
        actions.Controls.Add(b);
    }
}
