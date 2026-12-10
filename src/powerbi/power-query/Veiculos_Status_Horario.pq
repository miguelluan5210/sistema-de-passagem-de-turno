let
    Fonte=#"lstVeiculos",
    Validos=Table.SelectRows(Fonte,each [N_Veiculo]<>null and [Data_Registro]<>null and List.Contains({"22x06","06x14","14x22"},[Turno_Registro]) and [Tipo_Registro]="Status"),
    Campos=Table.SelectColumns(Validos,{"N_Veiculo", "Sala_Forno", "Turno_Registro", "Data_Registro", "Chave_Veiculo", "Hora1", "Hora2", "Hora3", "Hora4", "Hora5", "Hora6", "Hora7", "Hora8", "Hora9", "Hora10", "Hora11", "Hora12", "Hora13", "Hora14", "Hora15", "Hora16", "Hora17"}),
    Horarios=Table.Unpivot(Campos,{"Hora1", "Hora2", "Hora3", "Hora4", "Hora5", "Hora6", "Hora7", "Hora8", "Hora9", "Hora10", "Hora11", "Hora12", "Hora13", "Hora14", "Hora15", "Hora16", "Hora17"},"Hora_Indice","Status_Horario"),
    Consolidados=Table.Group(Horarios,{"N_Veiculo", "Sala_Forno", "Turno_Registro", "Data_Registro", "Chave_Veiculo", "Hora_Indice"},{{"Status_Horario",each if List.Contains([Status_Horario],"NOK") then "NOK" else if List.Contains([Status_Horario],"OK") then "OK" else null,type nullable text}}),
    Numero=Table.AddColumn(Consolidados,"Hora_Numero",each Int64.From(Number.FromText(Text.AfterDelimiter([Hora_Indice],"Hora"))),Int64.Type),
    Chave=Table.AddColumn(Numero,"Chave_Horario",each [Turno_Registro]&"|"&Text.From([Hora_Numero]),type text),
    Duracao=Table.AddColumn(Chave,"Duracao_Horas",each if [Hora_Numero]<17 then 0.5 else 0,type number),
    Quebra=Table.AddColumn(Duracao,"Periodo_Quebra",each [Sala_Forno]="S03" or List.Contains({3,4,5,6,11,12,13,14},[Hora_Numero]),type logical),
    Inicio=Table.AddColumn(Quebra,"Horario_Ordenado",each #datetime(2000,1,1,if [Turno_Registro]="22x06" then 22 else if [Turno_Registro]="06x14" then 6 else 14,0,0)+#duration(0,0,([Hora_Numero]-1)*30,0),type datetime),
    Final=Table.AddColumn(Inicio,"Horario",each Time.From([Horario_Ordenado]),type time)
in Final
