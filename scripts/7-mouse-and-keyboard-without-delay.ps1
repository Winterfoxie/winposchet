# winposchet — runs 100% locally. This script needs no internet connection and sends nothing anywhere.
$ErrorActionPreference='Continue'
$script:usb=0
$script:falhas=@(); $script:avisos=@()
function Falha($m){$script:falhas+=$m; Write-Host "FAILURE: $m" -ForegroundColor Red}
function Aviso($m){$script:avisos+=$m; Write-Host "WARNING: $m" -ForegroundColor Yellow}
function ChecarNativo($nome){if($LASTEXITCODE -ne 0){Falha "$nome (code $LASTEXITCODE)"}}
function Reg($p,$n,$v){try{if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $p -Name $n -Value $v -PropertyType DWord -Force -ErrorAction Stop|Out-Null; if((Get-ItemProperty $p -ErrorAction Stop).$n -ne $v){Falha "$p\$n did not become $v"}}catch{Falha "$p\$n : $($_.Exception.Message)"}}
function Fim($msgOk){if($script:falhas.Count -gt 0){Write-Host "FINISHED WITH $($script:falhas.Count) FAILURE(S): $($script:falhas -join '; ')" -ForegroundColor Red; exit 1}; if($script:avisos.Count -gt 0){Write-Host "Finished with $($script:avisos.Count) warning(s), see above. $msgOk" -ForegroundColor Yellow; exit 0}; Write-Host $msgOk -ForegroundColor Green}
# Mouse/keyboard delay: 6/11 sensitivity, USB without power saving, cores awake
Set-ItemProperty 'HKCU:\Control Panel\Mouse' -Name MouseSensitivity -Value '10'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Mouse\MouseSensitivity'}
Set-ItemProperty 'HKCU:\Control Panel\Mouse' -Name MouseSpeed -Value '0'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Mouse\MouseSpeed'}
Set-ItemProperty 'HKCU:\Control Panel\Mouse' -Name MouseThreshold1 -Value '0'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Mouse\MouseThreshold1'}
Set-ItemProperty 'HKCU:\Control Panel\Mouse' -Name MouseThreshold2 -Value '0'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Mouse\MouseThreshold2'}
Set-ItemProperty 'HKCU:\Control Panel\Keyboard' -Name KeyboardDelay -Value '0'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Keyboard\KeyboardDelay'}
Set-ItemProperty 'HKCU:\Control Panel\Keyboard' -Name KeyboardSpeed -Value '31'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Keyboard\KeyboardSpeed'}
# USB hubs without power management (they do not sleep mid-game)
Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{36fc9e60-c465-11cf-8056-444553540000}' -ErrorAction SilentlyContinue | ForEach-Object {
  if ((Get-ItemProperty $_.PSPath -EA SilentlyContinue).DriverDesc) {
    try{New-ItemProperty $_.PSPath -Name PnPCapabilities -Value 24 -PropertyType DWord -Force -ErrorAction Stop | Out-Null; $script:usb++}catch{Falha "hub USB $($_.PSChildName) : $($_.Exception.Message)"}
  }
}
# CPU cores without parking (core parking off in the current plan)
powercfg /setacvalueindex scheme_current 54533251-82be-4824-96c1-47b60b740e00 ea062031-0e34-4ff1-9b6d-eb1059334028 100; ChecarNativo 'powercfg /setacvalueindex scheme_current 54533251-82be-4824-'
powercfg /setactive scheme_current; ChecarNativo 'powercfg /setactive scheme_current'
if($script:usb -eq 0){Aviso 'no USB hub found to adjust'} else {Write-Host "$($script:usb) USB hub(s) adjusted."}
Fim 'Entrada otimizada. Restart the PC for everything to take effect.'
