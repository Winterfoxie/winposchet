# winposchet — runs 100% locally. This script needs no internet connection and sends nothing anywhere.
$ErrorActionPreference='Continue'
$script:falhas=@(); $script:avisos=@()
function Falha($m){$script:falhas+=$m; Write-Host "FAILURE: $m" -ForegroundColor Red}
function Aviso($m){$script:avisos+=$m; Write-Host "WARNING: $m" -ForegroundColor Yellow}
function ChecarNativo($nome){if($LASTEXITCODE -ne 0){Falha "$nome (code $LASTEXITCODE)"}}
function Reg($p,$n,$v){try{if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $p -Name $n -Value $v -PropertyType DWord -Force -ErrorAction Stop|Out-Null; if((Get-ItemProperty $p -ErrorAction Stop).$n -ne $v){Falha "$p\$n did not become $v"}}catch{Falha "$p\$n : $($_.Exception.Message)"}}
function Fim($msgOk){if($script:falhas.Count -gt 0){Write-Host "FINISHED WITH $($script:falhas.Count) FAILURE(S): $($script:falhas -join '; ')" -ForegroundColor Red; exit 1}; if($script:avisos.Count -gt 0){Write-Host "Finished with $($script:avisos.Count) warning(s), see above. $msgOk" -ForegroundColor Yellow; exit 0}; Write-Host $msgOk -ForegroundColor Green}
# Local clipboard history on (Win+V), without syncing
Reg 'HKCU:\Software\Microsoft\Clipboard' 'EnableClipboardHistory' 1
# Memory compression on and automatic page file
try{Enable-MMAgent -MemoryCompression -ErrorAction Stop}catch{Aviso "memory compression : $($_.Exception.Message)"}
if(-not (Get-MMAgent -ErrorAction SilentlyContinue).MemoryCompression){Falha 'memory compression did not stay on'}
$cs = Get-CimInstance Win32_ComputerSystem
if (-not $cs.AutomaticManagedPagefile) { try{$cs | Set-CimInstance -Property @{AutomaticManagedPagefile=$true} -ErrorAction Stop}catch{Falha "automatic page file : $($_.Exception.Message)"}; if(-not (Get-CimInstance Win32_ComputerSystem).AutomaticManagedPagefile){Falha 'page file did not become automatic'} }
# Free the Windows Update reserved space (about 7 GB)
DISM /Online /Set-ReservedStorageState /State:Disabled; if($LASTEXITCODE -eq 3010){Aviso 'DISM asks for a restart to take effect (3010)'} elseif($LASTEXITCODE -ne 0){Falha "DISM reserved storage (code $LASTEXITCODE)"}
# Clean shader caches (helps when a game starts stuttering out of nowhere)
foreach($c in "$env:LOCALAPPDATA\NVIDIA\DXCache","$env:LOCALAPPDATA\NVIDIA\GLCache","$env:LOCALAPPDATA\D3DSCache","$env:LOCALAPPDATA\AMD\DxCache","${env:ProgramFiles(x86)}\Steam\steamapps\shadercache"){
  if(Test-Path $c){ Remove-Item "$c\*" -Recurse -Force -ErrorAction SilentlyContinue; $restam=@(Get-ChildItem $c -Recurse -Force -ErrorAction SilentlyContinue).Count; if($restam -gt 0){Aviso "$restam shader-cache item(s) not deleted in $c (in use)"} }
}
Fim 'Pack 8 applied. Restart the PC for everything to take effect.'
