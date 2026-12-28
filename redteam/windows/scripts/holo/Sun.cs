// Wschod i zachod slonca liczone lokalnie (przyblizenie NOAA, dokladnosc ok. 1-2 min). Wspolne dla sondy i osi doby.
using System;
public static class Sun {
  public static double[] Times(DateTime day, double lat, double lon) {      // godziny czasu lokalnego, np. 7.73
    double g = 2 * Math.PI / 365 * (day.DayOfYear - 0.5), r = Math.PI / 180;
    double eq = 229.18 * (0.000075 + 0.001868 * Math.Cos(g) - 0.032077 * Math.Sin(g) - 0.014615 * Math.Cos(2 * g) - 0.040849 * Math.Sin(2 * g));
    double d = 0.006918 - 0.399912 * Math.Cos(g) + 0.070257 * Math.Sin(g) - 0.006758 * Math.Cos(2 * g) + 0.000907 * Math.Sin(2 * g) - 0.002697 * Math.Cos(3 * g) + 0.00148 * Math.Sin(3 * g);
    double c = Math.Cos(90.833 * r) / (Math.Cos(lat * r) * Math.Cos(d)) - Math.Tan(lat * r) * Math.Tan(d), ha = Math.Acos(Math.Max(-1, Math.Min(1, c))) / r, off = TimeZoneInfo.Local.GetUtcOffset(day.Date.AddHours(12)).TotalMinutes;
    return new[] { (720 - 4 * (lon + ha) - eq + off) / 60, (720 - 4 * (lon - ha) - eq + off) / 60 };
  }
  // przyblizone polozenie slonca i ksiezyca (ok. 1 stopnia): wysokosc nad horyzontem w stopniach; faza 0 = now, 0.5 = pelnia
  static double S(double d) { return Math.Sin(d * Math.PI / 180); } static double C(double d) { return Math.Cos(d * Math.PI / 180); }
  static double Days(DateTime utc) { return (utc - new DateTime(2000, 1, 1, 12, 0, 0, DateTimeKind.Utc)).TotalDays; }
  static double SunLng(double d) { double m = 357.5291 + 0.98560028 * d; return m + 1.9148 * S(m) + 0.02 * S(2 * m) + 102.9372 + 180; }
  static double MoonLng(double d) { return 218.316 + 13.176396 * d + 6.289 * S(134.963 + 13.064993 * d); }
  static double Alt(double d, double l, double b, double lat, double lon) {
    const double e = 23.4397; double dec = Math.Asin(S(b) * C(e) + C(b) * S(e) * S(l)) * 180 / Math.PI, ra = Math.Atan2(S(l) * C(e) - S(b) / C(b) * S(e), C(l)) * 180 / Math.PI, h = 280.16 + 360.9856235 * d + lon - ra;
    return Math.Asin(S(lat) * S(dec) + C(lat) * C(dec) * C(h)) * 180 / Math.PI;
  }
  public static double SunAlt(DateTime utc, double lat, double lon) { double d = Days(utc); return Alt(d, SunLng(d), 0, lat, lon); }
  public static double MoonAlt(DateTime utc, double lat, double lon) { double d = Days(utc); return Alt(d, MoonLng(d), 5.128 * S(93.272 + 13.22935 * d), lat, lon); }
  public static double MoonPhase(DateTime utc) { double d = Days(utc), p = (MoonLng(d) - SunLng(d)) / 360; return p - Math.Floor(p); }
  // jaka czesc drogi po niebie cialo ma za soba (0 = wschod, 1 = zachod); -1 = pod horyzontem
  public static double Way(bool moon, DateTime utc, double lat, double lon) {
    Func<DateTime, double> f = x => moon ? MoonAlt(x, lat, lon) : SunAlt(x, lat, lon); if (f(utc) < -0.8) return -1;
    int a = 0, b = 0; while (a < 288 && f(utc.AddMinutes(-5 * a)) >= -0.8) a++; while (b < 288 && f(utc.AddMinutes(5 * b)) >= -0.8) b++; return a / (double)(a + b);
  }
}