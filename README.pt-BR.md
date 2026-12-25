<div align="center">

<img src="docs/logo.svg" alt="logo do winposchet — uma raposa alada ciano" width="150">

# winposchet em breve

**Um otimizador de Windows gratuito e completo — ajuste, monitore e entenda
seu PC a partir de um único executável.**

Blocos de otimização com backup e desfazer · modos prontos em um clique ·
sensores ao vivo e Score do PC · overlay de FPS no jogo · detector de
gargalo · relatórios em PDF dinâmicos

[![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011%20(64--bit)-0078D4?style=flat-square&logo=windows&logoColor=white)](#requisitos-e-download)
[![Download](https://img.shields.io/badge/download-single%20.exe-512BD4?style=flat-square)](#requisitos-e-download)
[![Preço](https://img.shields.io/badge/pre%C3%A7o-100%25%20gr%C3%A1tis-2ea44f?style=flat-square)](#créditos-doações-e-termos)
[![Idiomas](https://img.shields.io/badge/idiomas-EN%20%C2%B7%20PT%20%C2%B7%20ES-1f6feb?style=flat-square)](#recursos)
[![Camada de auditoria](https://img.shields.io/badge/camada%20de%20auditoria-aberta%20para%20inspe%C3%A7%C3%A3o-f5b301?style=flat-square)](#como-este-repositório-funciona)

[English](README.md) · **Português** · [Español](README.es.md)

[Recursos](#recursos) · [Como este repositório funciona](#como-este-repositório-funciona) ·
[Segurança e backup](#segurança-e-backup) · [Download](#requisitos-e-download) ·
[Documentação](#documentação) · [Créditos e termos](#créditos-doações-e-termos)

</div>

---

## O que é o winposchet?

O **winposchet** é um aplicativo de otimização e diagnóstico do Windows, de
**bezerra17**. Ele reúne os ajustes, ferramentas e medições que um entusiasta
de PC costuma espalhar por uma dúzia de utilitários — políticas de grupo,
controles de privacidade e telemetria, planos de energia, ajustes de rede,
manutenção, monitoramento de hardware, overlay no jogo e relatórios de
desempenho honestos — em uma interface escura e minimalista que roda a partir
de um único executável, sem instalador.

| Princípio | O que significa na prática |
| --- | --- |
| **Local primeiro** | Otimização, modos, monitoramento, overlay, backup e desfazer rodam no seu PC. O uso de rede se limita aos momentos listados em [local e offline](docs/local-and-offline.md). |
| **Backup antes de mudar** | Os valores originais são salvos antes da modificação onde um backup é possível. A maioria das mudanças pode ser desfeita; itens documentados sem volta são declarados no log, em vez de prometidos de volta. |
| **Números honestos** | Sucesso, sucesso parcial e falha são relatados como aconteceram; um sensor que não pode ser lido com segurança mostra um traço, nunca um valor inventado. |
| **Administrador só quando necessário** | Um único executável abre em modo normal, marca as ações só de administrador com um cadeado e reabre elevado apenas quando você confirma. |
| **Grátis para todo mundo** | 100% grátis, sem conta, sem login, sem telemetria, sem paywall. |

> **Este repositório é a camada de auditoria do winposchet.** Os scripts dos
> blocos de otimização são publicados aqui exatamente como o app os executa,
> junto com as chaves de registro que eles tocam, permissões e comportamento
> de rede. As outras páginas são resumidas na documentação; isto é uma camada
> de auditoria, não o código-fonte completo. A interface, o layout e as
> ideias originais do aplicativo não fazem parte deste repositório.
> Veja [como este repositório funciona](#como-este-repositório-funciona).

A atividade de rede acontece apenas nos momentos que você inicia ou aprova:
a verificação de atualização contra este repositório quando o app abre,
downloads e instalações que você seleciona explicitamente (winget, PawnIO,
drivers), páginas oficiais que você abre e medições de ping/DNS. Veja
[local e offline](docs/local-and-offline.md) e
[rede e ferramentas embutidas](docs/network-and-embedded-tools.md).

## Recursos

### Otimizar

| Recurso | Detalhes |
| --- | --- |
| **Blocos de otimização** | Oito blocos auditáveis — políticas de grupo (51 políticas), jogos e sistema, privacidade e telemetria, Edge/Explorer/rede, Wi-Fi sem atraso, mouse e teclado sem atraso, jogos/GPU e limpeza — aplicados um a um ou todos de uma vez, sempre com backup primeiro. |
| **Modos prontos** | **Jogo**, **Equilibrado**, **Economia de energia** e **Silencioso** trocam o plano de energia em um clique, salvando e restaurando o plano anterior. **Apresentação** é um modo separado que silencia as notificações; não é um plano de energia. |
| **WINPOSCHET OTIMIZA** | Rotina pré-jogo em um clique: limpeza da memória standby, fechamento gracioso dos programas que você marca e ajustes de jogo do Windows (plano de energia, Modo de Jogo, gravação em segundo plano, agendamento de GPU) com restauração aos originais. |
| **Jogos** | Varredura local da biblioteca da Steam com perfis por jogo — prioridade do processo, energia de alto desempenho enquanto joga, GPU dedicada, tratamento da otimização de tela cheia e opções de inicialização. Nenhum login ou senha é pedido, nunca. |

### Monitorar e medir

| Recurso | Detalhes |
| --- | --- |
| **Monitoramento ao vivo** | Gráfico de carga da CPU (1, 5 ou 15 minutos), tabela de componentes com temperatura, carga, clock e energia lidos do Windows e do driver da placa de vídeo, donut de memória e disco, checklist de Saúde do PC e um Score do PC de 0 a 100. |
| **Overlay no jogo** | FPS, frametime, lows de 1% e 0,1%, carga de CPU/GPU, RAM e VRAM em uma leitura no estilo Afterburner, com gráfico de frametime ao vivo e sua escolha de cor, posição e tamanho. |
| **Detector de gargalo** | Uma medição de 5 segundos dos sensores reais que classifica o que está segurando o desempenho — CPU, GPU, RAM, temperatura ou monitor — com uma sugestão concreta, além de um teste de estresse de CPU seguro e limitado, um teste leve de RAM e um teste de monitor. |
| **Benchmark** | CPU single/multi-core, leitura e latência de memória, disco sequencial e aleatório 4K e ping mediano — medidos na sua máquina, com o método declarado, e salvos para os relatórios. |

### Relatar, manter e personalizar

| Recurso | Detalhes |
| --- | --- |
| **Relatórios em PDF** | Dois relatórios gerados 100% localmente e adaptados a cada máquina: um **relatório curto do Score do PC** (nota, fórmula, pontos ganhos e faltando, item a item) e um **relatório completo do PC** (hardware, sensores, saúde, ajustes aplicados, caminho de backup/desfazer e benchmark). O idioma e a cor de destaque seguem suas configurações. |
| **Manutenção e ferramentas** | Atualizações de programas pelo winget oficial, limpeza de arquivos temporários e cache com confirmação, verificações de sistema e disco, gerenciador de inicialização, ferramentas de driver, Timer Resolution, ajustes de TCP, pacotes de cursor e recursos do Windows. |
| **Backup automático** | Os valores originais são salvos antes de qualquer mudança. A página Backup automático lista cada backup salvo com data, tamanho e tipo — otimização, Windows Update, DNS, inicialização, cursor, ajustes de jogo e backups de driver com data — e restaura a partir dali com confirmação, administrador quando a área exige e validação completa antes de tocar em qualquer valor. Backups inválidos são mostrados, mas nunca restaurados sobre nada. |
| **Personalização** | English (padrão), Português e Español em todo o app; uma paleta de cores da interface que recolore gráfico, logo, bordas e constelações juntos, com prévia ao vivo antes de confirmar; borda colorida opcional; imagem de canto (nenhuma, Kurumi ou seu próprio upload). As configurações são lembradas entre sessões. |
| **Interface** | Layout responsivo (barra lateral só com ícones em janelas estreitas, cartões que aproveitam telas largas), gaveta de log inferior que abre enquanto o trabalho roda, densidade confortável/compacta, cabeçalho ao vivo com modo, plano de energia e Score, intensidade das constelações com opção de reduzir movimento, cartões expansíveis e busca rápida Ctrl+K por todas as páginas. |

## Como este repositório funciona

O winposchet é **meio open-source** por design. Este repositório publica a
camada de auditoria completa — tudo o que é preciso para verificar o que o
programa faz em um PC — enquanto o produto em si continua fechado:

| Aberto aqui, para inspeção | Fechado, só no app compilado |
| --- | --- |
| Os scripts dos blocos de otimização, extraídos do app real: [`Blocks.cs`](Blocks.cs) e os dez scripts em [`scripts/`](scripts/) | O código principal do aplicativo |
| Os comandos dos blocos e as chaves de registro, listados em [`commands/`](commands/) | A interface, o layout e a identidade visual |
| Uma base de funcionamento resumida em [`base/`](base/) — trechos ilustrativos, não o código entregue (arquitetura, portão de administrador, modos de energia, verificação de atualização) | As ideias originais — constelações, apresentação do Score, modos como foram desenhados, imagem de canto |
| Permissões, comportamento de rede e ferramentas embutidas: [`docs/permissions.md`](docs/permissions.md), [`docs/network-and-embedded-tools.md`](docs/network-and-embedded-tools.md) | — |
| Créditos e termos: [`docs/credits-and-terms.md`](docs/credits-and-terms.md) | — |

Em outras palavras: você pode auditar os scripts dos blocos exatamente como
eles rodam e ler um resumo do resto antes de confiar seu PC a ele, mas este
repositório não pode ser clonado em uma cópia do aplicativo. Comece pelo
[guia de auditoria](docs/audit-guide.md).

## Segurança e backup

| Proteção | Como funciona |
| --- | --- |
| **Backup antes de mudar** | Valores originais de registro, políticas, DNS, plano de energia e inicialização são salvos antes da modificação onde um backup é possível, e a maioria dos blocos tem caminho de desfazer; itens documentados sem volta são declarados no log. A página Backup automático lista cada backup salvo (data, tamanho e tipo) e o restaura a partir dali com confirmação e validação completa primeiro. |
| **Nada perigoso por padrão** | O winposchet não desativa o Windows Defender, o firewall nem o serviço do Windows Update, não toca em atalhos de acessibilidade nem em animações de janela e nunca pede para você desativar o Smart App Control. |
| **Resultados honestos** | As ações relatam sucesso, sucesso parcial ou falha como realmente aconteceram — um bloco que aplicou alguns itens e pulou outros é relatado como parcial, nunca como sucesso total nem falha total; sensores ilegíveis mostram um traço; o Score explica a própria fórmula. |
| **Administrador só quando necessário** | Um único executável contém os dois modos: abre em modo normal (selo MODO NORMAL), marca as ações só de administrador com um cadeado e reabre a si mesmo como administrador (selo ADMIN) apenas quando você confirma. Não há instalador nem download de administrador separado. |
| **Local por padrão** | Sem conta, sem login, sem telemetria. Configurações e backups vivem em `%AppData%\winposchet`, no seu próprio PC. |

### O que ele vê, acessa ou altera

O resumo está em [docs/what-it-changes.md](docs/what-it-changes.md), com os
comandos dos blocos e as chaves de registro em [`commands/`](commands/).
Em resumo:

- **Registro e políticas de grupo locais** (usuário atual, e sistema com
  administrador): políticas, privacidade, Modo de Jogo, gravação em segundo
  plano, prioridade de GPU, mouse/teclado, inicialização e cursores — sempre
  com backup dos valores originais primeiro.
- **Plano de energia**, guardando o plano anterior para restaurá-lo.
- **Serviços de telemetria e tarefas agendadas**, apenas os dos blocos que
  você escolher.
- **Rede**: DNS, propriedades do adaptador Wi-Fi e parâmetros de TCP, apenas
  nos blocos que você escolher.
- **Arquivos temporários e cache** durante limpeza e manutenção, com
  confirmação antes de apagar.
- **Programas instalados** pelo winget oficial, apenas os que você marcar.
- **Sensores de hardware** lidos do Windows e do driver da placa de vídeo; a
  temperatura da CPU exige o driver opcional PawnIO, que o app pode instalar
  para você pelo winget (`namazso.PawnIO`) apenas quando você clicar para
  instalar, ou você pode instalá-lo por conta própria a partir da fonte
  oficial dele.
- **Biblioteca local da Steam** para a página Biblioteca; nenhum login ou
  senha é pedido, nunca.
- **Internet**: a verificação de atualização contra este repositório do
  GitHub ao abrir, downloads e instalações que você selecionar, páginas
  oficiais que você abrir (incluindo uma busca do Google como alternativa
  para fabricantes desconhecidos, identificada como tal no app) e medição de
  ping/DNS (incluindo um alvo de ping fixo, 1.1.1.1, identificado no app).
  Sem conta, login ou telemetria.

## Requisitos e download

### Requisitos

- Windows 10 ou 11, 64 bits.
- Direitos de administrador apenas para as ações marcadas com um cadeado;
  todo o resto roda em modo normal.
- Nada para instalar: o winposchet é um único `winposchet.exe`
  autossuficiente. Não há instalador, não há zip e não há download do .NET —
  tudo o que o app precisa está incluído dentro do executável.

### Download

> **A v2.2.0 está atualmente em teste e ainda não foi publicada como
> release.** Quando for publicada, o download será o único
> `winposchet.exe` na
> [página de Releases](https://github.com/Winterfoxie/winposchet/releases).
> O SHA-256 abaixo é da build de teste atual da v2.2.0, para quem testa poder
> verificar o arquivo que recebeu; ele será republicado com a release quando
> a v2.2.0 for publicada.

1. Baixe o `winposchet.exe` da
   [página de Releases](https://github.com/Winterfoxie/winposchet/releases)
   quando a v2.2.0 for publicada (ela ainda está em teste).
2. Execute a partir de qualquer pasta — Downloads, Área de Trabalho, um
   pendrive. Não há instalador, não há zip e nada para configurar.
3. O app abre em modo normal. Quando uma ação precisa de administrador, ele
   pede e reabre a si mesmo elevado; o selo ao lado do nome sempre mostra
   qual modo está rodando.

### Aviso do Windows na primeira abertura — esperado

O winposchet ainda não é assinado digitalmente, então na primeira abertura o
SmartScreen do Windows pode mostrar **"O Windows protegeu seu PC"**. Esse
aviso não significa que o arquivo é um vírus: significa que o arquivo é novo
e ainda não construiu reputação. Para abrir o app, clique em
**Mais informações** e depois em **Executar assim mesmo**.

**Nunca desative o Windows Defender, o SmartScreen ou o Smart App Control
para nenhum programa — incluindo o winposchet.** Um programa que pede para
você desligar sua proteção está pedindo exatamente o que um malware pede. O
winposchet nunca pede isso.

Como mantemos o aviso honesto e diminuindo:

- **Enviado à Microsoft antes de cada release.** Como parte do processo de
  release, cada build pública de release é enviada à Microsoft para revisão
  de falso positivo antes de ser anunciada, para que o Windows Defender não
  trate o app como um trojan.
- **SHA-256 publicado.** O hash da build de teste atual da v2.2.0 está
  publicado abaixo. Verifique seu arquivo antes de executá-lo (no
  PowerShell, a partir da pasta onde você o salvou):

  ```powershell
  Get-FileHash .\winposchet.exe -Algorithm SHA256
  ```

  Se o hash for diferente, o arquivo não é o original — apague-o e baixe de
  novo deste repositório.
- **Explicado antes de você baixar.** Esta seção existe para que o aviso
  seja esperado, não uma surpresa.
- **Um arquivo estável.** O mesmo arquivo lançado fica no ar em vez de ser
  reconstruído com frequência, então downloads limpos constroem reputação
  para aquele arquivo exato e o aviso some por conta própria. Reconstruções
  frequentes zerariam essa reputação.

**SHA-256 da build de teste da v2.2.0 (ainda não publicada como release):**

| Arquivo | Tamanho (bytes) | SHA-256 |
| --- | --- | --- |
| `winposchet.exe` | 75,363,704 | `670e61d64ed0752af10f8831c4066b5a303386c728513df8896555566017cec6` |

Orientação completa: [docs/windows-warning.md](docs/windows-warning.md).

### Atualizações

Ao abrir, o winposchet verifica discretamente este repositório em busca de
uma release mais nova e só avisa no rodapé quando uma existe — nada é
baixado até você clicar no aviso e confirmar. A atualização então verifica o
SHA-256 antes de instalar qualquer coisa (e recusa a atualização se o resumo
ou o tamanho do arquivo não baterem), substitui o executável no mesmo lugar
sem deixar duplicatas e guarda uma cópia de volta até a nova versão ter
rodado de forma saudável. Existe uma única versão do winposchet, e ela só
atualiza para uma release mais nova dessa mesma versão única. Suas
configurações em `%AppData%\winposchet` são preservadas entre atualizações.
Veja [requisitos e instalação](docs/requirements-and-install.md).

## Documentação

Os documentos linkados abaixo estão em inglês.

| Comece aqui | Conteúdo |
| --- | --- |
| [Índice da documentação](docs/README.md) | Mapa de tudo abaixo |
| [Guia de auditoria](docs/audit-guide.md) | Como verificar o app contra este repositório |
| [Como funciona](docs/how-it-works.md) | Arquitetura e modelo de execução |
| [Seções principais](docs/main-sections.md) | Cada área do app, página a página |

| Segurança e transparência | Conteúdo |
| --- | --- |
| [O que ele altera](docs/what-it-changes.md) | A lista completa de mudanças por bloco |
| [Local e offline](docs/local-and-offline.md) | O que roda offline e os poucos momentos online |
| [Permissões](docs/permissions.md) | Modo normal vs administrador, sem conta, sem telemetria |
| [Rede e ferramentas embutidas](docs/network-and-embedded-tools.md) | Endpoints contatados e ferramentas embutidas no app |
| [Backup e desfazer de políticas de grupo](docs/gpedit-undo.md) | Como o backup do gpedit é feito e restaurado |
| [Aviso do Windows na primeira abertura](docs/windows-warning.md) | Por que o SmartScreen avisa, como verificar o arquivo e o que nunca desativar |

| Hardware e configuração | Conteúdo |
| --- | --- |
| [Lendo dados do Windows](docs/reading-windows-data.md) | Como sensores e dados do sistema são lidos |
| [Drivers](docs/drivers.md) | Páginas de driver e o driver opcional PawnIO |
| [Requisitos e instalação](docs/requirements-and-install.md) | Requisitos do sistema, download e atualizações |
| [Créditos e termos](docs/credits-and-terms.md) | Créditos, doação opcional e termos de uso |

## Créditos, doações e termos

O winposchet é **100% grátis**, feito por **bezerra17** sem nenhuma intenção
de ganhar dinheiro. Se você usa e quer agradecer, a página Créditos no app
convida pedidos de amizade na Steam para
[esp33y](https://steamcommunity.com/id/esp33y/) — e oferece uma doação em
Bitcoin discreta e totalmente opcional (qualquer quantia, até um dólar) por
um QR code gerado no app a partir do endereço de recebimento
`bc1qmyh3u7q3xzzlzaftpa0rhn60c0kt589u9mvs6f` (apenas rede Bitcoin;
transferências de cripto não podem ser reembolsadas). Doar não desbloqueia
nada — todos os recursos são grátis para todo mundo.

### Créditos

- Método de políticas de grupo baseado no vídeo do **1155 do ET**.
- HUD e referência de recursos inspirados no **ResetExplode**, de
  GustavoReset (MIT), com implementação própria — veja
  [`credits/`](credits/).
- Referência de recursos: **WinUtil**, de ChrisTitusTech (MIT).
- As ferramentas embutidas pertencem aos seus autores: **Timer Resolution**,
  **TCPOptimizer**, **AltSnap** (de RamonUnch), os pacotes **Vision
  Cursor** e o driver opcional **PawnIO** (de namazso), instalado apenas no
  seu clique explícito. Veja
  [rede e ferramentas embutidas](docs/network-and-embedded-tools.md).

### Termos

Engenharia reversa, descompilação, desmontagem ou tentativa de extrair o
código-fonte do winposchet é proibido, exceto onde a lei aplicável permitir
expressamente. Esta camada de auditoria é a parte aberta; o código principal,
o layout e as ideias originais continuam fechados. Veja
[docs/credits-and-terms.md](docs/credits-and-terms.md) e
[LICENSE.md](LICENSE.md).

---

<div align="center">

**winposchet** · por bezerra17 · 100% grátis

Projeto independente, sem afiliação com a Porsche AG ou a Microsoft.

</div>
