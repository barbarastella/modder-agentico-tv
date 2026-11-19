# Sessão 01 — Planejamento inicial

**Data:** 2026-11-19
**Harness:** Claude Code (extensão do VS Code), com o plugin superpowers 7.0.2 (skill `brainstorming`)
**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Horas gastas:** _(preencher)_
**Gasto com o modelo:** _(preencher)_
**Teto de gasto definido:** _(preencher antes da primeira sessão de desenvolvimento)_

## Ambiente

- **Notebook:** Windows 11 Home 10.0.26200, ADB 1.0.41 (platform-tools 36.0.2) já instalado pelo Android SDK.
- **TV:** TCL, Android TV 11, build AR2101, patch de segurança 2022-01-05, kernel Linux 4.19.116.
  - _A completar:_ modelo exato, armazenamento livre e RAM.

## O que foi feito

1. Pedi ao agente que lesse o enunciado do trabalho e a proposta (README) e confirmasse o que o enunciado pede de registro.
2. O agente confirmou que o registro pode ter formato livre e apontou o que a proposta não cobria:
   - anotar a previsão **antes** de cada etapa e o resultado **depois**;
   - fazer commits ao longo do trabalho, porque as datas comprovam a ordem;
   - registrar horas, gasto, o que aceitei, o que refiz, o que não deleguei, onde travou, e harness, modelo e versões;
   - definir um teto de gasto antes de começar;
   - tomar cuidado com código de terceiros (o APK do YouTube alternativo), já que a TV é um aparelho real e não um ambiente descartável.
3. O agente sugeriu usar uma pasta `registros/` com um arquivo por sessão, deixando no README só o índice. **Aceitei todas as sugestões.**
4. O agente levantou um ponto sobre o próprio experimento: se ele pesquisar e acertar tudo antes, isso interfere no que quero observar, que é se ele alucina. Combinamos que cada sugestão do agente fica registrada *antes* do teste na TV, como previsão, e o resultado é anotado depois, **em commits separados**.

## Percepções

- **Sobre a hipótese** (esclarecimento, não é mudança): se o agente acertar tudo, minha hipótese de que ele erraria não se confirma, e isso também é um resultado válido. Esperei problemas e, se não houver, é porque ele fez tudo corretamente. A hipótese original continua a mesma.
- Pedi que o agente considere o **armazenamento disponível na TV**, tanto para a troca do launcher quanto para a instalação do APK.
- Pedi que o agente me avise quando for o momento indicado de commitar.

## Aceito / refeito / não delegado

- **Aceito:** estrutura de registros, fluxo de previsão → teste → resultado com commits separados.
- **Refeito:** nada até agora.
- **Não delegado:** a decisão sobre o formato do registro e a coleta das informações da TV (feita por mim no aparelho).

## Próximos passos

- Informar o modelo exato da TV e o armazenamento livre.
- Definir o teto de gasto.
- O agente propõe as abordagens para a troca do launcher, e eu escolho uma.
