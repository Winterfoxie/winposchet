<#
  Desfaz a otimizacao gpedit usando o backup JSON gerado pelo script de aplicar.
  Uso (PowerShell como Admin, na pasta dos scripts):
    powershell -ExecutionPolicy Bypass -File .\desfazer-otimizacao-gpedit.ps1
    powershell -ExecutionPolicy Bypass -File .\desfazer-otimizacao-gpedit.ps1 -Backup .\backup-20261211-210000.json
  Sem -Backup, usa o backup-*.json mais recente da pasta.
  Valores que nao existiam antes sao removidos; os que existiam voltam ao valor anterior.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param([string]$Backup)

$ErrorActionPreference = 'Stop'
$identidade = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal  = New-Object Security.Principal.WindowsPrincipal($identidade)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'ERRO: abra o PowerShell como Administrador e rode de novo.' -ForegroundColor Red
    exit 1
}

$pasta = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $pasta) { $pasta = (Get-Location).Path }
if (-not $Backup) {
    $arq = Get-ChildItem -Path $pasta -Filter 'backup-*.json' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $arq) { Write-Host 'ERRO: nenhum backup-*.json encontrado nesta pasta.' -ForegroundColor Red; exit 1 }
    $Backup = $arq.FullName
}
Write-Host "Restaurando de: $Backup"
$itens = Get-Content -Path $Backup -Raw -Encoding UTF8 | ConvertFrom-Json

foreach ($i in $itens) {
    if ($i.Existia) {
        if ($PSCmdlet.ShouldProcess("$($i.Caminho)\$($i.Nome)", "Restaurar = $($i.ValorAnterior)")) {
            if (-not (Test-Path $i.Caminho)) { New-Item -Path $i.Caminho -Force | Out-Null }
            New-ItemProperty -Path $i.Caminho -Name $i.Nome -Value ([int]$i.ValorAnterior) -PropertyType DWord -Force | Out-Null
        }
        Write-Host "[restaurado] $($i.Descricao) = $($i.ValorAnterior)"
    } else {
        if ((Test-Path $i.Caminho) -and $PSCmdlet.ShouldProcess("$($i.Caminho)\$($i.Nome)", 'Remover valor')) {
            Remove-ItemProperty -Path $i.Caminho -Name $i.Nome -ErrorAction SilentlyContinue
        }
        Write-Host "[removido]   $($i.Descricao)"
    }
}
if ($PSCmdlet.ShouldProcess('Politicas locais', 'gpupdate /force')) { gpupdate /force | Out-Host }
Write-Host 'Pronto. Reinicie o PC quando quiser para tudo voltar ao normal.'
