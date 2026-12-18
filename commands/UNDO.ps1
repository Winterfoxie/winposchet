<#
  Desfaz as otimizacoes usando os backups JSON gerados ao aplicar:
    %AppData%\winposchet\backup-gpedit.json  (bloco 1, as 51 politicas)
    %AppData%\winposchet\blocks-backup.json  (blocos 2 a 8)
  Uso (PowerShell como Admin):
    powershell -ExecutionPolicy Bypass -File .\desfazer-otimizacao-gpedit.ps1
    powershell -ExecutionPolicy Bypass -File .\desfazer-otimizacao-gpedit.ps1 -Backup C:\caminho\backup-gpedit.json
  Valores que nao existiam antes sao removidos; os que existiam voltam
  ao valor anterior. Os backups moram em pasta editavel sem admin, por
  isso sao validados inteiros contra a lista do que os blocos podem
  tocar ANTES de mexer em qualquer valor; item fora da lista reprova o
  arquivo inteiro e nada e alterado. Cada item e conferido depois de
  gravar/remover e qualquer falha sai com codigo 1. Itens marcados
  como [nota] nao tem volta automatica (ex.: cache de shader apagado,
  netsh global) e sao so avisados, nunca dados como restaurados.
  Com sucesso (sem falhas e sem item restauravel nao restaurado)
  os backups do caminho padrao sao consumidos (apagados), para um
  Desfazer antigo nao ser reaplicado depois; backup passado por
  parametro e mantido. Notas e itens sem volta automatica
  documentados (cache de shader, plano criado, adaptador que nao
  existia, servico Boot/System, tarefa Running, RemoteRegistry,
  NoAutoUpdate ligado) sao mostrados e NAO seguram o backup nem o
  codigo de saida para sempre: tudo restauravel restaurado = 0.
  Item restauravel nao restaurado mantem o backup e sai com 2.
  -Idioma pt|en|es escolhe o idioma do resumo (padrao: config/pt).
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param([string]$Backup,[string]$BackupBlocos,[string]$Idioma)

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
$script:falhas=@(); $script:avisos=@(); $script:avisosSemVolta=0; $script:itemSemVolta=$false; $script:planoRestauradoGuid=$null; $script:planosEnergiaValores=@{}
function Falha($m){$m=TraduzirLog $m; $script:falhas+=$m; Write-Host "$(Msg 'FALHA' 'FAILED' 'FALLO'): $m" -ForegroundColor Red}
function Aviso($m){$m=TraduzirLog $m; $script:avisos+=$m; Write-Host "$(Msg 'AVISO' 'WARNING' 'AVISO'): $m" -ForegroundColor Yellow}
function Nota($m){$m=TraduzirLog $m; Write-Host "$(Msg 'NOTA' 'NOTE' 'NOTA'): $m" -ForegroundColor Cyan}
# Aviso de item sem volta automatica documentado: conta separado
# para o fim distinguir "so restou sem-volta" (consome o backup,
# exit 0) de aviso de item restauravel nao restaurado (mantem, 2).
function AvisoSemVolta($m){$script:avisosSemVolta++; Aviso $m}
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
$script:exeSc=Join-Path $script:sys32 'sc.exe'
function ExigirAdminScript{
  $principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
  if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){
    Write-Host (Msg 'ERRO: abra o PowerShell como Administrador e rode de novo. Nada foi aplicado.' 'ERROR: open PowerShell as Administrator and run again. Nothing was applied.' 'ERROR: abra PowerShell como Administrador y ejecute de nuevo. No se aplico nada.') -ForegroundColor Red
    exit 1
  }
}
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

# As 51 politicas do bloco 1: o backup gpedit so vale com
# exatamente estes caminho+nome.
$script:politicasGpeditEsperadas=@(
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection','AllowTelemetry'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','AITEnable'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','DisableEngine'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','DisablePCA'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','DisableInventory'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','DisableSwitchBack'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat','DisableStepsRecorder'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent','DisableCloudOptimizedContent'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent','DisableConsumerAccountStateContent'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent','DisableSoftLanding'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent','DisableWindowsConsumerFeatures'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Speech','AllowSpeechModelUpdate'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer','DisableGraphRecentItems'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI','DisableClickToDo'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI','DisableSettingsAgent'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\PushToInstall','DisablePushToInstall'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors','DisableWindowsLocationProvider'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\FindMyDevice','AllowFindMyDevice'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore','AutoDownload'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\MicrosoftEdge\TabPreloader','PreventTabPreloading'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\MicrosoftEdge\Main','AllowPrelaunch'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Edge','StartupBoostEnabled'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Edge','BackgroundModeEnabled'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','AlwaysUseAutoLangDetection'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','AllowSearchToUseLocation'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','AllowCloudSearch'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','EnableDynamicContentInWSB'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','AllowCortana'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search','ConnectedSearchPrivacy'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy','LetAppsAccessUserMovementInBackground'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy','LetAppsRunInBackground'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting','Disabled'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting','LoggingDisabled'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync','DisableSettingSync'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync','DisableSettingSyncUserOverride'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Dsh','AllowNewsAndInterests'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Dsh','DisableWidgetsOnLockScreen'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Dsh','DisableWidgetsBoard'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU','NoAutoUpdate'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU','AUOptions'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU','ScheduledInstallDay'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU','ScheduledInstallTime'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU','ScheduledInstallEveryWeek'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate','UpdateNotificationLevel'),
  @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer','NoRecentDocsHistory'),
  @('HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer','NoRecentDocsHistory'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo','DisabledByGroupPolicy'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System','UploadUserActivities'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System','AllowCrossDeviceClipboard'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System','PublishUserActivities'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System','EnableActivityFeed')
)
# Caminho+nome que os blocos 2 a 8 alteram no registro.
$script:paresRegistroPermitidos=@(
  @('HKCU:\Control Panel\Desktop','MenuShowDelay'),
  @('HKCU:\Control Panel\Keyboard','InitialKeyboardIndicators'),
  @('HKCU:\Control Panel\Keyboard','KeyboardDelay'),
  @('HKCU:\Control Panel\Keyboard','KeyboardSpeed'),
  @('HKCU:\Control Panel\Mouse','MouseSensitivity'),
  @('HKCU:\Control Panel\Mouse','MouseSpeed'),
  @('HKCU:\Control Panel\Mouse','MouseThreshold1'),
  @('HKCU:\Control Panel\Mouse','MouseThreshold2'),
  @('HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32','(Default)'),
  @('HKCU:\Software\Microsoft\Clipboard','CloudClipboardAutomaticUpload'),
  @('HKCU:\Software\Microsoft\Clipboard','EnableCloudClipboard'),
  @('HKCU:\Software\Microsoft\Clipboard','EnableClipboardHistory'),
  @('HKCU:\Software\Microsoft\GameBar','AllowAutoGameMode'),
  @('HKCU:\Software\Microsoft\GameBar','AutoGameModeEnabled'),
  @('HKCU:\Software\Microsoft\InputPersonalization','RestrictImplicitInkCollection'),
  @('HKCU:\Software\Microsoft\InputPersonalization','RestrictImplicitTextCollection'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo','Enabled'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager','SoftLandingEnabled'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager','SubscribedContent-338387Enabled'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager','SubscribedContent-338388Enabled'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager','SubscribedContent-338389Enabled'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager','SubscribedContent-353694Enabled'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager','SubscribedContent-353696Enabled'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager','SystemPaneSuggestionsEnabled'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer','ShowFrequent'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer','ShowRecent'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced','HideFileExt'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced','LaunchTo'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced','ShowCopilotButton'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced','ShowTaskViewButton'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced','Start_TrackProgs'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced','TaskbarEndTask'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize','StartupDelayInMSec'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings','NOC_GLOBAL_SETTING_ALLOW_TOASTS_ABOVE_LOCK'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy','TailoredExperiencesWithDiagnosticsDataEnabled'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Search','BingSearchEnabled'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Search','SearchboxTaskbarMode'),
  @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize','EnableTransparency'),
  @('HKCU:\System\GameConfigStore','GameDVR_Enabled'),
  @('HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile','NetworkThrottlingIndex'),
  @('HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile','SystemResponsiveness'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Edge','EdgeShoppingAssistantEnabled'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Edge','HideFirstRunExperience'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Edge','HubsSidebarEnabled'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Edge','PersonalizationReportingEnabled'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Edge','ShowRecommendationsEnabled'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Edge','SleepingTabsEnabled'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Edge','SleepingTabsTimeout'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization','DODownloadMode'),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR','AllowGameDVR'),
  @('HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem','LongPathsEnabled'),
  @('HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers','HwSchMode')
)
# --- Backup dos blocos 2 a 8: validacao contra o que os blocos tocam ---
# O arquivo mora em %APPDATA% (editavel sem admin) e este script roda
# como admin: sem esta lista, um backup adulterado viraria escrita em
# qualquer chave do registro. So caminho+nome que os blocos 2 a 8
# realmente alteram (mais os padroes com GUID: interfaces TCP, hubs
# USB e ajustes de energia) pode ser restaurado.
$script:regPermitidos=@{}
foreach($par in $script:paresRegistroPermitidos){
  $script:regPermitidos["$($par[0])|$($par[1])".ToLowerInvariant()]=$true
}
function RegistroPermitido($caminho,$nome){
  if($script:regPermitidos.ContainsKey("$caminho|$nome".ToLowerInvariant())){return $true}
  $guid='[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'
  if($nome -in 'TcpAckFrequency','TCPNoDelay' -and
     $caminho -match "^HKLM:\\SYSTEM\\CurrentControlSet\\Services\\Tcpip\\Parameters\\Interfaces\\\{$guid\}$"){return $true}
  if($nome -eq 'PnPCapabilities' -and
     $caminho -match '^HKLM:\\SYSTEM\\CurrentControlSet\\Control\\Class\\\{36fc9e60-c465-11cf-8056-444553540000\}\\\d{4}$'){return $true}
  # PowerSchemes: so os pares subgrupo/ajuste que os blocos usam
  # (USB, PCI Express, Wi-Fi, core parking). O GUID do plano pode
  # ser qualquer plano ativo, mas ajuste fora da lista nao entra.
  if($nome -in 'ACSettingIndex','DCSettingIndex' -and
     $caminho -match "^HKLM:\\SYSTEM\\CurrentControlSet\\Control\\Power\\User\\PowerSchemes\\$guid\\($guid)\\($guid)$" -and
     "$($Matches[1])|$($Matches[2])".ToLowerInvariant() -in @(
       '2a737441-1930-4402-8d77-b2bebba308a3|48e6b7a6-50f5-4782-a5d4-53bb8f07e226',
       'ee12f906-d277-404b-b6da-e5fa1a576df5|ee446679-9670-4f37-a904-25a47f60e96f',
       '19cbb8fa-5279-450e-9fac-8a3d5fedd0c1|12bbebe6-58d6-4636-9177-51f6469d0960',
       '54533251-82be-4824-96c1-47b60b740e00|ea062031-0e34-4ff1-9b6d-eb1059334028')){return $true}
  return $false
}
function AdaptadorNomeValido($nome){
  # Sem curingas (* ? [ ]): -Name/-InterfaceAlias tratam o nome como
  # padrao e um adaptador chamado "Wi*" casaria com varios.
  return ($nome -is [string] -and $nome.Length -ge 1 -and $nome.Length -le 128 -and
          $nome -eq $nome.Trim() -and $nome -notmatch '["'';|*?\[\]]' -and
          $nome -notmatch '[\x00-\x1F\x7F]')
}
function ServidoresDnsValidos($texto,$v6){
  if($texto -isnot [string]){return $false}
  if($texto.Trim() -eq ''){return $true}
  $partes=@($texto.Split(','))
  if($partes.Count -gt 8){return $false}
  $vistos=@{}
  foreach($parte in $partes){
    $p=$parte.Trim()
    if($vistos.ContainsKey($p.ToLowerInvariant())){return $false}
    $vistos[$p.ToLowerInvariant()]=$true
    if($v6){
      $ip=$null
      if($p.Contains('%') -or -not $p.Contains(':') -or
         -not [Net.IPAddress]::TryParse($p,[ref]$ip) -or
         $ip.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetworkV6){return $false}
    } else {
      $octetos=@($p.Split('.'))
      if($octetos.Count -ne 4){return $false}
      foreach($octeto in $octetos){
        if($octeto -notmatch '^\d{1,3}$'){return $false}
        if($octeto.Length -gt 1 -and $octeto.StartsWith('0')){return $false}
        if([int]$octeto -gt 255){return $false}
      }
    }
  }
  return $true
}
function CamposBackupOk($props,$obrigatorios,$opcionais){
  foreach($req in $obrigatorios){if($props -notcontains $req){return $false}}
  foreach($campo in $props){if($campo -notin $obrigatorios -and $campo -notin $opcionais){return $false}}
  return $true
}
function ChaveConteudoBk($i){
  switch($i.Tipo){
    'Registro'{return "registro|$($i.Caminho)|$($i.Nome)".ToLowerInvariant()}
    'Servico'{return "servico|$($i.Nome)".ToLowerInvariant()}
    'Tarefa'{return "tarefa|$($i.Caminho)".ToLowerInvariant()}
    'PlanoEnergia'{return 'planoenergia'}
    'AdaptadorProp'{return "adaptadorprop|$($i.Adaptador)|$($i.Keyword)".ToLowerInvariant()}
    'Dns'{return "dns|$($i.Adaptador)".ToLowerInvariant()}
    'Nota'{return "nota|$($i.Chave)".ToLowerInvariant()}
    'AdaptadorEnergia'{return "adaptadorenergia|$($i.Adaptador)".ToLowerInvariant()}
    'TcpGlobal'{return "tcpglobal|$($i.Chave)".ToLowerInvariant()}
    default{return ([string]$i.Tipo).ToLowerInvariant()}
  }
}
# Validacao dura de um item do blocks-backup.json: a mesma que o
# Desfazer faz antes de restaurar. Item fora da lista do que os blocos
# 2 a 8 tocam, campo a mais/a menos, tipo errado ou Chave que nao bate
# com o conteudo reprova o arquivo inteiro.
# $legado=$true so ao CARREGAR backup antigo: item RemoteRegistry
# gravado por versao anterior e tolerado na leitura (para nao travar
# o arquivo inteiro), mas nunca e gravado de novo nem restaurado.
function ValidarItemBk($i,$legado=$false){
  if($null -eq $i -or $i -is [string] -or $i -is [ValueType] -or $i -is [array]){return 'item nao e um objeto'}
  $props=@($i.PSObject.Properties.Name)
  if($props -notcontains 'Chave' -or $props -notcontains 'Tipo'){return 'item sem Chave/Tipo'}
  if($i.Chave -isnot [string] -or $i.Chave.Length -lt 1 -or $i.Chave.Length -gt 512 -or
     $i.Chave -match '[\x00-\x1F\x7F]'){return 'Chave invalida'}
  if($i.Tipo -isnot [string]){return 'Tipo invalido'}
  $chaveEsperada=$null
  switch($i.Tipo){
    'Registro'{
      if(-not(CamposBackupOk $props @('Chave','Tipo','Caminho','Nome','Existia','ValorAnterior','TipoValor') @('ChaveExistia'))){return 'Registro com campos errados'}
      if($i.Caminho -isnot [string] -or $i.Nome -isnot [string] -or $i.Nome.Length -lt 1 -or $i.Nome.Length -gt 255){return 'Registro sem Caminho/Nome'}
      if(-not(RegistroPermitido $i.Caminho $i.Nome)){return "Registro fora da lista permitida: $($i.Caminho)\$($i.Nome)"}
      if($i.Existia -isnot [bool]){return "Existia nao e true/false em $($i.Caminho)\$($i.Nome)"}
      if(($props -contains 'ChaveExistia') -and $i.ChaveExistia -isnot [bool]){return "ChaveExistia nao e true/false em $($i.Caminho)\$($i.Nome)"}
      if($i.TipoValor -notin 'DWord','String','ExpandString','MultiString','QWord','Binary'){return "TipoValor invalido em $($i.Caminho)\$($i.Nome)"}
      if(-not $i.Existia -and $i.TipoValor -ne 'DWord'){return "TipoValor sem Existia em $($i.Caminho)\$($i.Nome)"}
      $v=$i.ValorAnterior
      if(-not $i.Existia){
        if($null -ne $v){return "ValorAnterior presente com Existia=false em $($i.Caminho)\$($i.Nome)"}
      } else {
        switch($i.TipoValor){
          'DWord'{ if(($v -isnot [int] -and $v -isnot [long]) -or [long]$v -lt -2147483648 -or [long]$v -gt 4294967295){return "ValorAnterior DWord invalido em $($i.Caminho)\$($i.Nome)"} }
          'QWord'{ if($v -isnot [int] -and $v -isnot [long]){return "ValorAnterior QWord invalido em $($i.Caminho)\$($i.Nome)"} }
          {$_ -in 'String','ExpandString'}{ if($v -isnot [string] -or $v.Length -gt 8192 -or $v -match '[\x00-\x1F\x7F]'){return "ValorAnterior texto invalido em $($i.Caminho)\$($i.Nome)"} }
          'MultiString'{ if($v -isnot [array] -or @($v).Count -gt 128){return "ValorAnterior MultiString invalido em $($i.Caminho)\$($i.Nome)"}; foreach($linha in @($v)){if($linha -isnot [string] -or $linha.Length -gt 4096 -or $linha -match '[\x00-\x1F\x7F]'){return "ValorAnterior MultiString invalido em $($i.Caminho)\$($i.Nome)"}} }
          'Binary'{ if($v -isnot [array] -or @($v).Count -gt 8192){return "ValorAnterior Binary invalido em $($i.Caminho)\$($i.Nome)"}; foreach($b in @($v)){if(($b -isnot [int] -and $b -isnot [long] -and $b -isnot [byte]) -or [long]$b -lt 0 -or [long]$b -gt 255){return "ValorAnterior Binary invalido em $($i.Caminho)\$($i.Nome)"}} }
        }
      }
      # ValorAnterior DWord: faixa total int32/uint32 aceita (sem
      # faixa plausivel). Original recem-lido fora da faixa antiga
      # (booleano >1, LaunchTo, negativo) nunca aplicava e travava
      # bloco/retry/Desfazer para sempre. O caminho+nome continua
      # na allowlist e restaurar um DWORD conhecido e risco baixo;
      # plantio pela mesma conta ja podia gravar esse valor direto.
      if($i.Caminho -match '\\InprocServer32$' -and $i.Existia){
        # InprocServer32 e caminho de DLL que o Explorer carrega:
        # so vazio (menu classico) ou a DLL conhecida do sistema.
        # Qualquer outro caminho no backup e plantio de DLL.
        if($i.TipoValor -notin 'String','ExpandString' -or
           ($v -ne '' -and $v -notmatch '^(%SystemRoot%|%windir%|[A-Za-z]:\\Windows)\\System32\\Windows\.UI\.FileExplorer\.dll$')){
          return "InprocServer32 com DLL nao conhecida do sistema: $v"
        }
      }
      $chaveEsperada="reg|$($i.Caminho)|$($i.Nome)"
    }
    'Servico'{
      if(-not(CamposBackupOk $props @('Chave','Tipo','Nome','StartType','Status') @('DelayedAutostart','Dependentes'))){return 'Servico com campos errados'}
      # RemoteRegistry fora da lista: backup plantado nao pode
      # religar o registro remoto. Item antigo dele so passa na
      # leitura legada e e tratado como sem volta no Desfazer.
      if($i.Nome -eq 'RemoteRegistry' -and -not $legado){return 'Servico RemoteRegistry nao e aceito no backup (nunca restaurado/religado)'}
      if($i.Nome -notin 'DiagTrack','dmwappushservice','SysMain','MapsBroker','Fax','RetailDemo' -and -not($legado -and $i.Nome -eq 'RemoteRegistry')){return "Servico fora da lista permitida: $($i.Nome)"}
      if($i.StartType -notin 'Boot','System','Automatic','AutomaticDelayedStart','Manual','Disabled'){return "StartType invalido em $($i.Nome)"}
      if($i.Status -notin 'Running','Stopped','Paused','StartPending','StopPending','ContinuePending','PausePending'){return "Status invalido em $($i.Nome)"}
      if(($props -contains 'DelayedAutostart') -and $null -ne $i.DelayedAutostart -and $i.DelayedAutostart -isnot [bool]){return "DelayedAutostart nao e true/false em $($i.Nome)"}
      if(($props -contains 'Dependentes') -and $null -ne $i.Dependentes){
        if($i.Dependentes -isnot [array] -or @($i.Dependentes).Count -gt 16){return "Dependentes invalido em $($i.Nome)"}
        foreach($depBk in @($i.Dependentes)){
          if($depBk -notin 'DiagTrack','dmwappushservice','SysMain','MapsBroker','Fax','RetailDemo'){return "Dependente fora da lista permitida: $depBk"}
        }
      }
      $chaveEsperada="servico|$($i.Nome)"
    }
    'Tarefa'{
      if(-not(CamposBackupOk $props @('Chave','Tipo','Caminho','Estado') @())){return 'Tarefa com campos errados'}
      if($i.Caminho -notin '\Microsoft\Windows\Customer Experience Improvement Program\Consolidator','\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip','\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser','\Microsoft\Windows\Application Experience\ProgramDataUpdater','\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector'){return "Tarefa fora da lista permitida: $($i.Caminho)"}
      if($i.Estado -notin 'Ready','Disabled','Running','Queued','Unknown'){return "Estado invalido em $($i.Caminho)"}
      $chaveEsperada="tarefa|$($i.Caminho)"
    }
    'PlanoEnergia'{
      if(-not(CamposBackupOk $props @('Chave','Tipo','Guid') @())){return 'PlanoEnergia com campos errados'}
      if($i.Guid -isnot [string] -or $i.Guid -notmatch '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'){return 'Guid do plano de energia invalido'}
      $chaveEsperada='energia-plano'
    }
    'AdaptadorProp'{
      if(-not(CamposBackupOk $props @('Chave','Tipo','Adaptador','Keyword','Existia','ValorAnterior') @('InterfaceGuid'))){return 'AdaptadorProp com campos errados'}
      if(-not(AdaptadorNomeValido $i.Adaptador)){return 'Adaptador invalido'}
      if(($props -contains 'InterfaceGuid') -and $null -ne $i.InterfaceGuid -and
         ($i.InterfaceGuid -isnot [string] -or $i.InterfaceGuid -notmatch '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')){return 'InterfaceGuid invalido'}
      if($i.Keyword -notin '*PacketCoalescing','RoamAggressiveness','PreferredBandType','*PreferredBand','*MIMOPowerSaveMode','*InterruptModeration','*LsoV2IPv4','*LsoV2IPv6'){return "Keyword fora da lista permitida: $($i.Keyword)"}
      if($i.Existia -isnot [bool]){return "Existia nao e true/false em $($i.Keyword)"}
      if($i.Existia -and ($i.ValorAnterior -isnot [string] -or $i.ValorAnterior.Length -gt 128 -or $i.ValorAnterior -notmatch '^\d+(,\d+)*$')){return "ValorAnterior invalido em $($i.Keyword)"}
      if($i.Existia){foreach($parte in $i.ValorAnterior.Split(',')){if([long]$parte -gt 4294967295){return "ValorAnterior fora da faixa uint32 em $($i.Keyword)"}}}
      if(-not $i.Existia -and $null -ne $i.ValorAnterior){return "ValorAnterior presente com Existia=false em $($i.Keyword)"}
      $chaveEsperada="adaptador|$($i.Adaptador)|$($i.Keyword)"
    }
    'Dns'{
      if(-not(CamposBackupOk $props @('Chave','Tipo','Adaptador','Servidores') @('ServidoresV6','InterfaceGuid'))){return 'Dns com campos errados'}
      if(-not(AdaptadorNomeValido $i.Adaptador)){return 'Adaptador invalido'}
      if(($props -contains 'InterfaceGuid') -and $null -ne $i.InterfaceGuid -and
         ($i.InterfaceGuid -isnot [string] -or $i.InterfaceGuid -notmatch '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')){return 'InterfaceGuid invalido'}
      if(-not(ServidoresDnsValidos $i.Servidores $false)){return "Servidores DNS IPv4 invalidos para $($i.Adaptador)"}
      if($props -contains 'ServidoresV6' -and -not(ServidoresDnsValidos $i.ServidoresV6 $true)){return "Servidores DNS IPv6 invalidos para $($i.Adaptador)"}
      $chaveEsperada="dns|$($i.Adaptador)"
    }
    {$_ -in 'MmAgent','Pagefile'}{
      if(-not(CamposBackupOk $props @('Chave','Tipo','ValorAnterior') @())){return "$($i.Tipo) com campos errados"}
      if($i.ValorAnterior -isnot [bool]){return "ValorAnterior nao e true/false em $($i.Tipo)"}
      $chaveEsperada=if($i.Tipo -eq 'MmAgent'){'mmagent-compressao'}else{'pagefile-automatico'}
    }
    'ReservedStorage'{
      if(-not(CamposBackupOk $props @('Chave','Tipo','ValorAnterior') @())){return 'ReservedStorage com campos errados'}
      if($i.ValorAnterior -notin 'Enabled','Disabled'){return 'ValorAnterior invalido em ReservedStorage'}
      $chaveEsperada='reserved-storage'
    }
    'Nota'{
      if(-not(CamposBackupOk $props @('Chave','Tipo','Texto') @())){return 'Nota com campos errados'}
      if($i.Chave -notin 'nota|energia-adaptador','nota|tcp-global-bloco5','nota|tcp-global-bloco6','nota|cache-shader-bloco8','nota|plano-alto-desempenho'){return "Nota fora da lista permitida: $($i.Chave)"}
      if($i.Texto -isnot [string] -or $i.Texto.Length -lt 1 -or $i.Texto.Length -gt 2000 -or $i.Texto -match '[\x00-\x1F\x7F]'){return 'Nota invalida'}
      $chaveEsperada=$i.Chave
    }
    'AdaptadorEnergia'{
      if(-not(CamposBackupOk $props @('Chave','Tipo','Adaptador','InterfaceGuid','WakeOnMagicPacket','WakeOnPattern','DeviceSleepOnDisconnect','AllowComputerToTurnOffDevice') @('SelectiveSuspend'))){return 'AdaptadorEnergia com campos errados'}
      if(-not(AdaptadorNomeValido $i.Adaptador)){return 'Adaptador invalido'}
      if($i.InterfaceGuid -isnot [string] -or $i.InterfaceGuid -notmatch '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'){return 'InterfaceGuid invalido'}
      foreach($campoEnergia in 'WakeOnMagicPacket','WakeOnPattern','DeviceSleepOnDisconnect','SelectiveSuspend'){
        if(($props -contains $campoEnergia) -and $null -ne $i.$campoEnergia -and $i.$campoEnergia -notin 'Enabled','Disabled'){return "$campoEnergia invalido em AdaptadorEnergia"}
      }
      if($null -ne $i.AllowComputerToTurnOffDevice -and $i.AllowComputerToTurnOffDevice -isnot [bool]){return 'AllowComputerToTurnOffDevice invalido'}
      $chaveEsperada="adaptador-energia|$($i.Adaptador)"
    }
    'TcpGlobal'{
      if(-not(CamposBackupOk $props @('Chave','Tipo','AutoTuning','Rss','Ecn','Timestamps') @())){return 'TcpGlobal com campos errados'}
      if($i.Chave -notin 'tcp-global-bloco5','tcp-global-bloco6'){return "TcpGlobal fora da lista permitida: $($i.Chave)"}
      if($null -ne $i.AutoTuning -and $i.AutoTuning -notin 'disabled','highlyrestricted','restricted','normal','experimental'){return 'AutoTuning invalido'}
      foreach($campoTcp in 'Rss','Ecn','Timestamps'){
        if($null -ne $i.$campoTcp -and $i.$campoTcp -notin 'enabled','disabled'){return "$campoTcp invalido em TcpGlobal"}
      }
      if($i.Chave -eq 'tcp-global-bloco5' -and ($null -eq $i.AutoTuning -or $null -eq $i.Rss -or $null -ne $i.Ecn -or $null -ne $i.Timestamps)){return 'TcpGlobal bloco5 com campos errados'}
      if($i.Chave -eq 'tcp-global-bloco6' -and ($null -eq $i.Ecn -or $null -eq $i.Timestamps -or $null -ne $i.AutoTuning -or $null -ne $i.Rss)){return 'TcpGlobal bloco6 com campos errados'}
      $chaveEsperada=$i.Chave
    }
    default{ return "Tipo desconhecido: $($i.Tipo)" }
  }
  if($i.Chave.ToLowerInvariant() -ne $chaveEsperada.ToLowerInvariant()){return "Chave nao bate com o conteudo: $($i.Chave)"}
  return $null
}

# Le o netsh tcp global de forma estruturada (rotulos PT/EN/ES):
# devolve AutoTuning/Rss/Ecn/Timestamps normalizados ou $null por
# campo nao reconhecido, para backup restauravel sem nota solta.
function LerTcpGlobal{
  $saida=@(& $script:exeNetsh interface tcp show global)
  if($LASTEXITCODE -ne 0){return $null}
  $resultado=@{AutoTuning=$null;Rss=$null;Ecn=$null;Timestamps=$null}
  foreach($linha in $saida){
    if($linha -notmatch '^\s*([^:]+):\s*(.+?)\s*$'){continue}
    $rotulo=$Matches[1]; $valorBruto=$Matches[2].ToLowerInvariant().Trim()
    $valor=switch($valorBruto){
      {$_ -in 'enabled','habilitado','ativado'}{'enabled'}
      {$_ -in 'disabled','desabilitado','desativado','deshabilitado'}{'disabled'}
      {$_ -eq 'normal'}{'normal'}
      {$_ -in 'restricted','restrito','restringido'}{'restricted'}
      {$_ -in 'highlyrestricted','altamente restrito','muy restringido'}{'highlyrestricted'}
      {$_ -eq 'experimental'}{'experimental'}
      default{$null}
    }
    if($null -eq $valor){continue}
    if($rotulo -match 'Auto-Tuning|Autoajuste|ajuste autom'){$resultado.AutoTuning=$valor}
    elseif($rotulo -match 'Receive-Side Scaling|Dimensionamento|Escalado|RSS'){$resultado.Rss=$valor}
    elseif($rotulo -match 'ECN'){$resultado.Ecn=$valor}
    elseif($rotulo -match 'RFC 1323|Timestamps|Carimbos|Marcas de tiempo|Sellos de tiempo'){$resultado.Timestamps=$valor}
  }
  return $resultado
}
function ValidarBackupBlocos($arq){
  # Leitura unica: $script:itensBlocos e o conteudo validado, sem reler.
  $script:itensBlocos=@()
  try{
    if(-not(ExisteArquivo $arq)){return 'arquivo nao existe'}
    $parsed=LerJsonSeguro $arq
    if($parsed -isnot [array]){return 'a raiz nao e uma lista'}
    $itens=@($parsed)
    if($itens.Count -eq 0){
      # [] antigo/plantado: nada a restaurar, nao trava para sempre.
      Nota (Msg 'backup dos blocos vazio ([]) tratado como sem itens.' 'empty block backup ([]) treated as no items.' 'backup de bloques vacio ([]) tratado como sin elementos.')
      $script:itensBlocos=@(); return $null
    }
    if($itens.Count -gt 500){return 'itens demais'}
    $vistos=@{}; $vistosConteudo=@{}
    foreach($i in $itens){
      $erroItem=ValidarItemBk $i $true
      if($erroItem){return $erroItem}
      $chave=$i.Chave.ToLowerInvariant()
      if($vistos.ContainsKey($chave)){return "item duplicado: $($i.Chave)"}
      $vistos[$chave]=$true
      # Dedup de conteudo: mesmo alvo com Chave diferente tambem reprova.
      $conteudo=ChaveConteudoBk $i
      if($vistosConteudo.ContainsKey($conteudo)){return "conteudo duplicado no backup: $conteudo"}
      $vistosConteudo[$conteudo]=$true
    }
    $script:itensBlocos=$itens
    return $null
  }catch{return $_.Exception.Message}
}
# Mesma leitura do bloco 8, para conferir o DISM na volta.
function EstadoReservedStorage{
  $saida=(& $script:exeDism /Online /Get-ReservedStorageState) -join ' '
  if($LASTEXITCODE -ne 0){return $null}
  if($saida -match 'disabled|deshabilitado|desabilitado|desativado'){return 'Disabled'}
  if($saida -match 'enabled|habilitado|ativado'){return 'Enabled'}
  return $null
}
function RestaurarItemBloco{
  [CmdletBinding(SupportsShouldProcess=$true)]
  param($i)
  switch($i.Tipo){
    'Registro'{
      $desc="$($i.Caminho)\$($i.Nome)"
      if($i.Caminho -like 'HKCU:*' -and (ContaElevadaDivergente)){
        Aviso "conta de administrador diferente da sessao: $desc nao restaurado (iria para o perfil do administrador); backup mantido"
        $script:itemNaoRestaurado=$true; return
      }
      if($i.Caminho -match 'PowerSchemes\\([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})\\'){
        $script:teveEnergia=$true
        $script:planosEnergiaValores[$Matches[1].ToLowerInvariant()]=$true
      }
      if($i.Existia){
        $valor=$i.ValorAnterior
        if($i.TipoValor -eq 'DWord' -and [long]$valor -gt 2147483647){
          $valor=[BitConverter]::ToInt32([BitConverter]::GetBytes([uint32]$valor),0)
        } elseif($i.TipoValor -eq 'Binary'){ $valor=[byte[]]@($valor|ForEach-Object{[byte]$_}) }
        elseif($i.TipoValor -eq 'MultiString'){ $valor=[string[]]@($valor) }
        elseif($i.TipoValor -eq 'QWord'){ $valor=[long]$valor }
        elseif($i.TipoValor -eq 'DWord'){ $valor=[int]$valor }
        if($PSCmdlet.ShouldProcess($desc,"Restaurar = $($i.ValorAnterior)")){
          if(-not(Test-Path $i.Caminho)){New-Item -Path $i.Caminho -Force -ErrorAction Stop|Out-Null}
          New-ItemProperty -Path $i.Caminho -Name $i.Nome -Value $valor -PropertyType $i.TipoValor -Force -ErrorAction Stop|Out-Null
          $chaveReg=Get-Item $i.Caminho -ErrorAction Stop
          $nomeKind=if($i.Nome -eq '(Default)'){''}else{$i.Nome}
          if($chaveReg.GetValueKind($nomeKind).ToString() -ne $i.TipoValor){throw 'tipo do valor nao conferiu depois de gravar'}
          # ExpandString conferido sem expandir: %VAR% preservado.
          $lido=$chaveReg.GetValue($nomeKind,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
          $confere=if($i.TipoValor -in 'Binary','MultiString'){ (@($lido) -join ',') -eq (@($i.ValorAnterior) -join ',') } elseif($i.TipoValor -in 'String','ExpandString'){ $lido -ceq $valor } else { $lido -eq $valor }
          if(-not $confere){throw 'valor nao conferiu depois de gravar'}
          Write-Host "[restaurado] $desc = $($i.ValorAnterior)"
        } else { Write-Host "[simulacao] restauraria $desc = $($i.ValorAnterior)"; $script:simulados++ }
      } else {
        if($PSCmdlet.ShouldProcess($desc,'Remover valor')){
          $chaveReg=$null
          try{$chaveReg=Get-Item $i.Caminho -ErrorAction Stop}
          catch [System.Management.Automation.ItemNotFoundException]{$chaveReg=$null}
          if($chaveReg){Remove-ItemProperty -Path $i.Caminho -Name $i.Nome -ErrorAction SilentlyContinue}
          $nomeKind=if($i.Nome -eq '(Default)'){''}else{$i.Nome}
          $restou=$false
          try{$restou=(Get-Item $i.Caminho -ErrorAction Stop).GetValueNames() -contains $nomeKind}
          catch [System.Management.Automation.ItemNotFoundException]{$restou=$false}
          if($restou){throw 'valor continua existindo depois de remover'}
          # Menu classico: se a chave InprocServer32 foi criada pelo
          # bloco e ficou vazia, ela sai junto (volta ao original).
          if($i.Caminho -match '\\InprocServer32$' -and
             (@($i.PSObject.Properties.Name) -contains 'ChaveExistia') -and -not $i.ChaveExistia){
            try{
              $chaveVazia=Get-Item $i.Caminho -ErrorAction Stop
              if($chaveVazia.GetValueNames().Count -eq 0 -and $chaveVazia.GetSubKeyNames().Count -eq 0){
                Remove-Item $i.Caminho -Force -ErrorAction Stop
                Write-Host "[removido]   chave vazia $($i.Caminho) (criada pelo bloco)"
              }
            }catch [System.Management.Automation.ItemNotFoundException]{}
          }
          Write-Host "[removido]   $desc"
        } else { Write-Host "[simulacao] removeria $desc"; $script:simulados++ }
      }
    }
    'Servico'{
      if($i.Nome -eq 'RemoteRegistry'){
        AvisoSemVolta (Msg 'servico RemoteRegistry do backup antigo NAO foi restaurado/religado (seguranca); se quiser, ajuste manualmente nos Servicos. Item sem volta automatica.' 'RemoteRegistry service from the old backup was NOT restored/restarted (safety); if you want it, set it manually in Services. No-automatic-rollback item.' 'el servicio RemoteRegistry del backup antiguo NO fue restaurado/reiniciado (seguridad); si lo quieres, ajustalo manualmente en Servicios. Elemento sin vuelta automatica.')
        $script:itemNaoRestaurado=$true; $script:itemSemVolta=$true; return
      }
      $svc=Get-Service $i.Nome -ErrorAction SilentlyContinue
      if(-not $svc){AvisoSemVolta "servico $($i.Nome) nao existe mais; nada a restaurar"; $script:itemNaoRestaurado=$true; $script:itemSemVolta=$true; return}
      if($PSCmdlet.ShouldProcess($i.Nome,"StartType=$($i.StartType), Status=$($i.Status)")){
        $delayedDesejado=$null
        if((@($i.PSObject.Properties.Name) -contains 'DelayedAutostart') -and $null -ne $i.DelayedAutostart){
          $delayedDesejado=[bool]$i.DelayedAutostart
        }
        if($i.StartType -eq 'AutomaticDelayedStart'){$delayedDesejado=$true}
        if($i.StartType -in 'Automatic','AutomaticDelayedStart'){
          # Set-Service nao sabe delayed-auto: sc.exe config.
          $modoSc=if($delayedDesejado){'delayed-auto'}else{'auto'}
          & $script:exeSc config $i.Nome 'start=' $modoSc | Out-Null
          if($LASTEXITCODE -ne 0){throw "sc config start= $modoSc (codigo $LASTEXITCODE)"}
          $startEsperado=if($delayedDesejado){'AutomaticDelayedStart'}else{'Automatic'}
          if((Get-Service $i.Nome -ErrorAction Stop).StartType -ne $startEsperado){throw 'StartType nao conferiu'}
          $chaveSvc=Get-Item "HKLM:\SYSTEM\CurrentControlSet\Services\$($i.Nome)" -ErrorAction Stop
          $delayedAtual=(($chaveSvc.GetValueNames() -contains 'DelayedAutostart') -and
                         ([int]$chaveSvc.GetValue('DelayedAutostart') -ne 0))
          if([bool]$delayedAtual -ne [bool]$delayedDesejado){throw 'DelayedAutostart nao conferiu'}
        } elseif($i.StartType -in 'Manual','Disabled'){
          Set-Service $i.Nome -StartupType $i.StartType -ErrorAction Stop
          if((Get-Service $i.Nome -ErrorAction Stop).StartType -ne $i.StartType){throw 'StartType nao conferiu'}
        } else { AvisoSemVolta "servico $($i.Nome): StartType $($i.StartType) nao da para restaurar automaticamente"; $script:itemNaoRestaurado=$true; $script:itemSemVolta=$true }
        if($i.Status -eq 'Running'){ Start-Service $i.Nome -ErrorAction Stop }
        elseif($i.Status -eq 'Stopped'){ Stop-Service $i.Nome -Force -ErrorAction Stop }
        else{ AvisoSemVolta "servico $($i.Nome): status $($i.Status) nao da para restaurar automaticamente"; $script:itemNaoRestaurado=$true; $script:itemSemVolta=$true }
        $statusAtual=(Get-Service $i.Nome -ErrorAction Stop).Status
        if($i.Status -in 'Running','Stopped' -and $statusAtual -ne $i.Status){throw "servico ficou $statusAtual"}
        if($i.Status -eq 'Running' -and (@($i.PSObject.Properties.Name) -contains 'Dependentes') -and $i.Dependentes){
          foreach($dep in @($i.Dependentes)){
            try{
              Start-Service $dep -ErrorAction Stop
              (Get-Service $dep -ErrorAction Stop).WaitForStatus('Running',[TimeSpan]::FromSeconds(15))
            }catch{
              Aviso "dependente $dep de $($i.Nome) nao religou: $($_.Exception.Message)"
              $script:itemNaoRestaurado=$true
            }
          }
        }
        if(-not $script:itemNaoRestaurado){Write-Host "[restaurado] servico $($i.Nome): $($i.StartType)/$($i.Status)"}
      } else { Write-Host "[simulacao] restauraria servico $($i.Nome)"; $script:simulados++ }
    }
    'Tarefa'{
      $nomeT=($i.Caminho -split '\\')[-1]
      $pastaT=$i.Caminho.Substring(0,$i.Caminho.Length-$nomeT.Length)
      if($PSCmdlet.ShouldProcess($i.Caminho,"Estado=$($i.Estado)")){
        if($i.Estado -eq 'Disabled'){ Disable-ScheduledTask -TaskName $nomeT -TaskPath $pastaT -ErrorAction Stop|Out-Null }
        else{ Enable-ScheduledTask -TaskName $nomeT -TaskPath $pastaT -ErrorAction Stop|Out-Null }
        $estado=(Get-ScheduledTask -TaskName $nomeT -TaskPath $pastaT -ErrorAction Stop).State
        if(($i.Estado -eq 'Disabled') -ne ($estado -eq 'Disabled')){throw "tarefa ficou $estado"}
        if($i.Estado -notin 'Ready','Disabled'){AvisoSemVolta "tarefa $($i.Caminho): estado $($i.Estado) nao da para restaurar automaticamente (ficou $estado)"; $script:itemNaoRestaurado=$true; $script:itemSemVolta=$true}
        else{Write-Host "[restaurado] tarefa $($i.Caminho): $estado"}
      } else { Write-Host "[simulacao] restauraria tarefa $($i.Caminho)"; $script:simulados++ }
    }
    'PlanoEnergia'{
      $script:teveEnergia=$true
      if($PSCmdlet.ShouldProcess('plano de energia',"Ativar $($i.Guid)")){
        & $script:exePowercfg /setactive $i.Guid | Out-Null
        if($LASTEXITCODE -ne 0){
          # Plano original apagado: fallback declarado para o
          # Equilibrado conhecido, em vez de Falha eterna. Se o
          # plano existe mas nao ativou, e falha restauravel.
          $planosLista=(& $script:exePowercfg /list) -join ' '
          if($planosLista -match [regex]::Escape($i.Guid)){throw "powercfg /setactive (codigo $LASTEXITCODE)"}
          $guidEquilibrado='381b4222-f694-41f0-9685-ff5bb260df2e'
          & $script:exePowercfg /setactive $guidEquilibrado | Out-Null
          if($LASTEXITCODE -ne 0){throw "powercfg /setactive do plano original e do Equilibrado (codigo $LASTEXITCODE)"}
          if(((& $script:exePowercfg /getactivescheme) -join ' ') -notmatch [regex]::Escape($guidEquilibrado)){throw 'plano Equilibrado (fallback) nao ficou ativo'}
          $script:planoRestauradoGuid=$guidEquilibrado
          AvisoSemVolta (Msg "plano de energia original $($i.Guid) nao existe mais (apagado); ativei o Equilibrado ($guidEquilibrado) como fallback declarado" "original power plan $($i.Guid) no longer exists (deleted); activated Balanced ($guidEquilibrado) as the declared fallback" "el plan de energia original $($i.Guid) ya no existe (eliminado); active Equilibrado ($guidEquilibrado) como alternativa declarada")
          $script:itemNaoRestaurado=$true; $script:itemSemVolta=$true
        } else {
          if(((& $script:exePowercfg /getactivescheme) -join ' ') -notmatch [regex]::Escape($i.Guid)){throw 'plano nao ficou ativo'}
          $script:planoRestauradoGuid=$i.Guid.ToLowerInvariant()
          Write-Host "[restaurado] plano de energia $($i.Guid)"
        }
      } else { Write-Host "[simulacao] ativaria o plano $($i.Guid)"; $script:simulados++ }
    }
    'AdaptadorProp'{
      if(-not $i.Existia){
        AvisoSemVolta "propriedade $($i.Keyword) de $($i.Adaptador) nao existia antes e nao da para remover a propriedade gravada pelo bloco: valor atual mantido, item sem volta automatica"
        $script:itemNaoRestaurado=$true; $script:itemSemVolta=$true; return
      }
      if((@($i.PSObject.Properties.Name) -contains 'InterfaceGuid') -and $i.InterfaceGuid){
        $guidAtualProp=(Get-NetAdapter -Name $i.Adaptador -ErrorAction Stop).InterfaceGuid.ToString().Trim('{}')
        if($guidAtualProp.ToLowerInvariant() -ne $i.InterfaceGuid.ToLowerInvariant()){
          Aviso "adaptador $($i.Adaptador) mudou de InterfaceGuid desde o backup: propriedade $($i.Keyword) nao restaurada"
          $script:itemNaoRestaurado=$true; return
        }
      }
      if($PSCmdlet.ShouldProcess("$($i.Adaptador) $($i.Keyword)","Restaurar = $($i.ValorAnterior)")){
        $valores=@($i.ValorAnterior.Split(',')|ForEach-Object{if([long]$_ -gt 2147483647){[uint32]$_}else{[int]$_}}) 
        Set-NetAdapterAdvancedProperty -Name $i.Adaptador -RegistryKeyword $i.Keyword -RegistryValue $valores -ErrorAction Stop
        $lido=(Get-NetAdapterAdvancedProperty -Name $i.Adaptador -RegistryKeyword $i.Keyword -ErrorAction Stop).RegistryValue
        if((@($lido) -join ',') -ne $i.ValorAnterior){throw 'propriedade nao conferiu depois de gravar'}
        Write-Host "[restaurado] $($i.Adaptador) $($i.Keyword) = $($i.ValorAnterior)"
      } else { Write-Host "[simulacao] restauraria $($i.Adaptador) $($i.Keyword)"; $script:simulados++ }
    }
    'Dns'{
      if($PSCmdlet.ShouldProcess($i.Adaptador,"DNS IPv4 = $($i.Servidores)")){
        # DNS manual mora no NameServer do registro (Tcpip/Tcpip6);
        # ServerAddresses mistura DHCP e nao serve para conferir.
        $guid=(Get-NetAdapter -Name $i.Adaptador -ErrorAction Stop).InterfaceGuid.ToString().Trim('{}')
        if((@($i.PSObject.Properties.Name) -contains 'InterfaceGuid') -and $i.InterfaceGuid -and
           $guid.ToLowerInvariant() -ne $i.InterfaceGuid.ToLowerInvariant()){
          Aviso "adaptador $($i.Adaptador) mudou de InterfaceGuid desde o backup: DNS nao restaurado"
          $script:itemNaoRestaurado=$true; return
        }
        $chaveV4="HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\{$guid}"
        $chaveV6="HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces\{$guid}"
        function LerNameServer($chave){
          if(-not(Test-Path $chave)){return ''}
          $v=[string](Get-ItemProperty $chave -ErrorAction Stop).NameServer
          return (@($v -split '[, ]+' | Where-Object{$_}) -join ',')
        }
        $temV6=@($i.PSObject.Properties.Name) -contains 'ServidoresV6'
        $v4=$i.Servidores.Trim()
        $v6=if($temV6){$i.ServidoresV6.Trim()}else{$null}
        if($v4 -eq '' -or ($temV6 -and $v6 -eq '')){
          # ResetServerAddresses volta os DOIS ao DHCP: sem guardar o
          # IPv6, restaurar DHCP no IPv4 apagava o IPv6 manual. Backup
          # antigo sem ServidoresV6: preserva o IPv6 manual de agora.
          $v6Preservar=if($temV6){$v6}else{LerNameServer $chaveV6}
          Set-DnsClientServerAddress -InterfaceAlias $i.Adaptador -ResetServerAddresses -ErrorAction Stop
          if($v4 -ne ''){Set-DnsClientServerAddress -InterfaceAlias $i.Adaptador -ServerAddresses @($v4.Split(',')) -ErrorAction Stop}
          if($v6Preservar -ne ''){Set-DnsClientServerAddress -InterfaceAlias $i.Adaptador -ServerAddresses @($v6Preservar.Split(',')) -ErrorAction Stop}
          $v6=$v6Preservar
        } else {
          Set-DnsClientServerAddress -InterfaceAlias $i.Adaptador -ServerAddresses @($v4.Split(',')) -ErrorAction Stop
          if($temV6 -and $v6 -ne ''){Set-DnsClientServerAddress -InterfaceAlias $i.Adaptador -ServerAddresses @($v6.Split(',')) -ErrorAction Stop}
        }
        if((LerNameServer $chaveV4) -ne $v4){throw 'DNS IPv4 manual nao conferiu depois de gravar'}
        if($null -ne $v6 -and (LerNameServer $chaveV6) -ne $v6){throw 'DNS IPv6 manual nao conferiu depois de gravar'}
        Write-Host "[restaurado] DNS de $($i.Adaptador): IPv4 $(if($v4){$v4}else{'automatico (DHCP)'}), IPv6 $(if($null -eq $v6){'nao mexido (backup antigo)'}elseif($v6){$v6}else{'automatico (DHCP)'})"
      } else { Write-Host "[simulacao] restauraria DNS de $($i.Adaptador)"; $script:simulados++ }
    }
    'MmAgent'{
      if($PSCmdlet.ShouldProcess('compressao de memoria',"ValorAnterior=$($i.ValorAnterior)")){
        if($i.ValorAnterior){Enable-MMAgent -MemoryCompression -ErrorAction Stop}
        else{Disable-MMAgent -MemoryCompression -ErrorAction Stop}
        if([bool](Get-MMAgent -ErrorAction Stop).MemoryCompression -ne $i.ValorAnterior){throw 'compressao de memoria nao conferiu'}
        Write-Host "[restaurado] compressao de memoria: $($i.ValorAnterior)"
      } else { Write-Host (Msg '[simulacao] restauraria compressao de memoria' '[simulation] would restore memory compression' '[simulacion] restauraria la compresion de memoria'); $script:simulados++ }
    }
    'Pagefile'{
      if($PSCmdlet.ShouldProcess('arquivo de paginacao',"Automatico=$($i.ValorAnterior)")){
        $cs=Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
        $cs|Set-CimInstance -Property @{AutomaticManagedPagefile=[bool]$i.ValorAnterior} -ErrorAction Stop
        if([bool](Get-CimInstance Win32_ComputerSystem -ErrorAction Stop).AutomaticManagedPagefile -ne $i.ValorAnterior){throw 'arquivo de paginacao nao conferiu'}
        Write-Host "[restaurado] arquivo de paginacao automatico: $($i.ValorAnterior)"
      } else { Write-Host (Msg '[simulacao] restauraria arquivo de paginacao' '[simulation] would restore the page file' '[simulacion] restauraria el archivo de paginacion'); $script:simulados++ }
    }
    'ReservedStorage'{
      if($PSCmdlet.ShouldProcess('espaco reservado',"Estado=$($i.ValorAnterior)")){
        & $script:exeDism /Online /Set-ReservedStorageState /State:$($i.ValorAnterior) | Out-Null
        if($LASTEXITCODE -eq 3010){Nota (Msg 'DISM pede reiniciar para o espaco reservado valer (3010)' 'DISM asks for a restart for reserved storage to take effect (3010)' 'DISM pide reiniciar para que el espacio reservado surta efecto (3010)')}
        elseif($LASTEXITCODE -ne 0){throw "DISM reserved storage (codigo $LASTEXITCODE)"}
        else{
          $estadoRsConf=EstadoReservedStorage
          if($estadoRsConf -ne $i.ValorAnterior){throw "espaco reservado nao conferiu $($i.ValorAnterior) depois do DISM (ficou $(if($estadoRsConf){$estadoRsConf}else{'ilegivel'}))"}
        }
        Write-Host "[restaurado] espaco reservado: $($i.ValorAnterior)"
      } else { Write-Host (Msg '[simulacao] restauraria espaco reservado' '[simulation] would restore reserved storage' '[simulacion] restauraria el espacio reservado'); $script:simulados++ }
    }
    'AdaptadorEnergia'{
      $adaptadorAtual=Get-NetAdapter -Name $i.Adaptador -ErrorAction Stop
      if($adaptadorAtual.InterfaceGuid.ToString().Trim('{}').ToLowerInvariant() -ne $i.InterfaceGuid.ToLowerInvariant()){
        Aviso "adaptador $($i.Adaptador) mudou de InterfaceGuid desde o backup: energia do adaptador nao restaurada"
        $script:itemNaoRestaurado=$true; return
      }
      # Item todo-nulo: nada foi guardado, nada a restaurar; nao contar
      # como restaurado (senao o backup e consumido como se tivesse voltado).
      $temValorEnergia=$null -ne $i.AllowComputerToTurnOffDevice
      foreach($campoEnergia in 'WakeOnMagicPacket','WakeOnPattern','DeviceSleepOnDisconnect','SelectiveSuspend'){
        if((@($i.PSObject.Properties.Name) -contains $campoEnergia) -and $null -ne $i.$campoEnergia){$temValorEnergia=$true}
      }
      if(-not $temValorEnergia){
        AvisoSemVolta "energia do adaptador $($i.Adaptador): backup sem nenhum valor (todos nulos), nada a restaurar; item sem volta automatica"
        $script:itemNaoRestaurado=$true; $script:itemSemVolta=$true; return
      }
      # Misto nulo+valor (backup de versao que desligava tudo):
      # campo nulo pode ter sido desligado sem captura; restaura o
      # capturado e declara o resto sem volta (consome o backup).
      $camposNulosEnergia=@()
      foreach($campoEnergia in 'WakeOnMagicPacket','WakeOnPattern','DeviceSleepOnDisconnect','SelectiveSuspend'){
        if((@($i.PSObject.Properties.Name) -notcontains $campoEnergia) -or $null -eq $i.$campoEnergia){$camposNulosEnergia+=$campoEnergia}
      }
      if($null -eq $i.AllowComputerToTurnOffDevice){$camposNulosEnergia+='AllowComputerToTurnOffDevice'}
      if($camposNulosEnergia.Count -gt 0){
        AvisoSemVolta "energia do adaptador $($i.Adaptador): campo(s) sem captura no backup ($($camposNulosEnergia -join ', ')) nao voltam automaticamente; ajuste manualmente no Gerenciador de Dispositivos se precisar. Item parcial sem volta."
        $script:itemSemVolta=$true
      }
      if($PSCmdlet.ShouldProcess($i.Adaptador,'Restaurar energia do adaptador')){
        foreach($campoEnergia in 'WakeOnMagicPacket','WakeOnPattern','DeviceSleepOnDisconnect','SelectiveSuspend'){
          if((@($i.PSObject.Properties.Name) -notcontains $campoEnergia) -or $null -eq $i.$campoEnergia){continue}
          $paramsEnergia=@{$campoEnergia=$true}
          try{
            if($i.$campoEnergia -eq 'Enabled'){
              Enable-NetAdapterPowerManagement -Name $i.Adaptador @paramsEnergia -ErrorAction Stop
            } else {
              Disable-NetAdapterPowerManagement -Name $i.Adaptador @paramsEnergia -ErrorAction Stop
            }
          }catch{
            Aviso "energia do adaptador: $campoEnergia nao restaurado ($($_.Exception.Message))"
            $script:itemNaoRestaurado=$true
          }
        }
        if($null -ne $i.AllowComputerToTurnOffDevice){
          try{
            $pnpId=[string]$adaptadorAtual.PnPDeviceID
            if(-not $pnpId){throw 'adaptador sem PnPDeviceID'}
            $devEnable=Get-CimInstance -Namespace root/wmi -ClassName MSPower_DeviceEnable -ErrorAction Stop|Where-Object{$_.InstanceName -like "$pnpId*"}|Select-Object -First 1
            if(-not $devEnable){throw 'MSPower_DeviceEnable nao encontrado'}
            $devEnable|Set-CimInstance -Property @{Enable=[bool]$i.AllowComputerToTurnOffDevice} -ErrorAction Stop
            $confEnable=Get-CimInstance -Namespace root/wmi -ClassName MSPower_DeviceEnable -ErrorAction Stop|Where-Object{$_.InstanceName -like "$pnpId*"}|Select-Object -First 1
            if([bool]$confEnable.Enable -ne [bool]$i.AllowComputerToTurnOffDevice){throw 'AllowComputerToTurnOffDevice nao conferiu'}
          }catch{
            Aviso "AllowComputerToTurnOffDevice de $($i.Adaptador) nao restaurado: $($_.Exception.Message)"
            $script:itemNaoRestaurado=$true
          }
        }
        try{
          $pmAtual=Get-NetAdapterPowerManagement -Name $i.Adaptador -ErrorAction Stop
          foreach($campoEnergia in 'WakeOnMagicPacket','WakeOnPattern','DeviceSleepOnDisconnect','SelectiveSuspend'){
            if($null -ne $i.$campoEnergia -and [string]$pmAtual.$campoEnergia -ne $i.$campoEnergia){
              Aviso "energia do adaptador: $campoEnergia ficou $($pmAtual.$campoEnergia), esperado $($i.$campoEnergia)"
              $script:itemNaoRestaurado=$true
            }
          }
        }catch{
          Aviso "nao consegui conferir a energia do adaptador $($i.Adaptador): $($_.Exception.Message)"
          $script:itemNaoRestaurado=$true
        }
        if($camposNulosEnergia.Count -gt 0){$script:itemNaoRestaurado=$true}
        if(-not $script:itemNaoRestaurado){Write-Host "[restaurado] energia do adaptador $($i.Adaptador)"}
      } else { Write-Host "[simulacao] restauraria energia do adaptador $($i.Adaptador)"; $script:simulados++ }
    }
    'TcpGlobal'{
      if($PSCmdlet.ShouldProcess($i.Chave,'Restaurar netsh tcp global')){
        if($i.Chave -eq 'tcp-global-bloco5'){
          & $script:exeNetsh interface tcp set global "autotuninglevel=$($i.AutoTuning)" "rss=$($i.Rss)" | Out-Null
        } else {
          & $script:exeNetsh interface tcp set global "ecncapability=$($i.Ecn)" "timestamps=$($i.Timestamps)" | Out-Null
        }
        if($LASTEXITCODE -ne 0){throw "netsh tcp global (codigo $LASTEXITCODE)"}
        $tcpAtual=LerTcpGlobal
        $tcpConfere=$tcpAtual -and (
          (($i.Chave -eq 'tcp-global-bloco5') -and $tcpAtual.AutoTuning -eq $i.AutoTuning -and $tcpAtual.Rss -eq $i.Rss) -or
          (($i.Chave -eq 'tcp-global-bloco6') -and $tcpAtual.Ecn -eq $i.Ecn -and $tcpAtual.Timestamps -eq $i.Timestamps))
        if(-not $tcpConfere){
          Aviso "netsh tcp global ($($i.Chave)) nao conferiu depois de restaurar"
          $script:itemNaoRestaurado=$true
        } else { Write-Host "[restaurado] netsh tcp global ($($i.Chave))" }
      } else { Write-Host "[simulacao] restauraria netsh tcp global ($($i.Chave))"; $script:simulados++ }
    }
    'Nota'{
      Write-Host "[nota] $($i.Texto)" -ForegroundColor Yellow
      $script:notas++
    }
  }
}

if(-not $WhatIfPreference){ExigirAdminScript}

$backupGpeditExplicito=[bool]$Backup
$backupBlocosExplicito=[bool]$BackupBlocos
if (-not $Backup) { $Backup = Join-Path ([Environment]::GetFolderPath('ApplicationData')) 'winposchet\backup-gpedit.json' }
if (-not $BackupBlocos) { $BackupBlocos = Join-Path ([Environment]::GetFolderPath('ApplicationData')) 'winposchet\blocks-backup.json' }
# Lock entre processos do ler-restaurar-consumir ate o fim: bloco
# aplicando ao mesmo tempo espera (120s) ou o Desfazer falha
# fechado sem mexer. Simulacao (-WhatIf) nao pega o lock.
if(-not $WhatIfPreference){
  try{AdquirirLockBackup}catch{Write-Host "ERRO: $($_.Exception.Message). Nada foi alterado." -ForegroundColor Red; exit 1}
}
try{$temGpedit = ExisteArquivo $Backup; $temBlocos = ExisteArquivo $BackupBlocos}
catch{Write-Host "ERRO: nao consegui conferir os backups ($($_.Exception.Message)). Nada foi alterado." -ForegroundColor Red; LiberarLockBackup; exit 1}
if ($backupGpeditExplicito -and -not $temGpedit) {
    Write-Host "ERRO: backup nao encontrado em $Backup." -ForegroundColor Red; LiberarLockBackup; exit 1
}
if ($backupBlocosExplicito -and -not $temBlocos) {
    Write-Host "ERRO: backup dos blocos nao encontrado em $BackupBlocos." -ForegroundColor Red; LiberarLockBackup; exit 1
}
if (-not $temGpedit -and -not $temBlocos) {
    Write-Host "ERRO: nenhum backup encontrado ($Backup nem $BackupBlocos). Aplique algum bloco antes de desfazer." -ForegroundColor Red; LiberarLockBackup; exit 1
}
# Valida os dois arquivos inteiros antes de mexer em qualquer valor.
$itens=@()
if ($temGpedit) {
    $erroBk = ValidarBackupGpedit $Backup $script:politicasGpeditEsperadas
    if ($erroBk) { Write-Host "ERRO: backup gpedit invalido ($erroBk). Nada foi alterado." -ForegroundColor Red; LiberarLockBackup; exit 1 }
    # Mesmo conteudo ja validado, sem reler o arquivo.
    $itens = @($script:itensGpeditValidados)
    if($itens.Count -ne $script:politicasGpeditEsperadas.Count){Write-Host (Msg 'ERRO: backup gpedit validado inconsistente. Nada foi alterado.' 'ERROR: validated gpedit backup is inconsistent. Nothing was changed.' 'ERROR: el backup de gpedit validado es inconsistente. Nada se cambio.') -ForegroundColor Red; LiberarLockBackup; exit 1}
    Write-Host "Restaurando gpedit de: $Backup"
}
$script:itensBlocos=@()
if ($temBlocos) {
    $erroBlocos = ValidarBackupBlocos $BackupBlocos
    if ($erroBlocos) { Write-Host "ERRO: backup dos blocos invalido ($erroBlocos). Nada foi alterado." -ForegroundColor Red; LiberarLockBackup; exit 1 }
    Write-Host "Restaurando blocos 2 a 8 de: $BackupBlocos"
}

# Lista o que vai ser restaurado ANTES de mexer (DNS com os valores):
# a confirmacao na tela do winposchet mostra o mesmo; aqui fica no log.
if($script:itensBlocos.Count -gt 0){
  Write-Host (Msg 'Itens do backup dos blocos que serao restaurados:' 'Block backup items that will be restored:' 'Elementos de la copia de bloques que se restauraran:')
  foreach($itemLista in $script:itensBlocos){
    switch($itemLista.Tipo){
      'Dns'{Write-Host "  [dns] $($itemLista.Adaptador): IPv4 $(if($itemLista.Servidores){$itemLista.Servidores}else{'automatico (DHCP)'})$(if(@($itemLista.PSObject.Properties.Name) -contains 'ServidoresV6'){", IPv6 $(if($itemLista.ServidoresV6){$itemLista.ServidoresV6}else{'automatico (DHCP)'})"})"}
      'Servico'{Write-Host "  [servico] $($itemLista.Nome): $($itemLista.StartType)/$($itemLista.Status)$(if($itemLista.Nome -eq 'RemoteRegistry'){' (NAO sera restaurado)'})"}
      'Registro'{Write-Host "  [registro] $($itemLista.Caminho)\$($itemLista.Nome) = $(if($itemLista.Existia){$itemLista.ValorAnterior}else{'(remover)'})"}
      'Nota'{Write-Host "  [nota sem volta] $($itemLista.Texto)"}
      default{Write-Host "  [$($itemLista.Tipo)] $($itemLista.Chave)"}
    }
  }
}
if($itens.Count -gt 0){Write-Host (Msg "Itens do backup gpedit que serao restaurados: $($itens.Count) politica(s)." "Gpedit backup items that will be restored: $($itens.Count) policy(ies)." "Elementos de la copia gpedit que se restauraran: $($itens.Count) politica(s).")}
$ok = 0; $script:simulados = 0; $script:notas = 0; $script:naoRestaurados = 0; $script:naoRestauradosSemVolta = 0; $script:teveEnergia = $false
foreach ($i in $script:itensBlocos) {
    try {
        $antes=$script:simulados
        $script:itemNaoRestaurado=$false; $script:itemSemVolta=$false
        RestaurarItemBloco $i
        if ($script:itemNaoRestaurado) { $script:naoRestaurados++; if($script:itemSemVolta){$script:naoRestauradosSemVolta++} }
        elseif ($i.Tipo -ne 'Nota' -and $script:simulados -eq $antes) { $ok++ }
    } catch { Falha "blocos $($i.Chave) : $($_.Exception.Message)" }
}
foreach ($i in $itens) {
    # Descricao vem do arquivo: nao confia nela nem para exibir.
    $desc = "$($i.Caminho)\$($i.Nome)"
    try {
        if ($i.Caminho -like 'HKCU:*' -and (ContaElevadaDivergente)) {
            Aviso "conta de administrador diferente da sessao: $desc nao restaurado (iria para o perfil do administrador); backup mantido"
            $script:naoRestaurados++; continue
        }
        if ($i.Nome -eq 'NoAutoUpdate' -and $i.Existia -and [long]$i.ValorAnterior -ne 0) {
            AvisoSemVolta (Msg "DESTAQUE: o backup pede NoAutoUpdate=$($i.ValorAnterior) (Windows Update automatico DESLIGADO); nao restaurei esse valor por seguranca. Se era intencional, ajuste manualmente na Politica de Grupo. Item sem volta automatica." "HIGHLIGHT: the backup asks for NoAutoUpdate=$($i.ValorAnterior) (automatic Windows Update OFF); I did not restore that value for safety. If that was intentional, set it manually in Group Policy. No-automatic-rollback item." "DESTAQUE: el backup pide NoAutoUpdate=$($i.ValorAnterior) (Windows Update automatico DESACTIVADO); no restaure ese valor por seguridad. Si era intencional, ajustelo manualmente en la Politica de grupo. Elemento sin vuelta automatica.")
            $script:naoRestaurados++; $script:naoRestauradosSemVolta++; continue
        }
        if ($i.Existia) {
            $valor = if ([long]$i.ValorAnterior -gt 2147483647) {
                [BitConverter]::ToInt32([BitConverter]::GetBytes([uint32]$i.ValorAnterior), 0)
            } else { [int]$i.ValorAnterior }
            if ($PSCmdlet.ShouldProcess("$($i.Caminho)\$($i.Nome)", "Restaurar = $($i.ValorAnterior)")) {
                if (-not (Test-Path $i.Caminho)) { New-Item -Path $i.Caminho -Force -ErrorAction Stop | Out-Null }
                New-ItemProperty -Path $i.Caminho -Name $i.Nome -Value $valor -PropertyType DWord -Force -ErrorAction Stop | Out-Null
                if ((Get-ItemProperty $i.Caminho -ErrorAction Stop).($i.Nome) -ne $valor) { throw 'valor nao conferiu depois de gravar' }
                $ok++; Write-Host "[restaurado] $desc = $($i.ValorAnterior)"
            } else { $script:simulados++; Write-Host "[simulacao] restauraria $desc = $($i.ValorAnterior)" }
        } else {
            if ($PSCmdlet.ShouldProcess("$($i.Caminho)\$($i.Nome)", 'Remover valor')) {
                $chaveReg=$null
                try{$chaveReg=Get-Item $i.Caminho -ErrorAction Stop}
                catch [System.Management.Automation.ItemNotFoundException]{$chaveReg=$null}
                if ($chaveReg) { Remove-ItemProperty -Path $i.Caminho -Name $i.Nome -ErrorAction SilentlyContinue }
                $restou=$false
                try{$restou=(Get-Item $i.Caminho -ErrorAction Stop).GetValueNames() -contains $i.Nome}
                catch [System.Management.Automation.ItemNotFoundException]{$restou=$false}
                if ($restou) { throw 'valor continua existindo depois de remover' }
                $ok++; Write-Host "[removido]   $desc"
            } else { $script:simulados++; Write-Host "[simulacao] removeria $desc" }
        }
    } catch { Falha "$desc : $($_.Exception.Message)" }
}
$totalItens = $itens.Count + @($script:itensBlocos | Where-Object { $_.Tipo -ne 'Nota' }).Count
if ($WhatIfPreference -and $script:falhas.Count -eq 0) {
    Write-Host (Msg "Simulacao (-WhatIf): nada foi alterado. $($script:simulados) item(ns) seriam processados, $($script:naoRestaurados) nao restauravel(is), $($script:notas) nota(s) sem volta automatica." "Simulation (-WhatIf): nothing was changed. $($script:simulados) item(s) would be processed, $($script:naoRestaurados) not restorable, $($script:notas) note(s) with no automatic undo." "Simulacion (-WhatIf): nada se cambio. $($script:simulados) elemento(s) se procesarian, $($script:naoRestaurados) no restaurable(s), $($script:notas) nota(s) sin vuelta automatica.")
    exit 0
}
if ($script:teveEnergia -and -not $WhatIfPreference) {
    # Os valores AC/DC voltaram no GUID do plano dono deles; so
    # valem com esse plano ativo. Reativa o plano restaurado (ou o
    # unico dono dos valores, quando nao ha item PlanoEnergia) em
    # vez de reaplicar scheme_current cegamente; dono diferente do
    # ativo ganha Nota explicando que vale ao trocar de plano.
    $guidAtivoEnergia=$null
    $saidaAtivoEnergia=(& $script:exePowercfg /getactivescheme) -join ' '
    if($LASTEXITCODE -eq 0 -and $saidaAtivoEnergia -match '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'){$guidAtivoEnergia=$Matches[0].ToLowerInvariant()}
    $guidAlvoEnergia=$script:planoRestauradoGuid
    if(-not $guidAlvoEnergia -and $script:planosEnergiaValores.Count -eq 1){
        $guidAlvoEnergia=@($script:planosEnergiaValores.Keys)[0]
    }
    if($guidAlvoEnergia -and $guidAtivoEnergia -ne $guidAlvoEnergia){
        & $script:exePowercfg /setactive $guidAlvoEnergia | Out-Null
        if($LASTEXITCODE -ne 0){ Falha "powercfg /setactive $guidAlvoEnergia (plano dono dos valores restaurados) no fim do Desfazer (codigo $LASTEXITCODE)" }
        else{
            $guidAtivoEnergia=$guidAlvoEnergia
            Nota (Msg "plano de energia $guidAlvoEnergia reativado para os valores AC/DC restaurados valerem." "power plan $guidAlvoEnergia reactivated so the restored AC/DC values take effect." "plan de energia $guidAlvoEnergia reactivado para que los valores AC/DC restaurados surtan efecto.")
        }
    } else {
        & $script:exePowercfg /setactive scheme_current | Out-Null
        if ($LASTEXITCODE -ne 0) { Falha "powercfg /setactive scheme_current no fim do Desfazer (codigo $LASTEXITCODE)" }
    }
    foreach($guidValores in @($script:planosEnergiaValores.Keys)){
        if($guidAtivoEnergia -and $guidValores -ne $guidAtivoEnergia){
            Nota (Msg "valores AC/DC restaurados no plano $guidValores, que nao e o ativo ($guidAtivoEnergia): eles valem quando esse plano for ativado." "AC/DC values restored in plan $guidValores, which is not the active one ($guidAtivoEnergia): they take effect when that plan is activated." "valores AC/DC restaurados en el plan $guidValores, que no es el activo ($guidAtivoEnergia): surten efecto cuando ese plan se active.")
        }
    }
}
if ($temGpedit -and -not $WhatIfPreference) {
    $gp = RodarGpupdateComTimeout 120
    if ($gp -ne 0) { Falha "gpupdate /force (retorno $gp)" }
}
# Backup consumido apos desfazer: o arquivo padrao sai de cena para
# nao reaplicar um estado antigo depois. So item RESTAURAVEL nao
# restaurado (ou aviso fora dos sem-volta) mantem o backup para
# tentar de novo; notas/sem-volta ja mostrados nao seguram o
# backup nem o exit para sempre. Backup por parametro nunca apaga.
$naoRestauradosRestauraveis=$script:naoRestaurados-$script:naoRestauradosSemVolta
$consumiuBackup=$false
if (-not $WhatIfPreference -and $script:falhas.Count -eq 0 -and $naoRestauradosRestauraveis -eq 0 -and $script:avisos.Count -le $script:avisosSemVolta) {
    foreach($parBk in @(@($temGpedit,$backupGpeditExplicito,$Backup),@($temBlocos,$backupBlocosExplicito,$BackupBlocos))){
        if(-not $parBk[0]){continue}
        if($parBk[1]){Nota "backup explicito mantido em $($parBk[2]) (nao apagado)"; continue}
        try{
            $fiBk=Get-Item $parBk[2] -Force -ErrorAction Stop
            if($fiBk.Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'o backup virou um link'}
            Remove-Item $parBk[2] -Force -ErrorAction Stop
            if(ExisteArquivo $parBk[2]){throw 'o backup continua existindo'}
            $consumiuBackup=$true
            Nota (Msg "Backup consumido e removido: $($parBk[2])" "Backup consumed and removed: $($parBk[2])" "Copia consumida y eliminada: $($parBk[2])")
        }catch{Falha "restaurado, mas nao consegui remover o backup $($parBk[2]) ($($_.Exception.Message)); apague manualmente para nao reaplicar o estado antigo"}
    }
} elseif (-not $WhatIfPreference -and ($naoRestauradosRestauraveis -gt 0 -or $script:avisos.Count -gt $script:avisosSemVolta)) {
    Nota (Msg 'backup mantido: ha item(ns) restauravel(is) nao restaurado(s), para tentar de novo ou restaurar manualmente' 'backup kept: there are restorable item(s) not restored, to retry or restore manually' 'backup conservado: hay elemento(s) restaurable(s) no restaurado(s), para reintentar o restaurar manualmente')
}
if ($script:falhas.Count -gt 0) {
    Write-Host (Msg "Desfazer terminou com $($script:falhas.Count) falha(s): $ok de $totalItens item(ns) ok, $($script:naoRestaurados) nao restaurado(s). Veja as linhas FALHA acima." "Undo finished with $($script:falhas.Count) failure(s): $ok of $totalItens item(s) ok, $($script:naoRestaurados) not restored. See the FAILED lines above." "Deshacer termino con $($script:falhas.Count) fallo(s): $ok de $totalItens elemento(s) ok, $($script:naoRestaurados) no restaurado(s). Vea las lineas FALLO arriba.") -ForegroundColor Red
    LiberarLockBackup; exit 1
}
if ($naoRestauradosRestauraveis -gt 0 -or $script:avisos.Count -gt $script:avisosSemVolta) {
    Write-Host (Msg "Desfazer terminou com $($script:avisos.Count) aviso(s): $ok de $totalItens item(ns) restaurado(s)/removido(s), $naoRestauradosRestauraveis restauravel(is) nao restaurado(s), $($script:naoRestauradosSemVolta) sem volta automatica, $($script:notas) nota(s) (veja acima). Backup mantido; reinicie o PC quando quiser." "Undo finished with $($script:avisos.Count) warning(s): $ok of $totalItens item(s) restored/removed, $naoRestauradosRestauraveis restorable not restored, $($script:naoRestauradosSemVolta) with no automatic rollback, $($script:notas) note(s) (see above). Backup kept; restart the PC when you like." "Deshacer termino con $($script:avisos.Count) aviso(s): $ok de $totalItens elemento(s) restaurado(s)/eliminado(s), $naoRestauradosRestauraveis restaurable(s) no restaurado(s), $($script:naoRestauradosSemVolta) sin vuelta automatica, $($script:notas) nota(s) (vea arriba). Backup conservado; reinicie la PC cuando quiera.") -ForegroundColor Yellow
    LiberarLockBackup; exit 2
}
if ($script:notas -gt 0 -or $script:naoRestauradosSemVolta -gt 0) {
    Write-Host (Msg "Pronto: $ok de $totalItens item(ns) restaurado(s)/removido(s); tudo restauravel foi restaurado. Restaram $($script:notas) nota(s) e $($script:naoRestauradosSemVolta) item(ns) sem volta automatica (veja acima)$(if($consumiuBackup){'; backup consumido, nao repete na proxima execucao'}). Reinicie o PC quando quiser." "Done: $ok of $totalItens item(s) restored/removed; everything restorable was restored. $($script:notas) note(s) and $($script:naoRestauradosSemVolta) item(s) with no automatic rollback remain (see above)$(if($consumiuBackup){'; backup consumed, it will not repeat next run'}). Restart the PC when you like." "Listo: $ok de $totalItens elemento(s) restaurado(s)/eliminado(s); todo lo restaurable fue restaurado. Quedan $($script:notas) nota(s) y $($script:naoRestauradosSemVolta) elemento(s) sin vuelta automatica (vea arriba)$(if($consumiuBackup){'; backup consumido, no se repite en la proxima ejecucion'}). Reinicie la PC cuando quiera.") -ForegroundColor Green
    LiberarLockBackup; exit 0
}
Write-Host (Msg "Pronto: $ok de $totalItens item(ns) restaurado(s)/removido(s). Reinicie o PC quando quiser para tudo voltar ao normal." "Done: $ok of $totalItens item(s) restored/removed. Restart the PC when you like for everything to go back to normal." "Listo: $ok de $totalItens elemento(s) restaurado(s)/eliminado(s). Reinicie la PC cuando quiera para que todo vuelva a la normalidad.") -ForegroundColor Green
LiberarLockBackup
