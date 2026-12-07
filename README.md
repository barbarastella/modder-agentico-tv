# Modder Agêntico para TV

Este repositório acompanha a idealização e implementação do trabalho final da disciplina de Programação Agêntica, professor Me. Elder Bernardi.

> **Artigo final:** [artigo/artigo.pdf](artigo/artigo.pdf).

## 🔘 Proposta

1. **Curiosidade**: Como um agente de IA se sai escrevendo scripts de provisionamento e alteração de sistema via ADB para Android TV? Consigo delegar a ele a orquestração de permissões e a pesquisa de comandos sem que ele alucine?

2. **Hipótese**: Espero que o agente escreva muito bem a estrutura do script e os comandos ADB básicos. Imagino ocorrer alucinações com pacotes do sistema da TV ou URLs de download de aplicativos. Acredito que precisarei corrigir erros de permissões, por exemplo.

3. **Cenário**: Uma usuária comprou uma TV nova e está incomodada com a interface poluída, lenta, cheia de propagandas e aplicativos irrelevantes. Ela gostaria de rodar um script no seu notebook que se conectasse à TV, alterasse a interface feia, removesse os anúncios e instalasse um YouTube sem propaganda, tudo de forma automatizada.

4. **Produto**: Conjunto de scripts que utiliza ADB (Android Debug Bridge) via rede local para automatizar a instalação de aplicativos terceiros e alterar configurações do sistema para mudar o launcher padrão.

5. **Observações**: Pretendo anotar o tempo gasto quando o agente sugerir comandos que a TV recusa por falta de permissões. O registro estará na seção `Registros` deste README.md, informando o que precisei buscar manualmente sobre o sistema para corrigir as alucinações, caso aconteçam.

6. **Riscos**: O sistema pode impedir o acesso e a alteração do launcher como medida de segurança, podendo ser necessário que o agente busque formas de contornar as barreiras. Isso pode gerar bloqueios, exigindo hard reset da TV.

## 📒 Registros

Cada sessão de trabalho tem um arquivo próprio em [`registros/`](registros/), com data, previsões feitas antes de cada teste e resultados obtidos depois (em commits separados, para preservar a linha do tempo).

**Resumo rápido:** [previsões e resultados de cada etapa](registros/previsoes-e-resultados.md).

| Data       | Sessão                                                                                        | Horas   | Chamadas | Entrada (nova + cache criado) | Cache lido |    Saída |
| ---------- | --------------------------------------------------------------------------------------------- | ------- | -------: | ----------------------------: | ---------: | -------: |
| 2026-11-19 | [01 — Planejamento inicial](registros/2026-11-19-sessao-01-planejamento.md)                   | ~30 min |       32 |                       ~68 mil |    ~1,74 M |  ~24 mil |
| 2026-11-20 | [02 — Diagnóstico, limpeza e YouTube](registros/2026-11-20-sessao-02-diagnostico.md)          | 2h      |      126 |                      ~223 mil |    ~11,1 M | ~100 mil |
| 2026-11-20 | [03 — Launcher](registros/2026-11-20-sessao-03-launcher.md)                                   | 2h10    |      113 |                      ~117 mil |    ~10,3 M |  ~60 mil |
| 2026-11-20 | Consolidação final dos registros (sem arquivo próprio; mudanças neste README e nos registros) | —       |      ~18 |                       ~72 mil |    ~1,45 M |  ~18 mil |

### O que foi feito em cada sessão

- **01 — Planejamento:** o agente leu o enunciado e propôs a forma do registro (pasta `registros/`, previsão e resultado em commits separados, teto de gasto). Eu ativei a depuração na TV e a primeira conexão ADB pela rede funcionou.
- **02 — Diagnóstico, limpeza e YouTube:** o agente escreveu o script de diagnóstico, os scripts de limpeza e restauração e o de limpeza de arquivos. Removemos 10 apps de fábrica e o SmartTube beta antigo, apagamos APKs esquecidos e liberamos espaço (de 298 MB para 793 MB livres). O agente achou e baixou o SmartTube, e eu conferi a fonte. Eu escolhi o que remover e testei tudo na TV. O IPTV não funcionou fora de uma TV box, e desisti dele.
- **03 — Launcher:** o agente pesquisou launchers e eu escolhi o Projectivy, que instalei pela Play Store. O agente ligou a acessibilidade, desativou o launcher antigo e alguns apps em segundo plano, e diagnosticou a tela preta por print. Eu cancelei a atualização de sistema, tirei a TV da tomada, reconectei a rede e personalizei o Projectivy pelo controle.

## 📊 Uso de tokens

Medido pelos transcripts do Claude Code: a soma do campo `usage` de cada mensagem do modelo, com os subagentes. As tabelas dentro de cada sessão foram medidas antes do fechamento e por isso somam um pouco menos; os números abaixo vêm dos transcripts inteiros. O uso foi pela assinatura Claude Pro, então o custo é a mensalidade fixa e o limite de uso nunca foi atingido.

| Medida              | Estimativa ([sessão 01](registros/2026-11-19-sessao-01-planejamento.md#estimativa-de-gasto-teto-de-referência)) | Real                   | Real / teto |
| ------------------- | --------------------------------------------------------------------------------------------------------------- | ---------------------- | ----------: |
| Sessões             | 8 a 12                                                                                                          | **3** (+ consolidação) |           — |
| Chamadas por sessão | 30 a 60                                                                                                         | **~90**                |           — |
| Chamadas no total   | 240 a 720 (8 a 12 sessões × 30 a 60)                                                                            | **~289**               |         40% |
| Cache lido          | 25 a 40 M                                                                                                       | **~24,6 M**            |         61% |
| Entrada nova        | 1,5 a 2,5 M                                                                                                     | **~0,48 M**            |         19% |
| Saída               | 200 a 400 mil                                                                                                   | **~202 mil**           |         51% |

Os totais incluem a **consolidação final** dos registros (2026-11-20, depois da sessão 03): 18 chamadas, ~72 mil de entrada, ~1,45 M de cache lido e ~18 mil de saída, medidos antes das últimas edições deste README. As poucas chamadas finais ficaram de fora.

- **Ficou abaixo do teto em tudo, com folga.** A saída caiu dentro da faixa estimada, perto do mínimo; o cache lido ficou logo abaixo do mínimo; a entrada nova ficou em cerca de um terço do mínimo.
- **O número de sessões errou mais:** foram 3, e não 8 a 12. Em compensação, cada sessão teve cerca do dobro das chamadas previstas, e o total de chamadas caiu dentro da faixa estimada. O trabalho foi feito em menos sessões, mais longas. Também caiu parte do escopo: o IPTV foi abandonado.
- O cache lido é o maior número porque cada chamada relê o contexto inteiro. As atividades mais caras foram as de muitas chamadas curtas com contexto grande: a tela preta e as quedas do ADB, na sessão 03.

## ✅ Resultados frente à proposta

### O que o agente fez e o que eu fiz

| O agente                                                                        | Eu                                                                                        |
| ------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| Escreveu os scripts de diagnóstico, limpeza, restauração e limpeza de arquivos  | Fiz todas as previsões                                                                    |
| Testou os scripts com `-Simular` antes de mexer na TV                           | Escolhi quais apps remover ou desativar e quais manter                                    |
| Investigou o uso de espaço e o papel de cada pacote, só com comandos de leitura | Ativei a depuração e autorizei o computador na TV                                         |
| Pesquisou e baixou o SmartTube e pesquisou o launcher                           | Conferi a fonte e o hash do SmartTube; forneci o APK do IPTV                              |
| Rodou os comandos ADB de instalação, remoção, acessibilidade e desativação      | Instalei o Projectivy pela Play Store e o personalizei pelo controle                      |
| Diagnosticou problemas pelos logs, pelo `dumpsys` e por prints da tela          | Resolvi o que exigia mexer na TV: cancelar a atualização, tirar da tomada, religar a rede |
| Escreveu os registros                                                           | Revisei os registros e fiz todos os commits                                               |

### Hipótese

| Parte da hipótese                                                    | Resultado                                                                                                                                                                                                                                                                                                                                                                    |
| -------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| O agente escreve bem a estrutura do script e os comandos ADB básicos | ✅ **Confirmou.** Os scripts funcionaram na TV. A única correção vinda de um teste foi tentar reconectar quando o ADB dava timeout, e o agente a fez sozinho. Fora dos scripts, um comando avulso falhou porque o PowerShell estragou as aspas de um laço de shell enviado à TV.                                                                                             |
| Alucinações com pacotes do sistema da TV                             | ⚠️ **Em parte.** Os nomes de pacote estavam sempre certos, porque o agente os lia da TV. Ele errou ao **adivinhar** o hardware sem consultar (RAM, armazenamento, resolução, número de pacotes) e ao supor a função de um pacote (o `partnercustomizer` como origem do atalho do Movies & TV).                                                                               |
| Alucinações com URLs de download                                     | ❌ **Não confirmou.** O link do SmartTube era o GitHub oficial, e o hash do arquivo bateu. O agente também descobriu sozinho que versões antigas do SmartTube tinham saído com malware.                                                                                                                                                                                      |
| Precisarei corrigir erros de permissão                               | ❌ **Não confirmou.** A TV não recusou nenhum comando por falta de permissão. Remover apps (`pm uninstall --user 0`), desativar o launcher e ligar a acessibilidade funcionaram sem root. No entanto, precisei corrigir erros de rede, que o agente não conseguiu, e em determinado momento precisei reiniciar a televisão manualmente para corrigir um problema no display. |
| (Risco) O sistema bloqueia a troca do launcher e exige hard reset    | ⚠️ **Em parte.** Não foi preciso hard reset. Mas o Projectivy só assumiu o botão Home depois de o launcher antigo ser desativado pelo ADB, e a TV ficou com a tela preta até ser tirada da tomada.                                                                                                                                                                           |

**Erros de raciocínio do agente** (corrigidos depois, todos registrados nas sessões): achou que o Play Protect tinha removido um app que nós mesmos removemos; achou que a TV estava no Wi-Fi, quando está no cabo; tomou a carga normal do processador por travamento; mediu a RAM do Projectivy contando memória compartilhada; atribuiu a tela preta à falta de RAM. Nenhum deles causou dano, mas vários surgiram porque o agente não conferiu os próprios registros ou o aparelho antes de afirmar.

### Produto

| Objetivo do cenário                     | Resultado                                                                                                                                                                                                                     |
| --------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Conectar à TV a partir do notebook      | ✅ ADB pela rede, sem cabo nem root ([`conexao.ps1`](scripts/conexao.ps1)).                                                                                                                                                   |
| Remover anúncios e apps irrelevantes    | ✅ 12 apps de fábrica removidos e 4 desativados; os scripts são reversíveis ([`limpeza.ps1`](scripts/limpeza.ps1), [`restaurar.ps1`](scripts/restaurar.ps1)).                                                                 |
| Instalar um YouTube sem propaganda      | ✅ SmartTube estável, instalado pelo ADB e funcionando.                                                                                                                                                                       |
| Trocar a interface poluída              | ✅ Projectivy no lugar do launcher do Google, mais limpo, e a TV parou de travar.                                                                                                                                             |
| Tudo de forma automatizada, por script  | ⚠️ **Em parte.** A limpeza e a instalação do APK são scripts. A troca do launcher foi feita com comandos ADB avulsos, e a instalação e a personalização do Projectivy foram manuais (precisam da conta Google e do controle). |
| IPTV (pedido acrescentado na sessão 02) | ❌ Abandonado: o app só funciona num aparelho ativado antecipadamente.                                                                                                                                                        |

**Estado final da TV:** Projectivy como launcher, SmartTube como único YouTube sem anúncios, 117 pacotes, 603 MB livres em `/data` (eram 333 MB no diagnóstico) e a atualização de sistema de 801 MB não instalada, porque não cabe.
