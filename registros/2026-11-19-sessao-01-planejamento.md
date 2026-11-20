# Sessão 01 — Planejamento inicial

**Data:** 2026-11-19
**Harness:** Claude Code (extensão do VS Code), com o plugin superpowers 7.0.2 (skill `brainstorming`)
**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Horas gastas:** ~30 minutos.
**Gasto com o modelo:** assinatura Claude Pro (mensalidade fixa). O gasto é medido em tokens; ver tabela abaixo.
**Teto de gasto definido:** ver "Estimativa de gasto" abaixo.

## Ambiente

- **Notebook:** Windows 11 Home 10.0.26200, ADB 1.0.41 (platform-tools 36.0.2) já instalado pelo Android SDK.
- **TV:** TCL, Android TV 11, build AR2101, patch de segurança 2022-01-05, kernel Linux 4.19.116.
  - Versão de software `V8-T221T01-LF1V108.000193`; tipo de cliente `TCL-LA-MT9221-01` (provavelmente chip MediaTek MT9221, linha América Latina, mas isso é uma suposição do agente).
  - A TV mostra só "Smart TV" como modelo. Modelo exato, armazenamento livre e RAM ficam para o script de diagnóstico.
  - Números de série e MAC **não** entram no repositório, por serem dados identificáveis do aparelho. O IP é privado da rede local, e os scripts vão recebê-lo como parâmetro.

## Critério para novo arquivo de sessão

Um arquivo por **dia de trabalho**, para que a data do arquivo bata com a dos commits. Etapas diferentes no mesmo dia (ex.: previsão e teste do launcher) ficam como seções dentro do arquivo do dia, e cada uma tem seu próprio commit.

## Uso de tokens

Medido pelo transcript da sessão do Claude Code (soma do campo `usage` por mensagem do modelo).

| Atividade                                                                      | Chamadas | Entrada (nova + cache criado) |   Cache lido |         Saída |
| ------------------------------------------------------------------------------ | -------: | ----------------------------: | -----------: | ------------: |
| Leitura do enunciado, confirmação do registro, criação desta pasta             |        9 |                     ~30,6 mil |     ~470 mil |      ~7,8 mil |
| Critério de sessões, estimativa de gasto, dados da TV, assinatura e `/compact` |        4 |                        ~4 mil |     ~255 mil |      ~4,9 mil |
| Ativação da depuração, previsão e primeira conexão ADB (nova conversa)         |       11 |                     ~24,4 mil |     ~530 mil |      ~5,3 mil |
| **Total do dia**                                                               |   **24** |                   **~59 mil** | **~1,26 M** | **~17,9 mil** |

A tabela foi medida antes do fechamento da sessão. Somando os dois transcripts inteiros do dia, o total ficou em **32 chamadas, ~68 mil de entrada, ~1,74 M de cache lido e ~24 mil de saída**. O total do projeto e a comparação com a estimativa abaixo estão no [README](../README.md#-uso-de-tokens).

## Estimativa de gasto (teto de referência)

O teto é uma referência para conferir depois se a estimativa se confirmou. Passar dele não é problema, mas fica registrado.

Estimativa do agente para o projeto inteiro (launcher + APK + registros):

- **~8 a 12 sessões** de trabalho, com 30 a 60 chamadas ao modelo cada;
- **~25 a 40 milhões de tokens lidos do cache** (o contexto é relido a cada chamada, por isso é o maior número);
- **~1,5 a 2,5 milhões de tokens de entrada nova**;
- **~200 a 400 mil tokens de saída.**

**Teto de referência:** 40 M de cache lido, 2,5 M de entrada nova e 400 k de saída. Uso por **assinatura Claude Pro**: o custo em dinheiro é a mensalidade fixa, sem cobrança por token. Por isso o gasto é acompanhado em tokens e, como medida complementar, pelo percentual do limite de uso do plano (comando `/usage` do Claude Code). O risco no plano Pro não é a conta ficar alta, e sim **atingir o limite de uso** e ter que esperar a janela renovar. Se isso acontecer, fica registrado.

## O que foi feito

1. Pedi ao agente que lesse o enunciado do trabalho e a proposta (README) e confirmasse o que o enunciado pede de registro.
2. O agente confirmou que o registro pode ter formato livre e apontou o que a proposta não cobria:
   - anotar a previsão **antes** de cada etapa e o resultado **depois**;
   - fazer commits ao longo do trabalho, porque as datas comprovam a ordem;
   - registrar horas, gasto, o que aceitei, o que refiz, o que não deleguei, onde travou, e harness, modelo e versões;
   - definir um teto de gasto antes de começar;
   - tomar cuidado com código de terceiros (o APK do YouTube alternativo), já que a TV é um aparelho real e não um ambiente descartável.
3. O agente sugeriu usar uma pasta `registros/` com um arquivo por sessão, deixando no README só o índice. **Aceitei todas as sugestões.**
4. O agente levantou um ponto sobre o próprio experimento: se ele pesquisar e acertar tudo antes, isso interfere no que quero observar, que é se ele alucina. Combinamos que cada sugestão do agente fica registrada _antes_ do teste na TV, como previsão, e o resultado é anotado depois, **em commits separados**.

## Percepções

- **Sobre a hipótese** (esclarecimento, não é mudança): se o agente acertar tudo, minha hipótese de que ele erraria não se confirma, e isso também é um resultado válido. Esperei problemas e, se não houver, é porque ele fez tudo corretamente. A hipótese original continua a mesma.
- Pedi que o agente considere o **armazenamento disponível na TV**, tanto para a troca do launcher quanto para a instalação do APK.
- Pedi que o agente me avise quando for o momento indicado de commitar.

## Gestão de contexto (`/compact`)

- Pedi que o agente me avise quando for indicado usar `/compact` para limpar o contexto.
- Critério combinado: o agente sugere `/compact` **ao fim de cada etapa**, depois do commit e com os registros atualizados, porque o que importa já está nos arquivos. Também sugere quando o contexto acumular muita leitura que não serve mais (como o enunciado). Nunca no meio de um teste na TV.
- Motivo: cada chamada relê o contexto inteiro, então um contexto menor reduz os tokens lidos do cache (a maior linha da tabela).
- Primeiro uso: logo após o commit desta sessão, antes de começar o diagnóstico da TV.

## Incidentes

- A mesma mensagem foi enviada duas vezes por acidente: apertei a seta para cima, o texto que eu estava escrevendo foi apagado e o campo voltou para a mensagem anterior. O agente respondeu de novo, o que gastou tokens à toa (está incluído na tabela).

## Aceito / refeito / não delegado

- **Aceito:** estrutura de registros, fluxo de previsão → teste → resultado com commits separados.
- **Refeito:** nada até agora.
- **Não delegado:** a decisão sobre o formato do registro e a coleta das informações da TV (feita por mim no aparelho).

## Etapa: ativação da depuração e primeira conexão ADB

### Previsão do agente (antes do teste)

Caminho sugerido para a TCL com Android TV 11:

1. Configurações → Preferências do dispositivo → Sobre → clicar 7 vezes em **Versão/Build** para liberar as Opções do desenvolvedor.
2. Preferências do dispositivo → Opções do desenvolvedor → ligar **Depuração USB**. Se existir "Depuração de rede/ADB pela rede/Depuração sem fio", ligar também. Em muitas TCLs essa opção não existe.
3. Do notebook: `adb connect <IP>:5555` seguido de `adb devices`.

Resultado esperado:

- A porta **5555** responde só com a Depuração USB ligada, sem precisar de cabo nem de `adb tcpip`.
- Na primeira conexão, a TV mostra o aviso **"Permitir depuração?"**. Até ele ser aceito, `adb devices` mostra `unauthorized`. Depois, mostra `device`.

### Resultado (depois do teste)

- Depuração USB ativada pela usuária. O IP da TV na rede local foi obtido (não fica registrado).
- **Menus:** bateram "mais ou menos". O caminho geral estava certo, mas **o item "Versão" não existia** com esse nome. **Previsão parcialmente errada.**
- **Opção de rede:** não havia depuração pela rede nem sem fio. As únicas opções parecidas eram "Certificação de display sem fio" e "Ativar registro detalhado de Wi-Fi", que não têm relação com ADB. **Confirma a ressalva da previsão.**
- **Primeira conexão:** `adb connect <IP>:5555` respondeu `failed to authenticate`, e `adb devices` mostrou `unauthorized`. **Previsão confirmada.**
- **Depois de aceitar o aviso na TV** (com "Sempre permitir deste computador"): `adb devices -l` mostrou `device product:C06_2K_GB model:Smart_TV device:C06`, e `getprop ro.build.version.release` retornou `11`. **Previsão confirmada:** a porta 5555 funcionou só com a Depuração USB ligada, sem cabo nem `adb tcpip`.

## Próximos passos

- ~~Definir o teto de gasto.~~ Feito: ver "Estimativa de gasto".
- ~~Ativar a depuração na TV (Opções do desenvolvedor).~~ Feito: ver a etapa acima. A conexão ADB pela rede está funcionando.
- O agente registra a previsão do script de diagnóstico (comandos e resultado esperado), e eu commito.
- Rodar o diagnóstico para descobrir o modelo exato, a RAM, o armazenamento livre, os pacotes instalados e o launcher ativo.
- O agente propõe as abordagens para a troca do launcher, e eu escolho uma.
