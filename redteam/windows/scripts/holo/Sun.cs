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
}