let
    Fonte=Sql.Database(Servidor_SQL,Banco_SQL,[Query="SELECT Dt_Ev AS Data,Hr_Ev,Forno,Evento,Par3 AS DifEAAnt,Cd_Sala FROM dbo.tbEventos WHERE Evento='InicioEA' AND Dt_Ev BETWEEN GETDATE()-370 AND GETDATE()"]),
    Tipos=Table.TransformColumns(Fonte,{{"Data",each Date.From(_),type date},{"Hr_Ev",each try Time.From(_) otherwise null,type nullable time},{"Forno",each try Int64.From(_) otherwise null,Int64.Type},{"DifEAAnt",fxTexto,type nullable text},{"Cd_Sala",fxSala,type text}}),
    Final=Table.AddColumn(Tipos,"Dif_Hr",each fxHorasTexto([DifEAAnt]),type nullable number)
in Final
