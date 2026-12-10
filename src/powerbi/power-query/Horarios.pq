let
    Registros = List.Combine(List.Transform({"22x06","06x14","14x22"},(t) =>
        List.Transform({1..17},(n) => let h=#datetime(2000,1,1,if t="22x06" then 22 else if t="06x14" then 6 else 14,0,0)+#duration(0,0,(n-1)*30,0)
        in [Chave_Horario=t&"|"&Text.From(n),Turno=t,Hora_Numero=n,Horario_Ordenado=h,Rotulo=Time.ToText(Time.From(h),"HH:mm"),Duracao_Horas=if n<17 then 0.5 else 0]))),
    Final=Table.FromRecords(Registros,type table [Chave_Horario=text,Turno=text,Hora_Numero=Int64.Type,Horario_Ordenado=datetime,Rotulo=text,Duracao_Horas=number])
in Final
