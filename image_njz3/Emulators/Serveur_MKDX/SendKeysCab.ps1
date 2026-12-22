# Types into the window of serveurmariokart.exe, just started: C, a, b, then the number of the cabinet.
param([ValidateRange(1, 4)][int]$Cab = 1)
Add-Type -AssemblyName System.Windows.Forms
Start-Sleep -Milliseconds 1000
foreach ($key in 'C', 'a', 'b', "$Cab") { [Windows.Forms.SendKeys]::SendWait($key) }
