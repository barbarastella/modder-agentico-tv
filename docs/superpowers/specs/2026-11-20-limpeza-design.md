# Design: limpeza de apps da TV

**Data:** 2026-11-20
**Tamanho:** mudança pequena (design curto)

## Contexto e motivo

O diagnóstico mostrou só 333 MB livres em `/data` (2,7 GB) e ~918 MB de RAM. A usuária usa apenas o YouTube e o Brasil TV (IPTV). Antes de trocar o YouTube sem anúncios e o launcher, o script remove o que não é usado, para liberar espaço e deixar a interface mais limpa.

Esta é a 1ª de três partes. Depois vêm o YouTube sem anúncios e o launcher novo (com uma loja de apps).

## Objetivos

- Remover os apps que a usuária não usa, por script, a partir do notebook.
- Guardar o que foi removido, para poder desfazer.
- Medir o espaço livre antes e depois.

## Fora do escopo

- Launcher (`com.google.android.tvlauncher`) e recomendações (`com.google.android.tvrecommendations`): ficam para a etapa do launcher, para a TV não ficar sem tela inicial.
- Brasil TV (`com.interactive.htviptv`): a versão atual fica até a usuária fornecer o APK novo. A troca vai ser feita por um script de instalação, numa etapa posterior. O agente não busca nem baixa esse APK, porque é um serviço de IPTV sem licença. O APK é fornecido pela usuária (não delegado).

## Anti-objetivos

- Deixar a TV sem tela inicial, sem loja, sem configurações ou sem controle remoto funcionando.
- Remoção que não dê para desfazer.

## Lista (decidida pela usuária)

**Remover:**

| App | Pacote |
|---|---|
| Netflix | `com.netflix.ninja` |
| Prime Video | `com.amazon.amazonvideo.livingroom` |
| Stan | `au.com.stan.and` |
| Rakuten TV | `tv.wuaki.apptv` |
| Google Play Filmes | `com.google.android.videos` |
| Google Play Jogos | `com.google.android.play.games` |
| YouTube Music | `com.google.android.youtube.tvmusic` |
| Alexa da TCL | `com.tcl.smartalexa` |
| TCL Channel (acrescentado depois do plano) | `com.tcl.waterfall.overseas` |
| SmartTube beta (não funciona) | `com.liskovsoft.smarttubetv.beta` |

**Manter:**

- Chromecast (`com.google.android.apps.mediashell`)
- YouTube oficial (`com.google.android.youtube.tv`)
- Busca por voz (`com.google.android.katniss`, `com.google.android.tv.assistant`)
- Play Store (`com.android.vending`)
- Serviços do Google
- Configurações
- Pacotes `com.tcl.*` de sistema
- Brasil TV

## Abordagens

1. **`pm uninstall --user 0` (escolhida).** Remove o app para o usuário da TV e apaga as atualizações e os dados em `/data`. Apps de fábrica continuam na partição de sistema e voltam com `cmd package install-existing <pacote>`. O SmartTube, que é de terceiros, é removido de vez; para voltar, precisa reinstalar o APK.
2. **`pm disable-user --user 0`.** Só esconde o app e não libera espaço. Descartada, porque espaço é o motivo da limpeza.
3. **Remover da partição de sistema.** Exige root e não dá para desfazer. Descartada.

## Decisões do agente (a usuária pode corrigir)

- Script `scripts/limpeza.ps1`, com o mesmo padrão do `diagnostico.ps1`: parâmetro `-Ip` e até 3 tentativas de conexão.
- A lista de pacotes fica num arquivo `scripts/pacotes-remover.txt`, um por linha, para dar para editar sem mexer no código.
- Modo `-Simular`, que mostra o que seria removido, sem remover nada.
- Pacote que não existe na TV é pulado com aviso, sem erro.
- Mede o espaço livre em `/data` antes e depois.
- Os removidos vão para `saidas/removidos-<data>.txt`.
- Script `scripts/restaurar.ps1`, que reinstala de volta os apps de fábrica a partir desse arquivo.

## Fica para quem implementar

- Formato exato das mensagens.
- Tratamento de saída inesperada do `pm`.
