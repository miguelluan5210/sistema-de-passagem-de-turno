(Base as table) as table =>
let
    Familias = {"Fornos_QP", "EA_Consumo", "Medicao_Excecao"},
    Extras = {"Banho", "Temperatura_C", "Hora_EA", "Potencia_kW", "Tempo_EA_Min", "Nota_QP", "Data_QP", "Responsavel_QP", "Motivo_QP", "QP_Status", "QP_Atualizado_Em", "QP_Atualizado_Por", "QP_Turno_Confirmacao"},
    Texto = (v as any) as text => if v = null then "" else Text.Trim(Text.From(v)),
    Novo = (r as record) as logical => List.Contains(Familias, Texto(r[Tipo_Registro])) or Text.StartsWith(Texto(r[Tipo_Registro]), "TT3_"),
    ContextoIgual = (a as record, b as record) as logical => a[Data_Registro] = b[Data_Registro] and
        List.AllTrue(List.Transform({"Usuario", "Turno_Registro", "Sala_Forno", "Forno", "Ocorrencia"}, (c) => Texto(Record.Field(a,c)) = Texto(Record.Field(b,c)))),
    Montar = (Partes as table) as nullable record =>
        let
            Cabecalhos = Table.SelectRows(Partes, each List.Contains(Familias, Texto([Tipo_Registro]))),
            Pai = if Table.RowCount(Cabecalhos) = 1 then Table.First(Cabecalhos) else if Table.IsEmpty(Cabecalhos) then null
                else error Error.Record("Grupo de atividades duplicado", "Há mais de um cabeçalho para a mesma ocorrência.", Cabecalhos[ID]),
            Chave = if Pai = null then "" else Texto(Pai[Ocorrencia]),
            Estado = if Pai = null then "" else Texto(Pai[Status]),
            Revisao = if Text.Length(Estado) = 7 then Text.End(Estado,6) else "",
            NumeroRevisao = try Number.FromText(Revisao,"en-US") otherwise null,
            GUIDValido = Text.Length(Chave) = 36 and List.AllTrue(List.Transform({8,13,18,23}, (p) => Text.At(Chave,p) = "-")),
            Confirmado = Pai <> null and GUIDValido and Text.StartsWith(Estado,"G") and NumeroRevisao <> null and NumeroRevisao >= 1 and NumeroRevisao = Number.RoundDown(NumeroRevisao),
            Tipo = if Pai = null then "" else Texto(Pai[Tipo_Registro]),
            CamposNativos = if Tipo = "Medicao_Excecao" then {"Banho","Temperatura_C"} else if Tipo = "EA_Consumo" then {"Hora_EA","Potencia_kW","Tempo_EA_Min"} else {"Nota_QP","Data_QP","Responsavel_QP"},
            Nativo = Pai <> null and List.AnyTrue(List.Transform(CamposNativos, (c) => Record.FieldOrDefault(Pai,c,null) <> null)),
            Prefixos = if Tipo = "Medicao_Excecao" then {"TT3_MB_","TT3_MT_"} else if Tipo = "EA_Consumo" then {"TT3_EH_","TT3_EC_","TT3_ET_"} else {"TT3_QN_","TT3_QD_","TT3_QR_"},
            TiposEsperados = List.Transform(Prefixos, each _ & Revisao),
            Filhos = if Confirmado and not Nativo then Table.SelectRows(Partes, each List.Contains(TiposEsperados, Texto([Tipo_Registro])) and Texto([Status]) = "CAMPO") else Table.FirstN(Partes,0),
            LegadoCompleto = Table.RowCount(Filhos) = List.Count(TiposEsperados) and
                List.AllTrue(List.Transform(TiposEsperados, (t) => Table.RowCount(Table.SelectRows(Filhos, each Texto([Tipo_Registro]) = t)) = 1)) and
                List.AllTrue(List.Transform(Table.ToRecords(Filhos), (r) => ContextoIgual(r,Pai))),
            Campo = (nome as text, prefixo as text) as any =>
                if Nativo then Record.FieldOrDefault(Pai,nome,null) else if not LegadoCompleto then null else
                Record.Field(Table.First(Table.SelectRows(Filhos, each Texto([Tipo_Registro]) = prefixo & Revisao)),"Observacao"),
            Banho = if Tipo = "Medicao_Excecao" then fxNumero(Campo("Banho","TT3_MB_")) else null,
            Temperatura = if Tipo = "Medicao_Excecao" then fxNumero(Campo("Temperatura_C","TT3_MT_")) else null,
            HoraOriginal = if Tipo = "EA_Consumo" then Campo("Hora_EA","TT3_EH_") else null,
            HoraConvertida = if HoraOriginal = null then null else try Time.From(HoraOriginal) otherwise null,
            Hora = if HoraConvertida = null then null else Time.ToText(HoraConvertida,[Format="HH:mm",Culture="en-US"]),
            Potencia = if Tipo = "EA_Consumo" then fxNumero(Campo("Potencia_kW","TT3_EC_")) else null,
            Tempo = if Tipo = "EA_Consumo" then fxNumero(Campo("Tempo_EA_Min","TT3_ET_")) else null,
            Nota = if Tipo = "Fornos_QP" then fxTexto(Campo("Nota_QP","TT3_QN_")) else null,
            DataQP = if Tipo = "Fornos_QP" then try Date.From(Campo("Data_QP","TT3_QD_"),"en-US") otherwise null else null,
            Responsavel = if Tipo = "Fornos_QP" then fxTexto(Campo("Responsavel_QP","TT3_QR_")) else null,
            Motivo = if Tipo = "Fornos_QP" and Pai <> null then fxTexto(Pai[Observacao]) else null,
            ValoresValidos = Confirmado and (Nativo or LegadoCompleto) and
                (if Tipo = "Medicao_Excecao" then Banho <> null and Banho >= 0 and Temperatura <> null and Temperatura >= 0 else
                if Tipo = "EA_Consumo" then HoraConvertida <> null and Potencia <> null and Potencia >= 0 and Tempo <> null and Tempo >= 0 else
                Texto(Pai[Sala_Forno]) = "S03" and Nota <> null and DataQP <> null and Responsavel <> null and Motivo <> null),
            AndamentosQP = if Tipo <> "Fornos_QP" or not ValoresValidos then Table.FirstN(Partes,0) else
                Table.SelectRows(Partes, each Texto([Sala_Forno]) = Texto(Pai[Sala_Forno]) and Texto([Forno]) = Texto(Pai[Forno]) and
                    ((Texto([Tipo_Registro]) = "TT3_QS_" & Revisao and List.Contains({"PENDENTE","OK"},Texto([Status]))) or
                     (Texto([Tipo_Registro]) = "TT3_QI_" & Revisao and Texto([Status]) = "PENDENTE"))),
            FeitasQP = Table.SelectRows(AndamentosQP, each Texto([Status]) = "OK"),
            CandidatosQP = if Table.IsEmpty(FeitasQP) then AndamentosQP else FeitasQP,
            EventoQP = if Table.IsEmpty(CandidatosQP) then null else
                Table.First(Table.Sort(CandidatosQP,{{"ID",Order.Descending},{"Data_Alteracao",Order.Descending},{"ID_SQL",Order.Descending}})),
            ConfirmacaoQP = EventoQP <> null and Texto(EventoQP[Tipo_Registro]) = "TT3_QS_" & Revisao,
            SituacaoQP = if Tipo <> "Fornos_QP" then null else if EventoQP = null then "A confirmar" else
                if Texto(EventoQP[Status]) = "OK" then "Feito" else if ConfirmacaoQP then "Não feito" else "Pendente",
            EnviosQP = if Pai = null then {} else List.RemoveNulls(List.Combine({{Pai[Send_SQL]},AndamentosQP[Send_SQL]})),
            Resultado = if Pai <> null and Text.StartsWith(Estado,"G") and not Confirmado then
                error Error.Record("Cabeçalho confirmado inválido", "Confira o identificador da ocorrência e a revisão do lançamento.", [ID=Pai[ID],Ocorrencia=Chave,Status=Estado])
                else if not Confirmado then null else if not ValoresValidos then
                error Error.Record("Atividade confirmada incompleta", "Não foi possível ler todos os campos do lançamento. Confira o envio ao SQL.", [ID=Pai[ID],Tipo=Tipo,Ocorrencia=Chave])
                else Record.Combine({Pai,
                [Status="Registrado", Quantidade=null, Banho=Banho, Temperatura_C=Temperatura, Hora_EA=Hora,
                 Potencia_kW=Potencia, Tempo_EA_Min=Tempo, Nota_QP=Nota, Data_QP=DataQP,
                 Responsavel_QP=Responsavel, Motivo_QP=Motivo, QP_Status=SituacaoQP,
                 QP_Atualizado_Em=if ConfirmacaoQP then EventoQP[Data_Alteracao] else null,
                 QP_Atualizado_Por=if ConfirmacaoQP then Texto(EventoQP[Usuario]) else null,
                 QP_Turno_Confirmacao=if ConfirmacaoQP then Texto(EventoQP[Turno_Registro]) else null],
                 if Tipo = "Fornos_QP" and not List.IsEmpty(EnviosQP) then [Send_SQL=List.Max(EnviosQP)] else []})
        in Resultado,
    Legados = Table.SelectRows(Base, each not Novo(_)),
    LinhasNovas = Table.SelectRows(Base, each Novo(_)),
    Grupos = Table.Group(LinhasNovas,{"Ocorrencia"},{{"Partes",each _,type table}}),
    NovosMontados = List.RemoveNulls(List.Transform(Grupos[Partes], each Montar(_))),
    Prototipo = List.Accumulate(List.Difference(Extras,Table.ColumnNames(Base)), Table.FirstN(Base,0), (t,c) => Table.AddColumn(t,c,each null)),
    Registros = Table.FromRecords(List.Combine({Table.ToRecords(Legados),NovosMontados}),Table.ColumnNames(Prototipo),MissingField.UseNull),
    // Restauro os tipos q se perderam ao remontar os registros.
    Resultado = Table.TransformColumnTypes(Registros,{{"Data_Registro",type date},{"Data_Alteracao",type datetime},{"Quantidade",type number},{"Banho",type number},{"Temperatura_C",type number},{"Hora_EA",type text},{"Potencia_kW",type number},{"Tempo_EA_Min",type number},{"Nota_QP",type text},{"Data_QP",type date},{"Responsavel_QP",type text},{"Motivo_QP",type text},{"QP_Status",type text},{"QP_Atualizado_Em",type datetime},{"QP_Atualizado_Por",type text},{"QP_Turno_Confirmacao",type text}},"pt-BR")
in Resultado
