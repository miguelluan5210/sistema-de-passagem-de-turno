let
    Original = (let
    Fonte = Sql.Database(Servidor_SQL, Banco_SQL, [Query="SELECT #(lf)*#(lf)FROM #(lf)    [BD_Processo].[dbo].[tbEventos]#(lf)WHERE #(lf)    Evento = 'DerivBaixa'#(lf)    AND Dt_Ev BETWEEN GETDATE() - 370 AND GETDATE();"]),
    #"Colunas Renomeadas" = Table.RenameColumns(Fonte,{{"Dt_Ev", "Data"}})
in
    #"Colunas Renomeadas"),
    Final = Table.TransformColumns(Original,{{"Data",each Date.From(_),type date},{"Cd_Sala",fxSala,type text},{"Forno",each try Int64.From(_) otherwise null,Int64.Type},{"Hr_Ev",each try Time.From(_) otherwise null,type nullable time}}),
    #"Tipo Alterado" = Table.TransformColumnTypes(Final,{{"Par1", Int64.Type}, {"Par2", Int64.Type}, {"Par3", Int64.Type}, {"Par4", Int64.Type}, {"Par5", Int64.Type}}),
    Incrementos = (grupo as table) as table =>
        let
            Ordenados = Table.Sort(grupo, {{"Hr_Ev", Order.Ascending}, {"Id", Order.Ascending}}),
            Valores = List.Buffer(Ordenados[Par1]),
            N = List.Count(Valores),
            Valor = (i as number) as number => if Valores{i} = null then 0 else List.Max({0, Valores{i}}),
            Deltas = if N = 0 then {} else List.Generate(
                () => [i=0, anterior=0, pico=Valor(0)],
                each [i] < N,
                each let proximo=[i]+1, picoAnterior=[pico]
                    in [i=proximo, anterior=picoAnterior,
                        pico=if proximo < N then List.Max({picoAnterior, Valor(proximo)}) else picoAnterior],
                each if Valores{[i]} = null then null else [pico]-[anterior]),
            ComIncremento = Table.FromColumns(Table.ToColumns(Ordenados) & {Deltas}, Table.ColumnNames(Ordenados) & {"Incremento_DB"})
        in ComIncremento,
    Agrupados = Table.Group(#"Tipo Alterado", {"Data", "Forno"}, {{"Linhas", each Incrementos(_), type table}}),
    Expandido = Table.ExpandTableColumn(Agrupados, "Linhas", List.RemoveItems(Table.ColumnNames(#"Tipo Alterado"), {"Data", "Forno"}) & {"Incremento_DB"}),
    Reordenado = Table.ReorderColumns(Expandido, Table.ColumnNames(#"Tipo Alterado") & {"Incremento_DB"}),
    TipoResultado = Value.Type(Table.AddColumn(Table.FirstN(#"Tipo Alterado", 0), "Incremento_DB", each null, Int64.Type)),
    ComTipos = Value.ReplaceType(Reordenado, TipoResultado)
in ComTipos
