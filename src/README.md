# src/ — código anonimizado

Aqui está o código do projeto, tirado direto dos arquivos que uso no trabalho. Troquei por valores genéricos tudo que identifica a empresa: endereços do SharePoint, servidores, bancos, nomes de tabelas, listas e views, e-mails, IDs de listas e conexões, códigos de sala, numeração dos fornos e nomes de fornecedores. A lógica está igual à original.

## Por onde começar

- `powerautomate/AtividadesTTRec.json`: o fluxo diário que copia os registros pro SQL, confere se a cópia bateu e só depois limpa a lista do SharePoint. Se algo não confere, ele segura os registros e me avisa por e-mail
- `powerapps/TelaInicial.pa.yaml`: o timer que mantém os dados do app atualizados sem recarregar tudo
- `powerapps/App.pa.yaml`: fórmulas nomeadas, perfis de acesso e o carregamento inicial
- `powerbi/medidas.dax`: as medidas da visão gerencial

## powerapps/

Telas do app em Power Fx (.pa.yaml).

- `App.pa.yaml`: configuração geral, fórmulas nomeadas e carregamento inicial
- `Atividades.pa.yaml`: lançamento das atividades do turno
- `Equipamentos.pa.yaml`: equipamentos parados e liberados
- `GS.pa.yaml`: checklist das faixas de alimentação dos silos
- `GestaoPessoal.pa.yaml`: gestão de pessoal do turno
- `PontesRolantes.pa.yaml`: status das pontes rolantes
- `Registrar_Pessoal.pa.yaml`: registro de faltas e presença
- `TelaInicial.pa.yaml`: tela inicial, menu e timer de atualização
- `TelaUsuarios.pa.yaml`: cadastro de usuários e perfis
- `Veiculos_1.pa.yaml`: status dos veículos

## powerautomate/

Definição dos fluxos (.json).

Os fluxos `*Auto` disparam quando um item é criado ou alterado na lista e copiam o registro pro SQL. Os `*Rec` rodam uma vez por dia: conferem o que já está no SQL e limpam a lista, pra ela não passar do limite de consulta do SharePoint. `Gest.json` faz o mesmo pra gestão de pessoal.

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
- `power-query/`: uma consulta por tabela do modelo, com as fontes e os tratamentos

O código não roda sozinho: depende das listas, do banco e das conexões da empresa, que não estão aqui.
