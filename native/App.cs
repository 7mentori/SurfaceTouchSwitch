using System;
using System.IO;
using System.Drawing;
using System.Collections.Generic;
using System.Globalization;
using System.Reflection;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;
using System.Web.Script.Serialization;
using Microsoft.Win32;

[assembly: AssemblyVersion("3.0.0.0")]
[assembly: AssemblyInformationalVersion("3.0.0-beta.3")]
[assembly: AssemblyProduct("Surface Touch Switch")]
[assembly: AssemblyTitle("Surface Touch Switch")]
class App {
    public const string Title="Surface Touch Switch";
    public const string Pref=@"HKEY_CURRENT_USER\Software\SurfaceTouchSwitch3";
    public const string StopName=@"Local\SurfaceTouchSwitch3.Stop";
    public static readonly string[] Languages={"en-US","zh-TW","zh-CN","ja-JP","ko-KR","de-DE","fr-FR","es-ES"};
    static Dictionary<string,string> strings;
    public static Stream Resource(string name) {
        return Assembly.GetExecutingAssembly().GetManifestResourceStream(name);
    }
    public static Dictionary<string,string> Load(string lang) {
        using(var reader=new StreamReader(Resource(lang+".json")))
            return new JavaScriptSerializer().Deserialize<Dictionary<string,string>>(reader.ReadToEnd());
    }
    public static string T(string key) { return strings[key]; }
    public static string Language {
        get { return (string)Registry.GetValue(Pref,"Language","auto")??"auto"; }
        set { Registry.SetValue(Pref,"Language",value); Localize(value); }
    }
    public static void Localize(string lang) {
        var ci=CultureInfo.CurrentUICulture;
        if(!Languages.Contains(lang)) lang=ci.TwoLetterISOLanguageName=="zh" ?
            (new[]{"zh-TW","zh-HK","zh-MO","zh-Hant"}.Contains(ci.Name)?"zh-TW":"zh-CN") :
            Languages.FirstOrDefault(s=>s.StartsWith(ci.TwoLetterISOLanguageName+"-"))??"en-US";
        strings=Load(lang);
    }
    public static void Error(Exception e) {
        try {
            var dir=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"SurfaceTouchSwitch");
            Directory.CreateDirectory(dir);
            File.AppendAllText(Path.Combine(dir,"v3.log"),DateTime.Now+" "+e+"\r\n");
        } catch {}
        MessageBox.Show(e.Message,Title,MessageBoxButtons.OK,MessageBoxIcon.Error);
    }
    [STAThread]
    static void Main(string[] args) {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        Application.ThreadException+=(s,e)=>Error(e.Exception);
        try {
            Localize(Language);
#if SETUP
            Application.Run(new Manager());
#else
            if(args.Contains("/uninstall")) { Installer.Remove(); return; }
            if(args.Contains("/manage")) { Application.Run(new Manager()); return; }
            using(var mutex=new Mutex(false,@"Local\SurfaceTouchSwitch.PnP.Singleton")) {
                try { if(!mutex.WaitOne(0)) {
                    if(!args.Contains("/login")) MessageBox.Show(Title+"  →  "+T("exit")+"  →  "+T("run"),Title);
                    return;
                } } catch(AbandonedMutexException) {}
                try { Run(); } finally { mutex.ReleaseMutex(); }
            }
#endif
        } catch(Exception e) { Error(e); }
    }
    static void Run() {
        var touch=new Touch(new WindowsBus());
        if(touch.Targets.Length==0) throw new Exception(T("no_devices"));
        if(touch.Targets.Any(d=>d.Controller) && !Equals(Registry.GetValue(Pref,"Controller",0),1)) {
            if(MessageBox.Show(T("compat_body"),T("compat_title"),MessageBoxButtons.YesNo,
                MessageBoxIcon.Warning,MessageBoxDefaultButton.Button2)!=DialogResult.Yes) return;
            Registry.SetValue(Pref,"Controller",1);
        }
        using(var tray=new Tray(touch)) Application.Run();
    }
}

class Tray : IDisposable {
    internal static ContextMenuStrip MakeMenu(Action<bool> set,Func<bool> readStart,Action<bool> setStart,Action exit) {
        var m=new ContextMenuStrip();
        m.Items.Add(App.T("menu_on"),null,(s,e)=>set(true));
        m.Items.Add(App.T("menu_off"),null,(s,e)=>set(false));
        var auto=new ToolStripMenuItem(App.T("menu_start"));
        Action refresh=()=>{
            try { auto.Checked=readStart(); auto.Enabled=true; auto.ToolTipText=""; }
            catch(Exception error) { auto.Checked=false; auto.Enabled=false; auto.ToolTipText=error.Message; }
        };
        m.Opening+=(s,e)=>refresh();
        auto.Click+=(s,e)=>{
            try { setStart(!auto.Checked); }
            catch(Exception error) { App.Error(error); }
            finally { refresh(); }
        };
        m.Items.Add(auto);
        m.Items.Add(App.T("menu_exit"),null,(s,e)=>exit());
        return m;
    }
    readonly Touch touch;
    readonly NotifyIcon icon=new NotifyIcon();
    readonly ContextMenuStrip menu;
    readonly System.Windows.Forms.Timer timer=new System.Windows.Forms.Timer { Interval=2000 };
    readonly EventWaitHandle stop=new EventWaitHandle(false,EventResetMode.AutoReset,App.StopName);
    readonly Dictionary<string,Icon> icons=new Dictionary<string,Icon>();
    bool busy;
    public Tray(Touch t) {
        touch=t;
        foreach(var name in new[]{"enabled","disabled","mixed"}) {
            using(var stream=App.Resource("touch-"+name+".ico"))
                icons[name]=new Icon(stream,SystemInformation.SmallIconSize);
        }
        menu=MakeMenu(Switch,Installer.StartsAtLogin,Installer.SetStartup,Application.ExitThread);
        icon.ContextMenuStrip=menu;
        icon.MouseClick+=(s,e)=>{ if(e.Button==MouseButtons.Left && !busy) Switch(touch.Read()!="on"); };
        timer.Tick+=(s,e)=>{
            if(busy) return;
            if(stop.WaitOne(0)) Application.ExitThread();
            else Refresh();
        };
        Refresh();
        icon.Visible=true;
        timer.Start();
    }
    void Refresh() {
        if(busy) return;
        string state=touch.Read();
        icon.Icon=icons[state=="on"?"enabled":state=="off"?"disabled":"mixed"];
        string tip=App.T("tray_"+state);
        icon.Text=tip.Substring(0,Math.Min(tip.Length,63));
    }
    internal static async Task SwitchAndNotify(Touch target,bool enable,Action<string> notify) {
        await Task.Run(()=>target.Switch(enable));
        notify(App.T(enable?"notice_on":"notice_off"));
    }
    async void Switch(bool enable) {
        if(busy) return;
        busy=true;
        menu.Enabled=false;
        try {
            await SwitchAndNotify(touch,enable,text=>icon.ShowBalloonTip(1000,App.Title,text,ToolTipIcon.Info));
        } catch(Exception e) { App.Error(e); }
        finally { busy=false; menu.Enabled=true; Refresh(); }
    }
    public void Dispose() {
        timer.Dispose();
        icon.Visible=false;
        icon.Dispose();
        menu.Dispose();
        stop.Dispose();
        foreach(var image in icons.Values) image.Dispose();
    }
}
