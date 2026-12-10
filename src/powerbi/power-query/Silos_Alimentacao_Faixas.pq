let
    FaixasPorTurno = [#"06x14"={"301 AO 302 EXT", "308 AO 310 EXT", "401 AO 402 EXT", "408 AO 410 EXT", "315 AO 317 EXT", "415 AO 417 EXT", "303 AO 305 EXT", "310 AO 312 EXT", "403 AO 405 EXT", "410 AO 412 EXT", "317 AO 319 EXT", "417 AO 419 EXT", "305 AO 307 EXT", "313 AO 315 EXT", "405 AO 407 EXT", "413 AO 415 EXT", "320 AO 322 EXT", "420 AO 422 EXT"}, #"14x22"={"301 AO 302 INT", "308 AO 310 INT", "401 AO 402 INT", "408 AO 410 INT", "315 AO 317 INT", "415 AO 417 INT", "303 AO 305 INT", "310 AO 312 INT", "403 AO 405 INT", "410 AO 412 INT", "317 AO 319 INT", "417 AO 419 INT", "305 AO 307 INT", "313 AO 315 INT", "405 AO 407 INT", "413 AO 415 INT", "320 AO 322 INT", "420 AO 422 INT"}, #"22x06"={"322 AO 324 EXT", "325 AO 327 EXT", "327 AO 330 EXT", "422 AO 424 EXT", "425 AO 427 EXT", "427 AO 430 EXT", "322 AO 324 INT", "325 AO 327 INT", "327 AO 330 INT", "422 AO 424 INT", "425 AO 427 INT", "427 AO 430 INT"}],
    Fonte = Table.SelectRows(lstAtividades, each [Sala_Forno] = "S03" and List.Contains({"Silos","Alimentacao_Silos"},[Tipo_Registro])),
    Campos = Table.SelectColumns(Fonte,{"ID","Data_Registro","Turno_Registro","Sala_Forno","Forno","Status","Alimentacao_Silos"}),
    Faixas = Table.AddColumn(Campos,"Faixas", each
        if fxTexto([Alimentacao_Silos]) <> null then
            let
                Conteudo = try Json.Document([Alimentacao_Silos]),
                Lista = if Conteudo[HasError] then error Error.Record("JSON de silos inválido","Confira o lançamento no SQL.",[ID=[ID]])
                    else if not Value.Is(Conteudo[Value],type list) then error Error.Record("Silos inválidos","Esperada uma lista de faixas.",[ID=[ID]]) else Conteudo[Value],
                Registros = List.Transform(Lista,(r) => if not Value.Is(r,type record) then error "Faixa inválida no JSON de silos." else
                    [Faixa=fxTexto(Record.FieldOrDefault(r,"faixa",null)),Status_Faixa=fxStatus(Record.FieldOrDefault(r,"status",null))]),
                Esperadas = Record.FieldOrDefault(FaixasPorTurno,[Turno_Registro],{}),
                QuantidadeEsperada = List.Count(Esperadas),
                Valido = QuantidadeEsperada > 0 and List.Count(Registros) = QuantidadeEsperada and
                    List.Count(List.Distinct(List.Transform(Registros,each [Faixa]))) = QuantidadeEsperada and
                    List.AllTrue(List.Transform(Registros,each List.Contains(Esperadas,[Faixa]) and List.Contains({"OK","NOK"},[Status_Faixa])))
            in if Valido then Registros else error Error.Record("Faixas de silos incompletas","Confira quantidade, faixas repetidas e status do turno.",[ID=[ID]])
        else if fxTexto([Forno]) <> null then {[Faixa=[Forno],Status_Faixa=[Status]]}
        else if Text.StartsWith(if [Status]=null then "" else [Status],"G") then error Error.Record("Silos sem conteúdo","O lançamento confirmado não contém o JSON das faixas.",[ID=[ID]])
        else {},type list),
    Linhas = Table.ExpandListColumn(Faixas,"Faixas"),
    Expandida = Table.ExpandRecordColumn(Linhas,"Faixas",{"Faixa","Status_Faixa"}),
    Final = Table.SelectColumns(Expandida,{"ID","Data_Registro","Turno_Registro","Sala_Forno","Faixa","Status_Faixa"}),
    Tipos = Table.TransformColumnTypes(Final,{{"ID",Int64.Type},{"Data_Registro",type date},{"Turno_Registro",type text},{"Sala_Forno",type text},{"Faixa",type text},{"Status_Faixa",type text}})
in Tipos
