let
    Original = (let
    Fonte = Sql.Database(Servidor_SQL, Banco_SQL, [Query="SELECT [DATA]#(lf)      ,[SALA]#(lf)      ,[LIGADOS]#(lf)      ,[OPERANDO] as CUBAS_CORRENDO#(lf)      ,[PRODUCAO_KPI]#(lf)      ,[PRODUCAO_CCM]#(lf)      ,[EFICIENCIA]#(lf) #(lf)  FROM [BD_Processo].[dbo].[tbProducao]#(lf)  where DATA>=GETDATE()-365#(lf)  ORDER BY DATA DESC"]),
    #"Tipo Alterado" = Table.TransformColumnTypes(Fonte,{{"DATA", type date}})
in
    #"Tipo Alterado"),
    Final = Table.TransformColumns(Original,{{"SALA",fxSala,type text},{"DATA",each Date.From(_),type date}})
in Final
