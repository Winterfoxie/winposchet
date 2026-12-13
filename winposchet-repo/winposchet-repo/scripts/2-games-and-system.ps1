# winposchet — runs 100% locally. This script needs no internet connection and sends nothing anywhere.
$ErrorActionPreference='Continue'
$script:falhas=@(); $script:avisos=@()
function Falha($m){$script:falhas+=$m; Write-Host "FAILURE: $m" -ForegroundColor Red}
function Aviso($m){$script:avisos+=$m; Write-Host "WARNING: $m" -ForegroundColor Yellow}
function ChecarNativo($nome){if($LASTEXITCODE -ne 0){Falha "$nome (code $LASTEXITCODE)"}}
function Reg($p,$n,$v){try{if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $p -Name $n -Value $v -PropertyType DWord -Force -ErrorAction Stop|Out-Null; if((Get-ItemProperty $p -ErrorAction Stop).$n -ne $v){Falha "$p\$n did not become $v"}}catch{Falha "$p\$n : $($_.Exception.Message)"}}
function Fim($msgOk){if($script:falhas.Count -gt 0){Write-Host "FINISHED WITH $($script:falhas.Count) FAILURE(S): $($script:falhas -join '; ')" -ForegroundColor Red; exit 1}; if($script:avisos.Count -gt 0){Write-Host "Finished with $($script:avisos.Count) warning(s), see above. $msgOk" -ForegroundColor Yellow; exit 0}; Write-Host $msgOk -ForegroundColor Green}
# Games: Game Mode on, background recording off, GPU scheduling
Reg 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled' 1
Reg 'HKCU:\Software\Microsoft\GameBar' 'AllowAutoGameMode' 1
Reg 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled' 0
Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR' 'AllowGameDVR' 0
Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode' 2
# Mouse without acceleration (consistent aim)
Set-ItemProperty 'HKCU:\Control Panel\Mouse' -Name MouseSpeed -Value '0'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Mouse\MouseSpeed'}
Set-ItemProperty 'HKCU:\Control Panel\Mouse' -Name MouseThreshold1 -Value '0'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Mouse\MouseThreshold1'}
Set-ItemProperty 'HKCU:\Control Panel\Mouse' -Name MouseThreshold2 -Value '0'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Mouse\MouseThreshold2'}
# Explorer: show extensions, no startup-app delay, classic menu
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'HideFileExt' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarEndTask' 1
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize' 'StartupDelayInMSec' 0
try{New-Item 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32' -Force -ErrorAction Stop|Out-Null}catch{Falha "classic menu : $($_.Exception.Message)"}
Set-ItemProperty 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32' -Name '(Default)' -Value ''; if(-not $?){Falha 'did not write HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32\Default'}
# Search without Bing, NumLock on at startup
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'BingSearchEnabled' 0
Set-ItemProperty 'HKCU:\Control Panel\Keyboard' -Name InitialKeyboardIndicators -Value '2'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Keyboard\InitialKeyboardIndicators'}
# Delivery Optimization without P2P, long paths enabled
Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' 'DODownloadMode' 0
Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' 'LongPathsEnabled' 1
# Telemetry: services disabled; SysMain only with an SSD
foreach($s in 'DiagTrack','dmwappushservice'){$svc=Get-Service $s -ErrorAction SilentlyContinue; if($svc){Stop-Service $s -Force -ErrorAction SilentlyContinue; try{Set-Service $s -StartupType Disabled -ErrorAction Stop}catch{Falha "service $s : $($_.Exception.Message)"}; if((Get-Service $s -ErrorAction SilentlyContinue).StartType -ne 'Disabled'){Falha "service $s did not become Disabled"}} else {Aviso "service $s does not exist in this Windows"}}
if(Get-PhysicalDisk|Where-Object MediaType -eq 'SSD'){ Stop-Service SysMain -Force -ErrorAction SilentlyContinue; try{Set-Service SysMain -StartupType Disabled -ErrorAction Stop}catch{Falha "service SysMain : $($_.Exception.Message)"}; if((Get-Service SysMain -ErrorAction SilentlyContinue).StartType -ne 'Disabled'){Falha 'service SysMain did not become Disabled'} else {Write-Host 'SSD detected: SysMain disabled.'} } else { Aviso 'no SSD detected: SysMain kept as it was' }
# High-performance power plan
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c; ChecarNativo 'powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
if((Get-ItemProperty 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32' -ErrorAction SilentlyContinue).'(Default)' -ne ''){Falha 'classic menu was not written'}
Fim 'Pack 2 applied. Restart the PC for everything to take effect (GPU, menu, mouse).'
