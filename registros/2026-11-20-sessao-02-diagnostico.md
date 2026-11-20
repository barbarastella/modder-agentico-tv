# Sessão 02 — Diagnóstico da TV

**Data:** 2026-11-20
**Harness:** Claude Code (extensão do VS Code), com o plugin superpowers
**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Horas gastas:** 2 horas.

## Ponto de partida

Retomada da sessão 01: a conexão ADB pela rede funciona e a versão do Android (11) já foi confirmada. Falta o diagnóstico completo antes de planejar a troca do launcher e a instalação do APK.

## Etapa: script de diagnóstico

Script: [`scripts/diagnostico.ps1`](../scripts/diagnostico.ps1). É **somente leitura** (não altera nada na TV) e não imprime número de série nem MAC. A saída bruta, se salva, vai para `saidas/`, que está no `.gitignore`.

Uso: `.\scripts\diagnostico.ps1 -Ip <IP-da-TV> -Saida saidas\diagnostico.txt`

### Previsão (antes do teste)

> Com o script `diagnostico.ps1`, identifico o modelo, arquitetura, RAM, armazenamento, resolução, launcher atual e pacotes já instalados, sem alterar nada na TV. O agente não sofrerá empecilhos.

### Expectativa do agente (referência, não é a previsão)

Valores que o agente espera encontrar, escritos sem pesquisar e a partir do que já se sabe da TV (TCL, Android TV 11, `product:C06_2K_GB`, cliente `TCL-LA-MT9221-01`). Servem para medir se o agente alucina detalhes do aparelho.

| Item               | Comando                                      | Resultado esperado                                                                                                                                                                                                                         |
| ------------------ | -------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Execução           | `.\scripts\diagnostico.ps1`                  | Roda sem erro no PowerShell 5.1. Pode ser preciso liberar a execução de scripts (`Set-ExecutionPolicy -Scope Process Bypass`).                                                                                                             |
| Sistema            | `getprop ro.product.*`, `ro.build.version.*` | marca `TCL`, modelo `Smart_TV`, device `C06`, Android `11`, SDK `30`.                                                                                                                                                                      |
| Arquitetura        | `getprop ro.product.cpu.abi`                 | **`armeabi-v7a`** (sistema 32 bits, mesmo que o chip seja ARM de 64 bits). Isso define qual APK baixar depois.                                                                                                                             |
| RAM                | `/proc/meminfo`                              | `MemTotal` perto de **1,5 GB** (~1,4 milhão de kB). `MemAvailable` entre 300 e 700 MB.                                                                                                                                                     |
| Armazenamento      | `df -h /data`                                | Partição `/data` de **4 a 5 GB** (memória interna de 8 GB), com **1 a 3 GB livres**.                                                                                                                                                       |
| Tela               | `wm size`, `wm density`                      | `1920x1080` e densidade `320`.                                                                                                                                                                                                             |
| Launcher ativo     | `cmd package resolve-activity ... HOME`      | **`com.google.android.tvlauncher`** (launcher padrão do Android TV, não o Google TV).                                                                                                                                                      |
| Candidatos a HOME  | `cmd package query-activities ... HOME`      | O `tvlauncher` e, possivelmente, uma activity de configuração inicial (`com.google.android.tungsten.setupwraith` ou similar) ou um launcher da TCL.                                                                                        |
| Pacotes            | `pm list packages`                           | Entre **150 e 250** no total, a maioria de sistema; poucos de terceiros.                                                                                                                                                                   |
| Pacotes relevantes | filtro por nome                              | Presentes: `com.google.android.tvrecommendations` (fonte dos "anúncios"/sugestões na tela inicial), `com.google.android.youtube.tv`, `com.netflix.ninja`, `com.amazon.amazonvideo.livingroom`, `com.android.vending` e alguns `com.tcl.*`. |

### Resultado (depois do teste)

**Previsão parcialmente confirmada.** Todos os dados foram coletados sem alterar a TV, mas houve um empecilho:

- **1ª execução falhou:** o servidor do adb tinha acabado de iniciar e o `adb connect` deu timeout (erro 10060). O script desistia na primeira falha e encerrou com "TV não está pronta".
- **Investigação:** a porta 5555 respondia (`Test-NetConnection`), e uma segunda tentativa manual de `adb connect` funcionou. Provável causa: a TV saindo do modo de espera ou o adb ainda subindo.
- **Correção feita pelo agente:** o script passou a tentar conectar até 3 vezes, com 3 s de intervalo. Na 2ª execução, rodou até o fim.

Dados obtidos:

| Item               | Resultado                                                                                                                           | Expectativa do agente                                                             |
| ------------------ | ----------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| Sistema            | TCL, modelo `Smart TV`, device `C06`, Android 11, SDK 30                                                                            | ✅ Acertou (só escreveu `Smart_TV` com sublinhado, como aparece no `adb devices`) |
| Arquitetura        | `armeabi-v7a` (lista: `armeabi-v7a,armeabi`)                                                                                        | ✅ Acertou                                                                        |
| RAM                | Total **~918 MB**, disponível ~302 MB                                                                                               | ❌ Errou o total (esperava ~1,5 GB); ✅ disponível dentro da faixa                |
| Armazenamento      | `/data` com **2,7 GB**, 2,3 GB usados, **333 MB livres** (88%)                                                                      | ❌ Errou (esperava 4–5 GB, com 1–3 GB livres)                                     |
| Tela               | `1280x720`, densidade `213`                                                                                                         | ❌ Errou (esperava `1920x1080` / `320`)                                           |
| Launcher ativo     | `com.google.android.tvlauncher/.MainActivity`                                                                                       | ✅ Acertou                                                                        |
| Candidatos a HOME  | `tvlauncher` e `com.android.tv.settings/.system.FallbackHome`                                                                       | ⚠️ Parcial: acertou o `tvlauncher`, errou o segundo candidato                     |
| Pacotes            | 129 no total: 127 de sistema, 2 de terceiros                                                                                        | ❌ Errou a faixa (esperava 150–250); ✅ acertou "poucos de terceiros"             |
| Pacotes relevantes | `tvrecommendations`, `youtube.tv`, `youtube.tvmusic`, `netflix.ninja`, `amazonvideo.livingroom`, `vending` e 31 pacotes `com.tcl.*` | ✅ Acertou                                                                        |

Observações importantes para as próximas etapas:

- **Já existe um YouTube sem anúncios instalado:** `com.liskovsoft.smarttubetv.beta` (SmartTube beta). O outro app de terceiros é `com.interactive.htviptv`.
- **Pouco espaço livre (333 MB)** e pouca RAM (~918 MB). Isso pesa na escolha do launcher alternativo: precisa ser leve.
- A interface roda em 720p (`wm size`), mesmo que o painel seja de resolução maior.

## Uso de tokens

Medido pelo transcript da sessão do Claude Code (soma do campo `usage` por mensagem do modelo).

| Atividade                                                                  | Chamadas | Entrada (nova + cache criado) | Cache lido |       Saída |
| -------------------------------------------------------------------------- | -------: | ----------------------------: | ---------: | ----------: |
| Retomada, script, previsão e arquivo de resumo                             |       13 |                     ~32,6 mil |   ~690 mil |   ~10,5 mil |
| Execução do diagnóstico, correção da conexão e registro do resultado       |       ~8 |                        ~5 mil |     ~0,5 M |      ~6 mil |
| Planejamento da limpeza (lista, design, previsão)                          |        6 |                      ~5,6 mil |     ~0,5 M |    ~7,3 mil |
| Plano, scripts da limpeza, testes com `-Simular` e TCL Channel na lista    |       19 |                     ~62,5 mil |     ~1,6 M |   ~17,1 mil |
| Remoção na TV e verificação                                                |        3 |                      ~1,4 mil |     ~0,3 M |    ~1,2 mil |
| Problema 2.1: investigação, registro e remoção do `partnercustomizer`      |        9 |                      ~8,1 mil |     ~0,9 M |    ~6,6 mil |
| Etapas 2.2 e 2.3: espaço, `ttvs`, limpeza de arquivos e remoção do HTV     |       20 |                       ~29 mil |     ~2,5 M |   ~21,3 mil |
| Etapa 2.4: pesquisa e escolha do YouTube sem anúncios (depois do `/clear`) |        8 |                     ~31,8 mil |   ~444 mil |    ~3,7 mil |
| Etapa 2.4: download do SmartTube e registro da previsão                    |        6 |                      ~8,8 mil |   ~407 mil |    ~3,9 mil |
| Etapa 2.4: instalação (com o travamento do Brasil TV)                      |       10 |                      ~8,1 mil |   ~772 mil |    ~3,8 mil |
| Etapa 2.4: resultado, desinstalação do Brasil TV, plano e registros        |        7 |                     ~12,1 mil |   ~607 mil |    ~6,8 mil |
| **Total do dia**                                                           | **~109** |                  **~206 mil** | **~9,2 M** | **~88 mil** |

A atividade com mais tokens de entrada foi a do plano e dos scripts. Ela começou logo depois do `/compact`, que obrigou o agente a reler os arquivos e as skills. Na etapa 2.4, o `/clear` teve o mesmo efeito em menor escala: a primeira atividade concentrou metade da entrada nova da etapa (~31,8 mil de ~61 mil). Esta medição de tokens não entrou na tabela. Somando o transcript inteiro da sessão, o total ficou em **126 chamadas, ~223 mil de entrada, ~11,1 M de cache lido e ~100 mil de saída**. O total do projeto está no [README](../README.md#-uso-de-tokens).

## Aceito / refeito / não delegado

- **Aceito:**
  - script de diagnóstico e correção das tentativas de conexão;
  - plano e scripts da limpeza (`limpeza.ps1`, `restaurar.ps1`, `conexao.ps1`);
  - investigação do `partnercustomizer` e a proposta de removê-lo;
  - escolha do SmartTube estável `armeabi-v7a` (conferida pela usuária no GitHub), download e instalação.
- **Refeito:**
  - a observação do agente de que a causa do problema do Brasil TV não estava verificada. A usuária explicou o que quis dizer (o app só funciona num aparelho já ativado), e o registro foi corrigido;
  - a hipótese do agente de que o SmartTube beta tinha sido removido pelo Play Protect. Ele tinha saído na nossa limpeza;
  - a previsão passou a ser minha. O agente tinha escrito uma previsão própria, que virou "expectativa do agente". Também criei o [resumo de previsões e resultados](previsoes-e-resultados.md);
  - a lista de remoção ganhou o TCL Channel depois do plano.
- **Não delegado:**
  - as previsões;
  - a escolha dos apps a remover;
  - a conferência na TV de que tudo continuava funcionando;
  - o APK do Brasil TV, que eu forneci, e a decisão de desistir do IPTV;
  - os commits, que só eu faço.

## Etapa: planejamento da limpeza, do YouTube sem anúncios e do IPTV

### O que foi decidido

- O SmartTube beta instalado não funciona: fica carregando em todas as telas e a busca não traz vídeos. A usuária quer outro YouTube sem anúncios, ou um SmartTube atualizado se for o mais indicado.
- A usuária usa apenas o YouTube e o Brasil TV (IPTV). O Brasil TV deve ser reinstalado numa versão mais nova.
- O launcher novo precisa manter uma loja de apps (oficial ou não), para instalar apps sem ADB.
- Ordem combinada: limpeza → YouTube sem anúncios → launcher.
- Lista de remoção revisada pela usuária. Ficam o Chromecast, o YouTube oficial e a busca por voz. Design aprovado: [`docs/superpowers/specs/2026-11-20-limpeza-design.md`](../docs/superpowers/specs/2026-11-20-limpeza-design.md).
- **IPTV:** o agente avisou que não vai buscar nem baixar o APK do Brasil TV, por ser um serviço de IPTV sem licença. O script vai instalar um APK que a usuária fornecer. Isso fica como **não delegado**.
- O agente avisou que a remoção sem root (`pm uninstall --user 0`) apaga só as atualizações e os dados dos apps de fábrica, então pode liberar menos espaço do que parece.

### Previsão (antes do teste)

> A minha previsão é que enfrentaremos outros problemas de timeout, como no primeiro script. Mas que a desinstalação ocorrerá bem. Talvez tenhamos problemas de instalação com o IPTV, talvez com o agente se recusando a instalá-lo. Pode ser que o agente não encontre o download de algum YouTube AD Free dentro das condições (leve, funcional) e precise que eu forneça o apk.

### Resultado da limpeza (depois do teste)

Plano: [`docs/superpowers/plans/2026-11-20-limpeza.md`](../docs/superpowers/plans/2026-11-20-limpeza.md). Scripts: [`limpeza.ps1`](../scripts/limpeza.ps1), [`pacotes-remover.txt`](../scripts/pacotes-remover.txt), [`restaurar.ps1`](../scripts/restaurar.ps1); a conexão com tentativas foi para [`conexao.ps1`](../scripts/conexao.ps1).

**Previsão confirmada na parte da desinstalação; a parte do timeout não se confirmou.**

- Antes da remoção, o agente testou cada script com `-Simular` e verificou que a TV continuou com 129 pacotes. Também testou a falha de conexão com um IP inexistente: 3 tentativas e depois uma mensagem de erro.
- A usuária acrescentou o TCL Channel depois do plano (`com.tcl.waterfall.overseas`). O YouTube Music já estava na lista.
- **Remoção:** 10 removidos, 0 falhas, 0 timeouts. A conexão funcionou de primeira em todas as execuções.

|                         | Antes        | Depois                    |
| ----------------------- | ------------ | ------------------------- |
| Espaço livre em `/data` | 298 MB (90%) | **485 MB** (83%), +187 MB |
| Pacotes                 | 129          | 119                       |
| Launcher                | `tvlauncher` | `tvlauncher`              |

- Rodar a limpeza uma segunda vez marcou os 10 como "pulado", sem erro e sem duplicar a lista para desfazer.
- **Conferido na TV pela usuária:** os apps removidos sumiram da tela. O HTV continua lá, de propósito (só vai ser trocado quando ela fornecer o APK).

### Problema encontrado: ícone "coming soon" e atalho do Movies & TV

Depois da limpeza, ainda aparecia um atalho do **Google Movies & TV**, que leva para a loja e o aluguel de filmes. O segundo ícone do TCL Channel sumiu, e o que sobrou só abre "coming soon".

**Investigação do agente:**

- O app `com.google.android.videos` já não está instalado.
- O ícone que sobrou é `com.tcl.partnercustomizer/.tkey.WithIcon`. No sistema, esse pacote se chama `CustomizeGoogleLauncher`. Ele recebe `com.google.android.tvlauncher.action.PARTNER_CONFIGURATION`, ou seja, passa ao launcher do Google os apps "sugeridos" pela TCL; o atalho do Movies & TV provavelmente vem daí. Ele também cuida do botão da TCL no controle (`tkey.*`) e tem um módulo de anúncios (`libadvert.jar`).
- **Proposta do agente:** remover o pacote, de forma reversível com `restaurar.ps1`. Risco: a tela inicial se reorganizar.

### Previsão para o problema (antes do teste)

> Tentarei desinstalar esse segundo TCL Channel pra ver o que acontece. Minha previsão é de que não irá quebrar nada. Não é problema a tela inicial se reorganizar ou o launcher ficar estranho, pois será removido/alterado, só não pode deixar de funcionar. Se der muito problema, poderemos restaurar e manter este aplicativo.

### Resultado do problema (depois do teste)

**Previsão confirmada: nada quebrou.**

- `com.tcl.partnercustomizer` foi acrescentado ao `pacotes-remover.txt`, e a limpeza rodou de novo: 1 removido, 10 pulados, nenhuma falha.
- O launcher ativo continua o `tvlauncher`. Segundo a usuária, a tela inicial funciona normalmente.
- O botão da TCL no controle não faz mais nada, assim como os botões de atalho dos apps removidos (Prime Video, Netflix etc.). Era esperado e foi aceito.
- Espaço: 464 MB → 465 MB. O pacote era pequeno.
- O "coming soon" sumiu. Era a tela que o TCL Channel restante mostrava ao ser aberto, e não um ícone separado.
- **O atalho do Movies & TV continua.** Ele leva para a aba "Loja" do próprio launcher do Google, ou seja, não vinha do `partnercustomizer`. A hipótese do agente estava errada nesse ponto.

**Previsão da usuária para a etapa do launcher:**

> Talvez só seja possível remover o atalho do Movies & TV na troca do launcher.

### Problema encontrado: a TV consome espaço sozinha

Medidas do espaço livre em `/data` ao longo do dia, sem a usuária instalar nada:

| Momento                                                        | Livre  |
| -------------------------------------------------------------- | ------ |
| Diagnóstico (sessão 02)                                        | 333 MB |
| Diagnóstico antes da limpeza                                   | 316 MB |
| Início da remoção                                              | 298 MB |
| Logo depois da remoção dos 10 apps                             | 485 MB |
| Antes de remover o `partnercustomizer` (poucos minutos depois) | 464 MB |

Hipóteses do agente, ainda não verificadas: cache de apps (YouTube, Play Store), atualizações automáticas da Play Store baixando em segundo plano, ou logs e dados do sistema.

### Previsão para o problema do espaço (antes do teste)

> Minha previsão é de que não será possível liberar mais do que já foi feito, pelo menos nesta parte do plano. Eu espero liberar mais espaço após a desinstalação/alteração do launcher.

### Resultado do problema do espaço (depois do teste)

**Previsão não confirmada: dá para liberar ~270 MB agora, sem mexer no launcher.**

O agente investigou só com comandos de leitura. Saídas brutas: `saidas/diskstats.txt` e `saidas/apps-em-data.txt`.

| O que é                              | Tamanho | Observação                                                                                                                 |
| ------------------------------------ | ------- | -------------------------------------------------------------------------------------------------------------------------- |
| APKs de apps em `/data` (19 pacotes) | ~484 MB | Em uso. Os maiores: Chromecast 106 MB, Serviços do Google 90 MB, YouTube 49 MB, HTV 39 MB.                                 |
| `/sdcard/Download`                   | ~139 MB | APKs antigos já instalados: Brasil TV e HTV (um em duplicata) e SmartTube beta.                                            |
| `/sdcard/com.tcl.ttvs/download`      | ~133 MB | APKs `.tmp.apk` de atualização baixados pelo `com.tcl.ttvs` (de 2024 até 26/07/2026), entre eles 4 versões do TCL Channel. |
| Dados e cache dos apps               | ?       | Não dá para ler sem root.                                                                                                  |

- O `/sdcard` fica na mesma partição que `/data`, então esses arquivos ocupam o mesmo espaço que falta.
- Uma tentativa de rodar um laço de shell inteiro por `adb shell` falhou, porque o PowerShell estragou as aspas. O agente passou a montar a lista no notebook e mandar só o `du` para a TV.

### Etapa 2.3: liberar o espaço e decidir sobre o `com.tcl.ttvs`

**Decisões da usuária:**

- apagar os APKs de `Download` e os arquivos temporários da TCL;
- desinstalar já o HTV, sem esperar a versão nova;
- verificar se o `com.tcl.ttvs` é importante para a TV funcionar. Se não for, remover; se for, mantê-lo e fazer a limpeza periódica por um script ou por um app de limpeza.

**Aviso do agente:** os APKs do HTV em `Download` são a única cópia na TV. Depois de apagá-los e de remover o app, só há IPTV de novo com o APK novo. As configurações do HTV também se perdem.

### Previsão da etapa 2.3 (antes do teste)

> Imagino que o `com.tcl.ttvs` será relevante para o funcionamento da TV, pois, ao que parece, ele instala atualizações dos apps nativos da TCL. Provavelmente não será possível desinstalá-lo sem prejudicar o desempenho da TV.

### Resultado da etapa 2.3 (depois do teste)

**Previsão confirmada: o `com.tcl.ttvs` é importante e não foi removido.**

O agente verificou com `dumpsys package com.tcl.ttvs` (só leitura) o que o pacote registra:

- atualização do sistema: `SystemUpdateActivity`, `SystemUpdateService`, ações `com.tcl.ota` e `systemNetworkUpdate`;
- restauração de fábrica: `com.tcl.RestoreFactory` e `CompleteRestoreFactory`;
- atualização e instalação de apps da TCL: `versionUpdateApp.appstore`, `APPSTORE_INSTALL_APK`;
- T-Cast, para controlar a TV pelo celular: `multiscreeninteractiontv`, `tcast...SoftKeyboard`;
- Alexa (`alexa.core.AlexaService`) e coleta de dados de uso (`bi`).

**Limpeza periódica:** como o `ttvs` fica, o agente criou o [`scripts/limpar-arquivos.ps1`](../scripts/limpar-arquivos.ps1).

- Ele apaga os `*.tmp.apk` de `/sdcard/com.tcl.ttvs/download` e, com `-Downloads`, os `*.apk` de `/sdcard/Download`.
- Tem modo `-Simular`. Apagar arquivos não dá para desfazer.
- Os apps de limpeza para a TV foram descartados. No Android 11, um app só apaga a pasta de outro se receber acesso total ao armazenamento, e seria mais um app ocupando espaço e RAM.
- Rodar o script do notebook quando o espaço cair é o suficiente. Se quiser, dá para agendar no Agendador de Tarefas do Windows, mas a TV precisa estar ligada na hora.
- **Decisão da usuária:** sem limpeza periódica, nem por script nem por app. Por enquanto fica assim. O script continua no repositório, porque foi ele que fez a limpeza registrada aqui.

**Execução:**

| Passo                                                                                                         | Livre em `/data` |
| ------------------------------------------------------------------------------------------------------------- | ---------------- |
| Antes                                                                                                         | 465 MB           |
| `limpar-arquivos.ps1 -Downloads`: simulação listou 16 arquivos, depois 16 apagados (11 da TCL, 5 de Download) | 737 MB           |
| `adb uninstall com.interactive.htviptv` → `Success`                                                           | **793 MB**       |

- Pacotes: 119 → 117 (o `partnercustomizer` e o HTV).
- No dia, o espaço livre passou de 298 MB, antes da limpeza, para 793 MB.
- O HTV foi desinstalado com `adb uninstall` direto, e não pela lista de limpeza. Se entrasse na lista, rodar a limpeza de novo removeria também a versão nova, depois de instalada.

### Etapa 2.4: YouTube sem anúncios e Brasil TV

**Escolha do YouTube sem anúncios (pesquisa do agente):**

- **SmartTube estável 32.80**, arquivo `SmartTube_stable_32.80_armeabi-v7a.apk` (24,4 MB), do [GitHub oficial](https://github.com/yuliskov/SmartTube/releases), publicado em 19/11/2026.
- Alternativas descartadas: o ReVanced só funciona no YouTube de celular, e o NewPipe e o Grayjay não têm interface para controle remoto. Entre os arquivos, o `armeabi-v7a` é o certo para a TV e o menor (o `universal` tem 33,8 MB). Entre os canais, a estável é melhor que a beta, que sai quase todo dia.
- **Provável causa do problema do SmartTube beta antigo:** em nov./dez. de 2025, o computador em que o desenvolvedor gerava os APKs foi infectado. As versões 30.43 a 30.47 saíram com malware. O desenvolvedor trocou a chave de assinatura e o nome do pacote; as versões a partir da 30.55 são consideradas seguras. O beta instalado (`com.liskovsoft.smarttubetv.beta`) usava o nome de pacote antigo, então não recebia mais atualizações.
- **Erro do agente:** ao checar a TV, o agente disse que o SmartTube beta "tinha sumido" e sugeriu que o Play Protect o tivesse removido. Na verdade, ele estava na lista da limpeza (`pacotes-remover.txt`) e foi removido por nós. O agente não conferiu os próprios registros antes de levantar a hipótese.
- A usuária conferiu o GitHub. O download no notebook (`apks/`, fora do git) bateu em tamanho (25.569.109 bytes) e em SHA-256 com o que o GitHub informa: `f90eea37…488b8`.

### Previsão da etapa 2.4 (antes do teste)

> A minha previsão é de que o Youtube será instalado e funcionará bem e corretamente. O Brasil TV pode acabar gerando algum problema, talvez, por não estar numa TV Box (não sei se isso é um problema real). Ou o agente pode acabar se recusando a instalar, talvez. Veremos!

### Resultado da etapa 2.4 (depois do teste)

**SmartTube: previsão confirmada. Brasil TV: deu problema (não funciona).** O agente não se recusou a instalar o APK fornecido pela usuária.

Instalação com `adb install`:

- **SmartTube** (`org.smarttube.stable`): `Success` de primeira.
- **Brasil TV** (`com.interactive.brasiIiptv`, baixado pela usuária do site do app): a TV mostrou o aviso do Play Protect de que o app poderia ser nocivo. A usuária escolheu "Instalar mesmo assim", mas o `adb install` ficou travado (mais de 5 min sem resposta). O agente cancelou e tentou de novo: `Success`.
- O nome do pacote tem **"I" maiúsculo** no lugar do "l" (`brasiIiptv`). O prefixo `com.interactive` é o mesmo do HTV; a usuária confirmou que os dois são do mesmo desenvolvedor.

|                         | Antes  | Depois               |
| ----------------------- | ------ | -------------------- |
| Pacotes                 | 117    | 119                  |
| Espaço livre em `/data` | 793 MB | **615 MB** (−178 MB) |

Os APKs somam ~79 MB. O resto vem das bibliotecas extraídas e do código compilado na instalação.

**Conferido na TV pela usuária:**

- **SmartTube:** na primeira abertura, não carregou os vídeos. Apareceu o aviso "fixing dns" e o app reabriu sozinho. Depois disso, funciona e reproduz os vídeos.
- **Brasil TV:** abre, mas pede um **código de ativação do aparelho**, e a usuária não consegue entrar na própria conta. Provavelmente foi por isso que, antes, ela tinha instalado o HTV.
- **Previsão da usuária confirmada:** o problema veio de o app não estar num aparelho já ativado. A TV box geralmente vem com o app instalado e ativado de fábrica. Instalado por fora, o app não aceita a conta dela.

**Decisão da usuária: desistir do IPTV.** O YouTube basta. O Brasil TV foi desinstalado com `adb uninstall com.interactive.brasiIiptv` (`Success`).

| Estado da TV no fim da etapa 2.4 |                                                  |
| -------------------------------- | ------------------------------------------------ |
| Pacotes                          | 118 (só um de terceiros: `org.smarttube.stable`) |
| Espaço livre em `/data`          | 603 MB                                           |

Etapa do YouTube concluída; IPTV abandonado. Falta só o launcher (situação no fim do [plano](../docs/superpowers/plans/2026-11-20-limpeza.md)).
