# Funcionalidades

[← Voltar ao README](../README.md)

O app tem 10 telas e muda de layout pra celular, tablet e PC. Os nomes de salas e áreas aqui são genéricos (S02 a S07).

A regra que vale pra tudo: **só se lança o que não tá OK**. O que não é lançado conta como OK.

## Acesso e cadastro

- O usuário é identificado pelo e-mail da conta, cruzado com a base de funcionários ativos. Quem não é achado vê uma tela dizendo o e-mail usado.
- No primeiro acesso, faz o cadastro: sala, turno (06x14, 14x22, 22x06 ou ADM) e equipe.
- Três perfis: Administrador, Lançador e Consulta. O Lançador muda só o próprio turno e equipe.
- Enquanto o login não termina, o app avisa pra esperar e mostra o andamento.
- Clicar na foto do topo abre o próprio cadastro e depois volta pra tela de origem.

## Início

- Quanto falta pro turno acabar e quantas coisas estão fora do normal.
- Um cartão por módulo, com contador. Cada um aparece quando a leitura dele chega, sem esperar os outros.
- **O que o turno anterior deixou:** paradas, NOK e pendências, com um botão que abre direto o item.

## Pessoal

- Efetivo por função, folgas, férias e afastados.
- Falta é marcada pelo nome, numa lista das pessoas da sala.
- Um lançamento por sala, data e turno. Se outra pessoa já lançou, o app abre o dela com os números preenchidos.

## Equipamentos

- OK ou NOK com motivo, vários de uma vez.
- O que estava NOK no último lançamento aparece como "pra confirmar", e a pessoa diz se continua.
- Filtro por tipo e por situação, e histórico de cada equipamento.

## Pontes e veículos

- Toca nas meias horas em que ficou parado, ou em "parado o turno todo".
- O motivo é obrigatório e tem atalhos com os mais usados daquele tipo.
- Antes de salvar, o app mostra como fica a disponibilidade do turno.

## Atividades

| Tipo | O que registra |
|---|---|
| Segurança | Status de segurança do turno |
| Atividade | O que foi feito e o que o próximo turno precisa saber |
| Pendência | Fica aberta no Início até alguém resolver |
| Quebra programada (QP) | Forno, nota, data, responsável e motivo. Fica entre turnos até ser marcada como feita |
| Eventos de processo | Hora, potência e duração, com mínimos validados |
| Medições · exceções | Medições fora do padrão |
| Anomalias, pontas, topos, consumo, desligamento de linha, pontes rolantes | Quantidades por item |

Cada sala liga e desliga os tipos que usa. Segurança e pendências aparecem sempre.

## Silos

- Uma faixa por botão (12 ou 18, conforme o turno). A pessoa toca só na que não foi abastecida.
- Tudo é salvo num único registro, com o detalhe em JSON.

## Histórico

- O que foi lançado em qualquer dia e turno recente, por módulo, com foto, correção e cancelamento.

## Cadastros

- Administrador, supervisor e coordenador cuidam da própria sala: pontes, veículos, equipamentos, locais, tipos, motivos, itens, funções do efetivo e horário de quebra.
- Nada é apagado. O item é desligado e o histórico fica.

## Comum a todas as telas

- **Foto e arquivo:** até 6 por lançamento. Primeiro grava o lançamento, depois sobe o arquivo. Se o arquivo falhar, o lançamento continua salvo e dá pra tentar de novo.
- **Passo a passo:** o `?` de cada lançamento abre a explicação daquele processo, com imagem.
- **Cancelamento lógico:** marca `Cancelado = true`, pede confirmação e fica no histórico. Só quem lançou ou o administrador pode.
- **Virada de turno com o app aberto:** a tela passa pro turno novo e avisa. Com lançamento pela metade, só avisa.
- **Sem conexão com uma lista:** mantém o que já estava na tela e diz de que horas são os dados.
