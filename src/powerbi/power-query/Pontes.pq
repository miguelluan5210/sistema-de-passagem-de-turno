let
    Original = (let
    Fonte = SharePoint.Tables("https://empresa.sharepoint.com/sites/processos", [ApiVersion = 15]),
    #"934649d4-feea-4764-a53f-b76ac6be88e8" = Fonte{[Id="934649d4-feea-4764-a53f-b76ac6be88e8"]}[Items],
    #"Colunas Renomeadas" = Table.RenameColumns(#"934649d4-feea-4764-a53f-b76ac6be88e8",{{"ID", "ID.1"}}),
    #"Outras Colunas Removidas" = Table.SelectColumns(#"Colunas Renomeadas",{"Sala_Forno", "Ponte"})
in
    #"Outras Colunas Removidas"),
    Campos = Table.SelectColumns(Original,{"Sala_Forno","Ponte"}),
    Tipos = Table.TransformColumns(Campos,{{"Sala_Forno",fxSala,type text},{"Ponte",fxTexto,type nullable text}}),
    Validas = Table.SelectRows(Tipos,each [Ponte]<>null and [Sala_Forno]<>"Não informado"),
    Chave = Table.AddColumn(Validas,"Chave_Ponte",each Text.Upper([Sala_Forno]&"|"&[Ponte]),type text),
    Final = Table.Distinct(Chave,{"Chave_Ponte"})
in Final
