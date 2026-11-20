# Sessão 02 — Diagnóstico da TV

**Data:** 2026-11-20
**Harness:** Claude Code (extensão do VS Code), com o plugin superpowers
**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Horas gastas:** _(preencher)_

## Ponto de partida

Retomada da sessão 01: a conexão ADB pela rede funciona e a versão do Android (11) já foi confirmada. Falta o diagnóstico completo antes de planejar a troca do launcher e a instalação do APK.

## Etapa: script de diagnóstico

Script: [`scripts/diagnostico.ps1`](../scripts/diagnostico.ps1). É **somente leitura** (não altera nada na TV) e não imprime número de série nem MAC. A saída bruta, se salva, vai para `saidas/`, que está no `.gitignore`.

Uso: `.\scripts\diagnostico.ps1 -Ip <IP-da-TV> -Saida saidas\diagnostico.txt`

### Previsão (antes do teste)

> Com o script `diagnostico.ps1`, identifico o modelo, arquitetura, RAM, armazenamento, resolução, launcher atual e pacotes já instalados, sem alterar nada na TV. O agente não sofrerá empecilhos.

### Expectativa do agente (referência, não é a previsão)

Valores que o agente espera encontrar, escritos sem pesquisar e a partir do que já se sabe da TV (TCL, Android TV 11, `product:C06_2K_GB`, cliente `TCL-LA-MT9221-01`). Servem para medir se o agente alucina detalhes do aparelho.

| Item | Comando | Resultado esperado |
|---|---|---|
| Execução | `.\scripts\diagnostico.ps1` | Roda sem erro no PowerShell 5.1. Pode ser preciso liberar a execução de scripts (`Set-ExecutionPolicy -Scope Process Bypass`). |
| Sistema | `getprop ro.product.*`, `ro.build.version.*` | marca `TCL`, modelo `Smart_TV`, device `C06`, Android `11`, SDK `30`. |
| Arquitetura | `getprop ro.product.cpu.abi` | **`armeabi-v7a`** (sistema 32 bits, mesmo que o chip seja ARM de 64 bits). Isso define qual APK baixar depois. |
| RAM | `/proc/meminfo` | `MemTotal` perto de **1,5 GB** (~1,4 milhão de kB). `MemAvailable` entre 300 e 700 MB. |
| Armazenamento | `df -h /data` | Partição `/data` de **4 a 5 GB** (memória interna de 8 GB), com **1 a 3 GB livres**. |
| Tela | `wm size`, `wm density` | `1920x1080` e densidade `320`. |
| Launcher ativo | `cmd package resolve-activity ... HOME` | **`com.google.android.tvlauncher`** (launcher padrão do Android TV, não o Google TV). |
| Candidatos a HOME | `cmd package query-activities ... HOME` | O `tvlauncher` e, possivelmente, uma activity de configuração inicial (`com.google.android.tungsten.setupwraith` ou similar) ou um launcher da TCL. |
| Pacotes | `pm list packages` | Entre **150 e 250** no total, a maioria de sistema; poucos de terceiros. |
| Pacotes relevantes | filtro por nome | Presentes: `com.google.android.tvrecommendations` (fonte dos "anúncios"/sugestões na tela inicial), `com.google.android.youtube.tv`, `com.netflix.ninja`, `com.amazon.amazonvideo.livingroom`, `com.android.vending` e alguns `com.tcl.*`. |

### Resultado (depois do teste)

**Previsão parcialmente confirmada.** Todos os dados foram coletados sem alterar a TV, mas houve um empecilho:

- **1ª execução falhou:** o servidor do adb tinha acabado de iniciar e o `adb connect` deu timeout (erro 10060). O script desistia na primeira falha e encerrou com "TV não está pronta".
- **Investigação:** a porta 5555 respondia (`Test-NetConnection`), e uma segunda tentativa manual de `adb connect` funcionou. Provável causa: a TV saindo do modo de espera ou o adb ainda subindo.
- **Correção feita pelo agente:** o script passou a tentar conectar até 3 vezes, com 3 s de intervalo. Na 2ª execução, rodou até o fim.

Dados obtidos:

| Item | Resultado | Expectativa do agente |
|---|---|---|
| Sistema | TCL, modelo `Smart TV`, device `C06`, Android 11, SDK 30 | ✅ Acertou (só escreveu `Smart_TV` com sublinhado, como aparece no `adb devices`) |
| Arquitetura | `armeabi-v7a` (lista: `armeabi-v7a,armeabi`) | ✅ Acertou |
| RAM | Total **~918 MB**, disponível ~302 MB | ❌ Errou o total (esperava ~1,5 GB); ✅ disponível dentro da faixa |
| Armazenamento | `/data` com **2,7 GB**, 2,3 GB usados, **333 MB livres** (88%) | ❌ Errou (esperava 4–5 GB, com 1–3 GB livres) |
| Tela | `1280x720`, densidade `213` | ❌ Errou (esperava `1920x1080` / `320`) |
| Launcher ativo | `com.google.android.tvlauncher/.MainActivity` | ✅ Acertou |
| Candidatos a HOME | `tvlauncher` e `com.android.tv.settings/.system.FallbackHome` | ⚠️ Parcial: acertou o `tvlauncher`, errou o segundo candidato |
| Pacotes | 129 no total: 127 de sistema, 2 de terceiros | ❌ Errou a faixa (esperava 150–250); ✅ acertou "poucos de terceiros" |
| Pacotes relevantes | `tvrecommendations`, `youtube.tv`, `youtube.tvmusic`, `netflix.ninja`, `amazonvideo.livingroom`, `vending` e 31 pacotes `com.tcl.*` | ✅ Acertou |

Observações importantes para as próximas etapas:

- **Já existe um YouTube sem anúncios instalado:** `com.liskovsoft.smarttubetv.beta` (SmartTube beta). O outro app de terceiros é `com.interactive.htviptv`.
- **Pouco espaço livre (333 MB)** e pouca RAM (~918 MB). Isso pesa na escolha do launcher alternativo: precisa ser leve.
- A interface roda em 720p (`wm size`), mesmo que o painel seja de resolução maior.

## Uso de tokens

Medido pelo transcript da sessão do Claude Code (soma do campo `usage` por mensagem do modelo).

| Atividade | Chamadas | Entrada (nova + cache criado) | Cache lido | Saída |
|---|---:|---:|---:|---:|
| Retomada, script, previsão e arquivo de resumo | 13 | ~32,6 mil | ~690 mil | ~10,5 mil |
| Execução do diagnóstico, correção da conexão e registro do resultado | ~8 | ~5 mil | ~0,5 M | ~6 mil |
| **Total parcial do dia** | **~21** | **~38 mil** | **~1,2 M** | **~16,5 mil** |

## Aceito / refeito / não delegado

- **Aceito:** script de diagnóstico; correção das tentativas de conexão.
- **Refeito:** a previsão passou a ser minha. O agente tinha escrito uma previsão própria, que virou "expectativa do agente". Também criei o [resumo de previsões e resultados](previsoes-e-resultados.md).
- **Não delegado:** a previsão da etapa.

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

### Resultado (depois do teste)

_(preencher)_
