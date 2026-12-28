// Obrazki dla skinow HoloSky (slonce, fazy ksiezyca, zorza), HoloRain (deszcz, snieg, blyskawice) i HoloPulse (projektory). GDI+, C# 5.
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class HoloSky {
  static Bitmap bmp; static Graphics g; static float u;
  static void New(double w, double h) { bmp = new Bitmap((int)Math.Ceiling(w), (int)Math.Ceiling(h), PixelFormat.Format32bppArgb); g = Graphics.FromImage(bmp); g.SmoothingMode = SmoothingMode.AntiAlias; g.PixelOffsetMode = PixelOffsetMode.HighQuality; }
  static void Save(string dir, string name) { g.Dispose(); bmp.Save(Path.Combine(dir, name + ".png"), ImageFormat.Png); bmp.Dispose(); }
  static Color Al(int a, Color c) { return Color.FromArgb(Math.Max(0, Math.Min(255, a)), c); }
  static readonly Color Ice = Color.FromArgb(160, 220, 238), Copper = Color.FromArgb(255, 120, 66), Violet = Color.FromArgb(150, 84, 190), Pale = Color.FromArgb(255, 236, 228), Hot = Color.FromArgb(255, 190, 170), Red = Color.FromArgb(255, 42, 31);
  static void Glow(float x, float y, float rx, float ry, Color c, int a) {
    using (var p = new GraphicsPath()) { p.AddEllipse(x - rx, y - ry, 2 * rx, 2 * ry); using (var b = new PathGradientBrush(p)) { var cb = new ColorBlend(5); cb.Positions = new[] { 0f, .3f, .55f, .8f, 1f }; cb.Colors = new[] { Al(0, c), Al(a / 14, c), Al(a / 4, c), Al(a * 6 / 10, c), Al(a, c) }; b.InterpolationColors = cb; g.FillPath(b, p); } }
  }
  static void Cut(float y, float h) { var m = g.CompositingMode; g.CompositingMode = CompositingMode.SourceCopy; using (var b = new SolidBrush(Color.Transparent)) g.FillRectangle(b, 0, y, bmp.Width, h); g.CompositingMode = m; }
  static void Scan(double k) {      // linie skanowania jak na tapecie
    int sp = Math.Max(3, (int)Math.Round(3 * u)); for (int y = 0; y < bmp.Height; y += sp) for (int x = 0; x < bmp.Width; x++) { var c = bmp.GetPixel(x, y); if (c.A > 0) bmp.SetPixel(x, y, Al((int)(c.A * k), c)); }
  }

  static void Seg(Pen p, double x, double y, double r, double a0, double sw) { g.DrawArc(p, (float)(x - r), (float)(y - r), (float)(2 * r), (float)(2 * r), (float)a0, (float)sw); }
  // celownik systemu sledzacego: segmenty pierscienia, podzialka i narozniki
  static void Track(float c, float r, Color col, int a) {
    using (var p = new Pen(Al(a, col), 1.6f * u)) { Seg(p, c, c, r, -62, 44); Seg(p, c, c, r, 28, 104); Seg(p, c, c, r, 196, 58); }
    using (var p = new Pen(Al(a / 2, col), 1f * u)) for (int i = 0; i < 48; i++) { double t = i * Math.PI / 24, r1 = r + 3 * u, r2 = r1 + (i % 6 == 0 ? 5 : 2.4) * u; g.DrawLine(p, (float)(c + r1 * Math.Cos(t)), (float)(c + r1 * Math.Sin(t)), (float)(c + r2 * Math.Cos(t)), (float)(c + r2 * Math.Sin(t))); }
    float q = r + 8 * u, m = 10 * u; using (var p = new Pen(Al(a, col), 2.2f * u)) foreach (int sx in new[] { -1, 1 }) foreach (int sy in new[] { -1, 1 }) g.DrawLines(p, new[] { new PointF(c + sx * q, c + sy * (q - m)), new PointF(c + sx * q, c + sy * q), new PointF(c + sx * (q - m), c + sy * q) });
  }

  // slonce i ksiezyc maja srodek w srodku obrazka; zwraca "bok slonca;bok ksiezyca"
  public static string Sky(string dir, float unit, int zw, int zh) {
    u = unit; float R = 32 * u, S = 84 * u;
    // slonce: tarcza z paskow, kilka przesunietych jak przy zakloceniu sygnalu
    New(2 * S, 2 * S); Glow(S, S, S, S, Color.FromArgb(255, 74, 84), 130); float step = 3.8f * u; int nb = (int)(2 * R / step);
    for (int i = 0; i < nb; i++) { float y = -R + (i + .5f) * step, hw = (float)Math.Sqrt(Math.Max(0, R * R - y * y)); double k = i / (double)(nb - 1); float th = step * (float)(k < .42 ? .84 : .84 - (k - .42) * .95), off = i == 4 ? 7 * u : i == 5 ? -4 * u : i == 11 ? -9 * u : 0;
      var c = k < .5 ? Color.FromArgb(255, (int)(222 - 170 * k), (int)(170 - 150 * k)) : Color.FromArgb(255, (int)(137 - 190 * (k - .5)), (int)(95 + 40 * (k - .5)));
      using (var br = new SolidBrush(Al(248, c))) g.FillRectangle(br, S - hw + off, S + y - th / 2, 2 * hw, th); if (off != 0) using (var br = new SolidBrush(Al(150, Ice))) g.FillRectangle(br, off > 0 ? S + hw + off + 2 * u : S - hw + off - 9 * u, S + y - th / 2, 7 * u, th); }
    Track(S, R + 9 * u, Copper, 230); Save(dir, "sun");
    // ksiezyc: globus z siatki, oswietlona czesc wypelniona
    float r = 28 * u, M = 72 * u;
    for (int n = 0; n < 24; n++) { double p = n / 24.0, k = Math.Cos(2 * Math.PI * p), lit = (1 - k) / 2; New(2 * M, 2 * M); Glow(M, M, M, M, Violet, (int)(60 + 110 * lit));
      using (var b = new SolidBrush(Color.FromArgb(215, 20, 8, 22))) g.FillEllipse(b, M - r, M - r, 2 * r, 2 * r);
      Action<Color, int, float> grid = (c, a, w) => { using (var pn = new Pen(Al(a, c), w * u)) { for (int i = 1; i < 6; i++) { float x = (float)(r * Math.Sin(Math.PI * i / 12)); if (i % 2 == 0) g.DrawEllipse(pn, M - x, M - r, 2 * x, 2 * r); } g.DrawLine(pn, M, M - r, M, M + r); for (int i = -3; i <= 3; i++) { double z = i * Math.PI / 9; float y = (float)(r * Math.Sin(z)), hw = (float)(r * Math.Cos(z)); g.DrawArc(pn, M - hw, M + y - hw * .16f, 2 * hw, hw * .32f, 0, 180); } } };
      grid(Color.FromArgb(190, 110, 225), 120, 1f);
      if (n > 0) { var q = new PointF[82]; for (int i = 0; i <= 40; i++) { double a = Math.PI * (i / 40.0 - .5), y = r * Math.Sin(a), xe = r * Math.Cos(a), s = p <= .5 ? 1 : -1; q[i] = new PointF((float)(M + s * xe), (float)(M + y)); q[81 - i] = new PointF((float)(M + s * k * xe), (float)(M + y)); }
        using (var gp = new GraphicsPath()) { gp.AddPolygon(q); using (var b = new LinearGradientBrush(new PointF(0, M - r - 1), new PointF(0, M + r + 1), Color.FromArgb(235, 255, 232, 236), Color.FromArgb(215, 226, 120, 205))) g.FillPath(b, gp); g.SetClip(gp); grid(Color.FromArgb(120, 34, 96), 190, 1.3f); g.ResetClip(); using (var pn = new Pen(Al(255, Pale), 1.5f * u)) g.DrawPath(pn, gp); } }
      using (var pn = new Pen(Al(200, Color.FromArgb(214, 140, 240)), 1.4f * u)) g.DrawEllipse(pn, M - r, M - r, 2 * r, 2 * r); Scan(.82); Track(M, r + 8 * u, Color.FromArgb(196, 120, 235), 210); Save(dir, "moon" + n); }
    // zorza miejska: poswiata i poziome pasy, gestsze przy horyzoncie
    New(zw, zh); float dy = zh * .52f; using (var b = new LinearGradientBrush(new PointF(0, dy - 1), new PointF(0, zh + 1), Color.Transparent, Color.Transparent)) { var cb = new ColorBlend(3); cb.Positions = new[] { 0f, .55f, 1f }; cb.Colors = new[] { Al(0, Violet), Al(60, Color.FromArgb(226, 60, 130)), Al(150, Copper) }; b.InterpolationColors = cb; g.FillRectangle(b, 0, dy, zw, zh - dy); } for (int i = 0; i < 15; i++) { float y = zh - zh * .30f * (float)Math.Pow(i / 15.0, 1.5) - 1; using (var b = new LinearGradientBrush(new PointF(0, 0), new PointF(zw, 0), Color.Transparent, Color.Transparent)) { var cb = new ColorBlend(3); cb.Positions = new[] { 0f, .5f, 1f }; int al = 150 - i * 9; cb.Colors = new[] { Al(0, Copper), Al(al, Copper), Al(0, Copper) }; b.InterpolationColors = cb; g.FillRectangle(b, 0, y, zw, (i % 4 == 0 ? 2f : 1f) * u); } } Save(dir, "dusk");
    return bmpSide(S) + ";" + bmpSide(M);
  }  static int bmpSide(float s) { return (int)Math.Ceiling(2 * s); }

  // warstwy powtarzaja sie w pionie co wysokosc obrazka; ku srodkowi ekranu gasna (side: -1 lewa, 1 prawa strefa)
  public static void Rain(string dir, float unit, int w, int h, int side) {
    u = unit; float fade = 170 * u; Func<float, double> k = x => { double d = side < 0 ? w - x : x; return Math.Max(0, Math.Min(1, d / fade)); };
    foreach (bool near in new[] { false, true }) {
      var rnd = new Random(side * 10 + (near ? 1 : 2) + 100); New(w, h);
      for (int i = 0; i < (near ? 52 : 120); i++) { float x = (float)rnd.NextDouble() * w, y = (float)rnd.NextDouble() * h, l = (near ? 60 + 60 * (float)rnd.NextDouble() : 28 + 30 * (float)rnd.NextDouble()) * u; int a = (int)((near ? 90 + 70 * rnd.NextDouble() : 45 + 40 * rnd.NextDouble()) * k(x)); if (a < 4) continue;
        float tw = (near ? 1.8f : 1.1f) * u, sg = (near ? 9 : 6) * u; int ns = (int)(l / sg); bool hot = near && rnd.NextDouble() < .12;
        foreach (float o in new[] { 0f, -h }) for (int s = 0; s <= ns; s++) { bool head = s == ns; if (!head && Math.Abs(Math.Sin(i * 7.1 + s * 3.7)) < .22) continue; using (var b = new SolidBrush(head ? Al((int)(a * 1.6), Color.FromArgb(232, 250, 255)) : Al(a * (s + 1) / (ns + 1), hot ? Color.FromArgb(255, 70, 120) : Ice))) g.FillRectangle(b, x - (head ? tw * .4f : 0), y + o + s * sg, head ? tw * 1.8f : tw, sg * .68f); } }
      Save(dir, near ? "rain-near" : "rain-far");
      New(w, h);
      for (int i = 0; i < (near ? 60 : 150); i++) { float x = (float)rnd.NextDouble() * w, y = (float)rnd.NextDouble() * h, r = (near ? 1.7f + 1.5f * (float)rnd.NextDouble() : .8f + .8f * (float)rnd.NextDouble()) * u; int a = (int)((near ? 150 + 70 * rnd.NextDouble() : 80 + 60 * rnd.NextDouble()) * k(x)); if (a < 4) continue;
        foreach (float o in new[] { 0f, -h, h }) using (var b = new SolidBrush(Al(a, Color.FromArgb(200, 238, 250)))) { if (near && i % 3 == 0) { float z = r * 1.9f; using (var pn = new Pen(b, u)) g.DrawPolygon(pn, new[] { new PointF(x, y + o - z), new PointF(x + z, y + o), new PointF(x, y + o + z), new PointF(x - z, y + o) }); } else g.FillRectangle(b, x - r, y + o - r, 2 * r, 2 * r); } }
      Save(dir, near ? "snow-near" : "snow-far");
    }
    for (int n = 0; n < 3; n++) { var rnd = new Random(n * 7 + side + 40); New(w, h * 0.68); float x = w * (.25f + .22f * n), y = 0, end = h * 0.62f; var p = new System.Collections.Generic.List<PointF>(); while (y < end) { p.Add(new PointF(x, y)); y += (26 + 60 * (float)rnd.NextDouble()) * u; p.Add(new PointF(x, y)); float dx = (14 + 34 * (float)rnd.NextDouble()) * u * (rnd.NextDouble() < .5 ? -1 : 1); x += dx; y += Math.Abs(dx); } var q = p.ToArray();
      Glow(q[q.Length - 1].X, h * .64f, w * .55f, h * .3f, Ice, 120); foreach (var z in new[] { new[] { 16f, 26 }, new[] { 7f, 60 }, new[] { 2.2f, 255 } }) using (var pn = new Pen(Al((int)z[1], z[0] < 3 ? Color.FromArgb(236, 250, 255) : Ice), z[0] * u)) { pn.LineJoin = LineJoin.Round; g.DrawLines(pn, q); int j = q.Length / 2; var br = new[] { q[j], new PointF(q[j].X + 40 * u, q[j].Y + 50 * u), new PointF(q[j].X + 52 * u, q[j].Y + 110 * u) }; if (z[0] < 10) { g.DrawLines(pn, br); foreach (var e in new[] { br[2], q[q.Length - 1], q[2], q[q.Length / 3] }) g.DrawEllipse(pn, e.X - 5 * u, e.Y - 5 * u, 10 * u, 10 * u); } }
      Save(dir, "bolt" + n); }
  }

  // swiatlo projektora w rytm basu; srodek elipsy: (szerokosc/2, wysokosc - r*0.23 - 14u); zwraca "szerokosc;wysokosc"
  public static string Pulse(string dir, float unit, float r, float beam) {
    u = unit; float k = .23f, w = 2 * r + 60 * u, h = beam + r * k + 14 * u, x = w / 2, y = beam; New(w, h);
    using (var gp = new GraphicsPath()) { gp.AddPolygon(new[] { new PointF(x - r * .62f, y), new PointF(x + r * .62f, y), new PointF(x + r * .72f, 0), new PointF(x - r * .72f, 0) }); using (var b = new LinearGradientBrush(new PointF(0, y + 1), new PointF(0, -1), Al(110, Red), Al(0, Red))) g.FillPath(b, gp); } using (var b = new SolidBrush(Al(110, Red))) g.FillPie(b, x - r * .62f, y - r * k * .62f, 2 * r * .62f, 2 * r * k * .62f, 0, 180);
    foreach (var z in new[] { new[] { 1f, 14f, 40 }, new[] { 1f, 3f, 220 }, new[] { .62f, 18f, 60 }, new[] { .62f, 4f, 255 }, new[] { .34f, 8f, 90 }, new[] { .34f, 2.4f, 255 } }) using (var pn = new Pen(Al((int)z[2], z[1] > 5 ? Red : Hot), z[1] * u)) g.DrawEllipse(pn, x - r * z[0], y - r * k * z[0], 2 * r * z[0], 2 * r * k * z[0]);
    Glow(x, y, r * .5f, r * k * .5f, Pale, 255); Save(dir, "pulse"); return (int)Math.Ceiling(w) + ";" + (int)Math.Ceiling(h);
  }
}