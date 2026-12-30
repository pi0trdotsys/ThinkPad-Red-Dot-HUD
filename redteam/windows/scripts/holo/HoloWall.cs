// Renderer tapety holograficznej (GDI+, C# 5, zgodny z Windows PowerShell 5.1).
// Uklady: "wide" = hologram po lewej, projektor pod skin Core po prawej; "center" = hologram na srodku (laptop, ekran blokady).
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.Runtime.InteropServices;

public static class HoloWall {
  static float lu; static bool compact;      // lu: jednostka podpisow; compact: uklad holo na ekranie 16:9, wezsze pasy po bokach
  static int W, H; static float u; static Graphics g; static Random rnd;
  static PrivateFontCollection pfc; static FontFamily ff;
  static bool live; static System.Text.StringBuilder anc;      // live: dane na hologramie rysuje skin HoloT14s, tapeta podaje mu wspolrzedne
  static void Anc(string k, params PointF[] p) { anc.Append(k + "="); for (int i = 0; i < p.Length; i++) anc.Append((i > 0 ? "," : "") + p[i].X.ToString("0.##", System.Globalization.CultureInfo.InvariantCulture) + "," + p[i].Y.ToString("0.##", System.Globalization.CultureInfo.InvariantCulture)); anc.Append("\r\n"); }
  static void AncRect(string k, Map m, double x, double y, double w, double h) { Anc(k, m(x, y), m(x + w, y), m(x + w, y + h), m(x, y + h)); }

  static Color Red(double a) { return Color.FromArgb(Cl(a), 255, 42, 31); }
  static Color Deep(double a) { return Color.FromArgb(Cl(a), 170, 24, 20); }
  static Color Hot(double a) { return Color.FromArgb(Cl(a), 255, 190, 170); }
  static int Cl(double a) { return a < 0 ? 0 : a > 255 ? 255 : (int)a; }
  static double Sm(double x) { x = Math.Max(0, Math.Min(1, x)); return x * x * (3 - 2 * x); }

  // ---------- szum wartosci
  static double Hash(int x, int y) { unchecked { uint h = (uint)(x * 374761393 + y * 668265263); h = (h ^ (h >> 13)) * 1274126177; return ((h ^ (h >> 16)) & 0xffff) / 65535.0; } }
  static double Noise(double x, double y) {
    int xi = (int)Math.Floor(x), yi = (int)Math.Floor(y); double fx = Sm(x - xi), fy = Sm(y - yi);
    double a = Hash(xi, yi), b = Hash(xi + 1, yi), c = Hash(xi, yi + 1), d = Hash(xi + 1, yi + 1);
    return (a + (b - a) * fx) + ((c + (d - c) * fx) - (a + (b - a) * fx)) * fy;
  }

  // ---------- kamera hologramu
  static double ox, oy, sc, cyaw, syaw, cpit, spit;
  static void Cam(double x, double y, double scale, double yaw, double pitch) {
    ox = x; oy = y; sc = scale; cyaw = Math.Cos(yaw); syaw = Math.Sin(yaw); cpit = Math.Cos(pitch); spit = Math.Sin(pitch);
  }
  static PointF P(double x, double y, double z) {           // y w gore, z w glab
    double X = x * cyaw + z * syaw, Z = -x * syaw + z * cyaw;
    double Y = y * cpit + Z * spit, D = Z * cpit - y * spit;
    double k = 90.0 / (90.0 + D);
    return new PointF((float)(ox + X * sc * k), (float)(oy - Y * sc * k));
  }
  delegate PointF Map(double a, double b);

  static void Poly(Map m, double[] xy, Color line, float w, Color fill) {
    var p = new PointF[xy.Length / 2];
    for (int i = 0; i < p.Length; i++) p[i] = m(xy[2 * i], xy[2 * i + 1]);
    if (fill.A > 0) using (var b = new SolidBrush(fill)) g.FillPolygon(b, p);
    if (line.A > 0) using (var n = new Pen(line, w * u)) { n.LineJoin = LineJoin.Round; g.DrawPolygon(n, p); }
  }
  static void Rect(Map m, double x, double y, double w, double h, Color line, float lw, Color fill) { Poly(m, new[] { x, y, x + w, y, x + w, y + h, x, y + h }, line, lw, fill); }
  static void Round(Map m, double x, double y, double w, double h, double c, Color line, float lw, Color fill) {
    var l = new List<double>(); double[] cx = { x + w - c, x + c, x + c, x + w - c }, cy = { y + h - c, y + h - c, y + c, y + c };
    for (int q = 0; q < 4; q++) for (int i = 0; i <= 5; i++) { double t = Math.PI / 2 * (q + i / 5.0); l.Add(cx[q] + c * Math.Cos(t)); l.Add(cy[q] + c * Math.Sin(t)); }
    Poly(m, l.ToArray(), line, lw, fill);
  }
  static void Seg(Map m, double x1, double y1, double x2, double y2, Color c, float w) { using (var n = new Pen(c, w * u)) g.DrawLine(n, m(x1, y1), m(x2, y2)); }
  static void Circ(Map m, double x, double y, double r, Color c, float w, Color fill) {
    var l = new double[96]; for (int i = 0; i < 48; i++) { l[2 * i] = x + r * Math.Cos(i * Math.PI / 24); l[2 * i + 1] = y + r * Math.Sin(i * Math.PI / 24); } Poly(m, l, c, w, fill);
  }
  static void Text3(Map m, string s, double x, double y, double size, Color c) {   // tekst wyrysowany w plaszczyznie modelu
    using (var gp = new GraphicsPath()) {
      gp.AddString(s, ff, (int)FontStyle.Bold, 100f, new PointF(0, 0), StringFormat.GenericTypographic); gp.Flatten(null, 0.4f);
      var p = gp.PathPoints; var q = new PointF[p.Length];
      for (int i = 0; i < p.Length; i++) q[i] = m(x + p[i].X / 100 * size, y - p[i].Y / 100 * size);
      using (var gq = new GraphicsPath(q, gp.PathTypes)) using (var b = new SolidBrush(c)) g.FillPath(b, gq);
    }
  }

  // ---------- teren
  static void Terrain(float hor) {
    double f = H * 0.9, cam = 1.6, cx = W / 2.0; double st = 1.15; int rows = 52;
    double zFar = 4.0 + rows * st;
    int cols = (int)(W / 2.0 * zFar / f / st) + 3;
    Func<int, int, double> hh = (i, r) => {
      double X = i * st, z = 4.0 + r * st, m = Sm((Math.Abs(X) - 7) / 26.0);
      double n = Noise(i * 0.23 + 40, r * 0.23) * 0.65 + Noise(i * 0.61, r * 0.61 + 9) * 0.35;
      return m * Math.Pow(n, 1.7) * 9.5 * Sm((z - 9) / 22);
    };
    Func<int, int, PointF> pt = (i, r) => { double z = 4.0 + r * st; return new PointF((float)(cx + f * i * st / z), (float)(hor + f * (cam - hh(i, r)) / z)); };
    using (var fill = new SolidBrush(Color.FromArgb(255, 9, 4, 6)))
      for (int r = rows - 1; r >= 0; r--) {
        double d = r / (double)rows;
        for (int i = -cols; i < cols; i++) {
          var a = pt(i, r + 1); var b = pt(i + 1, r + 1); var c = pt(i + 1, r); var e = pt(i, r);
          if (Math.Max(b.X, c.X) < -40 || Math.Min(a.X, e.X) > W + 40) continue;
          g.FillPolygon(fill, new[] { a, b, c, e });
          double top = Math.Min(1, hh(i, r) / 4.0);
          double al = (34 + 95 * Math.Pow(1 - d, 1.6)) * (0.8 + 1.7 * top);
          using (var n = new Pen(Deep(al * 1.35), Math.Max(1f, (float)(1.25 * u * (1 - d * 0.6))))) { g.DrawLine(n, e, c); g.DrawLine(n, e, a); }
        }
      }
    // smugi swiatla w dolinie
    double[] lane = { -3.4, -2.3, 2.3, 3.4 };
    if (!live) for (int k = 0; k < lane.Length; k++) for (int s = 0; s < 5; s++) {      // w ukladzie z zegarem zostawala jedna przypadkowa kreska
      double z1 = 4.2 + Hash(k + 3, s) * 26, z2 = z1 * (1.12 + 0.3 * Hash(s, k + 11));
      var a = new PointF((float)(cx + f * lane[k] * st / z1), (float)(hor + f * cam / z1)); var b = new PointF((float)(cx + f * lane[k] * st / z2), (float)(hor + f * cam / z2));
      using (var n = new Pen(k < 2 ? Red(230) : Hot(200), (float)Math.Max(1.2, 14 * u / z1))) { n.StartCap = LineCap.Round; n.EndCap = LineCap.Round; g.DrawLine(n, a, b); }
    }
  }

  // ---------- projektor
  static void Base(float x, float y, float r, float topY, float topR) { Base(x, y, r, topY, topR, 36, 0); }
  static void Base(float x, float y, float r, float topY, float topR, float a0, float a1) {
    float k = 0.23f;
    using (var gp = new GraphicsPath()) {
      gp.AddPolygon(new[] { new PointF(x - r * 0.62f, y), new PointF(x + r * 0.62f, y), new PointF(x + topR, topY), new PointF(x - topR, topY) });
      using (var b = new LinearGradientBrush(new PointF(x, y + 2), new PointF(x, topY - 2), Red(a0), Red(a1))) g.FillPath(b, gp);
    }
    for (int i = 0; i < 26; i++) {                               // cienkie promienie
      double t = (i + 0.5) / 26 * 2 - 1; float a = 8 + 46 * (float)Hash(i, 77);
      using (var b = new LinearGradientBrush(new PointF(x, y + 2), new PointF(x, topY - 2), Red(a), Red(a1 * 1.6))) using (var n = new Pen(b, u)) g.DrawLine(n, (float)(x + t * r * 0.62), y, (float)(x + t * topR), topY);
    }
    using (var b = new SolidBrush(Color.FromArgb(200, 14, 5, 7))) g.FillEllipse(b, x - r, y - r * k, 2 * r, 2 * r * k);
    float[] rr = { 1f, 0.93f, 0.74f, 0.62f, 0.34f }; float[] aa = { 230, 90, 150, 255, 200 }; float[] ww = { 1.6f, 1f, 1f, 2.4f, 1.4f };
    for (int i = 0; i < rr.Length; i++) using (var n = new Pen(Red(aa[i]), ww[i] * u)) g.DrawEllipse(n, x - r * rr[i], y - r * k * rr[i], 2 * r * rr[i], 2 * r * k * rr[i]);
    for (int i = 0; i < 72; i++) {
      double t = i * Math.PI / 36; float r1 = r * 0.93f, r2 = r * (i % 6 == 0 ? 0.80f : 0.88f);
      using (var n = new Pen(Red(i % 6 == 0 ? 220 : 110), u)) g.DrawLine(n, (float)(x + r1 * Math.Cos(t)), (float)(y + r1 * k * Math.Sin(t)), (float)(x + r2 * Math.Cos(t)), (float)(y + r2 * k * Math.Sin(t)));
    }
    using (var b = new SolidBrush(Hot(120))) g.FillEllipse(b, x - r * 0.2f, y - r * k * 0.2f, r * 0.4f, r * k * 0.4f);
  }

  // ---------- T14s w rozlozeniu na warstwy (cm)
  static void Laptop(float cx, float cy, double scale, bool labels, float lx, float rx) { labs.Clear();
    Cam(cx, cy, scale, -0.56, 0.42);
    const double w = 32.9, d = 22.6; double L = -w / 2, F = -d / 2; Color no = Color.FromArgb(0, 0, 0, 0);
    double[] lev = { -21, -14.6, -7.6, 4.2 };                     // podstawa, bateria, plyta, klawiatura
    Map[] m = new Map[4]; for (int i = 0; i < 4; i++) { double y = lev[i]; m[i] = (a, b) => P(a, y, b); }
    // osie rozlozenia
    using (var n = new Pen(Red(120), u)) { n.DashPattern = new[] { 2f, 5f };
      foreach (double sx in new[] { L + 1, -L - 1 }) foreach (double sz in new[] { F + 1, -F - 1 }) g.DrawLine(n, P(sx, lev[0], sz), P(sx, lev[3], sz)); }
    // 0: podstawa
    Round(m[0], L, F, w, d, 1.4, Red(225), 1.6f, Red(16)); Round(m[0], L + .7, F + .7, w - 1.4, d - 1.4, 1, Red(80), 1, no);
    for (int i = 0; i < 22; i++) Seg(m[0], -8 + i * .75, 5.5, -8 + i * .75, 8.6, Red(130), 1);
    foreach (double fx in new[] { L + 2, -L - 5 }) { Rect(m[0], fx, F + 1.4, 3, .7, Red(170), 1, Red(50)); Rect(m[0], fx, -F - 2.1, 3, .7, Red(170), 1, Red(50)); }
    // 1: bateria
    Round(m[1], L + 3, F + 1.2, w - 6, 8.2, .5, Red(235), 1.5f, Color.FromArgb(190, 26, 6, 8));
    for (int i = 0; i < 4; i++) { Rect(m[1], L + 3.6 + i * 6.5, F + 1.8, 6, 7, Red(150), 1, Red(26)); for (int j = 1; j < 6; j++) Seg(m[1], L + 3.9 + i * 6.5, F + 1.8 + j * 1.16, L + 9.3 + i * 6.5, F + 1.8 + j * 1.16, Red(70), 1); }
    Seg(m[1], 0, F + 9.4, 0, F + 11.6, Hot(200), 1.6f);
    // 2: plyta glowna
    Poly(m[2], new[] { L + 1.5, -1, L + 9, -1, L + 9, 1.8, 6, 1.8, 6, -2.5, -L - 1.5, -2.5, -L - 1.5, -F - 1.4, L + 1.5, -F - 1.4 }, Red(235), 1.5f, Color.FromArgb(205, 24, 6, 8));
    for (int i = 0; i < 46; i++) { double x = L + 2.4 + Hash(i, 1) * 27, y = 2.2 + Hash(i, 2) * 7, dx = (Hash(i, 3) - .5) * 7, dy = (Hash(i, 4) - .5) * 4;
      double x2 = Math.Max(L + 2, Math.Min(-L - 2, x + dx)), y2 = Math.Max(2.2, Math.Min(9.6, y + dy)); Seg(m[2], x, y, x2, y, Red(80), 1); Seg(m[2], x2, y, x2, y2, Red(80), 1); Circ(m[2], x2, y2, .13, Red(150), 1, Red(150)); }
    Circ(m[2], L + 6, 5.4, 3.1, Red(235), 1.4f, Color.FromArgb(150, 20, 6, 8)); Circ(m[2], L + 6, 5.4, .9, Red(220), 1.2f, Red(60));
    for (int i = 0; i < 17; i++) { double t = i * Math.PI * 2 / 17; Seg(m[2], L + 6 + .9 * Math.Cos(t), 5.4 + .9 * Math.Sin(t), L + 6 + 2.9 * Math.Cos(t + .5), 5.4 + 2.9 * Math.Sin(t + .5), Red(150), 1); }
    for (int i = 0; i < 3; i++) Seg(m[2], L + 8.6, 6.2 + i * .35, -1.5, 6.2 + i * .35, Red(190), 1.1f);
    Rect(m[2], -2.6, 3.4, 5.2, 5.2, Red(255), 1.8f, Color.FromArgb(190, 40, 8, 9)); Rect(m[2], -1.4, 4.6, 2.8, 2.8, live ? Hot(150) : Hot(255), 1.6f, live ? Red(40) : Hot(150));
    for (int i = 0; i < 9; i++) { double q = -2.3 + i * .57; Seg(m[2], q, 2.9, q, 3.4, Red(200), 1); Seg(m[2], q, 8.6, q, 9.1, Red(200), 1); }
    for (int i = 0; i < 4; i++) Rect(m[2], 4.2 + (i % 2) * 2.2, 3.4 + (i / 2) * 2.7, 1.7, 2.2, Red(210), 1.1f, Red(60));
    Rect(m[2], 9.4, 4, 5.4, 2.1, Red(240), 1.3f, Red(48)); Rect(m[2], 9.9, 4.4, 1.6, 1.3, Red(180), 1, Red(70)); Rect(m[2], 12, 4.4, 2.2, 1.3, Red(180), 1, Red(70));
    // 3: klawiatura
    Round(m[3], L, F, w, d, 1.4, Red(255), 1.8f, Color.FromArgb(226, 26, 6, 8));
    double kx = L + 2.3, kw = w - 4.6;
    for (int r = 0; r < 6; r++) { double kh = r == 5 ? 1.05 : 1.72, ky = -.6 + r * 1.86; int nk = r == 0 ? 11 : 14; double pw = kw / nk;
      for (int k = 0; k < nk; k++) { if (r == 0 && k > 3 && k < 7) { if (k == 4) Rect(m[3], kx + 4 * pw, ky, pw * 3 - .22, kh, Red(170), 1, Red(24)); continue; } bool wasd = (r == 3 && k == 2) || (r == 2 && k >= 1 && k <= 3); Rect(m[3], kx + k * pw, ky, pw - .22, kh, Red(wasd ? 255 : 165), 1, Red(wasd ? 120 : 24)); } }
    Rect(m[3], -4.9, -2.5, 9.8, 1.2, Red(210), 1.1f, Red(40)); Seg(m[3], -1.7, -2.5, -1.7, -1.3, Red(200), 1); Seg(m[3], 1.7, -2.5, 1.7, -1.3, Red(200), 1);
    Round(m[3], -4.9, -9.6, 9.8, 6.8, .4, Red(220), 1.3f, Red(18));
    Circ(m[3], .1, 4.0, 1.0, Hot(255), 1.2f, Red(255)); Circ(m[3], .1, 4.0, 1.75, Red(200), 1, no);
    // pokrywa: zawias z tylu klawiatury, otwarta ~112 stopni
    double ang = 112 * Math.PI / 180, hz = -F, ca = -Math.Cos(ang), sa = Math.Sin(ang);
    Map lid = (a, b) => P(a, lev[3] + 1.2 + b * sa, hz + b * ca);
    Round(lid, L, 0, w, d - .6, 1.2, Red(255), 1.9f, Color.FromArgb(200, 24, 6, 8)); Rect(lid, L + 1.1, 1.7, w - 2.2, d - 4, Red(180), 1.1f, Red(20));
    for (int i = 1; i < 12; i++) Seg(lid, L + 1.1, 1.7 + i * (d - 4) / 12, -L - 1.1, 1.7 + i * (d - 4) / 12, Red(26), 1);
    Text3(lid, "ThinkPad", -11.2, 15.6, 4.6, Red(255));
    Circ(lid, -4.05, 14.9, .42, Hot(255), 1, Hot(255));
    if (live) {      // fale rysuja skiny: spoczynkowa HoloSkyL, a przy muzyce HoloAudio (punkt na ekranie i wektor "w gore")
      var tr = new PointF[61]; for (int i = 0; i <= 60; i++) { double t = i / 60.0; tr[i] = lid(L + 2 + t * (w - 4), 6 + Math.Sin(t * 34) * 2.3 * Math.Exp(-Math.Pow((t - .55) * 4.2, 2)) + Math.Sin(t * 13) * .5); } Anc("trace", tr);
      var wv = new PointF[66]; for (int i = 0; i <= 32; i++) { double x = L + 2 + i / 32.0 * (w - 4); var q = lid(x, 6); var q2 = lid(x, 7); wv[2 * i] = q; wv[2 * i + 1] = new PointF(q2.X - q.X, q2.Y - q.Y); } Anc("wave", wv);
    }
    PointF prev = PointF.Empty; if (!live) using (var n = new Pen(Hot(220), 1.5f * u)) for (int i = 0; i <= 120; i++) { double t = i / 120.0; double v = 6 + Math.Sin(t * 34) * 2.3 * Math.Exp(-Math.Pow((t - .55) * 4.2, 2)) + Math.Sin(t * 13) * .5; var q = lid(L + 2 + t * (w - 4), v); if (i > 0) g.DrawLine(n, prev, q); prev = q; }
    for (int i = 0; i < 4; i++) AncRect("bat" + i, m[1], L + 3.6 + i * 6.5, F + 1.8, 6, 7);
    AncRect("die", m[2], -1.4, 4.6, 2.8, 2.8); AncRect("pkg", m[2], -2.6, 3.4, 5.2, 5.2);
    Anc("fan", m[2](L + 6, 5.4), m[2](L + 7, 5.4), m[2](L + 6, 6.4));
    if (!labels) return;
    Lab(lid(-L - 1, 17), rx, "DISPLAY", "14.0 FHD IPS", 1); Lab(m[3](.1, 4), rx, "TRACKPOINT", "RED DOT", 1); Lab(m[3](L + 3.4, 1.2), lx, "KEYBOARD", "BACKLIT | PL", -1);
    Lab(m[2](1.4, 6), rx, "RYZEN 4750U", live ? "@cpu" : "8C | 16T | ZEN2", 1); Lab(m[2](L + 2.4, 3), lx, "COOLING", "HEATPIPE + FAN", -1);
    Lab(m[1](-L - 3.2, F + 5), rx, "BATTERY", live ? "@bat" : "57 Wh | LI-ION", 1); Lab(m[0](L + 1.5, 0), lx, "CHASSIS", "CARBON | MG", -1);
  }
  static readonly System.Collections.Generic.List<PointF> labs = new System.Collections.Generic.List<PointF>();      // prostokaty podpisow: rog i rozmiar
  static void Lab(PointF p, float x, string a, string b, int dir) {
    if (compact && dir < 0) b = " ";      // w waskim pasie po lewej tylko nazwa
    string key = b[0] == '@' ? b.Substring(1) : null; if (key != null) b = "100% LOAD";      // miejsce na odczyt na zywo
    float ty = p.Y + (dir > 0 ? -26 : 22) * lu;
    using (var f1 = new Font(ff, 13.5f * lu, FontStyle.Bold, GraphicsUnit.Pixel)) using (var f2 = new Font(ff, 12f * lu, FontStyle.Regular, GraphicsUnit.Pixel)) {
      float tw = Math.Max(g.MeasureString(a, f1).Width, g.MeasureString(b, f2).Width); float x0 = dir > 0 ? x - tw : x;      // rx = prawa krawedz, lx = lewa krawedz
      float near = dir > 0 ? x0 : x0 + tw; labs.Add(new PointF(x0 - 5 * lu, ty - 5 * lu)); labs.Add(new PointF(tw + 10 * lu, 42 * lu));
      using (var n = new Pen(Red(190), 1.1f * lu)) { float kx = near + (dir > 0 ? -16 : 16) * lu; g.DrawLines(n, new[] { p, new PointF(kx, ty + 16 * lu), new PointF(near, ty + 16 * lu) }); g.DrawLine(n, x0, ty + 16 * lu, x0 + tw, ty + 16 * lu); }
      using (var h = new SolidBrush(Hot(255))) g.FillEllipse(h, p.X - 3 * lu, p.Y - 3 * lu, 6 * lu, 6 * lu);
      using (var h = new SolidBrush(Red(255))) g.DrawString(a, f1, h, x0 - 2 * lu, ty - 2 * lu); if (key != null) Anc(key, new PointF(x0 - 1 * lu, ty + 18 * lu)); else using (var h = new SolidBrush(Color.FromArgb(225, 255, 150, 130))) g.DrawString(b, f2, h, x0 - 1 * lu, ty + 18 * lu);
    }
  }

  // ---------- miejsce na dashboardy: projektor, snop dokladnie na szerokosc paneli, celownicza rama
  static void Slot(float x, float y, float w, float h) {
    float cx = x + w / 2, bot = y + h, by = Math.Max(H * 0.80f, bot + (H - bot) * 0.62f), m = 13 * u, r = Math.Min(190 * u, (H - by) * 2.6f);
    Base(cx, by, r, bot + m, w / 2 + m, 44, 10); Anc("clock", new PointF(cx, bot + m), new PointF(cx, by - r * 0.23f)); Anc("projC", new PointF(cx, by), new PointF(r, 0)); Anc("zones", new PointF(x - m, x + w + m));
    float l = x - m, t = y - m, R = x + w + m, b = bot + m, a = 34 * u;
    using (var n = new Pen(Red(70), u)) g.DrawRectangle(n, l, t, R - l, b - t);
    using (var n = new Pen(Red(255), 2.6f * u)) {
      g.DrawLines(n, new[] { new PointF(l, t + a), new PointF(l, t), new PointF(l + a, t) }); g.DrawLines(n, new[] { new PointF(R - a, t), new PointF(R, t), new PointF(R, t + a) });
      g.DrawLines(n, new[] { new PointF(l, b - a), new PointF(l, b), new PointF(l + a, b) }); g.DrawLines(n, new[] { new PointF(R - a, b), new PointF(R, b), new PointF(R, b - a) }); }
    for (int i = 1; i < 60; i++) { float q = l + (R - l) * i / 60f; using (var n = new Pen(Red(i % 5 == 0 ? 200 : 90), u)) g.DrawLine(n, q, b, q, b + (i % 5 == 0 ? 8 : 4) * u); }
  }

  // ---------- poswiata: rozmycie w pomniejszeniu
  static byte[] Px(Bitmap b) { var d = b.LockBits(new Rectangle(0, 0, b.Width, b.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppRgb); var a = new byte[d.Stride * b.Height]; Marshal.Copy(d.Scan0, a, 0, a.Length); b.UnlockBits(d); return a; }
  static byte[] Blur(Bitmap src, int div, int rad) {
    int w = W / div, h = H / div; var s = new Bitmap(w, h, PixelFormat.Format32bppRgb);
    using (var q = Graphics.FromImage(s)) { q.InterpolationMode = InterpolationMode.HighQualityBilinear; q.PixelOffsetMode = PixelOffsetMode.HighQuality; q.DrawImage(src, 0, 0, w, h); }
    var a = Px(s); var t = new byte[a.Length];
    for (int pass = 0; pass < 3; pass++) for (int dir = 0; dir < 2; dir++) {
      int n1 = dir == 0 ? h : w, n2 = dir == 0 ? w : h, st = dir == 0 ? 4 : w * 4, ln = dir == 0 ? w * 4 : 4;
      for (int c = 0; c < 3; c++) for (int i = 0; i < n1; i++) { int o = i * ln + c, sum = 0; for (int j = -rad; j <= rad; j++) sum += a[o + Math.Max(0, Math.Min(n2 - 1, j)) * st];
        for (int j = 0; j < n2; j++) { t[o + j * st] = (byte)(sum / (2 * rad + 1)); sum += a[o + Math.Min(n2 - 1, j + rad + 1) * st] - a[o + Math.Max(0, j - rad) * st]; } }
      var z = a; a = t; t = z;
    }
    var d = s.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format32bppRgb); Marshal.Copy(a, 0, d.Scan0, a.Length); s.UnlockBits(d);
    var big = new Bitmap(W, H, PixelFormat.Format32bppRgb);
    using (var q = Graphics.FromImage(big)) { q.InterpolationMode = InterpolationMode.HighQualityBicubic; q.PixelOffsetMode = PixelOffsetMode.HighQuality; using (var ia = new ImageAttributes()) { ia.SetWrapMode(WrapMode.TileFlipXY); q.DrawImage(s, new Rectangle(0, 0, W, H), 0, 0, w, h, GraphicsUnit.Pixel, ia); } }
    var r = Px(big); s.Dispose(); big.Dispose(); return r;
  }

  // maska nieba dla skinow HoloSky: ile tla przeswituje w danym miejscu (ta sama scena na czarnym i na bialym tle)
  static void Mask(byte[] a, byte[] b, int x0, int x1, int h, string file) {
    int w = x1 - x0; var m = new Bitmap(w, h, PixelFormat.Format32bppArgb); var d = m.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb); var o = new byte[d.Stride * h];
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { int p = (y * W + x + x0) * 4, q = y * d.Stride + x * 4; o[q] = o[q + 1] = o[q + 2] = 255; o[q + 3] = (byte)Math.Max(0, Math.Min(255, b[p] - a[p])); }
    Marshal.Copy(o, 0, d.Scan0, o.Length); m.UnlockBits(d); m.Save(file, ImageFormat.Png); m.Dispose();
  }
  public static void Render(int w, int h, string layout, string outFile, string fontFile, float[] slot) {
    W = w; H = h; u = h / 1080f; rnd = new Random(7); anc = new System.Text.StringBuilder(); live = layout == "wide" && slot != null && slot.Length == 4; compact = live && w < 2 * h; lu = u;
    pfc = new PrivateFontCollection(); if (System.IO.File.Exists(fontFile)) { pfc.AddFontFile(fontFile); ff = pfc.Families[0]; } else ff = new FontFamily("Consolas");
    bool wide = layout == "wide"; float hor = H * 0.665f;
    float hx = wide ? W * 0.122f : W * 0.5f, vu = u, px = W * 0.878f, cy = H * 0.385f, cr = 262 * u;      // vu: jednostka hologramu, px: os reaktora, cr: jego promien
    if (compact) { float zone = slot[0] - 13 * u, right = slot[0] + slot[2]; vu = zone * 0.62f / 347; lu = Math.Max(vu, 0.82f * u); hx = zone * 0.53f; px = right + (W - 14 * u - right) / 2; cy = H * 0.42f; cr = 262 * (W - 14 * u - right - 10 * u) / 540; }
    Bitmap bmp = null, white = null;
    foreach (bool wh in live ? new[] { true, false } : new[] { false }) {
    rnd = new Random(7); anc.Length = 0; bmp = new Bitmap(W, H, PixelFormat.Format32bppRgb); if (wh) white = bmp; g = Graphics.FromImage(bmp); g.SmoothingMode = SmoothingMode.AntiAlias; g.TextRenderingHint = TextRenderingHint.AntiAlias; g.Clear(wh ? Color.White : Color.FromArgb(7, 4, 6));
    for (int i = 0; i < (int)(W * hor / 14000); i++) using (var b = new SolidBrush(Red(25 + 110 * Math.Pow(rnd.NextDouble(), 3)))) { float r = (float)(.6 + rnd.NextDouble()) * u; g.FillEllipse(b, (float)rnd.NextDouble() * W, (float)rnd.NextDouble() * hor, r * 2, r * 2); }
    Terrain(hor);
    if (compact) { Base(hx, H * 0.80f, 190 * vu, H * 0.44f, 215 * vu); Base(px, H * 0.80f, 190 * vu, H * 0.40f, 225 * vu); float keep = u; u = 0.8f * keep; Laptop(hx, cy, 10.0 * vu, true, 23 * keep, slot[0] - 18 * keep); u = keep; }
    else if (wide) { Base(hx, H * 0.80f, 190 * u, H * 0.40f, 215 * u); Base(px, H * 0.80f, 190 * u, H * 0.36f, 225 * u); Laptop(hx, cy, 10.0 * u, true, 34 * u, W * 0.238f - 32 * u); }
    else if (layout != "desk") { Base(hx, H * 0.84f, 300 * u, H * 0.44f, 330 * u); Laptop(hx, H * 0.43f, 13.2 * u, true, hx - 520 * u, hx + 540 * u); }
    if (slot != null && slot.Length == 4) Slot(slot[0], slot[1], slot[2], slot[3]);
    // ramka HUD jak w tapecie klasycznej
    float ins = 14 * u, arm = 48 * u, th = 3 * u; using (var n = new Pen(Color.FromArgb(255, 100, 18, 15), 1)) g.DrawRectangle(n, ins, ins, W - 2 * ins, H - 2 * ins);
    using (var b = new SolidBrush(Red(235))) for (int c = 0; c < 4; c++) { bool R = c % 2 == 1, B = c >= 2; g.FillRectangle(b, R ? W - ins - arm : ins, B ? H - ins - th : ins, arm, th); g.FillRectangle(b, R ? W - ins - th : ins, B ? H - ins - arm : ins, th, arm); }
    g.Dispose(); }
    if (live) { Anc("labels", labs.ToArray()); Anc("units", new PointF(vu, lu)); Anc("core", new PointF(px, cy), new PointF(cr, 0)); Anc("projL", new PointF(hx, H * 0.80f), new PointF(190 * vu, 0)); Anc("projR", new PointF(px, H * 0.80f), new PointF(190 * vu, 0)); var pa = Px(bmp); var pb = Px(white); white.Dispose(); int hh = (int)hor + 2; Mask(pa, pb, 0, (int)(slot[0] - 13 * u), hh, outFile + ".maskL.png"); Mask(pa, pb, (int)Math.Ceiling(slot[0] + slot[2] + 13 * u), W, hh, outFile + ".maskR.png"); }
    // skladanie: obraz + poswiata + tlo + linie skanowania + winieta + dithering
    var a = Px(bmp); var b1 = Blur(bmp, 2, Math.Max(1, (int)(2 * u))); var b2 = Blur(bmp, 8, Math.Max(2, (int)(3 * u))); var b3 = Blur(bmp, 16, Math.Max(3, (int)(6 * u)));
    double[] gx = wide ? new[] { (double)hx, (double)px } : new[] { (double)hx }; int sp = Math.Max(3, (int)Math.Round(3 * u));
    for (int y = 0; y < H; y++) { double scan = y % sp == 0 ? 0.80 : 1.0; double hg = Math.Exp(-Math.Pow((y - hor) / (H * 0.055), 2)) * 26;
      for (int x = 0; x < W; x++) { int o = (y * W + x) * 4; double glow = hg; foreach (double c in gx) { double dx = (x - c) / (H * 0.42), dy = (y - H * 0.42) / (H * 0.5); glow += 30 * Math.Exp(-(dx * dx + dy * dy) * 2.2); }
        double vx = (x - W / 2.0) / (W * 0.5), vy = (y - H / 2.0) / (H * 0.5), vig = 1 - 0.28 * Math.Pow(Math.Max(Math.Abs(vx), Math.Abs(vy)), 6);
        for (int c = 0; c < 3; c++) { double v = a[o + c] + b1[o + c] * 0.55 + b2[o + c] * 0.75 + b3[o + c] * 0.6 + glow * (c == 2 ? 1 : c == 1 ? .16 : .15); v = v * scan * vig + rnd.NextDouble() - 0.5; a[o + c] = (byte)(v < 0 ? 0 : v > 255 ? 255 : v); } } }
    var d = bmp.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.WriteOnly, PixelFormat.Format32bppRgb); Marshal.Copy(a, 0, d.Scan0, a.Length); bmp.UnlockBits(d);
    bmp.Save(outFile, ImageFormat.Png); bmp.Dispose(); if (live) System.IO.File.WriteAllText(outFile + ".txt", anc.ToString());
  }

  // ---------- avatar: operator w kapturze, oko = TrackPoint
  static PointF A(double x, double y) { return new PointF((float)(W / 2.0 + x * u), (float)(H / 2.0 + y * u)); }
  static void Fac(Color fill, Color line, float w, params double[] p) {
    var q = new PointF[p.Length / 2]; for (int i = 0; i < q.Length; i++) q[i] = A(p[2 * i], p[2 * i + 1]);
    using (var b = new SolidBrush(fill)) g.FillPolygon(b, q); if (line.A > 0) using (var n = new Pen(line, w * u)) { n.LineJoin = LineJoin.Round; g.DrawPolygon(n, q); }
  }
  static void RingA(float r, float w, float st, float sw, Color c) { using (var n = new Pen(c, w * u)) g.DrawArc(n, W / 2f - r * u, H / 2f - r * u, 2 * r * u, 2 * r * u, st, sw); }
  public static void Avatar(int size, string outFile) {
    W = H = size; u = size / 1024f; rnd = new Random(3); var bmp = new Bitmap(W, H, PixelFormat.Format32bppRgb); g = Graphics.FromImage(bmp); g.SmoothingMode = SmoothingMode.AntiAlias; g.PixelOffsetMode = PixelOffsetMode.HighQuality; g.Clear(Color.FromArgb(9, 4, 6));
    // tlo: siatka szesciokatow i pierscien reaktora
    for (int r = -9; r <= 9; r++) for (int c = -10; c <= 10; c++) { double hx = c * 62 + (r & 1) * 31, hy = r * 54, d = Math.Sqrt(hx * hx + hy * hy); if (d > 400) continue; var q = new double[12]; for (int k = 0; k < 6; k++) { q[2 * k] = hx + 33 * Math.Sin(k * Math.PI / 3); q[2 * k + 1] = hy + 33 * Math.Cos(k * Math.PI / 3); } Fac(Red(Hash(r + 40, c + 40) > .86 ? 26 : 0), Red(34), 1.2f, q); }
    RingA(492, 2.5f, 0, 360, Red(200)); for (int i = 0; i < 180; i++) { double a = i * Math.PI / 90, r2 = i % 15 == 0 ? 458 : i % 5 == 0 ? 468 : 476; using (var n = new Pen(Red(i % 15 == 0 ? 255 : 130), (i % 15 == 0 ? 4 : 2) * u)) g.DrawLine(n, A(486 * Math.Cos(a), 486 * Math.Sin(a)), A(r2 * Math.Cos(a), r2 * Math.Sin(a))); }
    RingA(428, 22, -90, 268, Red(38)); RingA(428, 22, -90, 212, Red(255)); for (double a = -90; a <= 180; a += 4) { double q = a * Math.PI / 180; using (var n = new Pen(Color.FromArgb(9, 4, 6), 5 * u)) g.DrawLine(n, A(412 * Math.Cos(q), 412 * Math.Sin(q)), A(444 * Math.Cos(q), 444 * Math.Sin(q))); }
    RingA(428, 5, 192, 66, Red(230)); RingA(392, 2, 0, 360, Red(90));
    // ramiona
    double[] ox = { 0, 108, 200, 252, 262, 226, 262 }, oy = { -352, -318, -226, -100, 40, 158, 236 }, ix = { 0, 78, 134, 156, 150, 116, 66 }, iy = { -226, -200, -118, -10, 88, 172, 236 };
    foreach (int s in new[] { -1, 1 }) {
      Fac(Color.FromArgb(255, 22, 6, 8), Red(235), 3, 0, 300, s * 150, 236, s * 262, 236, s * 372, 306, s * 432, 520, 0, 520); Fac(Color.FromArgb(255, 34, 8, 10), Red(170), 2, s * 262, 236, s * 372, 306, s * 250, 372, s * 150, 262); Fac(Color.FromArgb(255, 26, 7, 9), Red(170), 2, s * 372, 306, s * 432, 520, s * 270, 520, s * 250, 372);
      Fac(Color.FromArgb(255, 18, 5, 7), Red(150), 2, s * 150, 262, s * 250, 372, s * 110, 520, 0, 520, 0, 330);
    }
    // kaptur: scianki miedzy obrysem a otworem
    foreach (int s in new[] { -1, 1 }) for (int i = 0; i < 6; i++) {
      double l1 = (s < 0 ? 1.0 : .62) * (1 - i * .10), l2 = l1 * .66;
      double mx = (ox[i] + ox[i + 1] + ix[i] + ix[i + 1]) / 4, my = (oy[i] + oy[i + 1] + iy[i] + iy[i + 1]) / 4;
      Func<double, Color> sh = v => Color.FromArgb(255, Cl(20 + 120 * v), Cl(6 + 14 * v), Cl(8 + 13 * v));
      Fac(sh(l1), Red(200), 1.8f, s * ox[i], oy[i], s * ox[i + 1], oy[i + 1], s * mx, my); Fac(sh(l2), Red(150), 1.6f, s * ox[i + 1], oy[i + 1], s * ix[i + 1], iy[i + 1], s * mx, my);
      Fac(sh(l2 * .5), Red(200), 1.8f, s * ix[i + 1], iy[i + 1], s * ix[i], iy[i], s * mx, my); Fac(sh(l1 * .8), Red(150), 1.6f, s * ix[i], iy[i], s * ox[i], oy[i], s * mx, my);
    }
    var outl = new List<double>(); var inn = new List<double>(); for (int i = 6; i > 0; i--) { outl.Add(-ox[i]); outl.Add(oy[i]); inn.Add(-ix[i]); inn.Add(iy[i]); } for (int i = 0; i < 7; i++) { outl.Add(ox[i]); outl.Add(oy[i]); inn.Add(ix[i]); inn.Add(iy[i]); }
    using (var n = new Pen(Red(255), 5 * u)) { n.LineJoin = LineJoin.Round; var q = new PointF[13]; for (int i = 0; i < 13; i++) q[i] = A(outl[2 * i], outl[2 * i + 1]); g.DrawLines(n, q); }
    Fac(Color.FromArgb(255, 7, 2, 4), Red(255), 4, inn.ToArray());
    // maska: szczeka i kratka
    foreach (int s in new[] { -1, 1 }) { Fac(Color.FromArgb(255, 30, 7, 9), Red(170), 2, 0, 62, s * 92, 52, s * 128, 66, s * 104, 160, s * 58, 222, 0, 236); Fac(Color.FromArgb(255, 48, 10, 12), Red(170), 2, s * 92, 52, s * 128, 66, s * 104, 160, s * 62, 118); Fac(Color.FromArgb(255, 20, 5, 7), Red(150), 2, s * 62, 118, s * 104, 160, s * 58, 222, s * 34, 176); }
    for (int i = 0; i < 5; i++) using (var n = new Pen(Red(230 - i * 26), 5 * u)) { n.StartCap = n.EndCap = LineCap.Round; g.DrawLine(n, A(-30 + i * 3, 116 + i * 18), A(30 - i * 3, 116 + i * 18)); }
    // wizjer i oko
    double[] vis = { -146, -58, -70, -84, 70, -84, 146, -58, 134, 14, 62, 40, -62, 40, -134, 14 }; Fac(Color.FromArgb(255, 74, 11, 12), Red(255), 4.5f, vis);
    using (var gp = new GraphicsPath()) { var q = new PointF[8]; for (int i = 0; i < 8; i++) q[i] = A(vis[2 * i], vis[2 * i + 1]); gp.AddPolygon(q); var st = g.Save(); g.SetClip(gp);
      for (int i = 0; i < 20; i++) using (var n = new Pen(Red(46), 1.6f * u)) g.DrawLine(n, A(-150, -84 + i * 6.6), A(150, -84 + i * 6.6));
      using (var e = new GraphicsPath()) { var a = A(-120, -112); e.AddEllipse(a.X, a.Y, 240 * u, 180 * u); using (var b = new PathGradientBrush(e)) { b.CenterColor = Red(235); b.SurroundColors = new[] { Red(0) }; g.FillPath(b, e); } }
      using (var n = new Pen(Hot(210), 3 * u)) { g.DrawLine(n, A(-150, -22), A(-58, -22)); g.DrawLine(n, A(58, -22), A(150, -22)); } g.Restore(st); }
    foreach (var z in new[] { new[] { 46, 0 }, new[] { 30, 1 }, new[] { 15, 2 } }) { var a = A(-z[0], -22 - z[0]); var rc = new RectangleF(a.X, a.Y, 2 * z[0] * u, 2 * z[0] * u); if (z[1] == 0) { using (var b = new SolidBrush(Color.FromArgb(255, 20, 4, 6))) g.FillEllipse(b, rc); using (var n = new Pen(Red(255), 5 * u)) g.DrawEllipse(n, rc); } else using (var b = new SolidBrush(z[1] == 1 ? Red(255) : Color.FromArgb(255, 255, 228, 218))) g.FillEllipse(b, rc); }
    g.Dispose();
    var p = Px(bmp); var b1 = Blur(bmp, 2, Math.Max(1, (int)(3 * u))); var b2 = Blur(bmp, 8, Math.Max(1, (int)(4 * u))); var b3 = Blur(bmp, 16, Math.Max(1, (int)(5 * u))); int sp = Math.Max(3, (int)Math.Round(5 * u));
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) for (int c = 0; c < 3; c++) { int o = (y * W + x) * 4 + c; double v = (p[o] + b1[o] * .45 + b2[o] * .5 + b3[o] * .45) * (y % sp == 0 ? .84 : 1) + rnd.NextDouble() - .5; p[o] = (byte)(v < 0 ? 0 : v > 255 ? 255 : v); }
    var d2 = bmp.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.WriteOnly, PixelFormat.Format32bppRgb); Marshal.Copy(p, 0, d2.Scan0, p.Length); bmp.UnlockBits(d2); bmp.Save(outFile, ImageFormat.Png); bmp.Dispose();
  }
}