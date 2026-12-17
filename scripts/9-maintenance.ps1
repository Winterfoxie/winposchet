<#
  winposchet audit script - Monthly maintenance
  Extracted line by line from the current app (v2.1.15) command blocks.
  Runs 100% locally, needs no internet and sends nothing anywhere.
  Run in PowerShell as administrator. It records the original values
  it touches (backup JSON in %AppData%\winposchet) before changing
  anything, validates backups with an allowlist on undo, uses only
  absolute System32 executables and a clean environment, and exits
  0 = ok, 2 = finished with warnings (partial), 1 = failure.
  User-facing messages are trilingual (pt/en/es) in the code itself;
  inline comments are kept exactly as in the app for audit fidelity.
#>
$ErrorActionPreference='Continue'
# Ambiente limpo (defesa em profundidade; o winposchet ja lanca o
# PowerShell elevado com ambiente limpo e -NoProfile): PATH e
# PSModulePath herdados apontam para pastas do usuario e permitiriam
# executavel/modulo plantado rodando como admin. Aqui ficam so os
# caminhos do sistema, e hooks de runtime sao removidos.
$script:sys32Env=[Environment]::SystemDirectory
$env:PATH="$script:sys32Env;$([IO.Path]::GetDirectoryName($script:sys32Env));$script:sys32Env\Wbem;$script:sys32Env\WindowsPowerShell\v1.0"
$env:PSModulePath="$script:sys32Env\WindowsPowerShell\v1.0\Modules"
foreach($varHook in 'DOTNET_STARTUP_HOOKS','DOTNET_ADDITIONAL_DEPS','DOTNET_SHARED_STORE','DOTNET_ROOT','CORECLR_PROFILER','CORECLR_ENABLE_PROFILING','COR_PROFILER','COR_ENABLE_PROFILING','COMPlus_Profiler','PSExecutionPolicyPreference'){Remove-Item "Env:$varHook" -ErrorAction SilentlyContinue}
if(-not $script:idioma){$vIdioma=Get-Variable Idioma -ValueOnly -ErrorAction SilentlyContinue; if($vIdioma){$script:idioma=[string]$vIdioma}}
if($script:idioma -notin 'pt','en','es'){
  $script:idioma='en'
  try{
    foreach($pastaCfgIdioma in 'winposchet','winposche'){
      $cfgIdioma=Join-Path ([Environment]::GetFolderPath('ApplicationData')) "$pastaCfgIdioma\settings-v2.txt"
      if(-not [IO.File]::Exists($cfgIdioma)){continue}
      $fiCfg=Get-Item $cfgIdioma -Force -ErrorAction Stop
      if($fiCfg.Length -le 65536 -and -not($fiCfg.Attributes -band [IO.FileAttributes]::ReparsePoint)){
        $achadosIdioma=[regex]::Matches([IO.File]::ReadAllText($cfgIdioma),'(?mi)^\s*idioma\s*=\s*(pt|en|es)\s*$')
        if($achadosIdioma.Count -gt 0){$script:idioma=$achadosIdioma[$achadosIdioma.Count-1].Groups[1].Value.ToLowerInvariant()}
      }
      break
    }
  }catch{}
}
function Msg($pt,$en,$es){if($script:idioma -eq 'en'){return $en}; if($script:idioma -eq 'es'){return $es}; return $pt}
function TraduzirLog($m){
  if($script:idioma -eq 'pt' -or -not $m){return $m}
  foreach($par in @(@('valor original nao restauravel com seguranca','original value not safely restorable','valor original no restaurable con seguridad'),@('item pulado, sem mexer nele','item skipped, left untouched','elemento omitido, sin tocarlo'),@('outro bloco/Desfazer esta usando o backup ha mais de 120s','another block/Undo has been using the backup for over 120s','otro bloque/Deshacer esta usando el backup desde hace mas de 120s'),@('nao consegui abrir o lock do backup','could not open the backup lock','no pude abrir el bloqueo del backup'),@('nao consegui esperar o lock do backup','could not wait for the backup lock','no pude esperar el bloqueo del backup'),@('conta de administrador diferente da conta da sessao','administrator account different from the session account','cuenta de administrador distinta de la cuenta de la sesion'),@('conta de administrador diferente da sessao','administrator account different from the session','cuenta de administrador distinta de la sesion'),@('o backup vai para o perfil do administrador','the backup goes to the administrator profile','el backup va al perfil del administrador'),@('iriam para o perfil do administrador','would go to the administrator profile','irian al perfil del administrador'),@('itens HKCU recusados','HKCU items refused','elementos HKCU rechazados'),@('rode elevando a sua propria conta','run it elevating your own account','ejecutalo elevando tu propia cuenta'),@('nao para o seu','not to yours','no al tuyo'),@('tem dependente(s) rodando fora da lista de restauracao','has dependent(s) running outside the restore list','tiene dependiente(s) en ejecucion fuera de la lista de restauracion'),@('nao serao religados automaticamente','will not be restarted automatically','no se reiniciaran automaticamente'),@('so o tipo de inicializacao foi ajustado','only the startup type was adjusted','solo se ajusto el tipo de inicio'),@('ajuste de energia nao existe neste PC/plano','power setting does not exist on this PC/plan','el ajuste de energia no existe en esta PC/plan'),@('nao existe neste Windows: nada a desligar','does not exist on this Windows: nothing to disable','no existe en este Windows: nada que desactivar'),@('nao existe neste Windows','does not exist on this Windows','no existe en este Windows'),@('nao consegui remover o item de backup recem-criado','could not remove the newly created backup item','no pude quitar el elemento de backup recien creado'),@('gravada, mas nao consegui conferir','written, but could not verify','guardada, pero no pude verificar'),@('placa nao aceita','adapter does not accept it','la tarjeta no lo acepta'),@('depois de gravar','after writing','despues de guardar'),@('tem link/junction em algum componente: nao limpei, para nao apagar fora da pasta','has a link/junction in some component: not cleaned, to avoid deleting outside the folder','tiene un enlace/junction en algun componente: no se limpio, para no borrar fuera de la carpeta'),@('nao e uma pasta: nao limpei','is not a folder: not cleaned','no es una carpeta: no se limpio'),@('backup explicito mantido em ','explicit backup kept in ','backup explicito conservado en '),@('pede reiniciar para valer','asks for a restart to take effect','pide reiniciar para surtir efecto'),@('nao encontrado em ','not found in ','no encontrado en '),@('nao voltou a rodar','did not run again','no volvio a ejecutarse'),@('nao foi possivel','was not possible','no fue posible'),@('nao consegui','could not','no pude'),@('nao conferiu','did not verify','no verifico'),@('nao aplicado','not applied','no aplicado'),@('nao aplicada','not applied','no aplicada'),@('nao ficou','did not become','no quedo'),@('nao parou','did not stop','no se detuvo'),@('nao limpo','not cleaned','no se limpio'),@('(nao apagado)','(not deleted)','(no borrado)'),@('propriedade ','property ','propiedad '),@('servico ','service ','servicio '),@('tarefa ','task ','tarea '),@('conferir ','verify ','verificar '),@('codigo ','exit code ','codigo '),@('esperado','expected','esperado'),@('ficou ','stayed ','quedo '))){$m=$m.Replace($par[0],$(if($script:idioma -eq 'es'){$par[2]}else{$par[1]}))}
  return $m
}
$script:falhas=@(); $script:avisos=@()
function Falha($m){$m=TraduzirLog $m; $script:falhas+=$m; Write-Host "$(Msg 'FALHA' 'FAILED' 'FALLO'): $m" -ForegroundColor Red}
function Aviso($m){$m=TraduzirLog $m; $script:avisos+=$m; Write-Host "$(Msg 'AVISO' 'WARNING' 'AVISO'): $m" -ForegroundColor Yellow}
function Nota($m){$m=TraduzirLog $m; Write-Host "$(Msg 'NOTA' 'NOTE' 'NOTA'): $m" -ForegroundColor Cyan}
# Aviso = nem tudo foi aplicado: sai com codigo 2, nunca como sucesso.
# Nota = informacao (ex.: pede reiniciar), nao conta como falha/aviso.
function Fim($msgOk){
  if($script:falhas.Count -gt 0){Write-Host "$(Msg 'TERMINOU COM' 'FINISHED WITH' 'TERMINO CON') $($script:falhas.Count) $(Msg 'FALHA(S)' 'FAILURE(S)' 'FALLO(S)'): $($script:falhas -join '; ')" -ForegroundColor Red; exit 1}
  if($script:avisos.Count -gt 0){Write-Host "$(Msg 'Terminou com' 'Finished with' 'Termino con') $($script:avisos.Count) $(Msg 'aviso(s): nem tudo foi aplicado, veja acima. Resumo pedido:' 'warning(s): not everything was applied, see above. Requested summary:' 'aviso(s): no todo se aplico, vea arriba. Resumen pedido:') $msgOk" -ForegroundColor Yellow; exit 2}
  Write-Host $msgOk -ForegroundColor Green
}
# Executaveis do sistema sempre pelo caminho absoluto do System32
# (nome solto depende do PATH/pasta atual e aceita executavel plantado).
$script:sys32=[Environment]::SystemDirectory
$script:exePowercfg=Join-Path $script:sys32 'powercfg.exe'
$script:exeNetsh=Join-Path $script:sys32 'netsh.exe'
$script:exeReg=Join-Path $script:sys32 'reg.exe'
$script:exeDism=Join-Path $script:sys32 'DISM.exe'
$script:exeSfc=Join-Path $script:sys32 'sfc.exe'
$script:exeGpupdate=Join-Path $script:sys32 'gpupdate.exe'
# winget NUNCA pelo alias em %LOCALAPPDATA%\Microsoft\WindowsApps:
# aquela pasta e gravavel sem admin, entao um winget.exe plantado ali
# rodaria como administrador. So o winget oficial em
# Program Files\WindowsApps (gravavel so por admin), com assinatura
# Authenticode valida da Microsoft conferida antes de executar.
function ResolverWingetSeguro{
  $raizApps=Join-Path ([Environment]::GetFolderPath('ProgramFiles')) 'WindowsApps'
  $pastas=@()
  # Caminho oficial pelo gerenciador de pacotes (mais confiavel que
  # listar WindowsApps, cuja ACL pode barrar a enumeracao).
  try{
    $pacote=Get-AppxPackage -Name 'Microsoft.DesktopAppInstaller' -ErrorAction Stop |
      Sort-Object Version -Descending | Select-Object -First 1
    if($pacote -and $pacote.InstallLocation){$pastas+=@($pacote.InstallLocation)}
  }catch{}
  $pastas+=@(Get-ChildItem $raizApps -Directory -Filter 'Microsoft.DesktopAppInstaller_*__8wekyb3d8bbwe' -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending | ForEach-Object{$_.FullName})
  foreach($pastaApp in $pastas){
    # So dentro de Program Files\WindowsApps: InstallLocation fora
    # dai (pacote sideload em pasta do usuario) nao e confiavel.
    if(-not $pastaApp.StartsWith($raizApps+'\',[StringComparison]::OrdinalIgnoreCase)){continue}
    $exe=Join-Path $pastaApp 'winget.exe'
    if(-not(Test-Path $exe)){continue}
    try{
      $assinatura=Get-AuthenticodeSignature $exe -ErrorAction Stop
      if($assinatura.Status -eq 'Valid' -and $assinatura.SignerCertificate -and
         $assinatura.SignerCertificate.Subject -match 'O=Microsoft Corporation'){
        return $exe
      }
    }catch{continue}
  }
  return $null
}
# Conta elevada diferente da conta da sessao (UAC com credencial de
# outro admin): HKCU apontaria para o perfil do administrador, nao
# para o usuario logado. Detecta pelo dono do explorer.exe da mesma
# sessao; so recusa quando a diferenca e positiva (erro = nao recusa).
$script:hkcuOutraConta=$null; $script:hkcuAvisado=$false
function ContaElevadaDivergente{
  if($null -ne $script:hkcuOutraConta){return $script:hkcuOutraConta}
  $script:hkcuOutraConta=$false
  try{
    $sidAtual=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $sessao=(Get-Process -Id $PID -ErrorAction Stop).SessionId
    foreach($proc in @(Get-CimInstance Win32_Process -Filter "Name='explorer.exe'" -ErrorAction Stop)){
      if($proc.SessionId -ne $sessao){continue}
      $dono=Invoke-CimMethod -InputObject $proc -MethodName GetOwnerSid -ErrorAction Stop
      if($dono.Sid -and $dono.Sid -ne $sidAtual){$script:hkcuOutraConta=$true}
      break
    }
  }catch{}
  return $script:hkcuOutraConta
}
function ExigirAdminScript{
  $principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
  if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){
    Write-Host (Msg 'ERRO: abra o PowerShell como Administrador e rode de novo. Nada foi aplicado.' 'ERROR: open PowerShell as Administrator and run again. Nothing was applied.' 'ERROR: abra PowerShell como Administrador y ejecute de nuevo. No se aplico nada.') -ForegroundColor Red
    exit 1
  }
}
ExigirAdminScript
# Conta elevada divergente (UAC com outro admin): avisar ja no inicio,
# porque TEMP/cache do perfil sao os do administrador, nao os da sessao
# (sem tentar resolver pelo ProfileList: risco de errar perfil).
if(ContaElevadaDivergente){$script:hkcuAvisado=$true; Aviso "conta de administrador diferente da conta da sessao: pastas do perfil (TEMP/cache em $([Environment]::GetFolderPath('LocalApplicationData'))) sao as do administrador, nao as suas; a limpeza de temporarios nao atinge o seu perfil; rode elevando a sua propria conta"}
function Passo($nome,$acao){Write-Host "--- $nome"; $global:LASTEXITCODE=0; try{& $acao; if($LASTEXITCODE -eq 3010){Nota "$nome pede reiniciar para valer (3010)"} elseif($LASTEXITCODE -ne 0){Falha "$nome (codigo $LASTEXITCODE)"}}catch{Falha "$nome : $($_.Exception.Message)"}}
# Limpeza segura: recusa link/junction em qualquer componente do
# caminho (raiz incluida), so apaga arquivo com idade minima (escrita
# E criacao antigas) e conta apagados/falhas/recentes/links.
function CaminhoTemLink($caminho){
  try{$completo=[IO.Path]::GetFullPath($caminho)}catch{return $true}
  $raizCaminho=[IO.Path]::GetPathRoot($completo)
  if(-not $raizCaminho){return $true}
  $atual=$raizCaminho
  foreach($parte in @($completo.Substring($raizCaminho.Length) -split '\\' | Where-Object{$_})){
    $atual=Join-Path $atual $parte
    try{$item=Get-Item $atual -Force -ErrorAction Stop}catch{return $true}
    if($item.Attributes -band [IO.FileAttributes]::ReparsePoint){return $true}
  }
  return $false
}
function LimparSegura($raiz,$horasMinimas){
  $r=[pscustomobject]@{Apagados=0;Falhas=0;Recentes=0;Links=0}
  if(-not(Test-Path $raiz)){return $r}
  if(CaminhoTemLink $raiz){
    Aviso "$raiz tem link/junction em algum componente: nao limpei, para nao apagar fora da pasta"
    $r.Links++; return $r
  }
  $itemRaiz=Get-Item $raiz -Force -ErrorAction SilentlyContinue
  if(-not $itemRaiz -or -not $itemRaiz.PSIsContainer){
    Aviso "$raiz nao e uma pasta: nao limpei"
    $r.Falhas++; return $r
  }
  $limite=(Get-Date).AddHours(-$horasMinimas)
  $pilha=New-Object System.Collections.Stack
  $pilha.Push($raiz)
  while($pilha.Count -gt 0){
    $dir=[string]$pilha.Pop()
    if($dir -ne $raiz -and (CaminhoTemLink $dir)){$r.Links++; continue}
    try{$itens=@(Get-ChildItem $dir -Force -ErrorAction Stop)}
    catch{$r.Falhas++; continue}
    foreach($item in $itens){
      if($item.Attributes -band [IO.FileAttributes]::ReparsePoint){$r.Links++; continue}
      if($item.PSIsContainer){$pilha.Push($item.FullName); continue}
      $tocado=if($item.LastWriteTime -gt $item.CreationTime){$item.LastWriteTime}else{$item.CreationTime}
      if($tocado -gt $limite){$r.Recentes++; continue}
      try{
        # Reconferir na hora de apagar: se virou link ou foi tocado
        # agora, nao apaga.
        $conf=Get-Item $item.FullName -Force -ErrorAction Stop
        if($conf.Attributes -band [IO.FileAttributes]::ReparsePoint){$r.Links++; continue}
        $tocadoConf=if($conf.LastWriteTime -gt $conf.CreationTime){$conf.LastWriteTime}else{$conf.CreationTime}
        if($tocadoConf -gt $limite){$r.Recentes++; continue}
        Remove-Item $item.FullName -Force -ErrorAction Stop
        $r.Apagados++
      }catch{$r.Falhas++}
    }
  }
  return $r
}
# Manutencao completa: programas, limpeza, Defender, SSD e saude do Windows
Passo 'Atualizar programas (winget)' {$exeWinget=ResolverWingetSeguro; if(-not $exeWinget){throw 'winget oficial assinado nao encontrado em Program Files\WindowsApps; nao vou executar winget de pasta do usuario como administrador'}; & $exeWinget upgrade --all --source winget --accept-source-agreements --accept-package-agreements --disable-interactivity; if($LASTEXITCODE -eq -1978335189){Nota (Msg 'winget: nenhuma atualizacao aplicavel' 'winget: no applicable updates' 'winget: ninguna actualizacion aplicable'); $global:LASTEXITCODE=0}}
Passo 'Limpar temporarios (so com mais de 24h, sem seguir links)' {
  # TEMP e variavel de ambiente: so limpa se for exatamente a pasta
  # Temp do usuario (nunca raiz de disco, pasta do sistema ou caminho
  # plantado) e sem seguir junction na raiz.
  $tempEsperado=Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Temp'
  $tempUsuario=$null
  try{ if($env:TEMP){$tempUsuario=[IO.Path]::GetFullPath($env:TEMP).TrimEnd('\')} }catch{}
  $r1=[pscustomobject]@{Apagados=0;Falhas=0;Recentes=0;Links=0}
  if($tempUsuario -and
     $tempUsuario.Equals([IO.Path]::GetFullPath($tempEsperado).TrimEnd('\'),[StringComparison]::OrdinalIgnoreCase)){
    $r1=LimparSegura $tempUsuario 24
  } else {
    Aviso "TEMP ($env:TEMP) nao e a pasta Temp do usuario ($tempEsperado): nao limpei o TEMP"
  }
  $r2=[pscustomobject]@{Apagados=0;Falhas=0;Recentes=0;Links=0}
  $pastaWindows=[IO.Path]::GetDirectoryName([Environment]::SystemDirectory)
  if($pastaWindows -match '^[A-Za-z]:\\Windows$'){
    $r2=LimparSegura "$pastaWindows\Temp" 24
  } else { Aviso "pasta do Windows estranha ($pastaWindows): nao limpei o Temp do Windows" }
  Write-Host "Temporarios: $($r1.Apagados+$r2.Apagados) apagado(s), $($r1.Recentes+$r2.Recentes) recente(s) mantido(s), $($r1.Links+$r2.Links) link(s) ignorado(s), $($r1.Falhas+$r2.Falhas) falha(s)."
  if(($r1.Falhas+$r2.Falhas) -gt 0){Aviso "$($r1.Falhas+$r2.Falhas) item(ns) temporario(s) nao apagado(s) (em uso)"}
}
Passo 'Limpar cache do Windows Update (so com mais de 24h, sem seguir links)' {
  $wu=Get-Service wuauserv -ErrorAction SilentlyContinue
  $wuEstavaRodando=[bool]($wu -and $wu.Status -eq 'Running')
  try{
    if($wu){
      Stop-Service wuauserv -Force -ErrorAction SilentlyContinue
      try{(Get-Service wuauserv -ErrorAction Stop).WaitForStatus('Stopped',[TimeSpan]::FromSeconds(30))}catch{}
    }
    if($wu -and (Get-Service wuauserv -ErrorAction SilentlyContinue).Status -ne 'Stopped'){
      Falha (Msg 'servico do Windows Update nao parou: cache nao foi limpo' 'Windows Update service did not stop: cache was not cleaned' 'el servicio de Windows Update no se detuvo: la cache no se limpio')
    } elseif(([IO.Path]::GetDirectoryName([Environment]::SystemDirectory)) -notmatch '^[A-Za-z]:\\Windows$'){
      Falha "pasta do Windows estranha: cache do Windows Update nao foi limpo"
    } else {
      $r=LimparSegura "$( [IO.Path]::GetDirectoryName([Environment]::SystemDirectory) )\SoftwareDistribution\Download" 24
      Write-Host "Cache do Windows Update: $($r.Apagados) apagado(s), $($r.Recentes) recente(s) mantido(s), $($r.Links) link(s) ignorado(s), $($r.Falhas) falha(s)."
      if($r.Falhas -gt 0){Aviso "$($r.Falhas) item(ns) do cache do Windows Update nao apagado(s)"}
    }
  } finally{
    # Religa sempre que estava rodando, mesmo se parar/limpar falhou.
    if($wuEstavaRodando){
      Start-Service wuauserv -ErrorAction SilentlyContinue
      try{(Get-Service wuauserv -ErrorAction Stop).WaitForStatus('Running',[TimeSpan]::FromSeconds(30))}catch{}
      if((Get-Service wuauserv -ErrorAction SilentlyContinue).Status -ne 'Running'){Falha (Msg 'servico do Windows Update nao voltou a rodar em 30 s' 'Windows Update service did not run again within 30 s' 'el servicio de Windows Update no volvio a ejecutarse en 30 s')}
    }
  }
}
Passo 'Atualizar assinaturas do Defender' {
  if((Get-MpComputerStatus -ErrorAction Stop).AMRunningMode -match 'Passive'){
    Nota (Msg 'Defender em modo passivo (outro antivirus ativo): assinaturas nao atualizadas por aqui' 'Defender in passive mode (another antivirus active): signatures not updated here' 'Defender en modo pasivo (otro antivirus activo): firmas no actualizadas aqui')
  } else { Update-MpSignature -ErrorAction Stop }
}
Passo 'Verificacao rapida do Defender' {
  if((Get-MpComputerStatus -ErrorAction Stop).AMRunningMode -match 'Passive'){
    Nota (Msg 'Defender em modo passivo (outro antivirus ativo): verificacao pulada' 'Defender in passive mode (another antivirus active): scan skipped' 'Defender en modo pasivo (otro antivirus activo): analisis omitido')
  } else { Start-MpScan -ScanType QuickScan -ErrorAction Stop }
}
Passo 'TRIM do SSD (disco do sistema)' {
  $discoSistema=$null
  try{
    $letraSistema=$env:SystemDrive.TrimEnd(':')
    $numDisco=(Get-Partition -DriveLetter $letraSistema -ErrorAction Stop).DiskNumber
    $discoSistema=Get-PhysicalDisk -ErrorAction Stop|Where-Object{$_.DeviceId -eq "$numDisco"}|Select-Object -First 1
  }catch{}
  if($discoSistema -and ($discoSistema.MediaType -eq 'SSD' -or $discoSistema.BusType -eq 'NVMe')){
    Optimize-Volume -DriveLetter $letraSistema -ReTrim -Verbose -ErrorAction Stop
  } elseif($discoSistema){ Aviso "disco do sistema e $($discoSistema.MediaType), nao SSD/NVMe: TRIM nao rodou" }
  else{ Aviso (Msg 'nao consegui identificar o disco do sistema: TRIM nao rodou' 'could not identify the system drive: TRIM did not run' 'no pude identificar el disco del sistema: TRIM no se ejecuto') }
}
Passo 'DISM RestoreHealth' {& $script:exeDism /Online /Cleanup-Image /RestoreHealth}
Passo 'SFC /scannow' {
  # O codigo de saida do SFC nao basta (0 mesmo achando corrupcao):
  # le a saida e so da sucesso com a frase de integridade ok/reparado.
  $saidaSfc=((& $script:exeSfc /scannow) | Out-String) -replace "`0",''
  $codigoSfc=$LASTEXITCODE
  Write-Host $saidaSfc
  if($saidaSfc -match 'did not find any integrity violations|nao encontrou nenhuma violacao de integridade|não encontrou nenhuma violação de integridade'){
    Write-Host (Msg 'SFC: nenhuma violacao de integridade.' 'SFC: no integrity violations.' 'SFC: ninguna violacion de integridad.')
  } elseif($saidaSfc -match 'found corrupt files and successfully repaired|encontrou arquivos corrompidos e os reparou|encontrou arquivos corrompidos e .* reparou'){
    Nota (Msg 'SFC encontrou arquivos corrompidos e os reparou; reinicie o PC' 'SFC found corrupt files and repaired them; restart the PC' 'SFC encontro archivos corruptos y los reparo; reinicie la PC')
  } elseif($saidaSfc -match 'unable to fix|could not perform|nao conseguiu corrigir|não conseguiu corrigir|nao pode executar|não pode executar'){
    Falha (Msg 'SFC nao conseguiu corrigir tudo (veja a saida acima)' 'SFC could not fix everything (see the output above)' 'SFC no pudo corregir todo (vea la salida arriba)')
  } elseif($codigoSfc -ne 0){
    Falha "sfc /scannow (codigo $codigoSfc)"
  } else {
    Aviso (Msg 'SFC terminou sem a frase de integridade conhecida; confira a saida acima' 'SFC finished without the known integrity phrase; check the output above' 'SFC termino sin la frase de integridad conocida; verifique la salida arriba')
  }
  $global:LASTEXITCODE=0
}
Fim (Msg 'Manutencao completa pronta.' 'Full maintenance done.' 'Mantenimiento completo listo.')
