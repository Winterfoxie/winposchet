# winposchet — runs 100% locally. This script needs no internet connection and sends nothing anywhere.
$ErrorActionPreference='Continue'
$script:propsOk=0
function PropAdaptador($nome,$kw,$val){try{Set-NetAdapterAdvancedProperty -Name $nome -RegistryKeyword $kw -RegistryValue $val -ErrorAction Stop; $script:propsOk++}catch{Aviso "property $kw not accepted by the adapter"}}
$script:falhas=@(); $script:avisos=@()
function Falha($m){$script:falhas+=$m; Write-Host "FAILURE: $m" -ForegroundColor Red}
function Aviso($m){$script:avisos+=$m; Write-Host "WARNING: $m" -ForegroundColor Yellow}
function ChecarNativo($nome){if($LASTEXITCODE -ne 0){Falha "$nome (code $LASTEXITCODE)"}}
function Reg($p,$n,$v){try{if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $p -Name $n -Value $v -PropertyType DWord -Force -ErrorAction Stop|Out-Null; if((Get-ItemProperty $p -ErrorAction Stop).$n -ne $v){Falha "$p\$n did not become $v"}}catch{Falha "$p\$n : $($_.Exception.Message)"}}
function Fim($msgOk){if($script:falhas.Count -gt 0){Write-Host "FINISHED WITH $($script:falhas.Count) FAILURE(S): $($script:falhas -join '; ')" -ForegroundColor Red; exit 1}; if($script:avisos.Count -gt 0){Write-Host "Finished with $($script:avisos.Count) warning(s), see above. $msgOk" -ForegroundColor Yellow; exit 0}; Write-Host $msgOk -ForegroundColor Green}
# Wi-Fi without delay, part 2: advanced adapter properties
$a = Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -match 'Wireless|Wi-Fi|802.11' } | Select-Object -First 1
if ($a) {
  Write-Host "Adapter: $($a.Name)"
  # Prefer 5 GHz, MIMO without power saving, maximum power, no interrupt moderation
  PropAdaptador $a.Name 'PreferredBandType' 2
  PropAdaptador $a.Name '*PreferredBand' 2
  PropAdaptador $a.Name '*MIMOPowerSaveMode' 3
  PropAdaptador $a.Name '*InterruptModeration' 0
  PropAdaptador $a.Name '*LsoV2IPv4' 0
  PropAdaptador $a.Name '*LsoV2IPv6' 0
  Write-Host "Advanced properties accepted by the adapter: $script:propsOk of 6."
  if($script:propsOk -eq 0){Falha 'no advanced property was accepted by the Wi-Fi adapter'}
} else { Falha 'no active Wi-Fi found: this block was not applied' }
netsh interface tcp set global ecncapability=disabled timestamps=disabled | Out-Null; ChecarNativo 'netsh interface tcp set global ecncapability=disabled timest'
Fim 'Done. Restart the PC for the adapter to pick everything up.'
