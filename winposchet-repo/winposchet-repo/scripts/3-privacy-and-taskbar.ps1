# winposchet — runs 100% locally. This script needs no internet connection and sends nothing anywhere.
$ErrorActionPreference='Continue'
$script:falhas=@(); $script:avisos=@()
function Falha($m){$script:falhas+=$m; Write-Host "FAILURE: $m" -ForegroundColor Red}
function Aviso($m){$script:avisos+=$m; Write-Host "WARNING: $m" -ForegroundColor Yellow}
function ChecarNativo($nome){if($LASTEXITCODE -ne 0){Falha "$nome (code $LASTEXITCODE)"}}
function Reg($p,$n,$v){try{if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $p -Name $n -Value $v -PropertyType DWord -Force -ErrorAction Stop|Out-Null; if((Get-ItemProperty $p -ErrorAction Stop).$n -ne $v){Falha "$p\$n did not become $v"}}catch{Falha "$p\$n : $($_.Exception.Message)"}}
function Fim($msgOk){if($script:falhas.Count -gt 0){Write-Host "FINISHED WITH $($script:falhas.Count) FAILURE(S): $($script:falhas -join '; ')" -ForegroundColor Red; exit 1}; if($script:avisos.Count -gt 0){Write-Host "Finished with $($script:avisos.Count) warning(s), see above. $msgOk" -ForegroundColor Yellow; exit 0}; Write-Host $msgOk -ForegroundColor Green}
# Privacy and suggestions off
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy' 'TailoredExperiencesWithDiagnosticsDataEnabled' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Start_TrackProgs' 0
Reg 'HKCU:\Software\Microsoft\InputPersonalization' 'RestrictImplicitTextCollection' 1
Reg 'HKCU:\Software\Microsoft\InputPersonalization' 'RestrictImplicitInkCollection' 1
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SubscribedContent-338387Enabled' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SubscribedContent-338388Enabled' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SubscribedContent-338389Enabled' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SubscribedContent-353694Enabled' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SubscribedContent-353696Enabled' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SystemPaneSuggestionsEnabled' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' 'SoftLandingEnabled' 0
# Clean taskbar: no Copilot, no Task View, search as icon only
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowCopilotButton' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowTaskViewButton' 0
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'SearchboxTaskbarMode' 1
# Faster response: menus without delay, fast key repeat, no transparency
Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name MenuShowDelay -Value '0'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Desktop\MenuShowDelay'}
Set-ItemProperty 'HKCU:\Control Panel\Keyboard' -Name KeyboardDelay -Value '0'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Keyboard\KeyboardDelay'}
Set-ItemProperty 'HKCU:\Control Panel\Keyboard' -Name KeyboardSpeed -Value '31'; if(-not $?){Falha 'did not write HKCU:\Control Panel\Keyboard\KeyboardSpeed'}
Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency' 0
# Tarefas agendadas of telemetria desligadas
foreach($t in '\Microsoft\Windows\Customer Experience Improvement Program\Consolidator','\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip','\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser','\Microsoft\Windows\Application Experience\ProgramDataUpdater','\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector'){$nomeT=($t -split '\\')[-1]; $pastaT=$t.Substring(0,$t.Length-$nomeT.Length); $tarefa=Get-ScheduledTask -TaskName $nomeT -TaskPath $pastaT -ErrorAction SilentlyContinue; if($tarefa){try{Disable-ScheduledTask -TaskName $nomeT -TaskPath $pastaT -ErrorAction Stop|Out-Null}catch{Falha "task $t : $($_.Exception.Message)"}; if((Get-ScheduledTask -TaskName $nomeT -TaskPath $pastaT -ErrorAction SilentlyContinue).State -ne 'Disabled'){Falha "task $t did not become Disabled"}}}
# Services almost nobody uses
foreach($s in 'MapsBroker','Fax','RemoteRegistry','RetailDemo'){$svc=Get-Service $s -ErrorAction SilentlyContinue; if($svc){Stop-Service $s -Force -ErrorAction SilentlyContinue; try{Set-Service $s -StartupType Disabled -ErrorAction Stop}catch{Falha "service $s : $($_.Exception.Message)"}; if((Get-Service $s -ErrorAction SilentlyContinue).StartType -ne 'Disabled'){Falha "service $s did not become Disabled"}} else {Aviso "service $s does not exist in this Windows"}}
# Power: USB and PCI Express without power saving (avoids micro-stutters)
powercfg /setacvalueindex scheme_current 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0; ChecarNativo 'powercfg /setacvalueindex scheme_current 2a737441-1930-4402-'
powercfg /setacvalueindex scheme_current ee12f906-d277-404b-b6da-e5fa1a576df5 ee446679-9670-4f37-a904-25a47f60e96f 0; ChecarNativo 'powercfg /setacvalueindex scheme_current ee12f906-d277-404b-'
powercfg /setactive scheme_current; ChecarNativo 'powercfg /setactive scheme_current'
Fim 'Pack 3 applied. Restart the PC for everything to take effect.'
