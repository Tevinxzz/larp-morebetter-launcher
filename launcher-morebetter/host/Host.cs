// LARP-MoreBetter-Launcher.exe: janela própria com WebView2 (o mesmo motor da janela do VODKA), sem o Edge.
// Sobe o MoreBetterLauncher.ps1 escondido, lê o endereço local dele e mostra a página. Fechar a janela encerra o servidor.
// Compilar: csc /target:winexe /platform:x64 /r:runtime\Microsoft.Web.WebView2.Core.dll /r:runtime\Microsoft.Web.WebView2.WinForms.dll Host.cs
using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Threading.Tasks;
using System.Windows.Forms;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

static class Program {
    static string Dir = AppDomain.CurrentDomain.BaseDirectory;
    static string Runtime = Path.Combine(Dir, "launcher-morebetter", "runtime");

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern IntPtr LoadLibrary(string path);
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string c, string t);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);

    [STAThread]
    static void Main() {
        AppDomain.CurrentDomain.AssemblyResolve += (s, e) => {
            string f = Path.Combine(Runtime, new AssemblyName(e.Name).Name + ".dll");
            return File.Exists(f) ? Assembly.LoadFrom(f) : null;
        };
        // Uma janela só: abrir de novo traz a que já está aberta para a frente.
        bool first;
        var mutex = new System.Threading.Mutex(true, "LARP-MoreBetter-Launcher-1", out first);
        if (!first) {
            IntPtr h = FindWindow(null, "LARP More Better");
            if (h != IntPtr.Zero) { ShowWindow(h, 9); SetForegroundWindow(h); }
            return;
        }
        GC.KeepAlive(mutex);
        LoadLibrary(Path.Combine(Runtime, "WebView2Loader.dll"));
        Application.EnableVisualStyles();
        SetProcessDPIAware();
        Application.Run(new MainForm());
    }
}

class MainForm : Form {
    [DllImport("user32.dll")] static extern bool ReleaseCapture();
    [DllImport("user32.dll")] static extern IntPtr SendMessage(IntPtr h, int msg, IntPtr w, IntPtr l);
    [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr h, int attr, ref int val, int size);

    const int Grip = 5;
    [DllImport("user32.dll")] static extern int GetSystemMetrics(int i);
    Process server;
    WebView2 web;
    string dir = AppDomain.CurrentDomain.BaseDirectory;

    public MainForm() {
        Text = "LARP More Better";
        try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); } catch { }
        FormBorderStyle = FormBorderStyle.None;
        BackColor = Color.FromArgb(18, 17, 16);
        StartPosition = FormStartPosition.CenterScreen;
        AutoScaleMode = AutoScaleMode.Dpi;
        Size = new Size(1240, 820);
        MinimumSize = new Size(940, 620);
        Padding = new Padding(Grip);
        DoubleBuffered = true;
        web = new WebView2 { Dock = DockStyle.Fill, DefaultBackgroundColor = Color.FromArgb(18, 17, 16) };
        Controls.Add(web);
        Load += async (s, e) => await Start();
        FormClosing += (s, e) => { try { web.Dispose(); } catch { } StopServer(); };
    }

    protected override CreateParams CreateParams {
        get { var cp = base.CreateParams; cp.Style |= 0x00020000 | 0x00040000; /* minimizar pela barra de tarefas, redimensionar */ return cp; }
    }

    protected override void OnHandleCreated(EventArgs e) {
        base.OnHandleCreated(e);
        int round = 2; try { DwmSetWindowAttribute(Handle, 33, ref round, 4); } catch { }
        int dark = 1; try { DwmSetWindowAttribute(Handle, 20, ref dark, 4); } catch { }
    }

    // Bordas para redimensionar a janela sem moldura.
    protected override void WndProc(ref Message m) {
        if (m.Msg == 0x0083 && m.WParam != IntPtr.Zero) { m.Result = IntPtr.Zero; return; } // sem moldura nativa: a página desenha a barra
        if (m.Msg == 0x0084 && WindowState == FormWindowState.Normal) {
            base.WndProc(ref m);
            var p = PointToClient(new Point(m.LParam.ToInt32() & 0xffff, (int)((m.LParam.ToInt64() >> 16) & 0xffff)));
            bool l = p.X < Grip, r = p.X >= ClientSize.Width - Grip, t = p.Y < Grip, b = p.Y >= ClientSize.Height - Grip;
            if (t && l) m.Result = (IntPtr)13; else if (t && r) m.Result = (IntPtr)14; else if (b && l) m.Result = (IntPtr)16;
            else if (b && r) m.Result = (IntPtr)17; else if (l) m.Result = (IntPtr)10; else if (r) m.Result = (IntPtr)11;
            else if (t) m.Result = (IntPtr)12; else if (b) m.Result = (IntPtr)15;
            return;
        }
        base.WndProc(ref m);
    }

    async Task Start() {
        string ps1 = Path.Combine(dir, "launcher-morebetter", "MoreBetterLauncher.ps1");
        if (!File.Exists(ps1)) { MessageBox.Show("Não achei " + ps1, Text); Close(); return; }
        var si = new ProcessStartInfo("powershell.exe",
            "-NoProfile -STA -ExecutionPolicy Bypass -File \"" + ps1 + "\" -HostPid " + Process.GetCurrentProcess().Id) {
            UseShellExecute = false, CreateNoWindow = true, RedirectStandardOutput = true, WorkingDirectory = dir,
            StandardOutputEncoding = System.Text.Encoding.UTF8
        };
        server = Process.Start(si);
        string url = await Task.Run(() => {
            string line;
            while ((line = server.StandardOutput.ReadLine()) != null) if (line.StartsWith("URL: ")) return line.Substring(5).Trim();
            return null;
        });
        if (url == null) { MessageBox.Show("O servidor do launcher não iniciou.", Text); Close(); return; }
        Task.Run(() => { try { server.StandardOutput.ReadToEnd(); } catch { } });

        string data = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "LARP-MoreBetter-Launcher", "webview2");
        var opts = new CoreWebView2EnvironmentOptions("--disable-features=msSmartScreenProtection,Translate --disable-background-timer-throttling");
        CoreWebView2Environment env;
        try { env = await CoreWebView2Environment.CreateAsync(null, data, opts); }
        catch (Exception ex) { MessageBox.Show("O WebView2 Runtime da Microsoft não está instalado.\n\n" + ex.Message, Text); Close(); return; }
        await web.EnsureCoreWebView2Async(env);
        var c = web.CoreWebView2;
        c.Settings.AreDefaultContextMenusEnabled = false;
        c.Settings.IsStatusBarEnabled = false;
        c.Settings.IsZoomControlEnabled = false;
        c.Settings.AreBrowserAcceleratorKeysEnabled = false;
        c.Settings.IsPasswordAutosaveEnabled = false;
        c.Settings.IsGeneralAutofillEnabled = false;
        // Links externos abrem no navegador padrão; a janela só mostra a página local.
        c.NewWindowRequested += (s, e) => { e.Handled = true; };
        c.NavigationStarting += (s, e) => { if (!e.Uri.StartsWith(url)) e.Cancel = true; };
        c.WebMessageReceived += (s, e) => OnPageMessage(e.TryGetWebMessageAsString());
        await c.AddScriptToExecuteOnDocumentCreatedAsync("window.MB_HOST = 'webview2'");
        c.Navigate(url);
    }

    void OnPageMessage(string msg) {
        switch (msg) {
            case "drag": ReleaseCapture(); SendMessage(Handle, 0xA1, (IntPtr)2, IntPtr.Zero); break;
            case "min": WindowState = FormWindowState.Minimized; break;
            case "max": WindowState = WindowState == FormWindowState.Maximized ? FormWindowState.Normal : FormWindowState.Maximized; break;
            case "close": Close(); break;
        }
        if (msg == "max" || msg == "drag") try { web.CoreWebView2.PostWebMessageAsString(WindowState == FormWindowState.Maximized ? "maximized" : "normal"); } catch { }
    }

    protected override void OnResize(EventArgs e) {
        base.OnResize(e);
        int edge = GetSystemMetrics(32) + GetSystemMetrics(92);
        Padding = WindowState == FormWindowState.Maximized ? new Padding(edge) : new Padding(Grip);
        try { if (web != null && web.CoreWebView2 != null) web.CoreWebView2.PostWebMessageAsString(WindowState == FormWindowState.Maximized ? "maximized" : "normal"); } catch { }
    }

    void StopServer() {
        try { if (server != null && !server.HasExited) server.Kill(); } catch { }
    }
}
