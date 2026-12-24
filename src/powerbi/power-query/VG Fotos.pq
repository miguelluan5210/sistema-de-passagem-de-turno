let
    Host = "https://empresa.sharepoint.com",
    Listas = {
        {"Pontes", "8f6bec9a-3bd7-4bef-aeea-a0883fc7ccd6"},
        {"Veículos", "9152c1c4-4f44-4629-9a85-714eb9f6df25"},
        {"Equipamentos", "0455c4f5-6440-419a-9e9c-95401d7b712f"},
        {"Atividades", "5c4bd156-bfdc-43a8-90c0-a65980a3630c"}
    },
    // leio só o ID e o nome dos anexos de cada lista. Se uma lista não responder, o resto do BI atualiza igual e o aviso aparece embaixo do título das tabelas
    ConsultaInicial = [#"$select" = "Id,AttachmentFiles/FileName,AttachmentFiles/ServerRelativeUrl", #"$expand" = "AttachmentFiles", #"$orderby" = "Id asc", #"$top" = "2000"],
    LerPagina = (Guid as text, Consulta as record) as record =>
        let
            Resposta = Json.Document(Web.Contents("https://empresa.sharepoint.com/sites/processos", [RelativePath = "_api/web/lists(guid'" & Guid & "')/items", Query = Consulta, Headers = [Accept = "application/json;odata=nometadata"], Timeout = #duration(0, 0, 5, 0)])),
            Itens = Resposta[value],
            Proximo = Record.FieldOrDefault(Resposta, "odata.nextLink", Record.FieldOrDefault(Resposta, "@odata.nextLink", null))
        in
            [Itens = Itens, Proxima = if Proximo = null then null else Record.Combine({ConsultaInicial, Uri.Parts(Proximo)[Query]})],
    LerLista = (Nome as text, Guid as text) as list =>
        let
            Paginas = List.Generate(() => LerPagina(Guid, ConsultaInicial), each _ <> null, each if [Proxima] = null then null else LerPagina(Guid, [Proxima]), each [Itens]),
            Itens = List.Combine(Paginas),
            Linhas = List.Combine(List.Transform(Itens, (Linha as record) =>
                List.Transform(Record.FieldOrDefault(Linha, "AttachmentFiles", {}), (Anexo as record) => [
                    Lista = Nome,
                    ID = Int64.From(Linha[Id]),
                    Arquivo = Anexo[FileName],
                    URL = Host & Text.Combine(List.Transform(Text.Split(Anexo[ServerRelativeUrl], "/"), each Uri.EscapeDataString(_)), "/"),
                    Lancamento = Host & "/sites/processos/_layouts/15/listform.aspx?PageType=4&ListId=" & Guid & "&ID=" & Text.From(Linha[Id]),
                    Erro = null
                ])))
        in
            Linhas,
    Tudo = List.Combine(List.Transform(Listas, each let Lida = try List.Buffer(LerLista(_{0}, _{1})) in if Lida[HasError] then {[Lista = _{0}, ID = null, Arquivo = null, URL = null, Lancamento = null, Erro = Lida[Error][Message]]} else Lida[Value])),
    Final = Table.FromRecords(Tudo, type table [Lista = nullable text, ID = nullable Int64.Type, Arquivo = nullable text, URL = nullable text, Lancamento = nullable text, Erro = nullable text])
in
    Final
