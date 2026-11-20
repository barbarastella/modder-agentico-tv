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

_(preencher depois de rodar na TV)_

## Uso de tokens

_(preencher ao fim da etapa)_

## Aceito / refeito / não delegado

- **Aceito:** _(preencher)_
- **Refeito:** _(preencher)_
- **Não delegado:** _(preencher)_
