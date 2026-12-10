# Funcionalidades

[← Voltar ao README](../README.md)

O app tem 9 telas. Os nomes de salas e áreas aqui são genéricos (S02 a S07).

## Acesso e cadastro (Tela de Usuários)

- O usuário é identificado pelo e-mail da conta corporativa, que é cruzado com a base de funcionários ativos pra obter a matrícula e o cargo.
- No primeiro acesso, o app pede o cadastro: área de atuação, sala, turno (06x14, 14x22, 22x06 ou ADM) e equipe (A, B, C, D ou ADM).
- O perfil administrador pode consultar e desativar cadastros. A desativação pede confirmação.

## Tela inicial

- Saudação, sala e turno do usuário.
- **Resumo do turno:** o que já foi lançado na sala, data e turno selecionados.
- **Pendências em aberto** da sala, incluindo as de outros turnos.
- Botões pros módulos.
- Um timer que ressincroniza o cadastro do usuário. Se a sala ou o turno mudarem no cadastro, o app atualiza sem precisar fechar, mas nunca durante uma digitação.

## Gestão de pessoal

- Efetivo do turno por função (supervisor, técnico, operadores por grupo, operadores de ponte, empilhadeira, medição e outras).
- Faltas, folgas, férias, afastados e treinamento.
- Validação dos campos: só números inteiros, com destaque em vermelho no campo inválido.
- **Registrar pessoal:** tela auxiliar pra apontar *quem* faltou ou estava indisponível, ligada ao lançamento do turno. O BI usa essa informação pra listar os nomes sem precisar de uma coluna nova.

## Equipamentos

- Cadastro de equipamento por tipo, número e local.
- Lançamento de status (OK ou NOK) com observação.
- Galeria com o último status de cada equipamento da sala.

## Pontes rolantes e veículos

- Lista dos ativos da sala com o status atual.
- Registro de status **por intervalo do turno** (17 intervalos): o usuário clica no horário pra alternar entre OK e NOK.
- Observação por registro.
- A disponibilidade do turno é calculada direto na galeria a partir dos intervalos.

## Atividades

É o módulo mais completo. Os tipos de registro são:

| Tipo | O que registra |
|---|---|
| Segurança | Status de segurança do turno |
| Atividades e pendências | Ocorrências com status. Pendência aberta aparece na tela inicial até ser concluída |
| Limpeza, topos, desligamento de linha, PR, consumo | Registros operacionais específicos da área |
| Quebra programada (QP) | Forno, nota, data, responsável e motivo. Só pode ser lançada na sala onde se aplica. Fica como pendência entre turnos até ser marcada como feita |
| Eventos de processo | Hora (`HH:mm`), potência e duração, com limites mínimos validados no app |
| Medições — exceções | Medições de processo fora do padrão |
| Alimentação de silos | Situação OK/NOK de cada faixa (12 ou 18 faixas, conforme o turno), salva como um único registro |

Regras gerais do módulo:

- Só o autor edita ou cancela o próprio lançamento. O perfil administrador pode em todos.
- O cancelamento é lógico (`Cancelado = true`) e pede confirmação.
- A consulta de QPs tem filtro por forno e carregamento em lotes.
- Os lançamentos agrupados são cancelados por inteiro, depois de conferir se o grupo está consistente.

## Comportamentos comuns a todas as telas

- Botões travam durante o salvamento (`ttSalvando`).
- Erros de gravação aparecem com a mensagem do SharePoint, e o que foi digitado continua na tela.
- Aviso ao sair com alterações não salvas, com as opções "Continuar lançando" ou "Descartar e sair".
- Campos obrigatórios com validação visual depois da primeira tentativa de salvar (`ttValidar`).
