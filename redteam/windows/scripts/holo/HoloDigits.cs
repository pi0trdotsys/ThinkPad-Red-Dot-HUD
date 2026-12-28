// Holograficzne cyfry i os doby dla skinu HoloClock (GDI+, C# 5). Rysowane raz, przy budowie skinu; Rainmeter tylko podmienia gotowe obrazki.
// h0-h9: godziny (pelne), m0-m9: minuty (kontur), col: dwukropek, day-off-N/day-on-N: os 24 godzin dla N-tych dwoch tygodni roku.
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.IO;
using System.Runtime.InteropServices;

public static class HoloDigits {
  static void Lines(Bitmap b, int step, double k) {      // linie skanowania: co kilka pikseli przygaszony rzad
    var d = b.LockBits(new Rectangle(0, 0, b.Width, b.Height), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb); var a = new byte[d.Stride * b.Height]; Marshal.Copy(d.Scan0, a, 0, a.Length);
    for (int y = 0; y < b.Height; y++) if (y % step == 0) for (int x = 0; x < b.Width; x++) { int o = y * d.Stride + x * 4 + 3; a[o] = (byte)(a[o] * k); }
    Marshal.Copy(a, 0, d.Scan0, a.Length); b.UnlockBits(d);
  }
  static void Glyph(string file, GraphicsPath p, int w, int h, float u, bool solid, float top, float bot) {
    using (var b = new Bitmap(w, h, PixelFormat.Format32bppArgb)) { using (var g = Graphics.FromImage(b)) { g.SmoothingMode = SmoothingMode.AntiAlias; g.PixelOffsetMode = PixelOffsetMode.HighQuality;
        for (int i = 0; i < 6; i++) using (var n = new Pen(Color.FromArgb(solid ? 20 : 14, 255, 42, 31), (18 - i * 2.8f) * u)) { n.LineJoin = LineJoin.Round; g.DrawPath(n, p); }      // poswiata
        using (var e = (GraphicsPath)p.Clone()) using (var m = new Matrix()) { m.Translate(4 * u, -3 * u); e.Transform(m); using (var n = new Pen(Color.FromArgb(105, 255, 42, 31), 1.1f * u)) g.DrawPath(n, e); }      // echo
        using (var br = new LinearGradientBrush(new PointF(0, top - 1), new PointF(0, bot + 1), Color.FromArgb(solid ? 255 : 70, 255, 236, 228), Color.FromArgb(solid ? 235 : 26, 255, 62, 44))) g.FillPath(br, p);
        using (var n = new Pen(solid ? Color.FromArgb(190, 255, 200, 184) : Color.FromArgb(255, 255, 122, 98), (solid ? 1f : 1.9f) * u)) { n.LineJoin = LineJoin.Round; g.DrawPath(n, p); } }
      Lines(b, Math.Max(3, (int)Math.Round(3 * u)), 0.55); b.Save(file, ImageFormat.Png); }
  }
  static Color Mix(Color a, Color b, double k, int al) { k = Math.Max(0, Math.Min(1, k)); return Color.FromArgb(al, (int)(a.R + (b.R - a.R) * k), (int)(a.G + (b.G - a.G) * k), (int)(a.B + (b.B - a.B) * k)); }
  static Color Sky(double h, double[] sun, int al) {      // odleglosc od wschodu albo zachodu w godzinach: minus = noc
    Color night = Color.FromArgb(150, 84, 190), dawn = Color.FromArgb(255, 146, 74), noon = Color.FromArgb(255, 228, 208); double d = Math.Min(h - sun[0], sun[1] - h);
    return d < 0 ? Mix(dawn, night, -d / 1.5, al) : Mix(dawn, noon, d / 2, al);
  }
  // dh = wysokosc cyfry w px; zwraca "szerokosc komorki;wysokosc;margines;szerokosc dwukropka"
  public static string Make(string dir, float dh, float u, string fontFile, int dayW, double lat, double lon) {
    var pfc = new PrivateFontCollection(); FontFamily ff; if (File.Exists(fontFile)) { pfc.AddFontFile(fontFile); ff = pfc.Families[0]; } else ff = new FontFamily("Consolas");
    float pad = 12 * u; int h = (int)Math.Ceiling(dh + 2 * pad), w = 0; var ps = new GraphicsPath[10]; float maxW = 0;
    for (int i = 0; i < 10; i++) { ps[i] = new GraphicsPath(); ps[i].AddString(i.ToString(), ff, (int)FontStyle.Bold, 200f, new PointF(0, 0), StringFormat.GenericTypographic); }
    float k = dh / ps[8].GetBounds().Height; for (int i = 0; i < 10; i++) maxW = Math.Max(maxW, ps[i].GetBounds().Width * k); w = (int)Math.Ceiling(maxW + 2 * pad);
    for (int i = 0; i < 10; i++) { var r = ps[i].GetBounds(); using (var m = new Matrix()) { m.Translate(w / 2f, h / 2f); m.Scale(k, k); m.Translate(-(r.X + r.Width / 2), -(r.Y + r.Height / 2)); ps[i].Transform(m); }
      Glyph(Path.Combine(dir, "h" + i + ".png"), ps[i], w, h, u, true, pad, pad + dh); Glyph(Path.Combine(dir, "m" + i + ".png"), ps[i], w, h, u, false, pad, pad + dh); }
    int cw = (int)(2 * pad + 12 * u); using (var p = new GraphicsPath()) { float s = 9 * u, x = cw / 2f - s / 2; foreach (float y in new[] { h * 0.36f, h * 0.64f }) p.AddPolygon(new[] { new PointF(x + s / 2, y - s / 2), new PointF(x + s, y), new PointF(x + s / 2, y + s / 2), new PointF(x, y) }); Glyph(Path.Combine(dir, "col.png"), p, cw, h, u, true, h * 0.3f, h * 0.7f); }
    // os doby: kreska co pol godziny; noc fiolet, swit i zmierzch miedz, dzien jasny; dluzsze kreski: co 6 h oraz wschod i zachod
    for (int f = 0; f < 27; f++) { var s = Sun.Times(new DateTime(DateTime.Now.Year, 1, 1).AddDays(Math.Min(364, f * 14 + 7)), lat, lon);
      foreach (bool on in new[] { false, true }) using (var b = new Bitmap(dayW, (int)(16 * u), PixelFormat.Format32bppArgb)) { using (var g = Graphics.FromImage(b)) { g.PixelOffsetMode = PixelOffsetMode.HighQuality; float t = Math.Max(1.5f, 1.6f * u);
          for (int i = 0; i <= 48; i++) { float x = i * (dayW - t) / 48f, l = (i % 12 == 0 ? 14 : i % 2 == 0 ? 9 : 5) * u; using (var br = new SolidBrush(Sky(i / 2.0, s, on ? 255 : 105))) g.FillRectangle(br, x, 15 * u - l, t, l); }
          foreach (double sh in s) { float x = (float)(sh / 24 * (dayW - t)); using (var br = new SolidBrush(Color.FromArgb(on ? 255 : 170, 255, 146, 74))) g.FillRectangle(br, x, 1 * u, t * 1.3f, 14 * u); } }
        b.Save(Path.Combine(dir, (on ? "day-on-" : "day-off-") + f + ".png"), ImageFormat.Png); } }
    return w + ";" + h + ";" + (int)pad + ";" + cw;
  }
}