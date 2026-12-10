# Arquitetura

[← Voltar ao README](../README.md)

## Visão geral

A solução tem três camadas. O **Power Apps** grava nas listas do SharePoint. O **Power Automate** leva os registros pro SQL Server e mantém as listas enxutas. O **Power BI** lê o histórico do SQL.

```mermaid
flowchart TB
    subgraph Entrada["Entrada · SharePoint"]
        L1[Atividades]
        L2[Gestão de pessoal]
        L3[Equipamentos]
        L4[Pontes]
        L5[Veículos]
        LU[Usuários]
    end
    subgraph Historico["Histórico · SQL Server"]
        T1[TT_Atividades]
        T2[TT_Gestao_Pessoal]
        T3[TT_Equipamentos]
        T4[TT_Pontes]
        T5[TT_Veiculos]
    end
    APP[Power Apps] --> Entrada
    L1 & L2 & L3 & L4 & L5 -->|fluxos| Historico
    Historico --> BI[Power BI]
    LU --> BI
```

## Os 8 fluxos

| Fluxo | Tipo | Quando roda | O que faz |
|---|---|---|---|
| Atividades | Recorrente | 06h, 14h, 22h | Envio, cancelamentos, limpeza e regras dos lançamentos agrupados |
| Gestão de pessoal | Recorrente | 06h, 14h, 22h | Envio, cancelamentos e limpeza |
| Equipamentos | Recorrente | 06h, 14h, 22h | Envio, cancelamentos e limpeza |
| Pontes | Recorrente | 06h, 14h, 22h | Envio, cancelamentos e limpeza |
| Veículos | Recorrente | 06h, 14h, 22h | Envio, cancelamentos e limpeza |
| Atividades | Automático | Item alterado | Atualiza no SQL a linha que já tinha sido enviada |
| Pontes | Automático | Item alterado | Atualiza no SQL a linha que já tinha sido enviada |
| Veículos | Automático | Item alterado | Atualiza no SQL a linha que já tinha sido enviada |

Os recorrentes rodam nos horários de troca de turno (fuso de Brasília). Os automáticos só disparam pra itens que **já têm** `Send_SQL`. O primeiro envio é sempre do recorrente, e o automático cuida das edições feitas depois.

## Ciclo de um registro

```mermaid
sequenceDiagram
    autonumber
    participant App as Power Apps
    participant SP as SharePoint
    participant F as Fluxo recorrente
    participant SQL as SQL Server

    App->>SP: Patch (Send_SQL vazio)
    Note over F: 06h · 14h · 22h
    F->>SP: busca itens com Send_SQL vazio
    F->>SQL: procura Id_Lista (top 2)
    alt nenhuma linha
        F->>SQL: insere
        F->>SP: grava Send_SQL
    else exatamente uma linha
        F->>SP: grava Send_SQL
        F->>SQL: atualiza a linha
    else mais de uma linha
        F->>F: guarda o Id_Lista como duplicado
    end
    F->>SP: busca itens com Cancelado = 1 e sem Send_Cancelamento_SQL
    F->>SQL: marca Cancelado = 1
    F->>SP: grava Send_Cancelamento_SQL
    alt houve duplicado ou cancelamento pendente
        F-->>F: termina como Falha + e-mail (limpeza não roda)
    else tudo conferido
        F->>SP: exclui itens com mais de 7 dias já copiados (IF-MATCH com ETag)
    end
```

## Regras da limpeza

Um item só sai da lista do SharePoint quando:

- `Data_Registro` tem mais de 7 dias
- `Send_SQL` está preenchido (o item já foi copiado)
- não está cancelado, ou o cancelamento já foi confirmado no SQL (`Send_Cancelamento_SQL` preenchido)
- a exclusão é feita via API REST do SharePoint com `IF-MATCH` no ETag do item lido

Algumas regras são específicas de cada lista. Na de atividades, **pendências** ficam fora da limpeza normal: elas só saem um mês depois de concluídas, e só depois de conferir que a cópia no SQL está igual. Na de equipamentos, só entram na limpeza os registros de status.

## Lançamentos agrupados (atividades)

Alguns tipos de lançamento geram várias linhas ligadas pelo mesmo identificador de grupo: quebra programada de fornos, eventos de processo, medições fora do padrão e alimentação de silos. Pra esses, o fluxo de atividades:

1. Propaga o cancelamento do cabeçalho pras linhas do grupo.
2. Separa a limpeza "legada" (linhas soltas) da limpeza "agrupada".
3. Só apaga um grupo quando todas as linhas dele conferem no SQL. Se algum grupo não confere, ele fica retido e o fluxo manda um e-mail com a lista.

## Tratamento de falhas

| Situação | O que o fluxo faz |
|---|---|
| `Id_Lista` duplicado no SQL | Termina como Falha, não limpa, envia e-mail com os IDs |
| Cancelamento não confirmado no SQL | Termina como Falha, não limpa, envia e-mail |
| Colunas esperadas não existem no SQL | Para antes de qualquer gravação (`SQL_SCHEMA_INCOMPATIVEL`) |
| Grupo com cópia divergente | Retém o grupo, segue com o resto e avisa por e-mail |
| Item editado durante a limpeza | A exclusão com `IF-MATCH` falha e o item continua na lista |

Os e-mails trazem o link direto pra execução do fluxo, o que agiliza a investigação.

## Power BI

- **Fontes:** as 5 tabelas de histórico no SQL (`tbAtividades`, `tbEquipamentos`, `tbGestaoPessoal`, `tbPontes` e `tbVeiculos`), a base de usuários no SharePoint e as fontes de indicadores de processo. Servidor e banco ficam em parâmetros do Power Query.
- **Páginas:** Página Inicial (navegação), Acompanhamento Geral, Atividades, Gestão de Pessoal, Equipamentos, Pontes Rolantes, Veículos e cinco páginas de indicadores de processo.
- As páginas de detalhe ficam ocultas na navegação padrão. O acesso é pelos botões da Página Inicial.
