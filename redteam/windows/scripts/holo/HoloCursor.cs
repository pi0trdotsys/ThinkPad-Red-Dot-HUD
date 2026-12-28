// Kursory "RedTeam Holo": .cur (32/48/64/96 px) i .ani. Rysowane w ukladzie 32x32. C# 5, GDI+.
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;

public static class HoloCursor {
  static readonly int[] Sizes = { 32, 48, 64, 96 };
  static readonly Color R = Color.FromArgb(255, 255, 42, 31), Hot = Color.FromArgb(255, 255, 215, 200), Dark = Color.FromArgb(235, 12, 4, 6);
  static PointF Q(double x, double y) { return new PointF((float)x, (float)y); }
  static void Line(Graphics g, Color c, float w, params PointF[] p) {
    using (var d = new Pen(Dark, w + 2f)) { d.LineJoin = LineJoin.Round; d.StartCap = d.EndCap = LineCap.Round; g.DrawLines(d, p); }
    using (var d = new Pen(c, w)) { d.LineJoin = LineJoin.Round; g.DrawLines(d, p); }
  }
  static void Ring(Graphics g, float x, float y, float r, float w, float st, float sw, Color c) {
    using (var d = new Pen(Dark, w + 2f)) g.DrawArc(d, x - r, y - r, 2 * r, 2 * r, st, sw); using (var d = new Pen(c, w)) g.DrawArc(d, x - r, y - r, 2 * r, 2 * r, st, sw);
  }
  static void Dot(Graphics g, float x, float y, float r, Color c) { using (var b = new SolidBrush(Dark)) g.FillEllipse(b, x - r - 1, y - r - 1, 2 * r + 2, 2 * r + 2); using (var b = new SolidBrush(c)) g.FillEllipse(b, x - r, y - r, 2 * r, 2 * r); }
  static void Arrow(Graphics g) {
    var p = new[] { Q(1.6, 1.6), Q(22, 11.2), Q(13, 13.4), Q(9.4, 22) };
    foreach (float w in new[] { 5f, 3.4f }) using (var n = new Pen(Color.FromArgb(38, 255, 42, 31), w)) { n.LineJoin = LineJoin.Round; g.DrawPolygon(n, p); }
    using (var b = new SolidBrush(Dark)) g.FillPolygon(b, p); using (var n = new Pen(R, 1.7f)) { n.LineJoin = LineJoin.Miter; g.DrawPolygon(n, p); }
    using (var n = new Pen(Hot, 1.1f)) g.DrawLine(n, Q(4.6, 4.6), Q(10.4, 10.4));
  }
  static void Two(Graphics g, double deg) {                 // dwustronna strzalka
    var s = g.Save(); g.TranslateTransform(16, 16); g.RotateTransform((float)deg);
    Line(g, R, 1.8f, Q(0, -8), Q(0, 8)); foreach (int k in new[] { -1, 1 }) Line(g, R, 1.8f, Q(-4, 7.5 * k), Q(0, 12 * k), Q(4, 7.5 * k)); Dot(g, 0, 0, 1.5f, Hot); g.Restore(s);
  }
  static void Draw(Graphics g, string k, int f, int n) {
    float a = 360f * f / n;
    switch (k) {
      case "arrow": Arrow(g); break;
      case "link": Ring(g, 16, 16, 9, 1.8f, 20, 50, R); Ring(g, 16, 16, 9, 1.8f, 110, 50, R); Ring(g, 16, 16, 9, 1.8f, 200, 50, R); Ring(g, 16, 16, 9, 1.8f, 290, 50, R);
        foreach (var d in new[] { new[] { 0, -1 }, new[] { 0, 1 }, new[] { 1, 0 }, new[] { -1, 0 } }) Line(g, R, 1.6f, Q(16 + d[0] * 6, 16 + d[1] * 6), Q(16 + d[0] * 13, 16 + d[1] * 13)); Dot(g, 16, 16, 2.2f, Hot); break;
      case "beam": Line(g, R, 1.8f, Q(16, 6), Q(16, 26)); Line(g, R, 1.6f, Q(12.5, 4), Q(16, 6.5), Q(19.5, 4)); Line(g, R, 1.6f, Q(12.5, 28), Q(16, 25.5), Q(19.5, 28)); Line(g, Hot, 1.2f, Q(14.4, 16), Q(17.6, 16)); break;
      case "cross": Line(g, R, 1.4f, Q(16, 2), Q(16, 12)); Line(g, R, 1.4f, Q(16, 20), Q(16, 30)); Line(g, R, 1.4f, Q(2, 16), Q(12, 16)); Line(g, R, 1.4f, Q(20, 16), Q(30, 16)); Dot(g, 16, 16, 1.1f, Hot); break;
      case "busy": Ring(g, 16, 16, 12, 1.2f, 0, 360, Color.FromArgb(255, 110, 20, 17)); Ring(g, 16, 16, 12, 2.6f, a, 85, R); Ring(g, 16, 16, 12, 2.6f, a + 180, 85, R); Ring(g, 16, 16, 7.2f, 1.8f, -a * 2, 120, Hot); Dot(g, 16, 16, 2, R); break;
      case "working": Arrow(g); Ring(g, 23.5f, 23.5f, 6, 2f, a, 110, R); Ring(g, 23.5f, 23.5f, 6, 2f, a + 180, 110, R); Dot(g, 23.5f, 23.5f, 1.6f, Hot); break;
      case "no": Ring(g, 16, 16, 10.5f, 2.4f, 0, 360, R); Line(g, R, 2.4f, Q(8.8, 8.8), Q(23.2, 23.2)); break;
      case "move": Two(g, 0); Two(g, 90); break;
      case "size_ns": Two(g, 0); break;
      case "size_we": Two(g, 90); break;
      case "size_nesw": Two(g, 45); break;
      case "size_nwse": Two(g, -45); break;
      case "help": Arrow(g); Ring(g, 23, 19.5f, 3.6f, 2f, 180, 230, R); Line(g, R, 2f, Q(23, 23), Q(23, 25.6)); Dot(g, 23, 29, 1.1f, Hot); break;
      case "alt": Line(g, R, 2f, Q(16, 5), Q(16, 28)); Line(g, R, 2f, Q(10, 11), Q(16, 4), Q(22, 11)); break;
      case "pen": Line(g, R, 2.6f, Q(7, 7), Q(24, 24)); Line(g, Hot, 1.4f, Q(3, 3), Q(7, 7)); break;
    }
  }
  static byte[] Cur(string k, int hx, int hy, int f, int n) {
    var imgs = new List<byte[]>();
    foreach (int s in Sizes) using (var b = new Bitmap(s, s, PixelFormat.Format32bppArgb)) {
      using (var g = Graphics.FromImage(b)) { g.SmoothingMode = SmoothingMode.AntiAlias; g.PixelOffsetMode = PixelOffsetMode.HighQuality; g.ScaleTransform(s / 32f, s / 32f); Draw(g, k, f, n); }
      var d = b.LockBits(new Rectangle(0, 0, s, s), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb); var p = new byte[s * s * 4]; Marshal.Copy(d.Scan0, p, 0, p.Length); b.UnlockBits(d);
      var ms = new MemoryStream(); var w = new BinaryWriter(ms); int ms4 = ((s + 31) / 32) * 4;
      w.Write(40); w.Write(s); w.Write(s * 2); w.Write((short)1); w.Write((short)32); w.Write(0); w.Write(s * s * 4 + ms4 * s); w.Write(0); w.Write(0); w.Write(0); w.Write(0);
      for (int y = s - 1; y >= 0; y--) w.Write(p, y * s * 4, s * 4);
      for (int y = s - 1; y >= 0; y--) { var row = new byte[ms4]; for (int x = 0; x < s; x++) if (p[(y * s + x) * 4 + 3] == 0) row[x / 8] |= (byte)(0x80 >> (x % 8)); w.Write(row); }
      imgs.Add(ms.ToArray());
    }
    var o = new MemoryStream(); var q = new BinaryWriter(o); q.Write((short)0); q.Write((short)2); q.Write((short)imgs.Count); int off = 6 + 16 * imgs.Count;
    for (int i = 0; i < imgs.Count; i++) { int s = Sizes[i]; q.Write((byte)s); q.Write((byte)s); q.Write((short)0); q.Write((short)(hx * s / 32)); q.Write((short)(hy * s / 32)); q.Write(imgs[i].Length); q.Write(off); off += imgs[i].Length; }
    foreach (var i in imgs) q.Write(i); return o.ToArray();
  }
  static void Tag(BinaryWriter w, string s) { foreach (char c in s) w.Write((byte)c); }
  static void Ani(string path, string k, int hx, int hy, int n, int rate) {
    var fr = new MemoryStream(); var w = new BinaryWriter(fr); Tag(w, "fram"); for (int f = 0; f < n; f++) { var c = Cur(k, hx, hy, f, n); Tag(w, "icon"); w.Write(c.Length); w.Write(c); if (c.Length % 2 == 1) w.Write((byte)0); }
    var body = new MemoryStream(); w = new BinaryWriter(body); Tag(w, "ACON"); Tag(w, "anih"); w.Write(36); foreach (int v in new[] { 36, n, n, 0, 0, 0, 0, rate, 1 }) w.Write(v); Tag(w, "LIST"); w.Write((int)fr.Length); w.Write(fr.ToArray());
    using (var o = new BinaryWriter(File.Create(path))) { Tag(o, "RIFF"); o.Write((int)body.Length); o.Write(body.ToArray()); }
  }
  public static void Make(string dir) {
    Directory.CreateDirectory(dir);
    foreach (var s in new[] { "link", "beam", "cross", "no", "move", "size_ns", "size_we", "size_nesw", "size_nwse" }) File.WriteAllBytes(Path.Combine(dir, s + ".cur"), Cur(s, 16, 16, 0, 1));
    File.WriteAllBytes(Path.Combine(dir, "arrow.cur"), Cur("arrow", 1, 1, 0, 1)); File.WriteAllBytes(Path.Combine(dir, "help.cur"), Cur("help", 1, 1, 0, 1));
    File.WriteAllBytes(Path.Combine(dir, "alt.cur"), Cur("alt", 16, 4, 0, 1)); File.WriteAllBytes(Path.Combine(dir, "pen.cur"), Cur("pen", 2, 2, 0, 1));
    Ani(Path.Combine(dir, "busy.ani"), "busy", 16, 16, 12, 4); Ani(Path.Combine(dir, "working.ani"), "working", 1, 1, 12, 4);
  }
  public static void Sheet(string file) {                  // podglad
    var ks = new[] { "arrow", "link", "beam", "cross", "busy", "working", "no", "move", "size_ns", "size_nwse", "help", "alt", "pen" };
    using (var b = new Bitmap(ks.Length * 100, 200)) { using (var g = Graphics.FromImage(b)) { g.Clear(Color.FromArgb(16, 8, 10)); g.FillRectangle(Brushes.White, 0, 100, b.Width, 100); g.SmoothingMode = SmoothingMode.AntiAlias;
      for (int r = 0; r < 2; r++) for (int i = 0; i < ks.Length; i++) { var s = g.Save(); g.TranslateTransform(i * 100 + 2, r * 100 + 2); g.ScaleTransform(3, 3); Draw(g, ks[i], 2, 12); g.Restore(s); } } b.Save(file); }
  }
}
