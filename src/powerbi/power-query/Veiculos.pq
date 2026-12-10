let
    Fonte = Table.SelectColumns(#"lstVeiculos",List.Distinct(List.Combine({{"Chave_Veiculo","Data_Hora_Registro","ID_SQL","ID"},{"N_Veiculo", "Tipo_Veiculo", "Sala_Forno"}}))),
    Validas = Table.SelectRows(Fonte,each [N_Veiculo] <> null),
    Grupos = Table.Group(Validas,{"Chave_Veiculo"},{{"Registro",each Table.First(Table.Sort(_,{{"Data_Hora_Registro",Order.Descending},{"ID_SQL",Order.Descending},{"ID",Order.Descending}})),type record}}),
    Final = Table.ExpandRecordColumn(Grupos,"Registro",{"N_Veiculo", "Tipo_Veiculo", "Sala_Forno"})
in Final
