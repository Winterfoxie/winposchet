# winposchet — runs 100% locally. This script needs no internet connection and sends nothing anywhere.
$ErrorActionPreference='Continue'
$script:propsOk=0; $script:nagle=0
function PropAdaptador($nome,$kw,$val){try{Set-NetAdapterAdvancedProperty -Name $nome -RegistryKeyword $kw -RegistryValue $val -ErrorAction Stop; $script:propsOk++}catch{Aviso "property $kw not accepted by the adapter"}}
$script:falhas=@(); $script:avisos=@()
function Falha($m){$script:falhas+=$m; Write-Host "FAILURE: $m" -ForegroundColor Red}
function Aviso($m){$script:avisos+=$m; Write-Host "WARNING: $m" -ForegroundColor Yellow}
function ChecarNativo($nome){if($LASTEXITCODE -ne 0){Falha "$nome (code $LASTEXITCODE)"}}
function Reg($p,$n,$v){try{if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $p -Name $n -Value $v -PropertyType DWord -Force -ErrorAction Stop|Out-Null; if((Get-ItemProperty $p -ErrorAction Stop).$n -ne $v){Falha "$p\$n did not become $v"}}catch{Falha "$p\$n : $($_.Exception.Message)"}}
function Fim($msgOk){if($script:falhas.Count -gt 0){Write-Host "FINISHED WITH $($script:falhas.Count) FAILURE(S): $($script:falhas -join '; ')" -ForegroundColor Red; exit 1}; if($script:avisos.Count -gt 0){Write-Host "Finished with $($script:avisos.Count) warning(s), see above. $msgOk" -ForegroundColor Yellow; exit 0}; Write-Host $msgOk -ForegroundColor Green}
# Wi-Fi without delay: maximum power, no power saving, fast DNS, Nagle disabled
$a = Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -match 'Wireless|Wi-Fi|802.11' } | Select-Object -First 1
if ($a) {
  Write-Host "Adapter: $($a.Name) - $($a.InterfaceDescription)"
  try{Disable-NetAdapterPowerManagement -Name $a.Name -ErrorAction Stop}catch{Aviso 'could not disable Wi-Fi adapter power saving'}
  PropAdaptador $a.Name '*PacketCoalescing' 0
  PropAdaptador $a.Name 'RoamAggressiveness' 1
  try{Set-DnsClientServerAddress -InterfaceAlias $a.Name -ServerAddresses '1.1.1.1','1.0.0.1' -ErrorAction Stop}catch{Falha "DNS Cloudflare : $($_.Exception.Message)"}
} else { Aviso 'no active Wi-Fi found (are you on cable?): the adapter part was not applied' }
powercfg /setacvalueindex scheme_current 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-9177-51f6469d0960 0; ChecarNativo 'powercfg /setacvalueindex scheme_current 19cbb8fa-5279-450e-'
powercfg /setactive scheme_current; ChecarNativo 'powercfg /setactive scheme_current'
netsh interface tcp set global autotuninglevel=normal rss=enabled | Out-Null; ChecarNativo 'netsh interface tcp set global autotuninglevel=normal rss=en'
Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces' | ForEach-Object {
  $p = Get-ItemProperty $_.PSPath
  if ($p.DhcpIPAddress -or ($p.IPAddress -and $p.IPAddress[0] -ne '0.0.0.0')) {
    New-ItemProperty $_.PSPath -Name TcpAckFrequency -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty $_.PSPath -Name TCPNoDelay -Value 1 -PropertyType DWord -Force | Out-Null
    if((Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).TCPNoDelay -eq 1){$script:nagle++} else {Falha "Nagle was not disabled on $($_.PSChildName)"}
  }
}
try{Clear-DnsClientCache -ErrorAction Stop}catch{Aviso 'could not clear the DNS cache'}
if($a -and $script:propsOk -eq 0){Aviso 'no advanced property was accepted by the Wi-Fi adapter'}
if($script:nagle -eq 0){Aviso 'Nagle was not adjusted on any interface with an IP'}
Fim 'Wi-Fi optimized. Restart the PC and test your ping again.'
