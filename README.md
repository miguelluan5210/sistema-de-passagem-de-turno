# Sistema de Passagem de Turno · Power Platform

Sistema de troca de turno para a área de fornos de uma planta industrial. Desenvolvi o app de lançamentos em **Power Apps**, a integração com **SQL Server** via **Power Automate** e o relatório gerencial em **Power BI**.

> Este repositório é uma versão de portfólio. O sistema é usado numa empresa, então nada aqui é arquivo original: nomes, áreas, servidores, listas e dados foram trocados ou removidos. As telas do app mostram dados fictícios. Nas do Power BI, os números e os textos lançados foram embaralhados e borrados, e a marca também.

**In English:** Shift handover system for the furnace area of an industrial plant. I built the Power Apps entry app (phone, tablet and desktop), 8 Power Automate flows that move the history from SharePoint to SQL Server with reconciliation checks, and a 23-page management report in Power BI. Version 4.0 is a full redesign on top of the same lists and tables. Portfolio version: names, data sources and data were replaced or removed.

![Tela inicial do app](assets/screenshots/01-app-inicio.png)

## O desafio técnico

O app grava no SharePoint e o histórico fica no SQL, e o SharePoint não tem transação. O difícil foi manter as duas pontas iguais com 8 fluxos: cada registro carrega o ID de origem, a limpeza da lista usa o ETag do item pra nunca apagar uma versão que o SQL não tem, e qualquer divergência (ID duplicado, cancelamento não confirmado, esquema diferente) faz o fluxo parar e mandar e-mail em vez de seguir.

Na versão 4.0 o desafio foi outro: refazer o app e o relatório inteiros sem mudar uma coluna das listas nem do SQL. O app novo grava os mesmos nomes e valores do anterior, então os dois podem conviver durante a troca e dá pra voltar atrás sem perder lançamento.


---

## Sumário

- [O problema](#o-problema)
- [A solução](#a-solução)
- [Como funciona na prática](#como-funciona-na-prática)
- [Celular, tablet e PC](#celular-tablet-e-pc)
- [Funcionalidades](#funcionalidades)
- [Arquitetura](#arquitetura)
- [Decisões técnicas](#decisões-técnicas)
- [Tecnologias](#tecnologias)
- [O que mudou na versão 4.0](#o-que-mudou-na-versão-40)
- [O que o projeto entrega](#o-que-o-projeto-entrega)
- [Limitações conhecidas](#limitações-conhecidas)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Autor](#autor)

---

## O problema

Na passagem de turno, quem chega precisa saber o que aconteceu nas últimas 8 horas: quem faltou, quais equipamentos, pontes rolantes e veículos ficaram parados, quais atividades ficaram pendentes e o que aconteceu no processo. O app substituiu o relatório de troca de turno que era usado antes.

Tinha também um problema técnico. Os registros ficavam em listas do SharePoint, e uma lista que cresce todo turno chega rápido no limite de 5.000 itens de consulta. A partir daí os filtros começam a falhar e o app fica lento.

## A solução

Montei a solução em três camadas, cada uma com um papel:

| Camada | Ferramenta | Papel |
|---|---|---|
| Lançamento | Power Apps + SharePoint | Operação registra o turno pelo app. A lista do SharePoint funciona como "caixa de entrada" |
| Histórico | Power Automate + SQL Server | Fluxos copiam os registros pro SQL, propagam cancelamentos e limpam a lista com segurança |
| Análise | Power BI | Relatório lê do SQL e mostra o turno por sala, módulo e período |

A ideia central: o SharePoint guarda só os registros recentes e o SQL guarda o histórico inteiro. Assim o app continua rápido e nada se perde.

## Como funciona na prática

1. O usuário abre o app e é identificado pelo e-mail corporativo. No primeiro acesso, faz o cadastro com sala, turno e equipe.
2. No **Início** vê o que tá fora do normal na sala, o que o turno anterior deixou e quanto falta pro turno acabar.
3. Lança só o que **não** tá OK. O que não é lançado conta como OK:
   - **Pessoal:** efetivo por função, faltas, folgas, férias e afastados
   - **Equipamentos:** OK ou NOK com motivo. O que já estava NOK aparece pra confirmar se continua
   - **Pontes e veículos:** toca nos horários parados e diz o motivo. O app mostra a disponibilidade antes de salvar
   - **Atividades:** segurança, pendências, quebra programada de fornos (QP), eventos de processo, medições fora do padrão e outros
   - **Silos:** marca só a faixa que não foi abastecida
4. Se precisar, junta foto ou arquivo ao lançamento.
5. Nos horários de troca de turno, os fluxos levam tudo pro SQL.
6. Supervisão e gerência acompanham pelo Power BI.

Detalhes de cada módulo em [`docs/funcionalidades.md`](docs/funcionalidades.md).

**Lançamento de ponte**: a lista mostra só o que teve parada, e o efeito aparece antes de salvar.

![Lançamento de ponte](assets/screenshots/02-app-pontes.png)

**Visão geral no Power BI**: segurança, indicadores das últimas 24 h, placar das salas e onde atuar primeiro. A cor compara cada sala com o normal dela mesma.

![Visão geral](assets/screenshots/06-bi-visao-geral.png)

**Turno**: o que aconteceu, o que parou, o que voltou e os recados de cada sala.

![Turno](assets/screenshots/07-bi-turno.png)

**Situação das salas**: a distância de cada indicador pro normal da sala.

![Situação das salas](assets/screenshots/08-bi-salas.png)

**No celular**, o relatório tem layout próprio, com uma coluna só e sem barra de rolagem dentro dos quadros.

![Power BI no celular](assets/screenshots/09-bi-celular.png)

## Celular, tablet e PC

É o mesmo app nos três, com um layout pra cada uso. O celular é pra lançar rápido, o tablet pra operar e o PC pra acompanhar.

| | Celular | Tablet | PC |
|---|---|---|---|
| Menu | No rodapé, com os módulos mais usados e "Mais" | Lateral, com ícone e nome embaixo | Lateral completo, com contador |
| Lista e lançamento | Uma tela por vez | Em pé, uma por vez | Lado a lado |
| Janelas | Sobem de baixo | No centro | No centro |

Os botões têm tamanho pra tocar com o dedo, e as listas são paginadas, então dá pra usar sem rodinha de mouse. Nenhuma situação aparece só pela cor: sempre tem ícone ou texto junto.

![App no celular](assets/screenshots/03-app-celular.png)

![App no tablet](assets/screenshots/04-app-tablet.png)

## Funcionalidades

**No app**
- **Só lança o que não tá OK.** O que não é lançado conta como OK
- **O que o turno anterior deixou**, com botão que abre direto o item
- **Confirmação de NOK:** o que já estava com defeito pergunta se continua
- **Efeito antes de salvar:** a disponibilidade do turno aparece enquanto a pessoa marca
- **Motivos prontos** por tipo de equipamento
- **Foto e arquivo** no lançamento, direto da câmera
- **Falta marcada pelo nome**, numa lista da sala
- **Pendência** que atravessa turnos até alguém resolver
- **Histórico** por dia, turno e módulo, com correção e cancelamento
- **Cadastros por sala:** pontes, veículos, locais, tipos, motivos e horário de quebra, sem mexer em código
- **Passo a passo com imagem** no `?` de cada lançamento e uma explicação do sistema pra quem tá começando
- **Atualização sozinha** e virada de turno automática com o app aberto
- **Trava pra duas pessoas** no mesmo lançamento
- **Meu cadastro** a um toque, na foto do topo

![Foto, faltas, cadastros, histórico e explicação do app](assets/screenshots/05-app-recursos.png)

**No Power BI**
- **Visão geral** das últimas 24 h ou de um dia fechado
- **Turno:** qualquer um dos últimos 90 turnos, comparado com o mesmo horário
- **Situação das salas:** distância de cada indicador pro normal da própria sala
- **Prioridades:** quem mais ficou parado e quais fornos olhar de perto
- **Preenchimento:** quem lançou em cada turno
- **Foto do app** aberta por um ícone na tabela
- **Como ler:** a explicação de cada conta, dentro do próprio relatório

## Arquitetura

```mermaid
flowchart LR
    U([Operação e supervisão]) -->|lança o turno| APP[Power Apps<br/>Relatório Troca de Turno]
    APP -->|Patch| SP[(Listas SharePoint<br/>registros recentes)]
    APP -.->|lê cadastro| USR[(Base de usuários<br/>e funcionários)]

    SP -->|gatilho: item criado/alterado| AUTO[Fluxos automáticos<br/>atualizam linha já copiada]
    SP -->|06h · 14h · 22h| REC[Fluxos recorrentes<br/>envio · cancelamento · limpeza]
    AUTO --> SQL[(SQL Server<br/>histórico completo)]
    REC --> SQL
    REC -->|exclui só o que já<br/>está conferido no SQL| SP
    REC -.->|alerta de falha| MAIL[E-mail]

    SQL --> PBI[Power BI<br/>Relatório TT]
    PROC[(Indicadores<br/>de processo)] --> PBI
    PBI --> G([Supervisão e gerência])
```

São 5 tabelas de lançamento (atividades, gestão de pessoal, equipamentos, pontes e veículos) e **8 fluxos**: um recorrente por tabela e três automáticos nas tabelas que mais recebem edição depois do lançamento. Explico cada fluxo em [`docs/arquitetura.md`](docs/arquitetura.md).

## Decisões técnicas

As partes que deram mais trabalho, e que eu acho que mostram melhor o projeto:

**1. SharePoint como entrada, SQL como histórico.** Em vez de migrar o app inteiro pro SQL, mantive a gravação no SharePoint e passei o histórico pro SQL. Cada registro carrega o `Id_Lista` (ID do item no SharePoint) e um carimbo `Send_SQL`. O fluxo recorrente busca o que ainda não tem carimbo e insere no SQL ou atualiza a linha que já existe.

**2. Limpeza que não apaga nada sem conferir.** A lista só perde um item quando ele tem mais de 7 dias (90 se tiver foto), já tem `Send_SQL` e, se foi cancelado, o cancelamento já chegou no SQL. A exclusão usa o `ETag` do item (`IF-MATCH`). Se alguém editou o item no meio da execução, a exclusão falha em vez de apagar uma versão que o SQL não tem.

**3. Fluxo que para quando algo não confere.** Se o mesmo `Id_Lista` aparece duplicado no SQL, ou se algum cancelamento não foi confirmado, o fluxo termina como **Falha**, não executa a limpeza e manda um e-mail com o link da execução. Antes de gravar, o fluxo de atividades também confere se as colunas novas existem no SQL. Se o esquema não bater, ele para antes de mexer em qualquer coisa.

**4. Cancelamento lógico em vez de exclusão.** O botão de excluir no app não apaga o registro: marca `Cancelado = true` e zera os carimbos, e o fluxo propaga isso pro SQL. O histórico fica completo e os indicadores filtram `Cancelado = false`. Alguns lançamentos geram várias linhas (uma QP, por exemplo, gera o cabeçalho e as linhas de cada campo). Nesses casos o app confere se o grupo está consistente antes de cancelar, e cancela todas as linhas do grupo.

**5. Erro de gravação nunca passa em silêncio.** Toda gravação é `IfError(gravação, erro, sucesso)`. Se a lista recusa, o app não diz que salvou, e o que foi digitado continua na tela. Uma variável `ttSalvando` trava o botão enquanto o envio não termina.

**6. Duas pessoas no mesmo lançamento.** Antes de gravar, o app relê o registro e compara o conteúdo com o que estava aberto. Se alguém mudou no meio, ele mostra como ficou em vez de passar por cima. Não uso a data de modificação, porque o próprio fluxo mexe nela quando manda pro SQL.

**7. Atualização sozinha sem atrapalhar.** Cada tela tem um timer de 15 s que lê em coleção temporária e só troca se a leitura deu certo e algo mudou. Ele não roda durante gravação ou digitação, e espaça quando a tela fica parada. Na troca de turno, a tela passa pro turno novo sozinha, menos se tiver lançamento pela metade.

**8. Fórmula nomeada lida logo depois de um `Set`.** Na primeira vez que a janela abria, os campos vinham vazios; na segunda, certos. O app mudava a variável e, na mesma ação, lia uma fórmula nomeada que ainda tinha o valor antigo. Corrigi em todas as ações com esse padrão: depois do `Set`, a conta é feita ali mesmo em vez de usar o nome. Por isso algumas fórmulas em `src/` são compridas.

**9. Cada sala comparada com ela mesma.** No BI, normal é a média das 30 janelas de 24 h anteriores da própria sala. Âmbar é mais de 1 desvio pior, vermelho é mais de 2. Assim uma sala com característica diferente não fica vermelha pra sempre.

**10. A data certa do turno.** O SharePoint guarda em UTC, e um lançamento das 21h30 caía no dia seguinte no BI. Tirar 3 h de tudo quebraria o 22x06, que pertence ao dia em que termina. A correção é por turno, no Power Query, e vale também pro histórico que já estava no SQL.

Mais detalhes e trechos de código em [`docs/desenvolvimento.md`](docs/desenvolvimento.md).

## Tecnologias

| Ferramenta | Como usei |
|---|---|
| **Power Apps** (canvas) | 10 telas responsivas (celular, tablet e PC), cadastros por sala, foto em lançamento, passo a passo com imagens |
| **Power Fx** | Fórmulas nomeadas, `Patch`, `IfError`, `With`, `Concurrent`, coleções, `JSON()` para os silos, regex com `IsMatch` |
| **SharePoint Online** | Listas de entrada, cadastros por sala, base de usuários e anexos |
| **Power Automate** | 5 fluxos recorrentes e 3 automáticos, API REST do SharePoint, conector SQL, alertas por e-mail |
| **SQL Server** | Histórico das 5 tabelas, chave de rastreio `Id_Lista`, flag `Cancelado` |
| **Power BI** | 23 páginas com versão pra celular, 425 medidas DAX, visuais desenhados em SVG por medida, Power Query com parâmetros |

## O que mudou na versão 4.0

| Antes | Agora |
|---|---|
| Tela fixa, pensada pro PC | Celular, tablet e PC, cada um com o seu layout |
| Lista de módulos no início | Início com o que pede atenção e o que o turno anterior deixou |
| Pontes, veículos e locais fixos no código | Cada sala cuida dos próprios cadastros pelo app |
| Só texto | Foto e arquivo no lançamento, com link no BI |
| Quem tinha dúvida perguntava pra mim | Um `?` em cada lançamento, com passo a passo em imagem |
| BI com uma página de resumo | Visão geral, turno, salas, prioridades e preenchimento, além das páginas de detalhe |

Listas, tabelas e regras de gravação continuam as mesmas.

## O que o projeto entrega

- Um registro padronizado da troca de turno, por sala e turno, no lugar do relatório antigo
- Histórico no SQL sem depender do limite de itens do SharePoint
- Cancelamentos rastreáveis, sem apagar dado
- Uma visão gerencial de todas as salas num lugar só
- Falhas de sincronização que avisam por e-mail em vez de passar em silêncio

**Uso em produção da versão anterior** (métricas do próprio Power Apps, num período de 30 dias):

| Métrica | Valor |
|---|---|
| Sessões por dia | entre 25 e 50 na maior parte do período |
| Taxa de êxito de abertura do app | 100% |
| Tempo até 75% das sessões ficarem interativas | 1,7 s |
| Taxa de sucesso das solicitações de dados | 100% |

## Limitações conhecidas

- O app precisa de conexão. Ele não grava offline: se a conexão cai, os dados ficam na tela pra reenviar, mas não ficam guardados no dispositivo.
- A sincronização recorrente roda 3 vezes por dia. Fora desses horários, o BI mostra o último envio, e o próprio relatório exibe a hora da última atualização.
- O registro de alimentação dos silos é salvo como JSON num campo de texto limitado a 1.000 caracteres. Funciona pro tamanho atual, mas não escala bem se o número de faixas crescer.
- Os perfis do app organizam telas e botões. A segurança de verdade continua sendo a permissão no SharePoint.
- Ponte desligada e horário de quebra mudados nos cadastros do app ainda não chegam no BI.

## Estrutura do repositório

```
├── README.md
├── src/                      código anonimizado (veja src/README.md)
│   ├── powerapps/            telas do app em Power Fx (.pa.yaml)
│   ├── powerautomate/        definição dos fluxos (.json)
│   └── powerbi/              medidas e colunas DAX e consultas Power Query
├── assets/screenshots/       telas do app e do BI (anonimizadas)
├── docs/
│   ├── arquitetura.md        camadas, fluxos e sincronização
│   ├── funcionalidades.md    o que cada módulo do app faz
│   ├── desenvolvimento.md    decisões técnicas com trechos de código
│   └── modelo-de-dados.md    tabelas e colunas
└── examples/
    └── dados_ficticios/      CSVs fictícios no formato das tabelas SQL
```

Os arquivos originais (o app exportado, os fluxos em .zip e o arquivo do Power BI) não estão aqui, porque pertencem à empresa. O código em `src/` foi tirado deles, com conexões, endereços, e-mails e nomes trocados por valores genéricos.

## Autor

**Miguel Santos.** Estudante de Química Industrial e estagiário de Engenharia de Processos na indústria. Trabalho entre processo e dados, com análise de processos, indicadores industriais, Power BI, SQL e Power Platform.

Fiz o app, a versão nova dele e o relatório, desenhei a arquitetura de sincronização com o SQL e desenvolvi os fluxos. Hoje mantenho a solução em produção.

[LinkedIn](https://www.linkedin.com/in/miguellsantos) · [GitHub](https://github.com/miguelluan5210)
