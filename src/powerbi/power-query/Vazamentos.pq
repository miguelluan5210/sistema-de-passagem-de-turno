let
    Original = (let
    Fonte = Sql.Database(Servidor_SQL, Banco_SQL, [Query="Select *#(lf)  FROM [BD_Processo].[dbo].[tbOcorrencias] #(lf)  where Ds_Ocorrencia = 'Vazou' and Dt_Ocorrencia>=getdate()-365#(lf)  order by Dt_Ocorrencia desc"]),
    #"Tipo Alterado" = Table.TransformColumnTypes(Fonte,{{"Dt_Ocorrencia", type date}, {"Dt_Cronologica", type date}})
in
    #"Tipo Alterado"),
    Final = Table.TransformColumns(Original,{{"Ds_Sala",fxSala,type text},{"Dt_Ocorrencia",each Date.From(_),type date},{"Hr_Ocorrencia",each try Time.From(_) otherwise null,type nullable time},{"Cd_Forno",each try Int64.From(_) otherwise null,Int64.Type}})
in Final
