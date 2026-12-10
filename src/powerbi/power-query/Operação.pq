let
    Original = (let
    Fonte = Sql.Database(Servidor_SQL, Banco_SQL, [Query="SELECT #(lf)    E.[ID_Prog],#(lf)    E.[Forno],#(lf)    E.[Dt_Prog],#(lf)    E.[Dt_Exec],#(lf)    E.[Conclusao],#(lf)    E.[Letra_Exec],#(lf)    E.[Regiao_Exec],#(lf)    E.[Carvao],#(lf)    E.[ID],#(lf)    E.[Sala_Forno],#(lf)    P.[Motivo]#(lf)FROM [BD_Processo].[dbo].[tbExecucaoOp] E#(lf)LEFT JOIN [BD_Processo].[dbo].[tbProgramacaoOp] P#(lf)    ON E.[ID_Prog] = P.[ID]#(lf)WHERE #(lf)    E.[Conclusao] NOT IN ('', 'Adiamento', 'Cancelada', 'Em Observação', 'Preparado', 'Prioridade')#(lf)    AND E.[Dt_Exec] >= (GETDATE() - 370);"]),
    #"Linhas Filtradas" = Table.SelectRows(Fonte, each ([Conclusao] <> "Caverna Grande" and [Conclusao] <> "Caverna Média" and [Conclusao] <> "Caverna Pequena" and [Conclusao] <> "Desembuchado"))
in
    #"Linhas Filtradas"),
    Final = Table.TransformColumns(Original,{{"Sala_Forno",fxSala,type text},{"Forno",each try Int64.From(_) otherwise null,Int64.Type}})
in Final
