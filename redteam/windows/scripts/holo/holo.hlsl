// Windows Terminal: czerwony hologram (poswiata, linie skanowania, rozszczepienie barw, narozniki HUD).
// Celowo NIE uzywa zmiennej Time: terminal rysuje ponownie tylko wtedy, gdy zmienia sie tresc.
Texture2D shaderTexture;
SamplerState samplerState;
cbuffer PixelShaderSettings {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

static const float3 RED = float3(1.0, 0.165, 0.122);

float4 main(float4 pos : SV_POSITION, float2 tex : TEXCOORD) : SV_TARGET {
  float2 px = 1.0 / Resolution;
  float4 src = shaderTexture.Sample(samplerState, tex);
  // rozszczepienie barw: pol piksela, zeby litery zostaly ostre
  float ab = 0.55 * Scale * px.x;
  float3 col = src.rgb;
  col.r = lerp(col.r, shaderTexture.Sample(samplerState, tex - float2(ab, 0)).r, 0.6);
  col.b = lerp(col.b, shaderTexture.Sample(samplerState, tex + float2(ab, 0)).b, 0.6);
  // poswiata: dwa pierscienie po 8 probek
  float3 glow = 0;
  [unroll] for (int i = 0; i < 8; i++) {
    float a = i * 0.785398; float2 d = float2(cos(a), sin(a)) * px * Scale;
    glow += shaderTexture.Sample(samplerState, tex + d * 2.0).rgb * 0.60;
    glow += shaderTexture.Sample(samplerState, tex + d * 5.0).rgb * 0.40;
  }
  glow /= 8.0;
  float lum = dot(glow, float3(0.35, 0.45, 0.20));
  col += glow * 0.22 + RED * lum * 0.20;
  // linie skanowania
  float period = max(3.0, round(2.0 * Scale));
  col *= (fmod(floor(pos.y), period) < 1.0) ? 0.86 : 1.0;
  // delikatne swiatlo hologramu od dolu i winieta
  float2 c = tex * 2.0 - 1.0;
  col += RED * 0.030 * smoothstep(0.35, 1.0, tex.y);
  col *= 1.0 - 0.16 * pow(max(abs(c.x), abs(c.y)), 8.0);
  // narozniki HUD
  float2 e = min(pos.xy, Resolution - pos.xy); float t = 2.0 * Scale, arm = 22.0 * Scale;
  if ((e.x < t && e.y < arm) || (e.y < t && e.x < arm)) col = RED;
  return float4(saturate(col), src.a);
}
