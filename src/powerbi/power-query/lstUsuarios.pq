let
    Fonte = SharePoint.Tables("https://empresa.sharepoint.com/sites/processos", [ApiVersion = 15]),
    Origem = Fonte{[Id="6339f260-2ccd-479e-bbb0-283f883de7ec"]}[Items],
    Padrao = if Table.HasColumns(Origem, "Tipo_de_Registro") then Origem
        else Table.RenameColumns(Origem, {{"Tipo_Registro", "Tipo_de_Registro"}}),
    Campos = Table.SelectColumns(Padrao, {"ID", "Nome_Usuario", "Matricula_Usuario", "Data_Apontamento", "Sala_Forno", "Turno_Usuario", "Apontado_por", "Tipo_de_Registro", "Status_Presenca"}),
    Faltas_Ativas = Table.SelectRows(Campos, each [Tipo_de_Registro] = "Registro_Falta" and [Status_Presenca] = "Falta"),
    Tipos = Table.TransformColumns(Faltas_Ativas, {
        {"ID", Int64.From, Int64.Type},
        {"Nome_Usuario", fxTexto, type nullable text},
        {"Matricula_Usuario", fxTexto, type nullable text},
        {"Data_Apontamento", each Date.From(_, "pt-BR"), type nullable date},
        {"Sala_Forno", fxSala, type text},
        {"Turno_Usuario", fxTexto, type nullable text},
        {"Apontado_por", fxTexto, type nullable text}
    }),
    Com_Contexto_Sala = Table.AddColumn(Tipos, "Sala_Contexto", each
        if List.Contains({"S02", "S04", "S02/S04"}, [Sala_Forno]) then "S02/S04"
        else [Sala_Forno], type text),
    Com_Identificacao = Table.SelectRows(Com_Contexto_Sala, each [Nome_Usuario] <> null and [Data_Apontamento] <> null),
    Final = Table.SelectColumns(Com_Identificacao, {"ID", "Nome_Usuario", "Matricula_Usuario", "Data_Apontamento", "Sala_Forno", "Turno_Usuario", "Apontado_por", "Sala_Contexto"})
in
    Final
