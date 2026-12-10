# Desenvolvimento e decisões técnicas

[← Voltar ao README](../README.md)

Aqui eu explico com código algumas decisões que o README só resume. São trechos curtos e adaptados: o código completo do app não é publicado.

## 1. Um padrão único de salvamento

Todo botão de salvar segue a mesma estrutura. Repetir o padrão em todas as telas facilitou manter o app e corrigir problemas sem surpresa.

```powerfx
If(!ttSalvando,
    Set(ttSalvando, true); Set(ttValidar, true);
    IfError(
        If(IsBlank(DatePicker4_1.SelectedDate), Notify("Preencha a data.", NotificationType.Warning),
           // ...demais validações...
           IfError(
               Patch(lstAtividades, Defaults(lstAtividades), { /* campos */ }),
               Notify("Erro ao enviar os dados: " & FirstError.Message, NotificationType.Error),
               Set(ttAlterado, false); Set(ttValidar, false); ResetForm(Form4_1)
           )
        ); true,
        Notify("Não foi possível concluir. Seus dados continuam na tela. " & FirstError.Message, NotificationType.Error); false
    );
    Set(ttSalvando, false)
)
```

- `ttSalvando` impede clique duplo e trava os botões durante o envio.
- `ttValidar` só liga o destaque vermelho dos campos depois da primeira tentativa de salvar. Antes disso, o formulário não aparece cheio de erro.
- O `IfError` de fora garante que `ttSalvando` volta pra `false` mesmo quando algo inesperado falha.
- O formulário só é limpo quando o `Patch` dá certo.

## 2. Números digitados por operador

Em campo de chão de fábrica aparece de tudo: vírgula, ponto, espaço, valor gigante. Por isso validei com regex e converti sempre do mesmo jeito:

```powerfx
!IsMatch(Trim(TT_Medicao.Text), "[0-9]+([.,][0-9]{1,3})?", MatchOptions.Complete)
    || IfError(Value(Substitute(Trim(TT_Medicao.Text), ",", "."), "en-US") > 2147483647, true)
```

A conversão usa `"en-US"` depois de trocar vírgula por ponto, pra não depender do idioma configurado no dispositivo. O teto de 2.147.483.647 evita estourar a coluna inteira no SQL.

## 3. Cancelamento de lançamentos agrupados

Uma QP gera uma linha de cabeçalho e várias linhas de campos ligadas pelo mesmo grupo. Cancelar só o cabeçalho deixaria linhas órfãs no BI. O cancelamento segue estes passos:

1. Atualiza a lista e relê o cabeçalho direto da fonte (não confia na galeria).
2. Confere se o lançamento é do usuário atual e se o tipo é um dos esperados.
3. Carrega o grupo inteiro e verifica a consistência: todas as linhas do mesmo autor, com o prefixo de tipo esperado e o status esperado. Se algo não bate, não mexe em nada.
4. Cancela o cabeçalho e confere o retorno do `Patch`.
5. Cancela as demais linhas com `ForAll` + `Patch`, guardando o resultado de cada uma.
6. Relê o grupo e só mostra "cancelado" se todas as linhas voltaram com `Cancelado = true`.

Se o cancelamento fica parcial, o fluxo recorrente tem uma etapa que propaga o cancelamento pro restante do grupo.

## 4. Alimentação de silos em um registro só

O registro de silos tem 12 ou 18 faixas por turno. Uma linha por faixa encheria a lista rápido, então salvo tudo num único registro com o detalhe em JSON:

```powerfx
Set(ttSilosJSON, JSON(ForAll(ColSilosSala3 As silo, {faixa: silo.Item, status: silo.Situacao}), JSONFormat.Compact));
If(Len(ttSilosJSON) > 1000, Set(ttSilosErro, "O preenchimento ultrapassou os 1.000 caracteres permitidos. Seus dados foram mantidos."));
```

Antes de gravar, o app confere três coisas: se todas as faixas foram preenchidas, se nenhuma se repete e se já não existe lançamento pra mesma data e turno.

## 5. Sessão sincronizada sem atrapalhar quem digita

Se a supervisão muda a sala ou o turno de alguém no cadastro, o app precisa refletir isso sem pedir pra fechar e abrir. Um timer na tela inicial refaz a leitura do cadastro, mas só roda quando:

- a sessão já foi carregada,
- não tem outra sincronização em andamento,
- não tem salvamento em andamento nem alteração pendente,
- o usuário não está com o formulário de cadastro aberto.

Uma variável de revisão (`ttSessaoRevisao`) descarta o resultado se outra ação mudou a sessão enquanto a consulta estava em andamento.

## 6. Fluxos que preferem parar a errar

Nos fluxos, minha prioridade foi não perder dado:

- A busca no SQL usa `$top = 2` de propósito: basta saber se existem 0, 1 ou "mais de 1" linhas.
- Com mais de uma linha, o fluxo não escolhe uma. Ele registra o ID e, no fim, termina como **Falha**, sem rodar a limpeza.
- A exclusão no SharePoint usa a API REST com o cabeçalho `IF-MATCH` no ETag. Se o item mudou depois da leitura, a exclusão falha.
- Antes de gravar, o fluxo de atividades lê uma linha do SQL selecionando as colunas novas. Se o esquema da conexão estiver desatualizado, ele para com `SQL_SCHEMA_INCOMPATIVEL` antes de mexer em qualquer coisa.
- Os e-mails de falha trazem o link da execução, montado com `workflow()`.

## 7. Medidas DAX com a regra da operação

Alguns exemplos:

- **`Quem_Faltou`:** cruza os lançamentos com faltas com o apontamento individual por data, sala, turno e autor (`TREATAS`) e devolve os nomes em lista. Salas que lançam o efetivo juntas são normalizadas antes do cruzamento.
- **`Disponibilidade_Pontes`:** horas OK sobre horas apontadas. Sem apontamento, retorna 100%, pra não marcar como indisponível uma ponte que só não foi lançada. A cobertura de lançamento aparece numa medida separada (`Cobertura_Pontes`).
- **`TT3_QP_Abertas`:** conta as QPs cujo status normalizado (`UPPER(TRIM())`) não é "FEITO". Isso cobre status vazio e variações de digitação.

## O que eu faria diferente

- Avaliaria gravar direto no SQL pelo app, o que eliminaria a etapa de sincronização.
- Trocaria o JSON de silos por uma tabela filha.
- Moveria os perfis de acesso pra grupos de segurança em vez de controlar pelo cadastro do app.
