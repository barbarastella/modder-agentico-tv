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

### Resultado (depois do teste)

_(preencher depois do teste)_

## Uso de tokens

_(preencher no fim da sessão)_
