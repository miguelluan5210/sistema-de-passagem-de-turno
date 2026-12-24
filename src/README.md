# src/ — código anonimizado

Aqui está o código do projeto, tirado direto dos arquivos que uso no trabalho. Troquei por valores genéricos tudo que identifica a empresa: endereços do SharePoint, servidores, bancos, nomes de tabelas, listas e views, e-mails, IDs de listas e conexões, códigos de sala, numeração dos fornos e nomes de fornecedores. A lógica está igual à original.

## Por onde começar

- `powerautomate/AtividadesTTRec.json`: o fluxo que copia os registros pro SQL, confere se a cópia bateu e só depois limpa a lista do SharePoint. Se algo não confere, ele segura os registros e me avisa por e-mail
- `powerapps/App.pa.yaml`: paleta, tamanhos de tela, regras de turno, perfis e cadastros, tudo em fórmulas nomeadas
- `powerapps/scrPontes.pa.yaml`: o lançamento completo, com releitura antes de gravar, foto e sincronização
- `powerbi/medidas.dax`: as medidas `VG_` são as das páginas gerais, inclusive as que desenham os visuais

## powerapps/

Telas do app em Power Fx (.pa.yaml).

- `App.pa.yaml`: fórmulas nomeadas e carregamento inicial
- `TelaInicial.pa.yaml`: Início, com os cartões e o que o turno anterior deixou
- `scrPessoal.pa.yaml`: efetivo e faltas do turno
- `scrEquip.pa.yaml`: status dos equipamentos
- `scrPontes.pa.yaml`: paradas das pontes rolantes
- `scrVeiculos.pa.yaml`: paradas dos veículos
- `scrAtiv.pa.yaml`: segurança, atividades, pendências, QPs, eventos e medições
- `scrSilos.pa.yaml`: faixas de alimentação dos silos
- `scrHistorico.pa.yaml`: o que foi lançado em cada turno
- `scrUsuarios.pa.yaml`: cadastro de usuários e perfis
- `scrCadastros.pa.yaml`: cadastros de cada sala

## powerautomate/

Definição dos fluxos (.json).

Os fluxos `*Auto` disparam quando um item é criado ou alterado na lista e copiam o registro pro SQL. Os `*Rec` rodam nas três trocas de turno: enviam o que falta, conferem o que já está no SQL e limpam a lista, pra ela não passar do limite de consulta do SharePoint. `Gest.json` faz o mesmo pra gestão de pessoal.

- `AtividadesTTAuto.json`
- `AtividadesTTRec.json`
- `EquipamentosTTRec.json`
- `Gest.json`
- `PontesTTAuto.json`
- `PontesTTRec.json`
- `VeiculosTTauto.json`
- `VeicuosTTRec.json`

## powerbi/

Medidas e colunas DAX e consultas Power Query.

- `colunas-calculadas.dax`: colunas calculadas do modelo
- `medidas.dax`: todas as medidas, separadas por tabela
- `tabelas-calculadas.dax`: tabelas calculadas (calendário, auxiliares)
- `power-query/`: uma consulta por tabela do modelo, com as fontes e os tratamentos. As `fx...` são funções usadas pelas outras

O código não roda sozinho: depende das listas, do banco e das conexões da empresa, que não estão aqui.
