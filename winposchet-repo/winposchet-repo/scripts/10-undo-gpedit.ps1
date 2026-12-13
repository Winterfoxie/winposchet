# winposchet — runs 100% locally. This script needs no internet connection and sends nothing anywhere.
<#
  Desfaz a otimizacao gpedit usando o backup JSON gerado pelo script de aplicar.
  Uso (PowerShell como Admin):
    powershell -ExecutionPolicy Bypass -File .\desfazer-otimizacao-gpedit.ps1
    powershell -ExecutionPolicy Bypass -File .\desfazer-otimizacao-gpedit.ps1 -Backup C:\caminho\backup-gpedit.json
  Sem -Backup, usa %AppData%\winposchet\backup-gpedit.json (mesmo caminho gravado ao aplicar o bloco 1).
  Valores que nao existiam antes sao removidos; os que existiam voltam ao valor anterior.
  O backup e validado inteiro antes de mexer em qualquer valor; cada item e
  conferido depois de gravar/remover e qualquer falha sai com codigo 1.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param([string]$Backup)

$ErrorActionPreference='Continue'
$script:falhas=@(); $script:avisos=@()
function Falha($m){$script:falhas+=$m; Write-Host "FALHA: $m" -ForegroundColor Red}
function Aviso($m){$script:avisos+=$m; Write-Host "AVISO: $m" -ForegroundColor Yellow}
function ChecarNativo($nome){if($LASTEXITCODE -ne 0){Falha "$nome (codigo $LASTEXITCODE)"}}
function Reg($p,$n,$v){try{if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $p -Name $n -Value $v -PropertyType DWord -Force -ErrorAction Stop|Out-Null; if((Get-ItemProperty $p -ErrorAction Stop).$n -ne $v){Falha "$p\$n nao ficou $v"}}catch{Falha "$p\$n : $($_.Exception.Message)"}}
function Fim($msgOk){if($script:falhas.Count -gt 0){Write-Host "TERMINOU COM $($script:falhas.Count) FALHA(S): $($script:falhas -join '; ')" -ForegroundColor Red; exit 1}; if($script:avisos.Count -gt 0){Write-Host "Terminou com $($script:avisos.Count) aviso(s), veja acima. $msgOk" -ForegroundColor Yellow; exit 0}; Write-Host $msgOk -ForegroundColor Green}
function ValidarBackupGpedit($arq,$esperado){
  try{
    if(-not(Test-Path $arq)){return 'arquivo nao existe'}
    $raw=Get-Content $arq -Raw -Encoding UTF8 -ErrorAction Stop
    if([string]::IsNullOrWhiteSpace($raw)){return 'arquivo vazio'}
    $itens=@($raw|ConvertFrom-Json -ErrorAction Stop)
    if($itens.Count -eq 0){return 'lista vazia'}
    if($esperado -and $itens.Count -ne $esperado.Count){return "esperava $($esperado.Count) itens, achei $($itens.Count)"}
    $vistos=@{}
    foreach($i in $itens){
      if($null -eq $i -or $i -is [string] -or $i -is [ValueType]){return 'item nao e um objeto'}
      $props=$i.PSObject.Properties.Name
      foreach($req in 'Caminho','Nome','Existia'){if($props -notcontains $req){return "item sem o campo $req"}}
      if($i.Caminho -isnot [string] -or $i.Caminho -notmatch '^HK(LM|CU):\\'){return "Caminho invalido: $($i.Caminho)"}
      if($i.Nome -isnot [string] -or [string]::IsNullOrWhiteSpace($i.Nome)){return 'Nome invalido'}
      if($i.Existia -isnot [bool]){return "Existia nao e true/false em $($i.Caminho)\$($i.Nome)"}
      if($i.Existia){
        if($props -notcontains 'ValorAnterior'){return "sem ValorAnterior em $($i.Caminho)\$($i.Nome)"}
        $v=$i.ValorAnterior
        if($null -eq $v -or $v -is [bool] -or $v -is [string]){return "ValorAnterior nao numerico em $($i.Caminho)\$($i.Nome)"}
        if($v -isnot [int] -and $v -isnot [long] -and $v -isnot [double]){return "ValorAnterior com tipo invalido em $($i.Caminho)\$($i.Nome)"}
        if([double]$v -ne [Math]::Truncate([double]$v)){return "ValorAnterior nao inteiro em $($i.Caminho)\$($i.Nome)"}
        if([double]$v -lt -2147483648 -or [double]$v -gt 4294967295){return "ValorAnterior fora da faixa DWord em $($i.Caminho)\$($i.Nome)"}
      }
      $chave="$($i.Caminho)\$($i.Nome)".ToLowerInvariant()
      if($vistos.ContainsKey($chave)){return "item duplicado: $chave"}
      $vistos[$chave]=$true
    }
    if($esperado){
      foreach($e in $esperado){
        $chave="$($e[0])\$($e[1])".ToLowerInvariant()
        if(-not $vistos.ContainsKey($chave)){return "falta no backup: $($e[0])\$($e[1])"}
      }
    }
    return $null
  }catch{return $_.Exception.Message}
}
function RodarGpupdateComTimeout($segundos){
  $job=Start-Job -ScriptBlock{gpupdate /force; $LASTEXITCODE}
  try{
    if(-not(Wait-Job $job -Timeout $segundos)){Stop-Job $job -ErrorAction SilentlyContinue; Write-Host "gpupdate passou de $segundos s e foi interrompido." -ForegroundColor Red; return -1}
    $saida=@(Receive-Job $job -ErrorAction SilentlyContinue)
    foreach($l in $saida){if($l -is [string]){Write-Host $l}}
    $codigo=@($saida|Where-Object{$_ -is [int]})|Select-Object -Last 1
    if($null -eq $codigo){return -2}
    return [int]$codigo
  }finally{Remove-Job $job -Force -ErrorAction SilentlyContinue}
}

$identidade = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal  = New-Object Security.Principal.WindowsPrincipal($identidade)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'ERRO: abra o PowerShell como Administrador e rode de novo.' -ForegroundColor Red
    exit 1
}

if (-not $Backup) { $Backup = "$env:APPDATA\winposchet\backup-gpedit.json" }
if (-not (Test-Path $Backup)) { Write-Host "ERRO: backup nao encontrado em $Backup. Aplique o bloco 1 (gpedit do ET) antes de desfazer, ou passe -Backup <caminho>." -ForegroundColor Red; exit 1 }
$erroBk = ValidarBackupGpedit $Backup $null
if ($erroBk) { Write-Host "ERRO: backup invalido ($erroBk). Nada foi alterado." -ForegroundColor Red; exit 1 }
Write-Host "Restaurando de: $Backup"
$itens = @(Get-Content -Path $Backup -Raw -Encoding UTF8 | ConvertFrom-Json)

$ok = 0; $simulados = 0
foreach ($i in $itens) {
    $desc = if ($i.Descricao) { $i.Descricao } else { "$($i.Caminho)\$($i.Nome)" }
    try {
        if ($i.Existia) {
            $valor = if ([long]$i.ValorAnterior -gt 2147483647) {
                [BitConverter]::ToInt32([BitConverter]::GetBytes([uint32]$i.ValorAnterior), 0)
            } else { [int]$i.ValorAnterior }
            if ($PSCmdlet.ShouldProcess("$($i.Caminho)\$($i.Nome)", "Restaurar = $($i.ValorAnterior)")) {
                if (-not (Test-Path $i.Caminho)) { New-Item -Path $i.Caminho -Force -ErrorAction Stop | Out-Null }
                New-ItemProperty -Path $i.Caminho -Name $i.Nome -Value $valor -PropertyType DWord -Force -ErrorAction Stop | Out-Null
                if ((Get-ItemProperty $i.Caminho -ErrorAction Stop).($i.Nome) -ne $valor) { throw 'valor nao conferiu depois de gravar' }
                $ok++; Write-Host "[restaurado] $desc = $($i.ValorAnterior)"
            } else { $simulados++; Write-Host "[simulacao] restauraria $desc = $($i.ValorAnterior)" }
        } else {
            if ($PSCmdlet.ShouldProcess("$($i.Caminho)\$($i.Nome)", 'Remover valor')) {
                if (Test-Path $i.Caminho) { Remove-ItemProperty -Path $i.Caminho -Name $i.Nome -ErrorAction SilentlyContinue }
                $restou = (Test-Path $i.Caminho) -and ((Get-ItemProperty $i.Caminho -ErrorAction SilentlyContinue).PSObject.Properties.Name -contains $i.Nome)
                if ($restou) { throw 'valor continua existindo depois de remover' }
                $ok++; Write-Host "[removido]   $desc"
            } else { $simulados++; Write-Host "[simulacao] removeria $desc" }
        }
    } catch { Falha "$desc : $($_.Exception.Message)" }
}
if ($WhatIfPreference) {
    Write-Host "Simulacao (-WhatIf): nada foi alterado. $simulados item(ns) seriam processados."
    exit 0
}
$gp = RodarGpupdateComTimeout 120
if ($gp -ne 0) { Falha "gpupdate /force (retorno $gp)" }
if ($script:falhas.Count -gt 0) {
    Write-Host "Desfazer terminou com $($script:falhas.Count) falha(s): $ok de $($itens.Count) item(ns) ok. Veja as linhas FALHA acima." -ForegroundColor Red
    exit 1
}
Write-Host "Pronto: $ok de $($itens.Count) item(ns) restaurado(s)/removido(s). Reinicie o PC quando quiser para tudo voltar ao normal." -ForegroundColor Green

