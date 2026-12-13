# winposchet — runs 100% locally. This script needs no internet connection and sends nothing anywhere.
$ErrorActionPreference='Continue'
$script:falhas=@(); $script:avisos=@()
function Falha($m){$script:falhas+=$m; Write-Host "FALHA: $m" -ForegroundColor Red}
function Aviso($m){$script:avisos+=$m; Write-Host "AVISO: $m" -ForegroundColor Yellow}
function ChecarNativo($nome){if($LASTEXITCODE -ne 0){Falha "$nome (codigo $LASTEXITCODE)"}}
function Reg($p,$n,$v){try{if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $p -Name $n -Value $v -PropertyType DWord -Force -ErrorAction Stop|Out-Null; if((Get-ItemProperty $p -ErrorAction Stop).$n -ne $v){Falha "$p\$n nao ficou $v"}}catch{Falha "$p\$n : $($_.Exception.Message)"}}
function Fim($msgOk){if($script:falhas.Count -gt 0){Write-Host "TERMINOU COM $($script:falhas.Count) FALHA(S): $($script:falhas -join '; ')" -ForegroundColor Red; exit 1}; if($script:avisos.Count -gt 0){Write-Host "Terminou com $($script:avisos.Count) aviso(s), veja acima. $msgOk" -ForegroundColor Yellow; exit 0}; Write-Host $msgOk -ForegroundColor Green}
function Passo($nome,$acao){Write-Host "--- $nome"; $global:LASTEXITCODE=0; try{& $acao; if($LASTEXITCODE -eq 3010){Aviso "$nome pede reiniciar para valer (3010)"} elseif($LASTEXITCODE -ne 0){Falha "$nome (codigo $LASTEXITCODE)"}}catch{Falha "$nome : $($_.Exception.Message)"}}
# Manutencao completa: programas, limpeza, Defender, SSD e saude do Windows
Passo 'Atualizar programas (winget)' {winget upgrade --all --accept-source-agreements --accept-package-agreements --disable-interactivity; if($LASTEXITCODE -eq -1978335189){Aviso 'winget: nenhuma atualizacao aplicavel'; $global:LASTEXITCODE=0}}
Passo 'Limpar temporarios' {
  Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
  $restam=@(Get-ChildItem $env:TEMP -Force -ErrorAction SilentlyContinue).Count + @(Get-ChildItem "C:\Windows\Temp" -Force -ErrorAction SilentlyContinue).Count
  if($restam -gt 0){Aviso "$restam item(ns) temporario(s) nao apagado(s) (em uso)"}
}
Passo 'Limpar cache do Windows Update' {
  Stop-Service wuauserv -Force -ErrorAction SilentlyContinue
  try{Remove-Item "C:\Windows\SoftwareDistribution\Download\*" -Recurse -Force -ErrorAction SilentlyContinue}
  finally{Start-Service wuauserv -ErrorAction SilentlyContinue}
  if((Get-Service wuauserv -ErrorAction SilentlyContinue).Status -ne 'Running'){Falha 'servico do Windows Update nao voltou a rodar'}
}
Passo 'Atualizar assinaturas do Defender' {Update-MpSignature -ErrorAction Stop}
Passo 'Verificacao rapida do Defender' {Start-MpScan -ScanType QuickScan -ErrorAction Stop}
Passo 'TRIM do SSD (C:)' {Optimize-Volume -DriveLetter C -ReTrim -Verbose -ErrorAction Stop}
Passo 'DISM RestoreHealth' {DISM /Online /Cleanup-Image /RestoreHealth}
Passo 'SFC /scannow' {sfc /scannow}
Fim 'Manutencao completa pronta.'

