// Grafiki skina Core i BootHolo (przezroczyste PNG z poswiata). C# 5, GDI+.
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;

public static class HoloCore {
  static Color C(double a, int r, int gg, int b) { return Color.FromArgb(a < 0 ? 0 : a > 255 ? 255 : (int)a, r, gg, b); }
  static Color Red(double a) { return C(a, 255, 42, 31); }
  static void Arc(Graphics g, float c, float r, float st, float sw, float w, Color col, bool glow) {
    if (glow) foreach (float k in new[] { 9f, 5f, 2.6f }) using (var n = new Pen(C(col.A * 0.09, col.R, col.G, col.B), w + k * w / 1.6f)) g.DrawArc(n, c - r, c - r, 2 * r, 2 * r, st, sw);
    using (var n = new Pen(col, w)) g.DrawArc(n, c - r, c - r, 2 * r, 2 * r, st, sw);
  }
  static void Tick(Graphics g, float c, float r1, float r2, double deg, float w, Color col) {
    double t = deg * Math.PI / 180; float x = (float)Math.Cos(t), y = (float)Math.Sin(t); using (var n = new Pen(col, w)) g.DrawLine(n, c + x * r1, c + y * r1, c + x * r2, c + y * r2);
  }
  static Graphics New(int px, out Bitmap b) { b = new Bitmap(px, px, PixelFormat.Format32bppArgb); var g = Graphics.FromImage(b); g.SmoothingMode = SmoothingMode.AntiAlias; g.PixelOffsetMode = PixelOffsetMode.HighQuality; return g; }

  // wymiary w jednostkach bazowych: okno 540, srodek 270
  public static void Make(double s, string dir) {
    int px = (int)Math.Round(540 * s); float S = (float)s, c = px / 2f; Bitmap b;
    using (var g = New(px, out b)) {                                    // --- tlo
      using (var gp = new GraphicsPath()) { gp.AddEllipse(c - 266 * S, c - 266 * S, 532 * S, 532 * S); using (var p = new PathGradientBrush(gp)) { p.CenterColor = C(205, 30, 6, 9); p.SurroundColors = new[] { C(120, 8, 3, 5) }; g.FillPath(p, gp); } }
      Arc(g, c, 264 * S, 0, 360, 1.2f * S, Red(170), true);
      for (int i = 0; i < 180; i++) Tick(g, c, 262 * S, (i % 15 == 0 ? 250 : i % 5 == 0 ? 254 : 258) * S, i * 2, S, Red(i % 15 == 0 ? 230 : 105));
      float[] a = { 222, 206, 198, 184, 176, 164, 156, 146 };            // tory wskaznikow
      for (int i = 0; i < 8; i += 2) { float m = (a[i] + a[i + 1]) / 2 * S, w = (a[i] - a[i + 1]) * S; using (var n = new Pen(Red(26), w)) g.DrawArc(n, c - m, c - m, 2 * m, 2 * m, -90, 270); Arc(g, c, (a[i] + 1.5f) * S, -90, 270, .8f * S, Red(70), false); }
      Arc(g, c, 136 * S, 0, 360, S, Red(150), true);
      using (var gp = new GraphicsPath()) { gp.AddEllipse(c - 120 * S, c - 120 * S, 240 * S, 240 * S); using (var p = new PathGradientBrush(gp)) { p.CenterColor = C(215, 60, 9, 10); p.SurroundColors = new[] { C(225, 14, 4, 6) }; g.FillPath(p, gp); } }
      Arc(g, c, 119 * S, 0, 360, 2.2f * S, Red(255), true);
      for (int k = 0; k < 4; k++) { Arc(g, c, 111 * S, k * 90 + 20, 50, 1.2f * S, Red(150), false); }
      using (var n = new Pen(Red(90), S)) { g.DrawLine(n, c - 62 * S, c + 34 * S, c + 62 * S, c + 34 * S); g.DrawLine(n, c - 62 * S, c - 40 * S, c + 62 * S, c - 40 * S); }
    }
    b.Save(System.IO.Path.Combine(dir, "core-bg.png"), ImageFormat.Png); b.Dispose();
    using (var g = New(px, out b)) { for (double d = -90; d <= 180.1; d += 3) Tick(g, c, 223 * S, 145 * S, d, 1.7f * S, C(235, 14, 4, 6)); for (int i = 0; i < 60; i++) Tick(g, c, 133 * S, 125 * S, i * 6 + 3, 2.2f * S, C(235, 14, 4, 6)); }
    b.Save(System.IO.Path.Combine(dir, "core-mask.png"), ImageFormat.Png); b.Dispose();
    using (var g = New(px, out b)) {                                    // --- pierscien obrotowy
      float[] st = { 0, 74, 128, 200, 262, 318 }, sw = { 58, 40, 60, 46, 44, 30 };
      for (int i = 0; i < 6; i++) Arc(g, c, 238 * S, st[i], sw[i], (i % 2 == 0 ? 5 : 2) * S, Red(i % 2 == 0 ? 210 : 150), true);
      for (int i = 0; i < 3; i++) { double t = (i * 120 + 66) * Math.PI / 180; float x = c + 238 * S * (float)Math.Cos(t), y = c + 238 * S * (float)Math.Sin(t); using (var h = new SolidBrush(Red(60))) g.FillEllipse(h, x - 8 * S, y - 8 * S, 16 * S, 16 * S); using (var h = new SolidBrush(C(255, 255, 200, 185))) g.FillEllipse(h, x - 3 * S, y - 3 * S, 6 * S, 6 * S); }
    }
    b.Save(System.IO.Path.Combine(dir, "core-rot.png"), ImageFormat.Png); b.Dispose();
  }
}
