# Cofa pakiet A: obramowania okien, ukryte ikony pulpitu, auto-ukrywany pasek zadań, skin htop.
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
public class RevA {
  [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern IntPtr FindWindow(string c,string t);
  [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern IntPtr FindWindowEx(IntPtr p,IntPtr a,string c,string t);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h,uint m,IntPtr w,IntPtr l);
  [DllImport("user32.dll",CharSet=CharSet.Auto)] public static extern IntPtr SendMessageTimeout(IntPtr h,uint m,UIntPtr w,string l,uint f,uint t,out UIntPtr r);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
  [StructLayout(LayoutKind.Sequential)] public struct APPBARDATA { public int cbSize; public IntPtr hWnd; public uint uCallbackMessage; public uint uEdge; public RECT rc; public IntPtr lParam; }
  [DllImport("shell32.dll")] public static extern UIntPtr SHAppBarMessage(uint msg, ref APPBARDATA d);
  public static void SetAutoHide(bool on){
    var d=new APPBARDATA(); d.cbSize=Marshal.SizeOf(typeof(APPBARDATA)); d.hWnd=FindWindow("Shell_TrayWnd",null);
    d.lParam=(IntPtr)(on?1:2); SHAppBarMessage(0xA,ref d); }
  public static IntPtr DefView(){
    IntPtr pm=FindWindow("Progman",null); IntPtr dv=FindWindowEx(pm,IntPtr.Zero,"SHELLDLL_DefView",null);
    if(dv==IntPtr.Zero){ IntPtr w=IntPtr.Zero; while((w=FindWindowEx(IntPtr.Zero,w,"WorkerW",null))!=IntPtr.Zero){ dv=FindWindowEx(w,IntPtr.Zero,"SHELLDLL_DefView",null); if(dv!=IntPtr.Zero) break; } }
    return dv; }
}
'@
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\DWM' -Name ColorPrevalence -Value 0 -Type DWord
$r=[UIntPtr]::Zero; [RevA]::SendMessageTimeout([IntPtr]0xffff,0x1A,[UIntPtr]::Zero,'ImmersiveColorSet',2,2000,[ref]$r) | Out-Null
[RevA]::SetAutoHide($false)
if((Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced').HideIcons -eq 1){
  $dv=[RevA]::DefView(); if($dv -ne [IntPtr]::Zero){ [RevA]::SendMessage($dv,0x111,[IntPtr]0x7402,[IntPtr]::Zero) | Out-Null }
}
$rm='C:\Program Files\Rainmeter\Rainmeter.exe'
if(Test-Path $rm){ & $rm '!DeactivateConfig' 'RedTeam\Top' }
'Pakiet A cofniety.'
