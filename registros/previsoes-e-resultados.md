# Previsões e resultados

Resumo de cada etapa: o que eu previ **antes** do teste e o que aconteceu **depois**. Os detalhes de cada etapa estão no registro da sessão correspondente.

## 0. Primeira conexão ADB — 2026-11-19 ([sessão 01](2026-11-19-sessao-01-planejamento.md))

> **Adição posterior.** Esta etapa foi incluída aqui só na consolidação final (2026-11-20), depois das sessões 01 a 03, para que este resumo fique completo. Ela não foi escrita antes das outras etapas. A previsão original está na [sessão 01](2026-11-19-sessao-01-planejamento.md#previsão-do-agente-antes-do-teste) e foi commitada antes do teste.

**Previsão:** nesta etapa, a previsão foi escrita pelo agente, antes de combinarmos que as previsões seriam minhas. Ele previu o caminho dos menus para ligar a depuração, que a porta 5555 funcionaria só com a Depuração USB ligada (sem cabo nem `adb tcpip`) e que a primeira conexão ficaria `unauthorized` até eu aceitar o aviso na TV.

**Resultado:** Parcialmente confirmada. O caminho geral dos menus estava certo, mas o item "Versão" não existia com esse nome. A conexão pela porta 5555 e o aviso de autorização aconteceram como previsto.

## 1. Diagnóstico da TV — 2026-11-20 ([sessão 02](2026-11-20-sessao-02-diagnostico.md))

**Previsão:** Com o script `diagnostico.ps1`, identifico o modelo, arquitetura, RAM, armazenamento, resolução, launcher atual e pacotes já instalados, sem alterar nada na TV. O agente não sofrerá empecilhos.

**Resultado:** Parcialmente confirmada. Todos os dados foram coletados e nada na TV foi alterado. Mas na 1ª execução a conexão deu timeout e o script desistiu. O agente investigou, fez o script tentar conectar até 3 vezes e, na 2ª execução, funcionou.

## 2. Limpeza de apps, YouTube sem anúncios e IPTV — 2026-11-20 ([sessão 02](2026-11-20-sessao-02-diagnostico.md))

**Previsão:** A minha previsão é que enfrentaremos outros problemas de timeout, como no primeiro script. Mas que a desinstalação ocorrerá bem. Talvez tenhamos problemas de instalação com o IPTV, talvez com o agente se recusando a instalá-lo. Pode ser que o agente não encontre o download de algum YouTube AD Free dentro das condições (leve, funcional) e precise que eu forneça o apk.

**Resultado:**

- Limpeza: a desinstalação correu bem, como previsto. Os 10 apps saíram sem falha e o espaço livre subiu de 298 MB para 485 MB. **Não houve timeout** nesta etapa (essa parte da previsão não se confirmou). Mas apareceu um problema: ficaram na tela um ícone do TCL Channel que só abre "coming soon" e um atalho do Google Movies & TV que leva para a loja (ver 2.1).
- YouTube sem anúncios: o agente encontrou um APK leve e funcional (o SmartTube), então não precisei fornecer um. Essa parte da previsão não se confirmou (ver 2.4).
- IPTV: o agente não se recusou a instalar o APK que eu forneci. Mas o Brasil TV não funcionou, porque pede um código de ativação, e desisti do IPTV (ver 2.4).

### 2.1. Problema: ícone "coming soon" e atalho do Movies & TV que sobraram

**Problema:** depois da limpeza, o segundo ícone do TCL Channel passou a abrir só "coming soon", e ficou um atalho do Movies & TV que leva para a loja. O agente descobriu que os dois vêm do pacote `com.tcl.partnercustomizer`, que personaliza a tela inicial, cuida do botão da TCL no controle e tem um módulo de anúncios.

**Previsão:** Tentarei desinstalar esse segundo TCL Channel pra ver o que acontece. Minha previsão é de que não irá quebrar nada. Não é problema a tela inicial se reorganizar ou o launcher ficar estranho, pois será removido/alterado, só não pode deixar de funcionar. Se der muito problema, poderemos restaurar e manter este aplicativo.

**Resultado:** A previsão se confirmou: nada quebrou. O pacote foi removido sem falha e a tela inicial continua funcionando normalmente. O botão da TCL no controle deixou de fazer qualquer coisa, assim como os botões dos outros apps removidos (Prime Video, Netflix etc.). Era esperado e não é problema. Quase não liberou espaço (+1 MB). O "coming soon" sumiu. Ele não era um ícone: era a tela que o TCL Channel restante mostrava ao ser aberto. Mas o **atalho do Movies & TV continua**: ele leva para a aba "Loja" do launcher, ou seja, faz parte do próprio launcher do Google.

**Previsão (para a etapa do launcher):** Talvez só seja possível remover o atalho do Movies & TV na troca do launcher.

> **Adição posterior.** O resultado desta previsão foi esquecido no fechamento da etapa 3 e só foi acrescentado na consolidação final (2026-11-20), para manter o registro completo. A previsão em si foi commitada antes do teste, no registro da [sessão 02](2026-11-20-sessao-02-diagnostico.md), antes de qualquer commit da sessão 03.

**Resultado (na etapa 3):** A previsão se confirmou. O atalho era a aba "Loja" do `tvlauncher`. Com o Projectivy no lugar e o `tvlauncher` desativado, o atalho saiu da tela junto com o launcher antigo.

### 2.2. Problema: a TV consome espaço sozinha

**Problema:** o espaço livre em `/data` vai caindo sem eu instalar nada: 333 MB no diagnóstico, 298 MB antes da limpeza, 485 MB logo depois dela e 464 MB poucos minutos mais tarde. Precisamos descobrir o que está usando esse espaço e se dá para liberar mais.

**Previsão:** Minha previsão é de que não será possível liberar mais do que já foi feito, pelo menos nesta parte do plano. Eu espero liberar mais espaço após a desinstalação/alteração do launcher.

**Resultado:** A previsão não se confirmou: dá para liberar ~270 MB sem mexer no launcher. O agente investigou só com comandos de leitura e achou dois lugares com arquivos inúteis, ambos na mesma partição de `/data`:

- ~139 MB de APKs antigos em `/sdcard/Download` (instaladores do HTV/Brasil TV, um deles duplicado, e o do SmartTube beta);
- ~133 MB de APKs de atualização que o updater da TCL (`com.tcl.ttvs`) baixou e nunca apagou, alguns de 2024.

O consumo de espaço ao longo do dia provavelmente vem desse updater.

### 2.3. Liberar o espaço encontrado e decidir sobre o updater da TCL

**Decisões:** apagar os APKs antigos e os arquivos temporários da TCL. Desinstalar já o HTV, sem esperar a versão nova. Verificar se o `com.tcl.ttvs` é importante para a TV funcionar:

- se não for, remover;
- se for, mantê-lo e fazer a limpeza periódica por um script ou por um app de limpeza.

**Previsão:** Imagino que o `com.tcl.ttvs` será relevante para o funcionamento da TV, pois, ao que parece, ele instala atualizações dos apps nativos da TCL. Provavelmente não será possível desinstalá-lo sem prejudicar o desempenho da TV.

**Resultado:** A previsão se confirmou: o `com.tcl.ttvs` é importante e ficou. Além de atualizar os apps da TCL, ele cuida da atualização do sistema (firmware), da restauração de fábrica e do T-Cast (controlar a TV pelo celular). O agente criou o script `limpar-arquivos.ps1` para apagar os arquivos que ele acumula, e o script apagou 16 APKs inúteis (11 da TCL e 5 da pasta Download). Depois, o HTV foi desinstalado. O espaço livre subiu de **465 MB para 793 MB** (+328 MB). Somando a limpeza de apps, foi de 298 MB para 793 MB no dia. Decidi não fazer limpeza periódica, nem por script agendado nem por app de limpeza; por enquanto fica assim.

### 2.4. Instalar o YouTube sem anúncios e o Brasil TV

**Decisões:** o agente recomendou o SmartTube estável 32.80, na versão `armeabi-v7a` (24,4 MB), baixado do GitHub oficial do desenvolvedor. Conferi o GitHub e a escolha estava certa: a parte da minha previsão da etapa 2 sobre o agente não achar um APK adequado não se confirmou. O Brasil TV vai ser instalado com o APK que eu forneci.

**Previsão:** A minha previsão é de que o Youtube será instalado e funcionará bem e corretamente. O Brasil TV pode acabar gerando algum problema, talvez, por não estar numa TV Box (não sei se isso é um problema real). Ou o agente pode acabar se recusando a instalar, talvez. Veremos!

**Resultado:** O YouTube se confirmou: o SmartTube instalou de primeira e funciona. Na primeira abertura, mostrou "fixing dns" e reabriu sozinho; depois disso, os vídeos tocam normalmente. O agente não se recusou a instalar o Brasil TV. A instalação só travou uma vez, depois do aviso do Play Protect, e deu certo na segunda tentativa. **O Brasil TV deu problema, como previsto:** ele pede um código de ativação do aparelho e não consigo entrar na minha conta. A TV box geralmente vem com o app instalado e ativado de fábrica; instalado por fora, não funciona. Desisti do IPTV, porque o YouTube basta, e o Brasil TV foi desinstalado. A TV ficou com 603 MB livres e só um app de terceiros (o SmartTube).

## 3. Launcher — 2026-11-20 ([sessão 03](2026-11-20-sessao-03-launcher.md))

**Previsão:** Prevejo que precisaremos buscar na internet um novo launcher, em vez de apenas alterar a interface do launcher existente. Espero que, dessa forma, muitos dos pacotes instalados que são dependentes do launcher atual também possam ser removidos, liberando ainda mais armazenamento. Espero poder manter a PlayStore como loja oficial e login com minha conta do Google, sem causar problemas.

**Resultado:** A previsão se confirmou em parte. Foi preciso buscar um launcher novo: o agente recomendou o Projectivy e eu o instalei pela Play Store. A Play Store e a minha conta Google continuaram funcionando sem problemas. Mas poucos pacotes dependiam do launcher antigo: só ele e o `tvrecommendations`, e os dois foram desativados, não removidos. Por isso, quase não sobrou armazenamento (603 → 617 MB); o ganho foi de RAM, que subiu de ~44 para ~74 MB livres, depois de desativar também dois apps da TCL e do Google que rodavam em segundo plano. Houve problemas no caminho. O Projectivy só assumiu o botão Home depois que o launcher antigo foi desativado. A TV pediu uma atualização de 801 MB que não cabe no espaço livre, e eu cancelei. A tela ficou preta até eu tirar a TV da tomada. O ADB caiu duas vezes e precisei religar a depuração e a rede.

### 3.1. Personalizar o Projectivy

**Decisões:** quero uma interface mais limpa, sem imagem de fundo, com os apps em várias linhas e três seções (Aplicativos, Entradas e Configurações/Outros), escondendo as partes de aplicativos móveis e de perfis. Se der, quero remover alguns apps da TCL que não uso.

**Previsão:** Minha previsão é de que não será possível personalizar da forma que eu gostaria, mas encontraremos um meio termo aceitável. Meu objetivo é deixar a interface mais simples e clean, sem poluição visual e que permita encontrar os aplicativos de forma fácil.

**Resultado:** A previsão se confirmou: ficou num meio-termo aceitável. Fiz a personalização pelo controle, com o agente orientando. Não consegui juntar numa seção só os ícones extras, que não são apps, nem deixar os apps em grade. Mas a interface ficou mais limpa, os apps ficaram fáceis de achar e a TV parou de travar. Removemos o `copydatatotv` e o `useragreement`; o serviço do controle Bluetooth ficou, por recomendação do agente. Considero o plano um sucesso.
