# winposchet — runs 100% locally. This script needs no internet connection and sends nothing anywhere.
$ErrorActionPreference='Continue'
$script:falhas=@(); $script:avisos=@()
function Falha($m){$script:falhas+=$m; Write-Host "FAILURE: $m" -ForegroundColor Red}
function Aviso($m){$script:avisos+=$m; Write-Host "WARNING: $m" -ForegroundColor Yellow}
function ChecarNativo($nome){if($LASTEXITCODE -ne 0){Falha "$nome (code $LASTEXITCODE)"}}
function Reg($p,$n,$v){try{if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $p -Name $n -Value $v -PropertyType DWord -Force -ErrorAction Stop|Out-Null; if((Get-ItemProperty $p -ErrorAction Stop).$n -ne $v){Falha "$p\$n did not become $v"}}catch{Falha "$p\$n : $($_.Exception.Message)"}}
function Fim($msgOk){if($script:falhas.Count -gt 0){Write-Host "FINISHED WITH $($script:falhas.Count) FAILURE(S): $($script:falhas -join '; ')" -ForegroundColor Red; exit 1}; if($script:avisos.Count -gt 0){Write-Host "Finished with $($script:avisos.Count) warning(s), see above. $msgOk" -ForegroundColor Yellow; exit 0}; Write-Host $msgOk -ForegroundColor Green}
function ValidarBackupGpedit($arq,$esperado){
  try{
    if(-not(Test-Path $arq)){return 'file does not exist'}
    $raw=Get-Content $arq -Raw -Encoding UTF8 -ErrorAction Stop
    if([string]::IsNullOrWhiteSpace($raw)){return 'empty file'}
    $itens=@($raw|ConvertFrom-Json -ErrorAction Stop)
    if($itens.Count -eq 0){return 'empty list'}
    if($esperado -and $itens.Count -ne $esperado.Count){return "expected $($esperado.Count) items, found $($itens.Count)"}
    $vistos=@{}
    foreach($i in $itens){
      if($null -eq $i -or $i -is [string] -or $i -is [ValueType]){return 'item is not an object'}
      $props=$i.PSObject.Properties.Name
      foreach($req in 'Caminho','Nome','Existia'){if($props -notcontains $req){return "item missing field $req"}}
      if($i.Caminho -isnot [string] -or $i.Caminho -notmatch '^HK(LM|CU):\\'){return "Invalid path: $($i.Caminho)"}
      if($i.Nome -isnot [string] -or [string]::IsNullOrWhiteSpace($i.Nome)){return 'Invalid name'}
      if($i.Existia -isnot [bool]){return "Existia is not true/false in $($i.Caminho)\$($i.Nome)"}
      if($i.Existia){
        if($props -notcontains 'ValorAnterior'){return "missing ValorAnterior in $($i.Caminho)\$($i.Nome)"}
        $v=$i.ValorAnterior
        if($null -eq $v -or $v -is [bool] -or $v -is [string]){return "ValorAnterior is not numeric in $($i.Caminho)\$($i.Nome)"}
        if($v -isnot [int] -and $v -isnot [long] -and $v -isnot [double]){return "ValorAnterior has an invalid type in $($i.Caminho)\$($i.Nome)"}
        if([double]$v -ne [Math]::Truncate([double]$v)){return "ValorAnterior is not an integer in $($i.Caminho)\$($i.Nome)"}
        if([double]$v -lt -2147483648 -or [double]$v -gt 4294967295){return "ValorAnterior outside the DWord range in $($i.Caminho)\$($i.Nome)"}
      }
      $chave="$($i.Caminho)\$($i.Nome)".ToLowerInvariant()
      if($vistos.ContainsKey($chave)){return "duplicate item: $chave"}
      $vistos[$chave]=$true
    }
    if($esperado){
      foreach($e in $esperado){
        $chave="$($e[0])\$($e[1])".ToLowerInvariant()
        if(-not $vistos.ContainsKey($chave)){return "missing in backup: $($e[0])\$($e[1])"}
      }
    }
    return $null
  }catch{return $_.Exception.Message}
}
function RodarGpupdateComTimeout($segundos){
  $job=Start-Job -ScriptBlock{gpupdate /force; $LASTEXITCODE}
  try{
    if(-not(Wait-Job $job -Timeout $segundos)){Stop-Job $job -ErrorAction SilentlyContinue; Write-Host "gpupdate exceeded $segundos s and was stopped." -ForegroundColor Red; return -1}
    $saida=@(Receive-Job $job -ErrorAction SilentlyContinue)
    foreach($l in $saida){if($l -is [string]){Write-Host $l}}
    $codigo=@($saida|Where-Object{$_ -is [int]})|Select-Object -Last 1
    if($null -eq $codigo){return -2}
    return [int]$codigo
  }finally{Remove-Job $job -Force -ErrorAction SilentlyContinue}
}
$p=@(
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection','AllowTelemetry',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','AITEnable',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','DisableEngine',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','DisablePCA',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','DisableInventory',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','DisableSwitchBack',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','DisableStepsRecorder',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent','DisableCloudOptimizedContent',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent','DisableConsumerAccountStateContent',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent','DisableSoftLanding',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent','DisableWindowsConsumerFeatures',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Speech','AllowSpeechModelUpdate',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer','DisableGraphRecentItems',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI','DisableClickToDo',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI','DisableSettingsAgent',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\PushToInstall','DisablePushToInstall',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors','DisableWindowsLocationProvider',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\FindMyDevice','AllowFindMyDevice',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore','AutoDownload',2),
@('HKLM:\SOFTWARE\Policies\Microsoft\MicrosoftEdge\TabPreloader','PreventTabPreloading',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\MicrosoftEdge\Main','AllowPrelaunch',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Edge','StartupBoostEnabled',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Edge','BackgroundModeEnabled',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','AlwaysUseAutoLangDetection',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','AllowSearchToUseLocation',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','AllowCloudSearch',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','EnableDynamicContentInWSB',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','AllowCortana',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','ConnectedSearchPrivacy',3),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy','LetAppsAccessUserMovementInBackground',2),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy','LetAppsRunInBackground',2),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting','Disabled',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting','LoggingDisabled',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync','DisableSettingSync',2),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync','DisableSettingSyncUserOverride',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Dsh','AllowNewsAndInterests',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Dsh','DisableWidgetsOnLockScreen',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Dsh','DisableWidgetsBoard',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU','NoAutoUpdate',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU','AUOptions',2),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU','ScheduledInstallDay',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU','ScheduledInstallTime',3),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU','ScheduledInstallEveryWeek',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate','UpdateNotificationLevel',1),
@('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer','NoRecentDocsHistory',1),
@('HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer','NoRecentDocsHistory',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo','DisabledByGroupPolicy',1),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System','UploadUserActivities',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System','AllowCrossDeviceClipboard',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System','PublishUserActivities',0),
@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System','EnableActivityFeed',0)
)
$dirBk="$env:APPDATA\winposchet"; $arqBk="$env:APPDATA\winposchet\backup-gpedit.json"
if(Test-Path $arqBk){
  $erroBk=ValidarBackupGpedit $arqBk $p
  if($erroBk){Write-Host "ERROR: the existing backup is invalid ($erroBk ). Nothing was applied, to avoid losing the original state. Fix or rename $arqBk and try again." -ForegroundColor Red; exit 1}
  Write-Host "Original backup preserved at $arqBk (not overwritten)." -ForegroundColor Yellow
} else {
  try{
    if(-not(Test-Path $dirBk)){New-Item $dirBk -ItemType Directory -Force -ErrorAction Stop|Out-Null}
    $bk=@(); foreach($i in $p){$e=$false;$v=$null; if(Test-Path $i[0]){$pr=Get-ItemProperty $i[0] -ErrorAction SilentlyContinue; if($pr.PSObject.Properties.Name -contains $i[1]){$e=$true;$v=$pr.($i[1])}}; $bk+=[pscustomobject]@{Caminho=$i[0];Nome=$i[1];Descricao="$($i[0])\$($i[1])";Existia=$e;ValorAnterior=$v;ValorNovo=$i[2]}}
    $bk|ConvertTo-Json -Depth 4|Set-Content $arqBk -Encoding UTF8 -ErrorAction Stop
  }catch{Write-Host "ERROR writing the backup: $($_.Exception.Message). Nothing was applied." -ForegroundColor Red; exit 1}
  $erroBk=ValidarBackupGpedit $arqBk $p
  if($erroBk){Write-Host "ERROR: the written backup did not validate ($erroBk). Nothing was applied." -ForegroundColor Red; exit 1}
  Write-Host "Original backup written and validated at $arqBk" -ForegroundColor Green
}
$ok=0; foreach($i in $p){try{if(-not(Test-Path $i[0])){New-Item $i[0] -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $i[0] -Name $i[1] -Value $i[2] -PropertyType DWord -Force -ErrorAction Stop|Out-Null; if((Get-ItemProperty $i[0] -ErrorAction Stop).($i[1]) -eq $i[2]){$ok++} else {Falha "$($i[0])\$($i[1]) did not become $($i[2])"}}catch{Falha "$($i[0])\$($i[1]) : $($_.Exception.Message)"}}
Write-Host "Policies checked: $ok of $($p.Count)."
$gp=RodarGpupdateComTimeout 120
if($gp -ne 0){Falha "gpupdate /force (returned $gp)"}
Fim "OK: $ok of $($p.Count). Backup at $arqBk. Restart the PC for everything to take effect."

