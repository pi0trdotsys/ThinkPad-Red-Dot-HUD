// Sonda danych dla skinow holo (C# 5, .NET Framework). Uruchamiana co 10 s przez skin Top, konczy sie od razu po zapisie:
//   procs.txt  8 najwiekszych programow (nazwa;MB;procent wzgledem najwiekszego)
//   hud.txt    pamiec maszyny WSL w MB (0 = wylaczona);liczba procesow;GPU w %;dysk w % czasu;alarm 0-2;stan;szczegol;haslo
// Zastepuje powershell.exe i liczniki UsageMonitor "Process" i "GPU Engine", ktore kosztowaly wielokrotnie wiecej.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;

static class HudProbe {
  // --- GPU: laczny czas pracy silnikow karty ze sterownika (to samo zrodlo, z ktorego korzysta Process Explorer), bez drogich licznikow wydajnosci
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct OpenGdi { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Name; public uint Adapter; public int LuidLow, LuidHigh; public uint Source; }
  [DllImport("gdi32.dll")] static extern int D3DKMTOpenAdapterFromGdiDisplayName(ref OpenGdi o);
  [DllImport("gdi32.dll")] static extern int D3DKMTCloseAdapter(ref uint h);
  [DllImport("gdi32.dll")] static extern int D3DKMTQueryStatistics(IntPtr s);
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Dev { public int cb; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Name; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Str; public int Flags; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Id; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Key; }
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplayDevicesW(string d, int i, ref Dev x, int f);
  static List<long> Gpu() {
    var r = new List<long>(); string name = null; var dv = new Dev(); dv.cb = Marshal.SizeOf(typeof(Dev));
    for (int i = 0; EnumDisplayDevicesW(null, i, ref dv, 0); i++) if ((dv.Flags & 4) != 0) { name = dv.Name; break; }
    if (name == null) return r;
    var o = new OpenGdi(); o.Name = name; if (D3DKMTOpenAdapterFromGdiDisplayName(ref o) != 0) return r;
    const int size = 808, res = 24, query = 800; IntPtr b = Marshal.AllocHGlobal(size);      // D3DKMT_QUERYSTATISTICS: typ, LUID, proces, wynik, zapytanie
    Func<int, uint, bool> ask = (type, node) => { for (int i = 0; i < size; i += 8) Marshal.WriteInt64(b, i, 0); Marshal.WriteInt32(b, 0, type); Marshal.WriteInt32(b, 4, o.LuidLow); Marshal.WriteInt32(b, 8, o.LuidHigh); Marshal.WriteInt32(b, query, (int)node); return D3DKMTQueryStatistics(b) == 0; };
    if (ask(0, 0)) { int nodes = Math.Min(64, Marshal.ReadInt32(b, res + 4)); for (uint n = 0; n < nodes; n++) r.Add(ask(5, n) ? Marshal.ReadInt64(b, res) : 0); }
    Marshal.FreeHGlobal(b); D3DKMTCloseAdapter(ref o.Adapter); return r;
  }
  // --- dysk systemowy: czas bezczynnosci (IOCTL_DISK_PERFORMANCE, bez uprawnien administratora)
  [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern IntPtr CreateFileW(string n, uint acc, uint share, IntPtr sec, uint disp, uint fl, IntPtr t);
  [DllImport("kernel32.dll")] static extern bool DeviceIoControl(IntPtr h, uint code, IntPtr i, int il, byte[] o, int ol, out int ret, IntPtr ov);
  [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
  static long[] Disk() {
    var r = new long[2]; IntPtr h = CreateFileW(@"\\.\PhysicalDrive0", 0, 3, IntPtr.Zero, 3, 0, IntPtr.Zero); if (h == new IntPtr(-1)) return r;
    var o = new byte[88]; int n; if (DeviceIoControl(h, 0x70020, IntPtr.Zero, 0, o, o.Length, out n, IntPtr.Zero)) { r[0] = BitConverter.ToInt64(o, 32); r[1] = BitConverter.ToInt64(o, 56); } CloseHandle(h); return r;
  }
  static void Save(string file, string text) {      // najpierw plik tymczasowy, zeby skin nie trafil na polowe zapisu
    string tmp = file + ".tmp"; File.WriteAllText(tmp, text, new UTF8Encoding(false));
    if (File.Exists(file)) File.Replace(tmp, file, null); else File.Move(tmp, file);
  }

  // --- procesy: jedno zapytanie do jadra (nazwa, pamiec, czas procesora), bez otwierania kazdego procesu
  [DllImport("ntdll.dll")] static extern int NtQuerySystemInformation(int cls, IntPtr buf, int len, out int need);
  class Prog { public long Mem, Cpu; }
  static Dictionary<string, Prog> Procs(out int count, out long idle) {
    count = 0; idle = 0; var r = new Dictionary<string, Prog>(); int len = 1 << 20, need; IntPtr b;
    while (true) { b = Marshal.AllocHGlobal(len); int s = NtQuerySystemInformation(5, b, len, out need); if (s == 0) break; Marshal.FreeHGlobal(b); if (s != unchecked((int)0xC0000004) || len > 1 << 26) return r; len = Math.Max(len * 2, need + 65536); }
    for (IntPtr p = b; ; ) {      // SYSTEM_PROCESS_INFORMATION x64
      long cpu = Marshal.ReadInt64(p, 40) + Marshal.ReadInt64(p, 48); int next = Marshal.ReadInt32(p), nl = Marshal.ReadInt16(p, 56) / 2;
      if (Marshal.ReadInt64(p, 80) == 0) idle = cpu;
      else { string n = nl > 0 ? Marshal.PtrToStringUni(Marshal.ReadIntPtr(p, 64), nl) : "?"; if (n.EndsWith(".exe", StringComparison.OrdinalIgnoreCase)) n = n.Substring(0, n.Length - 4); Prog o; if (!r.TryGetValue(n, out o)) r[n] = o = new Prog(); o.Mem += Marshal.ReadInt64(p, 144); o.Cpu += cpu; count++; }
      if (next == 0) break; p = IntPtr.Add(p, next);
    }
    Marshal.FreeHGlobal(b); return r;
  }
  [StructLayout(LayoutKind.Sequential)] struct Power { public byte Ac, Flag, Pct, Saver; public int Left, Full; }
  [DllImport("kernel32.dll")] static extern bool GetSystemPowerStatus(out Power p);
  [StructLayout(LayoutKind.Sequential)] struct MemEx { public int Len, Load; public ulong a, b, c, d, e, f, g; }
  [DllImport("kernel32.dll")] static extern bool GlobalMemoryStatusEx(ref MemEx m);
  static string Clean(string s) { var n = new StringBuilder(); foreach (char ch in s) if (char.IsLetterOrDigit(ch) || ch == '_' || ch == '.' || ch == '-' || ch == ' ') n.Append(ch); if (n.Length > 18) n.Length = 18; return n.ToString(); }

  // --- haslo pod zegarem: swieta i szczegolne dni, potem pora dnia; zmienia sie co godzine
  static string Phrase(DateTime t) {
    int h = t.Hour, md = t.Month * 100 + t.Day; bool we = t.DayOfWeek == DayOfWeek.Saturday || t.DayOfWeek == DayOfWeek.Sunday; string[] s;
    if (md >= 1224 && md <= 1226) s = new[] { "MERRY CHRISTMAS, THE SERVERS CAN WAIT", "SILENT NIGHT, QUIET FANS" };
    else if (md == 1231) s = new[] { "LAST COMMIT OF THE YEAR", h >= 18 ? "COUNTDOWN TO A NEW EPOCH" : "TIME TO CLOSE THE OLD BRANCHES" };
    else if (md == 101) s = new[] { "NEW YEAR, CLEAN WORKING TREE" };
    else if (h < 5) s = new[] { "NIGHT CITY NEVER SLEEPS, YOU SHOULD", "THE BUG WILL STILL BE THERE TOMORROW", "GHOST SHIFT IN PROGRESS" };
    else if (h < 9) s = we ? new[] { "SLOW BOOT, NO ALARMS TODAY", "WEEKEND MODE LOADED" } : t.DayOfWeek == DayOfWeek.Monday ? new[] { "MONDAY DETECTED, COFFEE FIRST", "NEW WEEK, CLEAN BUFFER" } : new[] { "GOOD MORNING, OPERATOR", "COFFEE FIRST, THEN THE TERMINAL", "SYSTEMS WARM, DAY LOADING" };
    else if (we) s = h < 18 ? new[] { "WEEKEND MODE, SIDE PROJECTS ONLY", "NO TICKETS TODAY", "GO OUTSIDE, THE HOLOGRAM WILL WAIT" } : new[] { "WEEKEND EVENING, LOW POWER MODE", "NOTHING IS ON FIRE, ENJOY IT" };
    else if (h < 12) s = new[] { "DEEP WORK WINDOW IS OPEN", "BEST HOURS FOR HARD PROBLEMS", "ONE THING AT A TIME" };
    else if (h < 14) s = new[] { "HUMANS NEED FUEL TOO", "LUNCH IS A VALID COMMAND" };
    else if (h < 17) s = t.DayOfWeek == DayOfWeek.Friday ? new[] { "FRIDAY, DO NOT DEPLOY", "ALMOST THERE, SAVE YOUR WORK" } : new[] { "KEEP THE SIGNAL, DROP THE NOISE", "SMALL COMMITS, STEADY HANDS", "STAND UP, STRETCH, CONTINUE" };
    else if (h < 20) s = t.DayOfWeek == DayOfWeek.Friday ? new[] { "WEEKEND IS LOADING" } : new[] { "DAY SHIFT IS OVER, PUSH AND REST", "WRAP UP, TOMORROW HAS A SLOT" };
    else s = new[] { "NEON HOURS", "LATE SESSION, SAVE OFTEN", "THE CITY GLOWS, SO DOES THE TERMINAL" };
    return s[(t.DayOfYear * 7 + h) % s.Length];
  }

  // argumenty: katalog, temperatura w kelwinach (podaje ja skin Top)
  static int Main(string[] a) {
    string dir = a.Length > 0 ? a[0] : AppDomain.CurrentDomain.BaseDirectory; double temp = 0; if (a.Length > 1) double.TryParse(a[1], out temp); if (temp > 200) temp -= 273;
    int count; long idle; var ps = Procs(out count, out idle); Prog vm; long wsl = ps.TryGetValue("vmmemWSL", out vm) ? vm.Mem : 0;
    var top = new List<KeyValuePair<string, Prog>>(ps); top.Sort((x, y) => y.Value.Mem.CompareTo(x.Value.Mem));
    var sb = new StringBuilder();
    for (int i = 0; i < 8 && i < top.Count; i++) sb.Append(Clean(top[i].Key)).Append(';').Append((top[i].Value.Mem + 524288) / 1048576).Append(';').Append((int)Math.Round(100.0 * top[i].Value.Mem / Math.Max(1, top[0].Value.Mem))).Append('\n');
    Save(Path.Combine(dir, "procs.txt"), sb.ToString());
    // GPU, dysk i procesor: roznica wzgledem poprzedniego uruchomienia, czyli srednia z ostatnich ~10 s
    long now = DateTime.UtcNow.Ticks; var g = Gpu(); var d = Disk(); string sf = Path.Combine(dir, "hud-state.txt"), busy = ""; double gp = 0, io = 0, cpu = 0, best = 0;
    try { var ln = File.ReadAllLines(sf); var s = Array.ConvertAll(ln[0].Split(';'), long.Parse); double dt = now - s[0], dq = d[1] - s[2];
      if (dt > 0 && dt < 6e8) {
        if (dq > 0) io = 100 * (1 - (d[0] - s[1]) / dq); for (int i = 0; i < g.Count && i + 4 < s.Length; i++) gp = Math.Max(gp, 100.0 * (g[i] - s[i + 4]) / dt);
        cpu = 100 * (1 - (idle - s[3]) / (dt * Environment.ProcessorCount));
        for (int i = 1; i < ln.Length; i++) { int k = ln[i].LastIndexOf('|'); Prog o; if (k < 1 || !ps.TryGetValue(ln[i].Substring(0, k), out o)) continue; double v = o.Cpu - long.Parse(ln[i].Substring(k + 1)); if (v > best) { best = v; busy = ln[i].Substring(0, k); } } } } catch { }
    var st = new StringBuilder(now + ";" + d[0] + ";" + d[1] + ";" + idle); foreach (long x in g) st.Append(';').Append(x); foreach (var x in ps) st.Append('\n').Append(x.Key).Append('|').Append(x.Value.Cpu); File.WriteAllText(sf, st.ToString());
    // stan komputera: najwazniejsza rzecz jednym haslem, bez powtarzania liczb z paneli
    Power pw; GetSystemPowerStatus(out pw); bool dc = pw.Ac == 0; var mem = new MemEx(); mem.Len = Marshal.SizeOf(typeof(MemEx)); GlobalMemoryStatusEx(ref mem);
    double free = 99; try { free = new DriveInfo("C").AvailableFreeSpace / 1073741824.0; } catch { }
    string who = busy == "" ? "WORKING" : "BUSY: " + Clean(busy).ToUpperInvariant(), fat = top.Count > 0 ? "MOST: " + Clean(top[0].Key).ToUpperInvariant() : ""; int lv; string s1, s2;
    if (dc && pw.Pct <= 15) { lv = 2; s1 = "POWER CRITICAL"; s2 = "PLUG IN NOW"; }
    else if (temp >= 90) { lv = 2; s1 = "CORE OVERHEAT"; s2 = who; }
    else if (free < 5) { lv = 2; s1 = "DISK ALMOST FULL"; s2 = "CLEAN UP DRIVE C"; }
    else if (mem.Load >= 92) { lv = 1; s1 = "MEMORY TIGHT"; s2 = fat; }
    else if (temp >= 80) { lv = 1; s1 = "RUNNING HOT"; s2 = who; }
    else if (cpu >= 60) { lv = 1; s1 = "HEAVY LOAD"; s2 = who; }
    else if (dc) { lv = 0; s1 = "OFF THE GRID"; s2 = "RUNNING ON BATTERY"; }
    else if (gp >= 50) { lv = 0; s1 = "GPU AT WORK"; s2 = who; }
    else if (io >= 60) { lv = 0; s1 = "DISK AT WORK"; s2 = who; }
    else if (cpu >= 20) { lv = 0; s1 = "IN THE FLOW"; s2 = who; }
    else { lv = 0; s1 = "ALL QUIET"; s2 = "READY FOR INPUT"; }
    Func<double, int> cl = v => (int)Math.Round(Math.Max(0, Math.Min(100, v)));
    Save(Path.Combine(dir, "hud.txt"), wsl / 1048576 + ";" + count + ";" + cl(gp) + ";" + cl(io) + ";" + lv + ";" + s1 + ";" + s2 + ";" + Phrase(DateTime.Now) + "\n");
    return 0;
  }
}