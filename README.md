# Modder Agêntico para TV
Este repositório acompanha a idealização e implementação do trabalho final da disciplina de Programação Agêntica, professor Me. Elder Bernardi.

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

| Data | Sessão |
|------|--------|
| 2026-11-19 | [01 — Planejamento inicial](registros/2026-11-19-sessao-01-planejamento.md) |
| 2026-11-20 | [02 — Diagnóstico da TV](registros/2026-11-20-sessao-02-diagnostico.md) |