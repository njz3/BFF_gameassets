<#
.SYNOPSIS
  Ferme le BackForceFeeder normalement, comme par sa croix : il arrete la carte
  et enregistre ses reglages, ce qu'un arret force ne fait pas.

.DESCRIPTION
  Envoie WM_CLOSE a la fenetre principale de BFF, meme cachee dans la zone de
  notification, puis attend sa fin. taskkill sans /F ne convient pas : il
  s'adresse a une fenetre quelconque du processus, parfois a celle de l'icone.

  Code de retour : 0 si plus aucun BFF ne tourne, 1 sinon. Depuis WinRM
  (session 0) la fenetre n'est pas joignable.

.EXAMPLE
  Close-BFF.ps1
  Close-BFF.ps1 -Forcer      arret force de ce qui tourne encore apres l'attente
#>
param(
  [int]$Attente = 15,
  [switch]$Forcer
)
$noms = 'BackForceFeederWPF', 'BackForceFeederGUI', 'BackForceFeeder'
function ProcessusBff { @(Get-Process -Name $noms -ErrorAction SilentlyContinue) }
function Attendre([int]$secondes) {
  $fin = (Get-Date).AddSeconds($secondes)
  while ((ProcessusBff) -and (Get-Date) -lt $fin) { Start-Sleep -Milliseconds 250 }
}

if (-not (ProcessusBff)) { exit 0 }

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
public static class FenetresBff {
  delegate bool Rappel(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(Rappel r, IntPtr l);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  // "BackForceFeeder 0.9.0.247 - ..." : ni l'icone, ni le mini panneau
  public static int Fermer(int pid) {
    int n = 0;
    EnumWindows((h, l) => {
      uint p; GetWindowThreadProcessId(h, out p);
      if (p == (uint)pid) {
        var t = new StringBuilder(256); GetWindowText(h, t, 256);
        if (Regex.IsMatch(t.ToString(), "^BackForceFeeder [0-9]") && PostMessage(h, 0x0010, IntPtr.Zero, IntPtr.Zero)) n++;
      }
      return true;
    }, IntPtr.Zero);
    return n;
  }
}
'@

foreach ($p in ProcessusBff) { [void][FenetresBff]::Fermer($p.Id) }
Attendre $Attente

if ($Forcer) {
  foreach ($p in ProcessusBff) {
    Write-Warning "$($p.Name) ($($p.Id)) ne s'est pas ferme seul : arret force"
    Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
  }
  # Un processus arrete reste liste un court instant
  Attendre 5
}
if (ProcessusBff) { exit 1 }
exit 0
