let
    Fonte=Sql.Database(Servidor_SQL,Banco_SQL,[Query="SELECT Dt_Ev,Hr_Ev,Forno,Evento,Par1 AS Duracao,Par2 AS EaVMax,Par3 AS DifEAAnt,Cd_Sala FROM dbo.tbEventos WHERE Evento='FimEA' AND Dt_Ev BETWEEN GETDATE()-370 AND GETDATE()"]),
    Tipos=Table.TransformColumns(Fonte,{{"Dt_Ev",each Date.From(_),type date},{"Hr_Ev",each try Time.From(_) otherwise null,type nullable time},{"Forno",each try Int64.From(_) otherwise null,Int64.Type},{"Duracao",fxTexto,type nullable text},{"EaVMax",fxNumero,type nullable number},{"DifEAAnt",fxNumero,type nullable number},{"Cd_Sala",fxSala,type text}}),
    Final=Table.AddColumn(Tipos,"Duracao_Minutos",each let h=fxHorasTexto([Duracao]) in if h=null then null else h*60,type nullable number)
in Final
