let
    Fonte = Table.SelectColumns(#"lstEquipamentos",List.Distinct(List.Combine({{"Chave_Equipamento","Data_Hora_Registro","ID_SQL","ID"},{"Tipo_Equipamento", "N_Equipamento", "Sala_Forno"}}))),
    Validas = Table.SelectRows(Fonte,each [Tipo_Equipamento] <> null),
    Grupos = Table.Group(Validas,{"Chave_Equipamento"},{{"Registro",each Table.First(Table.Sort(_,{{"Data_Hora_Registro",Order.Descending},{"ID_SQL",Order.Descending},{"ID",Order.Descending}})),type record}}),
    Final = Table.ExpandRecordColumn(Grupos,"Registro",{"Tipo_Equipamento", "N_Equipamento", "Sala_Forno"})
in Final
