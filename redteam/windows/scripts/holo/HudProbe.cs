// Sonda danych dla skinow holo (C# 5, .NET Framework). Uruchamiana co 10 s przez skin Top, konczy sie od razu po zapisie:
//   procs.txt  8 najwiekszych programow (nazwa;MB;procent wzgledem najwiekszego)
//   hud.txt    pamiec maszyny WSL w MB (0 = wylaczona);liczba procesow;GPU w %;dysk w % czasu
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

  static int Main(string[] a) {
    string dir = a.Length > 0 ? a[0] : AppDomain.CurrentDomain.BaseDirectory;
    var sum = new Dictionary<string, long>(); long wsl = 0; var ps = Process.GetProcesses();
    foreach (var p in ps) { long m = p.WorkingSet64, o; string n = p.ProcessName; sum.TryGetValue(n, out o); sum[n] = o + m; if (n == "vmmemWSL" || n == "vmmem") wsl += m; }
    var top = new List<KeyValuePair<string, long>>(sum); top.Sort((x, y) => y.Value.CompareTo(x.Value));
    var sb = new StringBuilder();
    for (int i = 0; i < 8 && i < top.Count; i++) {
      var n = new StringBuilder(); foreach (char ch in top[i].Key) if (char.IsLetterOrDigit(ch) || ch == '_' || ch == '.' || ch == '-' || ch == ' ') n.Append(ch); if (n.Length > 18) n.Length = 18;
      sb.Append(n).Append(';').Append((top[i].Value + 524288) / 1048576).Append(';').Append((int)Math.Round(100.0 * top[i].Value / Math.Max(1, top[0].Value))).Append('\n');
    }
    Save(Path.Combine(dir, "procs.txt"), sb.ToString());
    // GPU i dysk: roznica wzgledem poprzedniego uruchomienia, czyli srednia z ostatnich ~10 s
    long now = DateTime.UtcNow.Ticks; var g = Gpu(); var d = Disk(); string sf = Path.Combine(dir, "hud-state.txt"); double gp = 0, io = 0;
    try { var s = Array.ConvertAll(File.ReadAllText(sf).Trim().Split(';'), long.Parse); double dt = now - s[0], dq = d[1] - s[2];
      if (dt > 0 && dt < 6e8) { if (dq > 0) io = 100 * (1 - (d[0] - s[1]) / dq); for (int i = 0; i < g.Count && i + 3 < s.Length; i++) gp = Math.Max(gp, 100.0 * (g[i] - s[i + 3]) / dt); } } catch { }
    var st = new StringBuilder(now + ";" + d[0] + ";" + d[1]); foreach (long x in g) st.Append(';').Append(x); File.WriteAllText(sf, st.ToString());
    Func<double, int> cl = v => (int)Math.Round(Math.Max(0, Math.Min(100, v)));
    Save(Path.Combine(dir, "hud.txt"), wsl / 1048576 + ";" + ps.Length + ";" + cl(gp) + ";" + cl(io) + "\n");
    return 0;
  }
}