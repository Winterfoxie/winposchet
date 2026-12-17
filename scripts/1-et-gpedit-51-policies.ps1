<#
  winposchet audit script - 1. ET gpedit (51 policies)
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
function ExigirAdminScript{
  $principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
  if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){
    Write-Host (Msg 'ERRO: abra o PowerShell como Administrador e rode de novo. Nada foi aplicado.' 'ERROR: open PowerShell as Administrator and run again. Nothing was applied.' 'ERROR: abra PowerShell como Administrador y ejecute de nuevo. No se aplico nada.') -ForegroundColor Red
    exit 1
  }
}
ExigirAdminScript
# Backup em pasta editavel sem admin: leitura unica (o conteudo validado
# e o mesmo usado, sem reler o arquivo depois), sem seguir link, com
# teto de tamanho e recusando arquivo gravavel por todos/usuarios.
# Plantio pela MESMA conta do usuario nao da para distinguir de backup
# legitimo sem segredo; por isso a validacao de conteudo e fail-closed
# (allowlist, tipos e valores dentro do permitido).
function ExisteArquivo($arq){
  try{$null=Get-Item $arq -Force -ErrorAction Stop; return $true}
  catch [System.Management.Automation.ItemNotFoundException]{return $false}
  catch [IO.FileNotFoundException]{return $false}
  catch [IO.DirectoryNotFoundException]{return $false}
}
function VerificarDaclBackup($arq){
  try{$acl=Get-Acl $arq -ErrorAction Stop}catch{throw "nao consegui conferir as permissoes do backup: $($_.Exception.Message)"}
  foreach($regra in @($acl.Access)){
    if($regra.AccessControlType -ne 'Allow'){continue}
    $sid=$null
    try{$sid=$regra.IdentityReference.Translate([Security.Principal.SecurityIdentifier]).Value}catch{continue}
    if($sid -notin 'S-1-1-0','S-1-5-11','S-1-5-32-545'){continue}
    # WriteData|AppendData|WriteExtendedAttributes|WriteAttributes|
    # DeleteSubdirectoriesAndFiles|Delete|ChangePermissions|TakeOwnership
    if([int]$regra.FileSystemRights -band 852310){throw 'backup gravavel por todos/usuarios: origem nao confiavel'}
  }
}
function LerJsonSeguro($arq){
  $fi=Get-Item $arq -Force -ErrorAction Stop
  if($fi.PSIsContainer){throw 'nao e um arquivo'}
  if($fi.Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'o arquivo e um link'}
  if($fi.Length -le 0 -or $fi.Length -gt 1048576){throw 'tamanho invalido'}
  VerificarDaclBackup $arq
  $fs=[IO.File]::Open($arq,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
  try{
    if($fs.Length -le 0 -or $fs.Length -gt 1048576){throw 'tamanho invalido'}
    $bytes=New-Object byte[] ([int]$fs.Length)
    $lidos=0
    while($lidos -lt $bytes.Length){$n=$fs.Read($bytes,$lidos,$bytes.Length-$lidos); if($n -le 0){break}; $lidos+=$n}
    if($lidos -ne $bytes.Length){throw 'leitura incompleta'}
  }finally{$fs.Dispose()}
  $raw=[Text.Encoding]::UTF8.GetString($bytes).TrimStart([char]0xFEFF)
  if([string]::IsNullOrWhiteSpace($raw)){throw 'arquivo vazio'}
  return ,($raw|ConvertFrom-Json -ErrorAction Stop)
}
# Lock entre processos em torno de carregar-alterar-salvar o backup
# JSON (sem ele, dois blocos/Desfazer ao mesmo tempo regravavam o
# arquivo inteiro e o ultimo apagava os itens do outro). Mutex
# nomeado Local\winposchet-backup: mesma sessao basta (scripts
# elevados rodam na sessao do usuario) e evita ACL de Global\.
# Conta de administrador diferente pode nao conseguir abrir o mutex
# criado por outra conta (a regra abaixo libera Administradores);
# se nao abrir/esperar em 120s, falha fechado sem mexer em nada.
# Mutex abandonado (processo morreu com o lock) conta como adquirido.
$script:bkMutex=$null; $script:bkMutexDepth=0
function AdquirirLockBackup{
  if($script:bkMutexDepth -gt 0){$script:bkMutexDepth++; return}
  $mutexNovo=$null
  try{
    $segMutex=New-Object Threading.MutexSecurity
    $regraMutex=New-Object Threading.MutexAccessRule((New-Object Security.Principal.SecurityIdentifier('S-1-5-32-544')),([Threading.MutexRights]::Synchronize -bor [Threading.MutexRights]::Modify),'Allow')
    $segMutex.AddAccessRule($regraMutex)
    $criadoMutex=$false
    $mutexNovo=New-Object Threading.Mutex($false,'Local\winposchet-backup',[ref]$criadoMutex,$segMutex)
  }catch{
    try{$mutexNovo=New-Object Threading.Mutex($false,'Local\winposchet-backup')}
    catch{throw "nao consegui abrir o lock do backup: $($_.Exception.Message); nada foi alterado"}
  }
  $adquirido=$false
  try{$adquirido=$mutexNovo.WaitOne(120000)}
  catch [Threading.AbandonedMutexException]{$adquirido=$true}
  catch{try{$mutexNovo.Dispose()}catch{}; throw "nao consegui esperar o lock do backup: $($_.Exception.Message); nada foi alterado"}
  if(-not $adquirido){try{$mutexNovo.Dispose()}catch{}; throw 'outro bloco/Desfazer esta usando o backup ha mais de 120s; nada foi alterado, tente de novo'}
  $script:bkMutex=$mutexNovo; $script:bkMutexDepth=1
}
function LiberarLockBackup{
  if($script:bkMutexDepth -le 0){return}
  $script:bkMutexDepth--
  if($script:bkMutexDepth -gt 0){return}
  try{$script:bkMutex.ReleaseMutex()}catch{}
  try{$script:bkMutex.Dispose()}catch{}
  $script:bkMutex=$null
}
function ComLockBackup($acao){
  AdquirirLockBackup
  try{& $acao}finally{LiberarLockBackup}
}
# Escrita atomica: temporario com nome aleatorio (GUID) na mesma pasta,
# criado com CreateNew (link plantado no nome nao e seguido), recusando
# pasta/destino linkados e trocando pelo destino de uma vez no fim.
function GravarAtomico($arq,$conteudo,$sobrescrever){
  $dir=Split-Path $arq
  if(ExisteArquivo $dir){
    $di=Get-Item $dir -Force -ErrorAction Stop
    if(-not $di.PSIsContainer){throw "a pasta do backup nao e uma pasta: $dir"}
    if($di.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "a pasta do backup e um link/junction: $dir"}
  }else{
    New-Item $dir -ItemType Directory -Force -ErrorAction Stop|Out-Null
    $di=Get-Item $dir -Force -ErrorAction Stop
    if($di.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "a pasta do backup e um link/junction: $dir"}
  }
  if(ExisteArquivo $arq){
    $fi=Get-Item $arq -Force -ErrorAction Stop
    if($fi.PSIsContainer){throw 'o destino do backup e uma pasta'}
    if($fi.Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'o arquivo de destino e um link: nao gravo atraves dele'}
    if(-not $sobrescrever){throw 'o arquivo de destino ja existe'}
  }
  $tmp="$arq.$([guid]::NewGuid().ToString('N')).tmp"
  try{
    $fs=[IO.File]::Open($tmp,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    try{
      $esc=New-Object IO.StreamWriter($fs,(New-Object Text.UTF8Encoding($true)))
      try{$esc.Write($conteudo); $esc.Flush()}finally{$esc.Dispose()}
    }catch{if($fs){$fs.Dispose()}; throw}
    $ti=Get-Item $tmp -Force -ErrorAction Stop
    if($ti.Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'o temporario virou um link'}
    if(ExisteArquivo $arq){
      if(-not $sobrescrever){throw 'o arquivo de destino ja existe'}
      $fi2=Get-Item $arq -Force -ErrorAction Stop
      if($fi2.Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'o arquivo de destino e um link: nao gravo atraves dele'}
      [IO.File]::Replace($tmp,$arq,$null)
    }else{
      [IO.File]::Move($tmp,$arq)
    }
  }finally{
    if(ExisteArquivo $tmp){
      $ti=Get-Item $tmp -Force -ErrorAction SilentlyContinue
      if($ti -and -not($ti.Attributes -band [IO.FileAttributes]::ReparsePoint)){Remove-Item $tmp -Force -ErrorAction SilentlyContinue}
    }
  }
}
function ValidarItensGpedit($itens,$esperado){
  # Validacao em memoria (objeto recem-montado ou ja lido do
  # disco): o bloco 1 valida ANTES de gravar, para nunca persistir
  # um backup que a propria leitura rejeitaria depois.
  # O conteudo validado fica em $script:itensGpeditValidados:
  # quem usa NAO reler o arquivo (sem janela entre validar e usar).
  $script:itensGpeditValidados=$null
  try{
    $itens=@($itens)
    if($itens.Count -eq 0){return 'lista vazia'}
    if($esperado -and $itens.Count -ne $esperado.Count){return "esperava $($esperado.Count) itens, achei $($itens.Count)"}
    # Mapa do esperado: chave -> ValorNovo (quando a lista o traz).
    $mapaEsperado=@{}; $temValorNovo=@{}
    if($esperado){
      foreach($e in $esperado){
        $chaveE="$($e[0])\$($e[1])".ToLowerInvariant()
        $mapaEsperado[$chaveE]=$true
        if(@($e).Count -ge 3){$temValorNovo[$chaveE]=[long]$e[2]}
      }
    }
    $vistos=@{}
    foreach($i in $itens){
      if($null -eq $i -or $i -is [string] -or $i -is [ValueType] -or $i -is [array]){return 'item nao e um objeto'}
      $props=@($i.PSObject.Properties.Name)
      # Exatamente os 6 campos que o bloco 1 grava: nem a mais, nem a menos.
      foreach($req in 'Caminho','Nome','Descricao','Existia','ValorAnterior','ValorNovo'){
        if($props -notcontains $req){return "item sem o campo $req"}
      }
      if($props.Count -ne 6){return 'item com campo desconhecido'}
      if($i.Caminho -isnot [string] -or $i.Caminho -notmatch '^HK(LM|CU):\\' -or
         $i.Caminho -ne $i.Caminho.Trim() -or $i.Caminho -match '[*?\[\]]' -or
         $i.Caminho -match '[\x00-\x1F\x7F]'){return "Caminho invalido: $($i.Caminho)"}
      if($i.Nome -isnot [string] -or [string]::IsNullOrWhiteSpace($i.Nome) -or
         $i.Nome -ne $i.Nome.Trim() -or $i.Nome -match '[*?\[\]\\]' -or
         $i.Nome -match '[\x00-\x1F\x7F]'){return 'Nome invalido'}
      if($i.Descricao -isnot [string] -or $i.Descricao -ne "$($i.Caminho)\$($i.Nome)"){return "Descricao nao bate com Caminho\\Nome em $($i.Caminho)\$($i.Nome)"}
      if($i.Existia -isnot [bool]){return "Existia nao e true/false em $($i.Caminho)\$($i.Nome)"}
      $vn=$i.ValorNovo
      if(($vn -isnot [int] -and $vn -isnot [long]) -or [long]$vn -lt -2147483648 -or [long]$vn -gt 4294967295){return "ValorNovo nao e DWord inteiro em $($i.Caminho)\$($i.Nome)"}
      if($i.Existia){
        $v=$i.ValorAnterior
        # ValorAnterior: faixa total int32/uint32, sem faixa
        # plausivel por politica. Original recem-lido fora da
        # faixa antiga (negativo, >maximo) era gravado antes de
        # validar e travava backup/retry/Desfazer para sempre.
        # Allowlist das 51 + ValorNovo exato continuam; restaurar
        # um DWORD de politica conhecida e risco baixo (plantio
        # pela mesma conta ja podia gravar esse valor direto).
        if(($v -isnot [int] -and $v -isnot [long]) -or [long]$v -lt -2147483648 -or [long]$v -gt 4294967295){return "ValorAnterior nao e DWord inteiro em $($i.Caminho)\\$($i.Nome)"}
      } elseif($null -ne $i.ValorAnterior){
        return "ValorAnterior presente com Existia=false em $($i.Caminho)\$($i.Nome)"
      }
      $chave="$($i.Caminho)\$($i.Nome)".ToLowerInvariant()
      if($vistos.ContainsKey($chave)){return "item duplicado: $chave"}
      $vistos[$chave]=$true
      if($esperado -and -not $mapaEsperado.ContainsKey($chave)){return "item fora da lista esperada: $($i.Caminho)\$($i.Nome)"}
      if($temValorNovo.ContainsKey($chave) -and [long]$vn -ne $temValorNovo[$chave]){return "ValorNovo diferente do esperado em $($i.Caminho)\$($i.Nome)"}
    }
    if($esperado){
      foreach($chaveE in $mapaEsperado.Keys){
        if(-not $vistos.ContainsKey($chaveE)){return "falta no backup: $chaveE"}
      }
    }
    $script:itensGpeditValidados=$itens
    return $null
  }catch{return $_.Exception.Message}
}
function ValidarBackupGpedit($arq,$esperado){
  $script:itensGpeditValidados=$null
  try{
    if(-not(ExisteArquivo $arq)){return 'arquivo nao existe'}
    $parsed=LerJsonSeguro $arq
    if($parsed -isnot [array]){return 'a raiz nao e uma lista'}
    return ValidarItensGpedit @($parsed) $esperado
  }catch{return $_.Exception.Message}
}
function RodarGpupdateComTimeout($segundos){
  $job=Start-Job -ArgumentList $script:exeGpupdate -ScriptBlock{param($exe) & $exe /force; $LASTEXITCODE}
  try{
    if(-not(Wait-Job $job -Timeout $segundos)){Stop-Job $job -ErrorAction SilentlyContinue; Write-Host "gpupdate passou de $segundos s e foi interrompido." -ForegroundColor Red; return -1}
    $saida=@(Receive-Job $job -ErrorAction SilentlyContinue)
    foreach($l in $saida){if($l -is [string]){Write-Host $l}}
    $codigo=@($saida|Where-Object{$_ -is [int]})|Select-Object -Last 1
    if($null -eq $codigo){return -2}
    return [int]$codigo
  }finally{Remove-Job $job -Force -ErrorAction SilentlyContinue}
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
function RecusarHkcuOutraConta($p){
  if($p -notlike 'HKCU:*'){return $false}
  if(-not(ContaElevadaDivergente)){return $false}
  if(-not $script:hkcuAvisado){
    $script:hkcuAvisado=$true
    Aviso (Msg 'conta de administrador diferente da conta da sessao: itens HKCU recusados (iriam para o perfil do administrador, nao para o seu); rode elevando a sua propria conta' 'administrator account different from the session account: HKCU items refused (they would go to the administrator profile, not yours); run it elevating your own account' 'cuenta de administrador distinta de la cuenta de la sesion: elementos HKCU rechazados (irian al perfil del administrador, no al tuyo); ejecutalo elevando tu propia cuenta')
  }
  return $true
}
# Conta elevada divergente (UAC com outro admin): avisar ja no inicio,
# porque backup e cache do perfil vao para o administrador, nao para
# a sessao (sem tentar resolver pelo ProfileList: risco de errar perfil).
if(ContaElevadaDivergente){$script:hkcuAvisado=$true; Aviso "conta de administrador diferente da conta da sessao: o backup vai para o perfil do administrador ($([Environment]::GetFolderPath('ApplicationData'))\winposchet), nao para o seu, e itens HKCU/cache do seu perfil sao recusados/pulados; o Desfazer rodado pela sua conta nao vai encontrar esse backup; rode elevando a sua propria conta"}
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
$pastaBk=Join-Path ([Environment]::GetFolderPath('ApplicationData')) 'winposchet'
$arqBk=Join-Path $pastaBk 'backup-gpedit.json'
if(-not [Environment]::GetFolderPath('ApplicationData')){Write-Host (Msg 'ERRO: pasta AppData nao encontrada. Nada foi aplicado.' 'ERROR: AppData folder not found. Nothing was applied.' 'ERROR: carpeta AppData no encontrada. Nada se aplico.') -ForegroundColor Red; exit 1}
# Lock entre processos do conferir-criar backup ate o fim: outro
# bloco 1/Desfazer ao mesmo tempo espera (120s) ou falha fechado.
try{AdquirirLockBackup}catch{Write-Host "ERRO: $($_.Exception.Message). Nada foi aplicado." -ForegroundColor Red; exit 1}
try{$existeBk=ExisteArquivo $arqBk}catch{Write-Host "ERRO: nao consegui conferir o backup existente ($($_.Exception.Message)). Nada foi aplicado." -ForegroundColor Red; LiberarLockBackup; exit 1}
if($existeBk){
  $erroBk=ValidarBackupGpedit $arqBk $p
  if($erroBk){Write-Host "ERRO: o backup existente esta invalido ($erroBk). Nada foi aplicado, para nao perder o estado original. Corrija ou renomeie $arqBk e tente de novo." -ForegroundColor Red; LiberarLockBackup; exit 1}
  Nota (Msg "Backup original preservado em $arqBk (nao sobrescrito)." "Original backup preserved in $arqBk (not overwritten)." "Copia original preservada en $arqBk (no sobrescrita).")
} else {
  try{
    $bk=@()
    foreach($i in $p){
      $e=$false; $v=$null; $chaveReg=$null
      # Leitura que falha NAO vira "nao existia": so a ausencia da
      # chave conta como nao existia; qualquer outro erro aborta.
      try{$chaveReg=Get-Item $i[0] -ErrorAction Stop}
      catch [System.Management.Automation.ItemNotFoundException]{$chaveReg=$null}
      if($chaveReg -and ($chaveReg.GetValueNames() -contains $i[1])){
        if($chaveReg.GetValueKind($i[1]).ToString() -ne 'DWord'){throw "valor atual de $($i[0])\$($i[1]) nao e DWord; nao aplico para nao perder o original"}
        $e=$true; $v=$chaveReg.GetValue($i[1])
        if($v -isnot [int] -and $v -isnot [long]){throw "valor atual de $($i[0])\$($i[1]) nao e DWord numerico; nao aplico para nao perder o original"}
      }
      $bk+=[pscustomobject]@{Caminho=$i[0];Nome=$i[1];Descricao="$($i[0])\$($i[1])";Existia=$e;ValorAnterior=$v;ValorNovo=$i[2]}
    }
    # Valida EM MEMORIA antes de gravar: backup novo invalido nao
    # chega ao disco (antes gravava e so depois validava, travando
    # retry e Desfazer com o arquivo invalido persistido).
    $erroMemoria=ValidarItensGpedit @($bk) $p
    if($erroMemoria){throw "backup em memoria nao validou antes de gravar: $erroMemoria"}
    $jsonBk=ConvertTo-Json -InputObject @($bk) -Depth 4
    try{GravarAtomico $arqBk $jsonBk $false}
    catch{
      # Se um backup valido apareceu no meio do caminho, ele e o
      # original preservado; qualquer outra coisa e erro.
      $erroConcorrente=$null
      try{if(ExisteArquivo $arqBk){$erroConcorrente=ValidarBackupGpedit $arqBk $p}else{$erroConcorrente='nao existe'}}
      catch{$erroConcorrente=$_.Exception.Message}
      if($erroConcorrente){throw}
      Nota (Msg "Backup original preservado em $arqBk (nao sobrescrito)." "Original backup preserved in $arqBk (not overwritten)." "Copia original preservada en $arqBk (no sobrescrita).")
    }
  }catch{Write-Host "ERRO ao gravar o backup: $($_.Exception.Message). Nada foi aplicado." -ForegroundColor Red; LiberarLockBackup; exit 1}
  $erroBk=ValidarBackupGpedit $arqBk $p
  if($erroBk){Write-Host "ERRO: o backup gravado nao validou ($erroBk). Nada foi aplicado." -ForegroundColor Red; LiberarLockBackup; exit 1}
  Write-Host (Msg "Backup original gravado e validado em $arqBk" "Original backup saved and validated in $arqBk" "Copia original guardada y validada en $arqBk") -ForegroundColor Green
}
$ok=0; foreach($i in $p){if($i[0] -like 'HKCU:*' -and (ContaElevadaDivergente)){Aviso "conta de administrador diferente da sessao: politica HKCU $($i[1]) recusada (iria para o perfil do administrador)"; continue}; try{if(-not(Test-Path $i[0])){New-Item $i[0] -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $i[0] -Name $i[1] -Value $i[2] -PropertyType DWord -Force -ErrorAction Stop|Out-Null; $chaveReg=Get-Item $i[0] -ErrorAction Stop; if($chaveReg.GetValueKind($i[1]).ToString() -eq 'DWord' -and $chaveReg.GetValue($i[1]) -eq $i[2]){$ok++} else {Falha "$($i[0])\$($i[1]) nao ficou $($i[2])"}}catch{Falha "$($i[0])\$($i[1]) : $($_.Exception.Message)"}}
Write-Host (Msg "Politicas conferidas: $ok de $($p.Count)." "Policies verified: $ok of $($p.Count)." "Politicas verificadas: $ok de $($p.Count).")
# Efeito por edicao: gravado nao quer dizer valendo (item 12).
try{
  $edicao=(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop).EditionID
  if($edicao -notmatch 'Enterprise|Education|IoT'){
    Aviso "AllowTelemetry=0 gravado sem efeito completo nesta edicao ($edicao): Home/Pro tem minimo Basic (1); so Enterprise/Education aceitam Security (0)"
  }
  if($edicao -match '^Core'){
    Aviso "ConnectedSearchPrivacy gravado sem efeito garantido nesta edicao ($edicao): politica de pesquisa sem suporte completo no Home"
  }
}catch{}
$gp=RodarGpupdateComTimeout 120
if($gp -ne 0){Falha "gpupdate /force (retorno $gp)"}
LiberarLockBackup
Fim (Msg "OK: $ok de $($p.Count). Backup em $arqBk. Reinicie o PC para valer tudo." "OK: $ok of $($p.Count). Backup in $arqBk. Restart the PC for everything to take effect." "OK: $ok de $($p.Count). Copia en $arqBk. Reinicie la PC para que todo surta efecto.")
