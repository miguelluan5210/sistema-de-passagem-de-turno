# Modelo de dados

[← Voltar ao README](../README.md)

As listas do SharePoint e as tabelas do SQL têm as mesmas colunas de negócio. O SQL tem colunas extras de rastreio. Os nomes das tabelas e listas foram trocados por nomes genéricos; as colunas são as do projeto. Os tipos não aparecem porque esta documentação foi montada a partir dos fluxos.

## Colunas de controle (todas as tabelas)

| Coluna | Para que serve |
|---|---|
| `Id_Lista` | ID do item no SharePoint. É a chave que liga a linha do SQL ao item de origem |
| `Send_SQL` | Data/hora em que o item foi copiado pro SQL. Vazio = ainda não enviado |
| `Cancelado` | Cancelamento lógico. Os indicadores filtram `Cancelado = false` |
| `Send_Cancelamento_SQL` | (SharePoint) Confirmação de que o cancelamento chegou no SQL |
| `Dt_Insert` | (SQL) Quando a linha foi inserida |

## tbAtividades

Tabela principal. A coluna `Tipo_Registro` define o que a linha representa (segurança, pendência, atividade, QP, evento de processo, medição, silos etc.).

`Usuario`, `Data_Registro`, `Turno_Registro`, `Sala_Forno`, `Forno`, `Tipo_Registro`, `Status`, `Ocorrencia`, `Observacao`, `Quantidade`, `Data_Alteracao`, `Modificado`, `Modificado_por`, `Alimentacao_Silos`, `Nota_QP`, `Data_QP`, `Responsavel_QP`, além das colunas numéricas dos eventos de processo e das medições.

As colunas de QP, eventos e medições entraram numa evolução do app, quando passei a registrar esses lançamentos com campos próprios em vez de texto livre.

## tbGestaoPessoal

`Nome_Usuario`, `Matricula_Usuario`, `Data_Registro`, `Turno_Registro`, `Sala_Forno`, `Faltas`, `Ferias`, `Folgas`, `Afastados`, e uma coluna `QTD_*` por função (supervisor, técnico, ponte, empilhadeira, medição, treinamento, operadores por grupo e outras).

## tbEquipamentos

`Tipo_Equipamento`, `N_Equipamento`, `Equipamento`, `Local_Equipamento`, `Usuario`, `Tipo_Registro`, `Turno_Registro`, `Status_Equipamento`, `Observacao`, `Sala_Forno`, `Data_Registro`

## tbPontes

`Ponte`, `Sala_Forno`, `Turno`, `Status_Ponte`, `Usuario`, `Data_Registro`, `Observacao`, `Hora1` a `Hora17` (OK/NOK por intervalo do turno)

## tbVeiculos

`N_Veiculo`, `Tipo_Veiculo`, `Usuario`, `Data_Registro`, `Tipo_Registro`, `Turno_Registro`, `Local_Veiculo`, `Sala_Forno`, `Observacao`, `Hora1` a `Hora17`

## lstCadastros (só SharePoint)

Lista única dos cadastros que cada sala cuida pelo app: locais, tipos, motivos prontos, itens e parâmetros como o horário de quebra.

`Tipo`, `Nome`, `Sala_Forno` (vazio = todas), `Valor`, `Ordem`, `Ativo`

O app já traz um padrão de fábrica. A lista guarda só o que a sala mudou, e nada é apagado: item que saiu de uso fica desligado.

## Dados de exemplo

Em [`examples/dados_ficticios`](../examples/dados_ficticios) tem CSVs com uma semana inventada, no formato dessas tabelas (com parte das colunas).
