# Sistema de Passagem de Turno · Power Platform

Sistema de troca de turno para a área de fornos de uma planta industrial. Desenvolvi o app de lançamentos em **Power Apps**, a integração com **SQL Server** via **Power Automate** e o relatório gerencial em **Power BI**.

> Este repositório é uma versão de portfólio. O app está em uso numa empresa, então nada aqui é arquivo original: nomes, áreas, servidores, listas e dados foram trocados ou removidos. Os dados de exemplo são fictícios, e nas imagens a marca da empresa e os nomes das salas foram borrados.

**In English:** Shift handover system for the furnace area of an industrial plant. I built the Power Apps entry app, 8 Power Automate flows that move the history from SharePoint to SQL Server with reconciliation checks, and the management report in Power BI. Portfolio version: names, data sources and data were replaced or removed.

![Tela inicial do app](assets/screenshots/01-app-inicio.png)


## O desafio técnico

O app grava no SharePoint e o histórico fica no SQL, e o SharePoint não tem transação. O difícil foi manter as duas pontas iguais com 8 fluxos: cada registro carrega o ID de origem, a limpeza da lista usa o ETag do item pra nunca apagar uma versão que o SQL não tem, e qualquer divergência (ID duplicado, cancelamento não confirmado, esquema diferente) faz o fluxo parar e mandar e-mail em vez de seguir. No app, o cancelamento de lançamentos agrupados segue a mesma lógica: só aparece como concluído quando todas as linhas do grupo voltam canceladas.

---

## Sumário

- [O problema](#o-problema)
- [A solução](#a-solução)
- [Como funciona na prática](#como-funciona-na-prática)
- [Arquitetura](#arquitetura)
- [Decisões técnicas](#decisões-técnicas)
- [Tecnologias](#tecnologias)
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

1. O usuário abre o app e é identificado pelo e-mail corporativo. No primeiro acesso, faz o cadastro com matrícula, sala, turno e equipe.
2. Na tela inicial escolhe o módulo e vê o resumo do turno e as pendências em aberto da sala.
3. Lança os registros do turno nos módulos:
   - **Gestão de pessoal:** efetivo por função, faltas, folgas, férias e afastados
   - **Equipamentos:** status de cada equipamento e observações
   - **Pontes rolantes e veículos:** status OK/NOK por intervalo do turno, clicando no horário
   - **Atividades:** segurança, pendências, ocorrências, quebra programada de fornos (QP), eventos de processo, medições fora do padrão e alimentação de silos
4. Nos horários de troca de turno, os fluxos levam tudo pro SQL.
5. Supervisão e gerência acompanham pelo Power BI, com uma página de **Acompanhamento Geral** que resume todas as salas numa tela só.

Detalhes de cada módulo em [`docs/funcionalidades.md`](docs/funcionalidades.md).

**Acompanhamento Geral no Power BI**: segurança por sala e turno, pontos de atenção do dia e equipe e recursos.

![Acompanhamento Geral](assets/screenshots/02-bi-acompanhamento-geral.png)

Mais abaixo na mesma página, a variação em relação ao turno anterior e o preenchimento do app por sala e turno, que mostra quem lançou e o que ficou faltando.

![Preenchimento por sala e turno](assets/screenshots/03-bi-preenchimento.png)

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

**2. Limpeza que não apaga nada sem conferir.** A lista só perde um item quando ele tem mais de 7 dias, já tem `Send_SQL` e, se foi cancelado, o cancelamento já chegou no SQL. A exclusão usa o `ETag` do item (`IF-MATCH`). Se alguém editou o item no meio da execução, a exclusão falha em vez de apagar uma versão que o SQL não tem.

**3. Fluxo que para quando algo não confere.** Se o mesmo `Id_Lista` aparece duplicado no SQL, ou se algum cancelamento não foi confirmado, o fluxo termina como **Falha**, não executa a limpeza e manda um e-mail com o link da execução. Antes de gravar, o fluxo de atividades também confere se as colunas novas existem no SQL. Se o esquema não bater, ele para antes de mexer em qualquer coisa.

**4. Cancelamento lógico em vez de exclusão.** O botão de excluir no app não apaga o registro: marca `Cancelado = true` e zera os carimbos, e o fluxo propaga isso pro SQL. O histórico fica completo e os indicadores filtram `Cancelado = false`. Alguns lançamentos geram várias linhas (uma QP, por exemplo, gera o cabeçalho e as linhas de cada campo). Nesses casos o app confere se o grupo está consistente antes de cancelar, e cancela todas as linhas do grupo.

**5. Validação e proteção do que foi digitado.** Todo salvamento passa por `IfError`. Se der erro, os dados continuam na tela, e o app avisa antes de sair se houver alteração sem salvar (`ConfirmExit`). Os campos numéricos aceitam vírgula ou ponto, com até três casas decimais, e as horas são validadas no formato `HH:mm`. Uma variável `ttSalvando` trava o botão enquanto o envio não termina, pra evitar registro duplicado por clique repetido.

**6. Regras de acesso dentro do app.** O perfil vem do cadastro do usuário. Editar e cancelar um lançamento é permitido só pro autor ou pro perfil administrador. Algumas ações também liberam coordenador e supervisor. Um timer na tela inicial ressincroniza sala, turno e equipe do usuário, mas só quando não tem nada sendo digitado.

**7. Consultas pesadas com carregamento em lotes.** A consulta de QPs (quebras programadas) ficava lenta conforme a lista crescia. Mudei pra carregar por forno e em lotes, com controle de cursor e de geração da consulta. Assim uma resposta antiga não sobrescreve uma consulta mais nova.

**8. BI com regra de negócio explícita.** O modelo tem cerca de 200 medidas DAX. As do Acompanhamento Geral tratam as particularidades da operação: salas que lançam o efetivo juntas mas têm equipamentos separados, "sem lançamento" que conta como OK em segurança e como "sem registro" nos outros módulos, e pendências por idade.

Mais detalhes e trechos de código em [`docs/desenvolvimento.md`](docs/desenvolvimento.md).

## Tecnologias

| Ferramenta | Como usei |
|---|---|
| **Power Apps** (canvas) | 9 telas, validações, controle de acesso, cancelamento lógico, carregamento em lotes |
| **Power Fx** | `Patch`, `IfError`, `With`, `ForAll`, coleções, `JSON()` para os silos, regex com `IsMatch` |
| **SharePoint Online** | Listas de entrada e base de usuários |
| **Power Automate** | 5 fluxos recorrentes e 3 automáticos, API REST do SharePoint, conector SQL, alertas por e-mail |
| **SQL Server** | Histórico das 5 tabelas, chave de rastreio `Id_Lista`, flag `Cancelado` |
| **Power BI** | 12 páginas, cerca de 200 medidas DAX, Power Query com parâmetros de servidor e banco |

## O que o projeto entrega

- Um registro padronizado da troca de turno, por sala e turno, no lugar do relatório antigo
- Histórico no SQL sem depender do limite de itens do SharePoint
- Cancelamentos rastreáveis, sem apagar dado
- Uma visão gerencial de todas as salas num lugar só
- Falhas de sincronização que avisam por e-mail em vez de passar em silêncio

**Uso em produção** (métricas do próprio Power Apps, num período de 30 dias):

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
- Os perfis de acesso são controlados dentro do app, não por permissão no SharePoint.

## Estrutura do repositório

```
├── README.md
├── src/                      código anonimizado (veja src/README.md)
│   ├── powerapps/            telas do app em Power Fx (.pa.yaml)
│   ├── powerautomate/        definição dos fluxos (.json)
│   └── powerbi/              medidas e colunas DAX e consultas Power Query
├── assets/screenshots/       telas do app e do BI (borradas)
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

Reconstruí o app do zero, desenhei a arquitetura de sincronização com o SQL e desenvolvi os fluxos e o BI. Hoje mantenho a solução em produção.

[LinkedIn](https://www.linkedin.com/in/miguellsantos) · [GitHub](https://github.com/miguelluan5210)
