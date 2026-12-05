# Cofa zmiany wyglądu Windows: poprzednia tapeta, przezroczystość włączona, brak akcentu na pasku zadań.
$old = 'C:\Users\piotr\OneDrive\Obrazy\Screenshots\Zrzut ekranu 2026-09-13 204657.png'
$p = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
Set-ItemProperty $p -Name EnableTransparency -Value 1 -Type DWord
Set-ItemProperty $p -Name ColorPrevalence    -Value 0 -Type DWord
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
public class W { [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern bool SystemParametersInfo(int a,int b,string c,int d);
  [DllImport("user32.dll",CharSet=CharSet.Auto)] public static extern IntPtr SendMessageTimeout(IntPtr h,uint m,UIntPtr w,string l,uint f,uint t,out UIntPtr r); }
'@
if (Test-Path -LiteralPath $old) { [W]::SystemParametersInfo(0x14,0,$old,3) | Out-Null }
$r=[UIntPtr]::Zero; [W]::SendMessageTimeout([IntPtr]0xffff,0x1A,[UIntPtr]::Zero,'ImmersiveColorSet',2,2000,[ref]$r) | Out-Null
'Cofnięto.'
