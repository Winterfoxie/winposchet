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
$script:propsOk=0; $script:nagle=0
function PropAdaptador($nome,$kw,$val,$silencioso=$false){
  # Item de backup criado NESTA chamada com Existia=false: se o Set
  # falhar, nada foi gravado e o item poluiria o backup como sem-volta
  # eterno no Desfazer; remover so esse item recem-criado (item que ja
  # existia no backup fica, mesmo com Existia=false).
  $chavePropBk="adaptador|$nome|$kw".ToLowerInvariant()
  $bkPropJaExistia=$false
  try{BkRecarregarSePreciso}catch{}
  try{$bkPropJaExistia=$null -ne $script:bkChaves -and $script:bkChaves.ContainsKey($chavePropBk)}catch{}
  try{BkAdaptadorProp $nome $kw}catch{if(-not $silencioso){Falha "propriedade $kw sem backup: $($_.Exception.Message); nao aplicada"}; return $false}
  $bkPropRecemCriadoSemExistia=$false
  if(-not $bkPropJaExistia){
    $itemPropBk=$script:bkItens|Where-Object{$_.Chave -eq $chavePropBk}|Select-Object -First 1
    if($itemPropBk -and -not $itemPropBk.Existia){$bkPropRecemCriadoSemExistia=$true}
  }
  try{
    Set-NetAdapterAdvancedProperty -Name $nome -RegistryKeyword $kw -RegistryValue $val -ErrorAction Stop
  }catch{
    if($bkPropRecemCriadoSemExistia){try{BkRemoverItem $chavePropBk}catch{if(-not $silencioso){Aviso "propriedade $kw nao aplicada e nao consegui remover o item de backup recem-criado: $($_.Exception.Message)"}}}
    if(-not $silencioso){Aviso "propriedade $kw nao aplicada (placa nao aceita)"}; return $false
  }
  # Set gravou: daqui em diante o backup fica (a propriedade pode ter
  # sido criada; sem-volta no Desfazer e a verdade, nao poluicao).
  try{
    $lido=(Get-NetAdapterAdvancedProperty -Name $nome -RegistryKeyword $kw -ErrorAction Stop).RegistryValue
    if(@($lido) -notcontains $val){if(-not $silencioso){Aviso "propriedade $kw nao conferiu depois de gravar (ficou $(@($lido) -join ','))"}; return $false}
    $script:propsOk++; return $true
  }catch{if(-not $silencioso){Aviso "propriedade $kw gravada, mas nao consegui conferir depois de gravar"}; return $false}
}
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
function Falha($m){
  # Original recem-lido fora do restauravel com seguranca: pula so
  # este item com Aviso (exit 2), sem mexer nele e sem derrubar o
  # bloco inteiro como Falha (exit 1). Quem chamou ja nao aplicou.
  if($m -match 'ORIGINAL-NAO-RESTAURAVEL:'){Aviso (($m.Replace('ORIGINAL-NAO-RESTAURAVEL:','valor original nao restauravel com seguranca:'))+' (item pulado, sem mexer nele)'); return}
  $m=TraduzirLog $m; $script:falhas+=$m; Write-Host "$(Msg 'FALHA' 'FAILED' 'FALLO'): $m" -ForegroundColor Red
}
function Aviso($m){$m=TraduzirLog $m; $script:avisos+=$m; Write-Host "$(Msg 'AVISO' 'WARNING' 'AVISO'): $m" -ForegroundColor Yellow}
function Nota($m){$m=TraduzirLog $m; Write-Host "$(Msg 'NOTA' 'NOTE' 'NOTA'): $m" -ForegroundColor Cyan}
function ChecarNativo($nome){if($LASTEXITCODE -ne 0){Falha "$nome (codigo $LASTEXITCODE)"}}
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
function Reg($p,$n,$v){if(RecusarHkcuOutraConta $p){return}; try{BkReg $p $n; if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}; New-ItemProperty $p -Name $n -Value $v -PropertyType DWord -Force -ErrorAction Stop|Out-Null; $chaveReg=Get-Item $p -ErrorAction Stop; if($chaveReg.GetValueKind($n).ToString() -ne 'DWord' -or $chaveReg.GetValue($n) -ne $v){Falha "$p\$n nao ficou $v"}}catch{Falha "$p\$n : $($_.Exception.Message)"}}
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
# Conta elevada divergente (UAC com outro admin): avisar ja no inicio,
# porque backup e cache do perfil vao para o administrador, nao para
# a sessao (sem tentar resolver pelo ProfileList: risco de errar perfil).
if(ContaElevadaDivergente){$script:hkcuAvisado=$true; Aviso "conta de administrador diferente da conta da sessao: o backup vai para o perfil do administrador ($([Environment]::GetFolderPath('ApplicationData'))\winposchet), nao para o seu, e itens HKCU/cache do seu perfil sao recusados/pulados; o Desfazer rodado pela sua conta nao vai encontrar esse backup; rode elevando a sua propria conta"}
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
# --- Backup dos valores originais tocados (blocos 2 a 8) ---
# Antes de mexer em cada valor, o original e gravado em
# %APPDATA%\winposchet\blocks-backup.json (so a primeira vez: rodar de
# novo nao sobrescreve o original). Se o backup nao gravar, o valor nao
# e alterado: quem chama registra Falha e nao aplica. Ao carregar, o
# arquivo inteiro e validado com o mesmo criterio duro do Desfazer
# (lista do que os blocos podem tocar, tipos, Chave batendo com o
# conteudo, sem duplicado de Chave nem de conteudo); qualquer item
# invalido aborta o bloco antes de mexer em qualquer coisa.
$script:bkArq=Join-Path ([Environment]::GetFolderPath('ApplicationData')) 'winposchet\blocks-backup.json'
$script:bkItens=@(); $script:bkChaves=@{}; $script:bkConteudos=@{}
$script:regPermitidos=@{}
foreach($par in ('hkcu:\control panel\desktop|menushowdelay;hkcu:\control panel\keyboard|initialkeyboardindicators;hkcu:\control panel\keyboard|keyboarddelay;hkcu:\control panel\keyboard|keyboardspeed;hkcu:\control panel\mouse|mousesensitivity;hkcu:\control panel\mouse|mousespeed;hkcu:\control panel\mouse|mousethreshold1;hkcu:\control panel\mouse|mousethreshold2;hkcu:\software\classes\clsid\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\inprocserver32|(default);hkcu:\software\microsoft\clipboard|cloudclipboardautomaticupload;hkcu:\software\microsoft\clipboard|enablecloudclipboard;hkcu:\software\microsoft\clipboard|enableclipboardhistory;hkcu:\software\microsoft\gamebar|allowautogamemode;hkcu:\software\microsoft\gamebar|autogamemodeenabled;hkcu:\software\microsoft\inputpersonalization|restrictimplicitinkcollection;hkcu:\software\microsoft\inputpersonalization|restrictimplicittextcollection;hkcu:\software\microsoft\windows\currentversion\advertisinginfo|enabled;hkcu:\software\microsoft\windows\currentversion\contentdeliverymanager|softlandingenabled;hkcu:\software\microsoft\windows\currentversion\contentdeliverymanager|subscribedcontent-338387enabled;hkcu:\software\microsoft\windows\currentversion\contentdeliverymanager|subscribedcontent-338388enabled;hkcu:\software\microsoft\windows\currentversion\contentdeliverymanager|subscribedcontent-338389enabled;hkcu:\software\microsoft\windows\currentversion\contentdeliverymanager|subscribedcontent-353694enabled;hkcu:\software\microsoft\windows\currentversion\contentdeliverymanager|subscribedcontent-353696enabled;hkcu:\software\microsoft\windows\currentversion\contentdeliverymanager|systempanesuggestionsenabled;hkcu:\software\microsoft\windows\currentversion\explorer|showfrequent;hkcu:\software\microsoft\windows\currentversion\explorer|showrecent;hkcu:\software\microsoft\windows\currentversion\explorer\advanced|hidefileext;hkcu:\software\microsoft\windows\currentversion\explorer\advanced|launchto;hkcu:\software\microsoft\windows\currentversion\explorer\advanced|showcopilotbutton;hkcu:\software\microsoft\windows\currentversion\explorer\advanced|showtaskviewbutton;hkcu:\software\microsoft\windows\currentversion\explorer\advanced|start_trackprogs;hkcu:\software\microsoft\windows\currentversion\explorer\advanced|taskbarendtask;hkcu:\software\microsoft\windows\currentversion\explorer\serialize|startupdelayinmsec;hkcu:\software\microsoft\windows\currentversion\notifications\settings|noc_global_setting_allow_toasts_above_lock;hkcu:\software\microsoft\windows\currentversion\privacy|tailoredexperienceswithdiagnosticsdataenabled;hkcu:\software\microsoft\windows\currentversion\search|bingsearchenabled;hkcu:\software\microsoft\windows\currentversion\search|searchboxtaskbarmode;hkcu:\software\microsoft\windows\currentversion\themes\personalize|enabletransparency;hkcu:\system\gameconfigstore|gamedvr_enabled;hklm:\software\microsoft\windows nt\currentversion\multimedia\systemprofile|networkthrottlingindex;hklm:\software\microsoft\windows nt\currentversion\multimedia\systemprofile|systemresponsiveness;hklm:\software\policies\microsoft\edge|edgeshoppingassistantenabled;hklm:\software\policies\microsoft\edge|hidefirstrunexperience;hklm:\software\policies\microsoft\edge|hubssidebarenabled;hklm:\software\policies\microsoft\edge|personalizationreportingenabled;hklm:\software\policies\microsoft\edge|showrecommendationsenabled;hklm:\software\policies\microsoft\edge|sleepingtabsenabled;hklm:\software\policies\microsoft\edge|sleepingtabstimeout;hklm:\software\policies\microsoft\windows\deliveryoptimization|dodownloadmode;hklm:\software\policies\microsoft\windows\gamedvr|allowgamedvr;hklm:\system\currentcontrolset\control\filesystem|longpathsenabled;hklm:\system\currentcontrolset\control\graphicsdrivers|hwschmode' -split ';')){ $script:regPermitidos[$par]=$true }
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

function DefinirEstadoBk($itens){
  $script:bkItens=@($itens); $script:bkChaves=@{}; $script:bkConteudos=@{}
  foreach($i in $script:bkItens){
    $script:bkChaves[$i.Chave.ToLowerInvariant()]=$true
    $script:bkConteudos[(ChaveConteudoBk $i)]=$true
  }
}
# Le e valida o blocks-backup.json do disco (sem mexer no estado).
# [] (gravado pela versao antiga ao remover o ultimo item, ou
# plantado) e tratado como sem itens: nao ha nada a restaurar nele
# e ele nao pode travar bloco/Desfazer para sempre. BkSalvar nunca
# mais grava []: lista vazia apaga o arquivo.
function LerItensBkDisco{
  if(-not(ExisteArquivo $script:bkArq)){return ,@()}
  $parsed=LerJsonSeguro $script:bkArq
  if($parsed -isnot [array]){throw 'a raiz nao e uma lista'}
  $itens=@($parsed)
  if($itens.Count -eq 0){return ,@()}
  if($itens.Count -gt 500){throw 'itens demais'}
  $vistos=@{}; $vistosConteudo=@{}
  foreach($i in $itens){
    $erroItem=ValidarItemBk $i $true
    if($erroItem){throw $erroItem}
    $chave=$i.Chave.ToLowerInvariant()
    if($vistos.ContainsKey($chave)){throw "item duplicado: $($i.Chave)"}
    $conteudo=ChaveConteudoBk $i
    if($vistosConteudo.ContainsKey($conteudo)){throw "conteudo duplicado no backup: $conteudo"}
    $vistos[$chave]=$true; $vistosConteudo[$conteudo]=$true
  }
  return ,$itens
}
function RecarregarBkDisco{ DefinirEstadoBk (LerItensBkDisco) }
# Estado fresco do disco sob o lock, antes de decidir que um item
# ja tem backup (outro processo pode ter adicionado/removido).
function BkRecarregarSePreciso{ ComLockBackup { RecarregarBkDisco } }
function BkSalvar{
  # Chamado sempre com o lock (ComLockBackup). Lista vazia apaga o
  # arquivo (com anti-link) em vez de gravar [], que a leitura
  # antiga rejeitava e travava tudo.
  if(@($script:bkItens).Count -eq 0){
    if(ExisteArquivo $script:bkArq){
      $fiBk=Get-Item $script:bkArq -Force -ErrorAction Stop
      if($fiBk.PSIsContainer){throw 'o backup dos blocos e uma pasta: nao apago'}
      if($fiBk.Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'o backup dos blocos e um link: nao apago atraves dele'}
      Remove-Item $script:bkArq -Force -ErrorAction Stop
      if(ExisteArquivo $script:bkArq){throw 'o backup dos blocos continua existindo depois de apagar'}
    }
    return
  }
  GravarAtomico $script:bkArq (ConvertTo-Json -InputObject @($script:bkItens) -Depth 6) $true
}
function BkCarregar{
  try{
    ComLockBackup {
      $existiaBk=ExisteArquivo $script:bkArq
      RecarregarBkDisco
      if($existiaBk -and @($script:bkItens).Count -eq 0){
        Nota (Msg 'backup dos blocos vazio ([]) tratado como sem itens; nada a preservar nele.' 'empty block backup ([]) treated as no items; nothing to preserve in it.' 'backup de bloques vacio ([]) tratado como sin elementos; nada que preservar en el.')
      }
    }
  }catch{
    Write-Host "ERRO: o backup dos blocos ($script:bkArq) esta invalido ou inacessivel ($($_.Exception.Message)). Nada foi aplicado, para nao perder os valores originais. Corrija ou renomeie o arquivo e tente de novo." -ForegroundColor Red
    exit 1
  }
}
function BkAdicionar($item){
  $erroItem=ValidarItemBk $item
  if($erroItem){
    # Valor original fora do restauravel com seguranca (ex.:
    # InprocServer32 com DLL de terceiro, texto gigante/com
    # controle, adaptador nao numerico): sinaliza para o chamador
    # pular so este item com Aviso, sem aplicar e sem Falha geral.
    if($erroItem -match 'ValorAnterior|InprocServer32|Servidores DNS|TipoValor invalido'){
      throw "ORIGINAL-NAO-RESTAURAVEL: $erroItem"
    }
    throw "backup invalido, valor nao alterado: $erroItem"
  }
  # Carregar-alterar-salvar sob o lock, relendo o disco: item que
  # outro processo ja gravou nao e sobrescrito nem duplicado, e o
  # original dele (o primeiro) e o que fica.
  ComLockBackup {
    RecarregarBkDisco
    $chave=$item.Chave.ToLowerInvariant()
    $conteudo=ChaveConteudoBk $item
    if($script:bkChaves.ContainsKey($chave) -or $script:bkConteudos.ContainsKey($conteudo)){return}
    $itensAntes=@($script:bkItens)
    $script:bkItens=@($script:bkItens)+$item
    try{BkSalvar}catch{
      DefinirEstadoBk $itensAntes
      throw "nao consegui gravar o backup ($($_.Exception.Message)); valor nao alterado"
    }
    DefinirEstadoBk $script:bkItens
  }
}
function BkReg($p,$n){
  $chave="reg|$p|$n".ToLowerInvariant()
  BkRecarregarSePreciso
  if($script:bkChaves.ContainsKey($chave)){return}
  $existia=$false; $valor=$null; $tipo='DWord'; $chaveReg=$null
  # Leitura que falha NAO vira "nao existia" (isso apagaria o valor
  # real no Desfazer): so a ausencia da chave conta como nao existia.
  try{$chaveReg=Get-Item $p -ErrorAction Stop}
  catch [System.Management.Automation.ItemNotFoundException]{$chaveReg=$null}
  if($chaveReg){
    $nomeKind=if($n -eq '(Default)'){''}else{$n}
    if($chaveReg.GetValueNames() -contains $nomeKind){
      $existia=$true
      $tipo=$chaveReg.GetValueKind($nomeKind).ToString()
      # ExpandString sem expandir: o %VAR% original fica preservado.
      $valor=$chaveReg.GetValue($nomeKind,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
    }
  }
  if($valor -is [byte[]]){$valor=@($valor)}
  BkAdicionar ([pscustomobject]@{Chave=$chave;Tipo='Registro';Caminho=$p;Nome=$n;Existia=$existia;ValorAnterior=$valor;TipoValor=$tipo;ChaveExistia=[bool]$chaveReg})
}
function RegStr($p,$n,$v){
  if(RecusarHkcuOutraConta $p){return}
  try{
    BkReg $p $n
    if(-not(Test-Path $p)){New-Item $p -Force -ErrorAction Stop|Out-Null}
    New-ItemProperty $p -Name $n -Value $v -PropertyType String -Force -ErrorAction Stop|Out-Null
    $chaveReg=Get-Item $p -ErrorAction Stop
    $nomeKind=if($n -eq '(Default)'){''}else{$n}
    $lido=$chaveReg.GetValue($nomeKind,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
    if($chaveReg.GetValueKind($nomeKind).ToString() -ne 'String' -or $lido -cne $v){Falha "$p\$n nao ficou $v (String)"}
  }catch{Falha "$p\$n : $($_.Exception.Message)"}
}
function BkServico($nome){
  $chave="servico|$nome".ToLowerInvariant()
  BkRecarregarSePreciso
  if($script:bkChaves.ContainsKey($chave)){return}
  $svc=Get-Service $nome -ErrorAction SilentlyContinue
  if(-not $svc){throw "servico $nome nao encontrado para o backup; nao alterado"}
  # DelayedAutostart mora no registro; StartType sozinho perde isso.
  $delayed=[string]$svc.StartType -eq 'AutomaticDelayedStart'
  try{
    $chaveSvc=Get-Item "HKLM:\SYSTEM\CurrentControlSet\Services\$nome" -ErrorAction Stop
    if($chaveSvc.GetValueNames() -contains 'DelayedAutostart'){
      $delayed=[int]$chaveSvc.GetValue('DelayedAutostart') -ne 0
    }
  }catch{}
  # Dependentes rodando: parar o servico para eles junto; registra
  # os da lista restauravel para o Desfazer religar.
  $dependentes=@(); $depFora=@()
  foreach($dep in @($svc.DependentServices)){
    if($dep.Status -ne 'Running'){continue}
    if($dep.Name -in 'DiagTrack','dmwappushservice','SysMain','MapsBroker','Fax','RetailDemo'){$dependentes+=$dep.Name}
    else{$depFora+=$dep.Name}
  }
  if($depFora.Count -gt 0){Aviso "servico $nome tem dependente(s) rodando fora da lista de restauracao ($($depFora -join ', ')): nao serao religados automaticamente pelo Desfazer"}
  BkAdicionar ([pscustomobject]@{Chave=$chave;Tipo='Servico';Nome=$nome;StartType=[string]$svc.StartType;Status=[string]$svc.Status;DelayedAutostart=[bool]$delayed;Dependentes=@($dependentes)})
}
function PararServicoConferir($nome){
  Stop-Service $nome -Force -ErrorAction SilentlyContinue
  try{(Get-Service $nome -ErrorAction Stop).WaitForStatus('Stopped',[TimeSpan]::FromSeconds(10))}catch{}
  $statusSvc=(Get-Service $nome -ErrorAction SilentlyContinue).Status
  if($statusSvc -ne 'Stopped'){Aviso "servico $nome nao parou (ficou $statusSvc); so o tipo de inicializacao foi ajustado"}
}
function BkTarefa($caminhoTarefa){
  $nomeT=($caminhoTarefa -split '\\')[-1]
  $pastaT=$caminhoTarefa.Substring(0,$caminhoTarefa.Length-$nomeT.Length)
  $chave="tarefa|$caminhoTarefa".ToLowerInvariant()
  BkRecarregarSePreciso
  if($script:bkChaves.ContainsKey($chave)){return}
  $t=Get-ScheduledTask -TaskName $nomeT -TaskPath $pastaT -ErrorAction SilentlyContinue
  if(-not $t){throw "tarefa $caminhoTarefa nao encontrada para o backup; nao alterada"}
  BkAdicionar ([pscustomobject]@{Chave=$chave;Tipo='Tarefa';Caminho=$caminhoTarefa;Estado=[string]$t.State})
}
function BkPlanoEnergia{
  BkRecarregarSePreciso
  if($script:bkChaves.ContainsKey('energia-plano')){return}
  $saida=(& $script:exePowercfg /getactivescheme) -join ' '
  if($LASTEXITCODE -eq 0 -and $saida -match '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'){
    BkAdicionar ([pscustomobject]@{Chave='energia-plano';Tipo='PlanoEnergia';Guid=$Matches[0].ToLowerInvariant()})
  } else { throw 'nao consegui ler o plano de energia ativo para o backup; plano nao alterado' }
}
function EnergiaSet($sub,$ajuste,$valor,$nome){
  $base=$null
  try{
    $saida=(& $script:exePowercfg /getactivescheme) -join ' '
    if($LASTEXITCODE -eq 0 -and $saida -match '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'){
      $base="HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes\$($Matches[0])\$sub\$ajuste"
      $null=& $script:exePowercfg /query scheme_current $sub $ajuste
      if($LASTEXITCODE -ne 0){Aviso "$nome : ajuste de energia nao existe neste PC/plano; nao aplicado"; return}
      BkReg $base 'ACSettingIndex'; BkReg $base 'DCSettingIndex'
    } else { throw 'sem plano ativo lido para o backup' }
  }catch{ Falha "$nome (backup): $($_.Exception.Message); nao aplicado"; return }
  & $script:exePowercfg /setacvalueindex scheme_current $sub $ajuste $valor; ChecarNativo "powercfg AC $nome"
  & $script:exePowercfg /setdcvalueindex scheme_current $sub $ajuste $valor; ChecarNativo "powercfg DC $nome"
  & $script:exePowercfg /setactive scheme_current; ChecarNativo 'powercfg /setactive scheme_current'
  try{
    $conf=Get-ItemProperty $base -ErrorAction Stop
    if($conf.ACSettingIndex -ne $valor -or $conf.DCSettingIndex -ne $valor){Falha "$nome nao conferiu no registro (AC=$($conf.ACSettingIndex) DC=$($conf.DCSettingIndex), esperado $valor)"}
  }catch{Falha "conferir $nome : $($_.Exception.Message)"}
}
function BkAdaptadorProp($nome,$kw){
  if(-not(AdaptadorNomeValido $nome)){throw "ORIGINAL-NAO-RESTAURAVEL: nome de adaptador invalido (curinga ou caractere proibido): $nome"}
  $chave="adaptador|$nome|$kw".ToLowerInvariant()
  BkRecarregarSePreciso
  $guidAtual=(Get-NetAdapter -Name $nome -ErrorAction Stop).InterfaceGuid.ToString().Trim('{}').ToLowerInvariant()
  if($script:bkChaves.ContainsKey($chave)){
    $existente=$script:bkItens|Where-Object{$_.Chave -eq $chave}|Select-Object -First 1
    if($existente -and (@($existente.PSObject.Properties.Name) -contains 'InterfaceGuid') -and $existente.InterfaceGuid -and
       $existente.InterfaceGuid.ToLowerInvariant() -ne $guidAtual){
      throw "adaptador $nome mudou de InterfaceGuid desde o backup; propriedade nao aplicada"
    }
    return
  }
  # Lista tudo com Stop: erro de leitura nao vira "nao existia".
  $prop=@(Get-NetAdapterAdvancedProperty -Name $nome -ErrorAction Stop | Where-Object{$_.RegistryKeyword -eq $kw}) | Select-Object -First 1
  $existia=$null -ne $prop
  $valor=if($existia){@($prop.RegistryValue) -join ','}else{$null}
  BkAdicionar ([pscustomobject]@{Chave=$chave;Tipo='AdaptadorProp';Adaptador=$nome;Keyword=$kw;Existia=$existia;ValorAnterior=$valor;InterfaceGuid=$guidAtual})
}
function NormalizarDnsOriginal($texto,$v6){
  # DNS original recem-lido: canoniza zeros a esquerda, caixa e
  # duplicados preservando os servidores (restaurar a forma canonica
  # e o mesmo DNS). Mais de 8 servidores, zona IPv6 (%) ou endereco
  # invalido nao da para restaurar com seguranca: $null, e quem
  # chama pula o DNS com Aviso sem mexer nele.
  $partes=@($texto -split '[, ]+' | Where-Object{$_})
  if($partes.Count -gt 8){return $null}
  $vistos=@{}; $saida=@()
  foreach($parte in $partes){
    $p=$parte.Trim()
    if($v6){
      if($p.Contains('%') -or -not $p.Contains(':')){return $null}
      $ip=$null
      if(-not [Net.IPAddress]::TryParse($p,[ref]$ip) -or $ip.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetworkV6){return $null}
      $canon=$ip.ToString().ToLowerInvariant()
    } else {
      $octetos=@($p.Split('.'))
      if($octetos.Count -ne 4){return $null}
      $nums=@()
      foreach($octeto in $octetos){
        if($octeto -notmatch '^\d{1,3}$' -or [int]$octeto -gt 255){return $null}
        $nums+=[int]$octeto
      }
      $canon=$nums -join '.'
    }
    if($vistos.ContainsKey($canon)){continue}
    $vistos[$canon]=$true; $saida+=$canon
  }
  return ($saida -join ',')
}
function BkDns($nome){
  if(-not(AdaptadorNomeValido $nome)){throw "ORIGINAL-NAO-RESTAURAVEL: nome de adaptador invalido (curinga ou caractere proibido): $nome"}
  $chave="dns|$nome".ToLowerInvariant()
  BkRecarregarSePreciso
  $guidDnsAtual=(Get-NetAdapter -Name $nome -ErrorAction Stop).InterfaceGuid.ToString().Trim('{}').ToLowerInvariant()
  if($script:bkChaves.ContainsKey($chave)){
    $existente=$script:bkItens|Where-Object{$_.Chave -eq $chave}|Select-Object -First 1
    if($existente -and (@($existente.PSObject.Properties.Name) -contains 'InterfaceGuid') -and $existente.InterfaceGuid -and
       $existente.InterfaceGuid.ToLowerInvariant() -ne $guidDnsAtual){
      throw "adaptador $nome mudou de InterfaceGuid desde o backup; DNS nao aplicado"
    }
    return
  }
  # Guarda o DNS MANUAL (NameServer no registro) de IPv4 E IPv6:
  # ServerAddresses mistura o que veio do DHCP, e voltar ao DHCP
  # (ResetServerAddresses) apaga o manual dos dois. Vazio = DHCP.
  # Leitura que falha nao vira "DHCP": so a ausencia da chave conta.
  $guid=(Get-NetAdapter -Name $nome -ErrorAction Stop).InterfaceGuid.ToString().Trim('{}')
  function LerNameServerBk($chaveRegDns){
    $itemReg=$null
    try{$itemReg=Get-Item $chaveRegDns -ErrorAction Stop}
    catch [System.Management.Automation.ItemNotFoundException]{return ''}
    if($itemReg.GetValueNames() -notcontains 'NameServer'){return ''}
    return [string]$itemReg.GetValue('NameServer',$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
  }
  $atual=LerNameServerBk "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\{$guid}"
  $atualV6=LerNameServerBk "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces\{$guid}"
  $atualNorm=NormalizarDnsOriginal $atual $false
  $atualV6Norm=NormalizarDnsOriginal $atualV6 $true
  if($null -eq $atualNorm -or $null -eq $atualV6Norm){
    throw "ORIGINAL-NAO-RESTAURAVEL: DNS original de $nome fora do restauravel com seguranca (mais de 8 servidores, zona IPv6 ou endereco invalido); DNS nao alterado"
  }
  $atual=$atualNorm; $atualV6=$atualV6Norm
  BkAdicionar ([pscustomobject]@{Chave=$chave;Tipo='Dns';Adaptador=$nome;Servidores=$atual;ServidoresV6=$atualV6;InterfaceGuid=$guidDnsAtual})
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
function BkRemoverItem($chave){
  ComLockBackup {
    RecarregarBkDisco
    $chaveLower=$chave.ToLowerInvariant()
    $item=$script:bkItens|Where-Object{$_.Chave.ToLowerInvariant() -eq $chaveLower}|Select-Object -First 1
    if(-not $item){return}
    $itensAntes=@($script:bkItens)
    $script:bkItens=@($script:bkItens|Where-Object{$_.Chave.ToLowerInvariant() -ne $chaveLower})
    try{BkSalvar}catch{DefinirEstadoBk $itensAntes; throw}
    DefinirEstadoBk $script:bkItens
  }
}
# Nota sem volta: atualiza o texto a cada aplicacao em vez de manter
# a nota velha da primeira vez.
function BkNotaAtualizar($chave,$texto){
  $chaveNota="nota|$chave".ToLowerInvariant()
  $erroItem=ValidarItemBk ([pscustomobject]@{Chave=$chaveNota;Tipo='Nota';Texto=$texto})
  if($erroItem){throw "nota invalida: $erroItem"}
  ComLockBackup {
    RecarregarBkDisco
    $item=$script:bkItens|Where-Object{$_.Chave.ToLowerInvariant() -eq $chaveNota}|Select-Object -First 1
    if(-not $item){
      $itensAntes=@($script:bkItens)
      $script:bkItens=@($script:bkItens)+[pscustomobject]@{Chave=$chaveNota;Tipo='Nota';Texto=$texto}
      try{BkSalvar}catch{DefinirEstadoBk $itensAntes; throw "nao consegui gravar a nota ($($_.Exception.Message))"}
    } else {
      $textoAntes=$item.Texto; $item.Texto=$texto
      try{BkSalvar}catch{$item.Texto=$textoAntes; throw "nao consegui atualizar a nota ($($_.Exception.Message))"}
    }
    DefinirEstadoBk $script:bkItens
  }
}
function BkNota($chave,$texto){
  # Sem engolir o erro: quem chama decide nao aplicar sem a nota.
  BkAdicionar ([pscustomobject]@{Chave="nota|$chave";Tipo='Nota';Texto=$texto})
}
function BkSimples($chave,$tipo,$valor){
  BkAdicionar ([pscustomobject]@{Chave=$chave;Tipo=$tipo;ValorAnterior=$valor})
}
BkCarregar
# Wi-Fi sem delay: energia maxima, sem economia, DNS rapido, Nagle desligado
$a = Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -match 'Wireless|Wi-Fi|802.11' -and $_.InterfaceDescription -notmatch 'Virtual|VPN|Hyper-V' } | Sort-Object LinkSpeed -Descending | Select-Object -First 1
if (-not $a) {
  # Sem Wi-Fi o bloco inteiro nao se aplica: sai antes de EnergiaSet,
  # netsh global e Nagle (que mexeriam no PC sem o adaptador alvo).
  Falha (Msg 'nenhum Wi-Fi ativo encontrado (esta no cabo?): bloco 5 nao aplicado' 'no active Wi-Fi found (on cable?): block 5 not applied' 'ningun Wi-Fi activo encontrado (con cable?): bloque 5 no aplicado')
  Fim (Msg 'Wi-Fi otimizado. Reinicie o PC e teste o ping de novo.' 'Wi-Fi optimized. Restart the PC and test the ping again.' 'Wi-Fi optimizado. Reinicie la PC y pruebe el ping de nuevo.')
}
if (-not (AdaptadorNomeValido $a.Name)) {
  Falha "nome do adaptador Wi-Fi invalido (curinga ou caractere proibido): $($a.Name); bloco 5 nao aplicado"
  Fim (Msg 'Wi-Fi otimizado. Reinicie o PC e teste o ping de novo.' 'Wi-Fi optimized. Restart the PC and test the ping again.' 'Wi-Fi optimizado. Reinicie la PC y pruebe el ping de nuevo.')
}
if ($a) {
  Write-Host "Adaptador: $($a.Name) - $($a.InterfaceDescription)"
  $bkEnergiaAdaptador=$true
  try{
    # Backup estruturado restauravel (antes era so nota sem volta):
    # WakeOn*/DeviceSleep/SelectiveSuspend + AllowComputerToTurnOffDevice.
    BkRecarregarSePreciso
    $existenteEnergia=$script:bkItens|Where-Object{$_.Chave -eq "adaptador-energia|$($a.Name)".ToLowerInvariant()}|Select-Object -First 1
    if($existenteEnergia -and $existenteEnergia.InterfaceGuid.ToLowerInvariant() -ne $a.InterfaceGuid.ToString().Trim('{}').ToLowerInvariant()){
      throw "adaptador $($a.Name) mudou de InterfaceGuid desde o backup; economia de energia nao desligada"
    }
    $pm=Get-NetAdapterPowerManagement -Name $a.Name -ErrorAction Stop
    function EstadoPm($objPm,$propPm){
      if(@($objPm.PSObject.Properties.Name) -notcontains $propPm){return $null}
      $vPm=[string]$objPm.$propPm
      if($vPm -in 'Enabled','Disabled'){return $vPm}
      return $null
    }
    $allowTurnOff=$null
    try{
      $pnpId=[string]$a.PnPDeviceID
      if($pnpId){
        $devEnable=Get-CimInstance -Namespace root/wmi -ClassName MSPower_DeviceEnable -ErrorAction Stop|Where-Object{$_.InstanceName -like "$pnpId*"}|Select-Object -First 1
        if($devEnable){$allowTurnOff=[bool]$devEnable.Enable}
      }
    }catch{}
    if($null -eq $allowTurnOff -and (@($pm.PSObject.Properties.Name) -contains 'AllowComputerToTurnOffDevice')){
      $allowTurnOff=[bool]$pm.AllowComputerToTurnOffDevice
    }
    $script:pmCapturado=@{WakeOnMagicPacket=(EstadoPm $pm 'WakeOnMagicPacket');WakeOnPattern=(EstadoPm $pm 'WakeOnPattern');DeviceSleepOnDisconnect=(EstadoPm $pm 'DeviceSleepOnDisconnect');SelectiveSuspend=(EstadoPm $pm 'SelectiveSuspend');AllowComputerToTurnOffDevice=$allowTurnOff}
    BkAdicionar ([pscustomobject]@{Chave="adaptador-energia|$($a.Name)".ToLowerInvariant();Tipo='AdaptadorEnergia';Adaptador=$a.Name;InterfaceGuid=$a.InterfaceGuid.ToString().Trim('{}').ToLowerInvariant();WakeOnMagicPacket=$script:pmCapturado.WakeOnMagicPacket;WakeOnPattern=$script:pmCapturado.WakeOnPattern;DeviceSleepOnDisconnect=$script:pmCapturado.DeviceSleepOnDisconnect;SelectiveSuspend=$script:pmCapturado.SelectiveSuspend;AllowComputerToTurnOffDevice=$allowTurnOff})
    try{BkRemoverItem 'nota|energia-adaptador'}catch{}
  }catch{
    if($_.Exception.Message -match 'mudou de InterfaceGuid'){
      $bkEnergiaAdaptador=$false; Falha "backup da economia de energia do adaptador: $($_.Exception.Message)"
    } else {
      # Sem leitura estruturada nao desliga nada: sem captura nao
      # ha volta. Nota registra a nao-aplicacao.
      $bkEnergiaAdaptador=$false
      Aviso (Msg 'economia de energia do adaptador nao desligada: nao consegui capturar o estado original para desfazer' 'adapter power saving not turned off: could not capture the original state to undo it' 'ahorro de energia del adaptador no desactivado: no pude capturar el estado original para deshacerlo')
      try{BkNotaAtualizar 'energia-adaptador' "Economia de energia do adaptador $($a.Name) NAO desligada pelo bloco 5 em $(Get-Date -Format 'yyyy-MM-dd HH:mm'): estado original nao capturado."}catch{}
    }
  }
  if($bkEnergiaAdaptador){
    # Desliga SO o que foi capturado no backup: campo nulo (nao
    # lido) nao e mexido, senao o Desfazer nao teria como voltar.
    $pmCap=$script:pmCapturado
    if(-not $pmCap){
      # Backup ja existia de aplicacao anterior: captura atual nao
      # vale como original; desliga so campos presentes no backup.
      $pmCap=@{}
      if($existenteEnergia){foreach($cPm in 'WakeOnMagicPacket','WakeOnPattern','DeviceSleepOnDisconnect','SelectiveSuspend','AllowComputerToTurnOffDevice'){if((@($existenteEnergia.PSObject.Properties.Name) -contains $cPm) -and $null -ne $existenteEnergia.$cPm){$pmCap[$cPm]=$existenteEnergia.$cPm}}}
    }
    $desligouPm=$false
    foreach($cPm in 'WakeOnMagicPacket','WakeOnPattern','DeviceSleepOnDisconnect','SelectiveSuspend'){
      if($pmCap.ContainsKey($cPm) -and $null -ne $pmCap[$cPm]){
        $paramsPm=@{$cPm=$true}
        try{Disable-NetAdapterPowerManagement -Name $a.Name @paramsPm -ErrorAction Stop; $desligouPm=$true}
        catch{Aviso (Msg "nao consegui desligar $cPm da placa Wi-Fi" "could not turn off $cPm on the Wi-Fi adapter" "no pude desactivar $cPm de la tarjeta Wi-Fi")}
      }
    }
    if($pmCap.ContainsKey('AllowComputerToTurnOffDevice') -and $null -ne $pmCap.AllowComputerToTurnOffDevice){
      try{
        $pnpId2=[string]$a.PnPDeviceID
        if(-not $pnpId2){throw 'adaptador sem PnPDeviceID'}
        $devEnable2=Get-CimInstance -Namespace root/wmi -ClassName MSPower_DeviceEnable -ErrorAction Stop|Where-Object{$_.InstanceName -like "$pnpId2*"}|Select-Object -First 1
        if(-not $devEnable2){throw 'MSPower_DeviceEnable nao encontrado'}
        $devEnable2|Set-CimInstance -Property @{Enable=$false} -ErrorAction Stop
        $desligouPm=$true
      }catch{Aviso (Msg 'nao consegui desligar AllowComputerToTurnOffDevice da placa Wi-Fi' 'could not turn off AllowComputerToTurnOffDevice on the Wi-Fi adapter' 'no pude desactivar AllowComputerToTurnOffDevice de la tarjeta Wi-Fi')}
    }
    if(-not $desligouPm){
      Aviso (Msg 'economia de energia do adaptador: nenhum campo foi capturado no backup, entao nada foi desligado (sem captura nao ha volta)' 'adapter power saving: no field was captured in the backup, so nothing was turned off (no capture, no undo)' 'ahorro de energia del adaptador: ningun campo fue capturado en el backup, asi que nada se desactivo (sin captura no hay vuelta)')
    }
  }
  $null=PropAdaptador $a.Name '*PacketCoalescing' 0
  $null=PropAdaptador $a.Name 'RoamAggressiveness' 1
  try{
    BkDns $a.Name
    Set-DnsClientServerAddress -InterfaceAlias $a.Name -ServerAddresses '1.1.1.1','1.0.0.1' -ErrorAction Stop
    $dnsLido=(Get-DnsClientServerAddress -InterfaceAlias $a.Name -AddressFamily IPv4 -ErrorAction Stop).ServerAddresses
    if(@($dnsLido) -notcontains '1.1.1.1' -or @($dnsLido) -notcontains '1.0.0.1'){throw 'DNS nao conferiu depois de gravar'}
    Write-Host (Msg 'DNS Cloudflare aplicado (IPv4; o DNS IPv6 nao foi mexido).' 'Cloudflare DNS applied (IPv4; IPv6 DNS untouched).' 'DNS de Cloudflare aplicado (IPv4; el DNS IPv6 no se toco).')
  }catch{Falha "DNS Cloudflare : $($_.Exception.Message)"}
}
EnergiaSet '19cbb8fa-5279-450e-9fac-8a3d5fedd0c1' '12bbebe6-58d6-4636-9177-51f6469d0960' 0 'Wi-Fi sem economia'
try{
  $tcpAntes=LerTcpGlobal
  if($tcpAntes -and $tcpAntes.AutoTuning -and $tcpAntes.Rss){
    BkAdicionar ([pscustomobject]@{Chave='tcp-global-bloco5';Tipo='TcpGlobal';AutoTuning=$tcpAntes.AutoTuning;Rss=$tcpAntes.Rss;Ecn=$null;Timestamps=$null})
    try{BkRemoverItem 'nota|tcp-global-bloco5'}catch{}
  } else {
    BkNotaAtualizar 'tcp-global-bloco5' "Antes do bloco 5 em $(Get-Date -Format 'yyyy-MM-dd HH:mm'), netsh interface tcp show global era: $((& $script:exeNetsh interface tcp show global) -join ' | ')"
  }
  & $script:exeNetsh interface tcp set global autotuninglevel=normal rss=enabled | Out-Null; ChecarNativo 'netsh autotuninglevel/rss'
}catch{Falha "netsh tcp global sem backup: $($_.Exception.Message); nao aplicado"}
# Nagle so na interface Wi-Fi escolhida (pelo GUID dela), nunca em
# todas as interfaces: VPN, APIPA (169.254.x) e 0.0.0.0 ficam fora.
$guidIface="{$($a.InterfaceGuid.ToString().Trim('{}'))}"
$caminhoIface="HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guidIface"
$pIface=Get-ItemProperty $caminhoIface -ErrorAction SilentlyContinue
$ipsIface=@()
if($pIface){
  if($pIface.DhcpIPAddress){$ipsIface+=@($pIface.DhcpIPAddress)}
  if($pIface.IPAddress){$ipsIface+=@($pIface.IPAddress)}
}
$ipValido=@($ipsIface | Where-Object { $_ -and $_ -ne '0.0.0.0' -and $_ -notlike '169.254.*' }) | Select-Object -First 1
if(-not $ipValido){
  Aviso "interface Wi-Fi escolhida sem IPv4 valido (0.0.0.0/APIPA/sem IP): Nagle nao ajustado"
} else {
  try{
    BkReg $caminhoIface 'TcpAckFrequency'; BkReg $caminhoIface 'TCPNoDelay'
    New-ItemProperty $caminhoIface -Name TcpAckFrequency -Value 1 -PropertyType DWord -Force -ErrorAction Stop | Out-Null
    New-ItemProperty $caminhoIface -Name TCPNoDelay -Value 1 -PropertyType DWord -Force -ErrorAction Stop | Out-Null
    $conf=Get-ItemProperty $caminhoIface -ErrorAction Stop
    if($conf.TCPNoDelay -eq 1 -and $conf.TcpAckFrequency -eq 1){$script:nagle++}
    else{Falha "Nagle nao desligou em $guidIface"}
  }catch{Falha "Nagle em $guidIface : $($_.Exception.Message)"}
}
try{Clear-DnsClientCache -ErrorAction Stop}catch{Aviso (Msg 'nao consegui limpar o cache de DNS' 'could not flush the DNS cache' 'no pude limpiar la cache de DNS')}
if($a -and $script:propsOk -eq 0){Aviso (Msg 'nenhuma propriedade avancada foi aceita pela placa Wi-Fi' 'no advanced property was accepted by the Wi-Fi adapter' 'ninguna propiedad avanzada fue aceptada por la tarjeta Wi-Fi')}
if($a -and $script:propsOk -eq 1){Aviso (Msg 'sucesso parcial: 1 de 2 propriedades avancadas aceita pela placa Wi-Fi' 'partial success: 1 of 2 advanced properties accepted by the Wi-Fi adapter' 'exito parcial: 1 de 2 propiedades avanzadas aceptada por la tarjeta Wi-Fi')}
if($script:nagle -eq 0){Aviso (Msg 'Nagle nao foi ajustado na interface Wi-Fi escolhida' 'Nagle was not adjusted on the chosen Wi-Fi interface' 'Nagle no se ajusto en la interfaz Wi-Fi elegida')}
Fim (Msg 'Wi-Fi otimizado. Reinicie o PC e teste o ping de novo.' 'Wi-Fi optimized. Restart the PC and test the ping again.' 'Wi-Fi optimizado. Reinicie la PC y pruebe el ping de nuevo.')