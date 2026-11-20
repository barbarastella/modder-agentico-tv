# Sessão 03 — Launcher

**Data:** 2026-11-20
**Harness:** Claude Code (extensão do VS Code), com o plugin superpowers
**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Horas gastas:** _(preencher)_

## Ponto de partida

Retomada da [sessão 02](2026-11-20-sessao-02-diagnostico.md): limpeza feita, SmartTube instalado e IPTV abandonado. Falta só a etapa 3 do [plano](../docs/superpowers/plans/2026-11-20-limpeza.md): alterar o launcher ou instalar outro.

Estado da TV no início da sessão:

| Item | Valor |
|---|---|
| Launcher ativo | `com.google.android.tvlauncher` (Android TV padrão) |
| Pacotes | 118 (só um de terceiros: `org.smarttube.stable`) |
| Espaço livre em `/data` | 603 MB |
| RAM | ~918 MB |

Requisitos combinados na sessão 02:

- O launcher precisa ser leve, por causa da pouca RAM e do pouco espaço.
- Precisa manter uma loja de apps (oficial ou não), para instalar apps sem ADB.

## Etapa 3: launcher

### Previsão (antes do teste)

> Prevejo que precisaremos buscar na internet um novo launcher, em vez de apenas alterar a interface do launcher existente. Espero que, dessa forma, muitos dos pacotes instalados que são dependentes do launcher atual também possam ser removidos, liberando ainda mais armazenamento. Espero poder manter a PlayStore como loja oficial e login com minha conta do Google, sem causar problemas.

### Levantamento na TV (somente leitura)

- Candidatos a HOME: `com.google.android.tvlauncher` e `com.android.tv.settings/.system.FallbackHome`. A `com.google.android.tungsten.setupwraith` também está instalada; em alguns aparelhos ela reativa o launcher padrão quando ele é desativado.
- Apps do sistema ligados ao launcher. Todos têm atualizações gravadas em `/data`, a partição com pouco espaço:

| Pacote | Função | Atualização em `/data` |
|---|---|---|
| `com.google.android.tvlauncher` | launcher atual | 13 MB |
| `com.google.android.tvrecommendations` | canais/recomendações da tela inicial | 6,9 MB |
| `com.google.android.katniss` | busca por voz / Assistente | 32 MB |
| `com.google.android.backdrop` | protetor de tela (Ambient) | 7,4 MB |
| **Total** | | **~59 MB** |

- Fora do launcher, mas também ocupando espaço: `com.google.android.youtube.tv` (YouTube oficial), com 49 MB de atualização, que perdeu a função desde que o SmartTube foi instalado.
- `com.android.vending` (Play Store, 26 MB) e `com.google.android.gms` (90 MB) não podem ser mexidos, porque deles dependem a loja e a conta Google.

### Pesquisa de launchers (agente)

- **Projectivy Launcher:** o mais recomendado. Está na Play Store, é gratuito, não tem anúncios e foi atualizado em 02/11/2026. Consegue assumir o botão Home sozinho, por um serviço de acessibilidade. O bloqueio dessa função que saiu nas notícias aconteceu numa atualização do **Google TV**; esta TV usa o Android TV 11, então não deve ser afetada.
- **FLauncher:** é o mais leve e tem código aberto, mas a última versão é de abril de 2023. Ele não assume o botão Home sozinho: é preciso desativar o `tvlauncher` pelo ADB.
- Método com ADB: `pm disable-user --user 0 com.google.android.tvlauncher`. Para reverter, `pm enable`. O risco é o botão Home ficar sem destino, ou a `setupwraith` reativar o launcher padrão.

**Dúvida da usuária:** uma das fontes dizia que uma atualização do Google TV tinha "quebrado" o Projectivy. O agente verificou:

- O problema foi relatado em março de 2026 ([Phonandroid](https://www.phonandroid.com/?p=2687694)), só em aparelhos com **Google TV**. A causa mais provável é um firmware da **TCL**, e não o Google TV em si. O Projectivy parou de abrir sozinho e a TV voltava para o launcher padrão (`launcherx`).
- O contorno relatado usa o ADB: desativar o launcher padrão e a `setupwraith`.
- Esta TV é TCL, mas roda Android TV 11 com o `tvlauncher`, não o Google TV, então não está no grupo afetado. Mesmo que o problema apareça, o ADB já está funcionando e o contorno pode ser aplicado (com o `tvlauncher` no lugar do `launcherx`).
- O agente não conseguiu ler a reportagem original do Android Authority, porque o site recusou o acesso automatizado (HTTP 403).

### Decisões da usuária

- **Launcher escolhido:** Projectivy.
- **YouTube oficial (`com.google.android.youtube.tv`) fica**, mesmo ocupando 49 MB.
- **Intervenção manual:** a usuária instala o Projectivy **com o controle remoto, pela Play Store da TV**. O agente não faz essa instalação, porque precisa da conta Google dela. Isso fica registrado como parte do trabalho que não foi feita pelo agente.

### Instalação do Projectivy (manual, pela usuária)

A usuária instalou o Projectivy pela Play Store e disse que o tinha ativado. O agente conferiu pelo ADB:

| Item | Valor |
|---|---|
| Pacote / versão | `com.spocky.projengmenu` 4.73, instalado em 2026-11-20 às 14:33 |
| Tamanho do APK | 14 MB |
| Espaço livre em `/data` | 603 MB → 622 MB (subiu, apesar da instalação; o sistema deve ter limpado algum cache) |
| RAM do Projectivy aberto | ~119 MB (PSS) |
| Launcher padrão (HOME) | **ainda é o `tvlauncher`** |
| Serviço de acessibilidade | **desligado** (`accessibility_enabled = 0`) |

O Projectivy estava aberto na tela, mas o botão Home ainda não tinha sido assumido por ele, porque o serviço de acessibilidade (`ProjectivyAccessibilityService`) estava desligado.

### Pedido de atualização de sistema e queda do ADB

- Durante a sessão, a TV pediu uma **atualização de sistema de ~800 MB**, mas só havia 622 MB livres em `/data`. O agente recomendou adiar, por três motivos: a falta de espaço; o problema do Projectivy relatado num firmware TCL; e o risco de a atualização desfazer a limpeza e o launcher. **A usuária cancelou a atualização.**
- Depois disso, o ADB ficou `offline` e a TV parou de responder na rede: o ping falhou e nenhum aparelho da rede `192.168.1.x` tinha a porta 5555 aberta. O IP continuava o mesmo e a depuração continuava ligada. A conexão voltou depois que a usuária **reconectou a TV ao Wi-Fi**.

### Ativação do Projectivy pelo ADB

A pedido da usuária, o agente ligou o serviço de acessibilidade do Projectivy:

```
settings put secure enabled_accessibility_services com.spocky.projengmenu/.services.ProjectivyAccessibilityService
settings put secure accessibility_enabled 1
```

- Antes: `null` / `0`. Depois: o serviço apareceu em `Enabled services` no `dumpsys accessibility`.
- Para desfazer: `settings delete secure enabled_accessibility_services` e `settings put secure accessibility_enabled 0`.

### Teste 1: botão Home (falhou)

- **Usuária:** o botão Home continuou abrindo a tela inicial antiga. Nada mudou.
- **Diagnóstico do agente:**
  - O serviço estava **habilitado, mas não conectado** (`Bound services:{}`). O processo do Projectivy nem estava rodando.
  - O Projectivy aparece como candidato a HOME, mas o `tvlauncher` tem prioridade 2 (de sistema) e o Projectivy, prioridade 0. Por isso a TV escolhe o `tvlauncher` sem perguntar.
- **Tentativa 2:** `cmd package set-home-activity --user 0 com.spocky.projengmenu/.ui.home.MainActivity`. O comando respondeu `Success`, mas a TV continuou escolhendo o `tvlauncher`. Desligar e religar a acessibilidade também não fez o serviço se conectar.

### Problema: tela preta depois de reiniciar

- **Usuária:** desligou e ligou a TV, e a tela ficou totalmente preta. A sobreposição do Projectivy sobre o launcher antigo estava ativada.
- **Diagnóstico do agente (depois se viu que estava incompleto, ver a seção seguinte):** a TV estava **sem memória**. Tinha 67 MB de RAM livres de 917 MB, 458 de 599 MB de swap em uso e carga média de **~50**. O `tvlauncher` ocupava 181 MB e usava 65% da CPU, e o Projectivy rodava ao mesmo tempo. O gerenciador de memória da TCL (`com.tcl.guard`, nos logs `TGuardMemoryManager` / `tguard-kill-Gms`) fechava processos o tempo todo, até os do Google. Isso explica a tela preta e também por que o serviço do Projectivy nunca se conectava.
- **Decisão da usuária:** desativar o launcher antigo.

```
pm disable-user --user 0 com.google.android.tvlauncher
```

Para desfazer: `pm enable com.google.android.tvlauncher`.

| Logo depois | Valor |
|---|---|
| HOME | `com.spocky.projengmenu/.ui.home.MainActivity` ✅ |
| Serviço de acessibilidade | **conectado** (`Bound services: Projectivy Launcher`) ✅ |
| `tvlauncher` | `disabled-user` (a `setupwraith` não o reativou) |
| Projectivy | 138 MB de RAM |
| Swap usada | 458 → 312 MB |
| RAM livre | ainda baixa (~32–38 MB) |

### Problema: tela preta continuou com o Projectivy

- **Usuária:** a tela continuou preta. O botão Home deixou de fazer o "clique" e de acender o LED; os outros botões, como Configurações, continuavam fazendo.
- **Diagnóstico do agente:** o print tirado pelo ADB (`screencap`) mostrou que o Android estava desenhando a tela normalmente: o **Projectivy carregado** e, por cima, a **janela da atualização de sistema** (`com.tcl.ttvs`, "Espaço insuficiente… 801 MB… espaço livre: 624 MB"). Essa janela tinha o foco e segurava o botão Home. O agente fechou a janela com `input keyevent KEYCODE_BACK`. Usou o Voltar de propósito, porque a janela tem um botão "Restauração de fábrica".
- **Causa da tela preta:** não era o Projectivy. O Android funcionava, mas a TV não exibia a imagem no painel. **A usuária tirou a TV da tomada e ligou de novo, e a imagem voltou.**
- Depois de religar, o ADB não reconectou de imediato (`offline` / sem resposta), como já tinha acontecido antes.

### Reconexão do ADB depois de tirar a TV da tomada

A TV não respondia nem ao ping. Para o ADB voltar, foram precisos três passos da usuária:

1. desligar e religar a depuração;
2. desligar e religar a internet da TV, que está ligada por **cabo**;
3. autorizar de novo este computador ("Permitir depuração USB?").

**Erro do agente:** ele supôs que a TV usava Wi-Fi e sugeriu "voltar para o Wi-Fi". A TV sempre esteve no cabo.

### RAM e apps em segundo plano

- **Correção do agente:** a carga de processador de ~45–50 aparece mesmo com a TV calma, então parece normal neste aparelho. Não era sinal de travamento, como o agente tinha suposto.
- **Correção do agente:** os 119 MB e 138 MB medidos antes para o Projectivy contavam a memória compartilhada. Pelo PSS, com a TV calma, ele usa **~50 MB**, e o `tvlauncher` usava 181 MB (essa medida também contava a parte compartilhada). Os travamentos vêm da soma do que roda em segundo plano, não do launcher.
- O agente propôs desativar cinco apps. A usuária **manteve** a busca por voz (`katniss`) e o Chromecast (`mediashell`) e mandou desativar os outros três:

```
pm disable-user --user 0 com.google.android.tvrecommendations      # canais do launcher antigo (~21 MB)
pm disable-user --user 0 com.tcl.usercenter                        # conta TCL (~27 MB)
pm disable-user --user 0 com.google.android.apps.nbu.smartconnect.tv  # conexão com o celular (~14 MB)
```

Para desfazer: `pm enable <pacote>`.

| | Antes | Depois |
|---|---|---|
| RAM livre (`free`) | 44 MB | 74 MB |
| Free RAM (`dumpsys meminfo`, inclui cache) | — | 127 MB |
| Swap usada | 375 MB | 348 MB |

O Android usa a memória que sobra para guardar outros apps em cache. Por isso a RAM livre não sobe exatamente os ~62 MB que esses apps ocupavam.

### Resultado (depois do teste)

**A previsão se confirmou em parte.** Item por item:

| Parte da previsão | Resultado |
|---|---|
| Buscar um launcher novo na internet, em vez de mudar o atual | ✅ **Confirmou.** O agente pesquisou e recomendou o Projectivy, e a usuária o instalou pela Play Store. Não houve tentativa de mudar a aparência do `tvlauncher`. |
| Remover muitos pacotes que dependem do launcher atual | ⚠️ **Parcial.** Só **dois** dependiam dele de fato: o próprio `tvlauncher` e o `tvrecommendations`. Os dois foram **desativados**, não removidos. Outros dois foram desativados para economizar RAM, sem ligação com o launcher (`tcl.usercenter` e `smartconnect.tv`). A busca por voz e o Chromecast ficaram, por escolha da usuária. |
| Liberar mais armazenamento | ❌ **Não confirmou.** Desativar um app não apaga o APK nem a atualização dele em `/data`. O espaço livre foi de 603 MB para 617 MB, mesmo com os 14 MB do Projectivy, mas essa variação vem de cache, não dos apps desativados. O ganho real foi de **RAM**: a livre subiu de ~44 MB para ~74 MB. |
| Manter a Play Store e o login no Google sem problemas | ✅ **Confirmou.** A Play Store (`com.android.vending`) e os serviços do Google não foram mexidos, e o Projectivy foi instalado com a conta da usuária. |

**Contratempos que não estavam previstos:**

- O serviço de acessibilidade do Projectivy não assumiu o botão Home enquanto o `tvlauncher` estava ativo. O Projectivy só virou o launcher depois que o antigo foi desativado.
- A TV pediu uma atualização de sistema de 801 MB, com só ~620 MB livres. A janela dessa atualização prendeu o botão Home.
- A tela ficou preta, mas o Android funcionava, como mostrou o print pelo ADB. A imagem só voltou depois de tirar a TV da tomada.
- O ADB caiu duas vezes e só voltou depois de religar a depuração e a rede e de autorizar o computador de novo.
- O agente errou três vezes no diagnóstico: disse que a TV estava no Wi-Fi, interpretou a carga do processador como travamento e mediu a RAM do Projectivy de um jeito que contava a memória compartilhada. As três correções estão nas seções acima.

| Estado da TV no fim da etapa 3 | |
|---|---|
| Launcher | Projectivy 4.73 (`com.spocky.projengmenu`), com serviço de acessibilidade ativo |
| Desativados | `tvlauncher`, `tvrecommendations`, `tcl.usercenter`, `smartconnect.tv` |
| Apps de terceiros | `org.smarttube.stable`, `com.spocky.projengmenu` |
| Espaço livre em `/data` | 617 MB |
| RAM livre | ~74 MB |

## Etapa 3.1: personalização do Projectivy

### O que a usuária quer

- Uma interface mais limpa: **sem imagens passando nem imagem de fundo**.
- **Esconder** as seções de aplicativos móveis e de perfis.
- Se der, **apagar** os apps `com.tcl.copydatatotv`, `com.tcl.tcl_bt_rcu_service`, o de termos de uso (`com.tcl.useragreement`) e o de videochamada.
- Mostrar a lista de apps da TV em **várias linhas**, em vez de uma fileira única que obriga a ficar rolando para o lado.
- Mostrar **Entradas** abaixo da seção de apps, que é a principal e fica no início.
- O ideal são **3 seções**: Aplicativos, Entradas e Configurações/Outros, com todo o resto.

### Previsão (antes do teste)

> Minha previsão é de que não será possível personalizar da forma que eu gostaria, mas encontraremos um meio termo aceitável. Meu objetivo é deixar a interface mais simples e clean, sem poluição visual e que permita encontrar os aplicativos de forma fácil.

### Resultado (depois do teste)

_(preencher depois do teste)_

## Uso de tokens

_(preencher no fim da sessão)_
