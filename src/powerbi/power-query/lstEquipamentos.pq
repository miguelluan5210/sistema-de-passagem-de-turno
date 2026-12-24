let
    Fonte = Sql.Database(Servidor_SQL, Banco_SQL, [CreateNavigationProperties=false]),
    Tabela_SQL = Fonte{[Schema="dbo", Item="tbEquipamentos"]}[Data],
    Base = fxBaseTT(Tabela_SQL, "tbEquipamentos", {"Tipo_Equipamento", "N_Equipamento", "Equipamento", "Local_Equipamento", "Local_Veiculo", "Usuario", "Tipo_Registro", "Turno_Registro", "Status_Equipamento", "Observacao", "Sala_Forno", "Data_Registro"}),
    Renomeada = Table.RenameColumns(Base, {{"Equipamento", "EQUIPAMENTO"}}),
    Tipos = Table.TransformColumns(Renomeada, {{"Tipo_Equipamento",fxTexto,type nullable text},{"N_Equipamento",fxTexto,type nullable text},{"EQUIPAMENTO",fxTexto,type nullable text},{"Local_Equipamento",fxTexto,type nullable text},{"Local_Veiculo",fxTexto,type nullable text},{"Usuario",fxTexto,type nullable text},{"Tipo_Registro",fxTexto,type nullable text},{"Turno_Registro",fxTexto,type nullable text},{"Status_Equipamento",fxStatus,type nullable text},{"Observacao",fxTexto,type nullable text}}),
    ComChave = Table.AddColumn(Tipos, "Chave_Equipamento", each Text.Upper(Text.Combine({[Sala_Forno], if [Tipo_Equipamento]=null then "N/I" else [Tipo_Equipamento], if [N_Equipamento]<>null then "NUM:" & [N_Equipamento] else if [EQUIPAMENTO]<>null then "NUM:" & [EQUIPAMENTO] else "LOCAL:" & (if [Local_Equipamento]=null then "N/I" else [Local_Equipamento])}, "|")), type text),
    // data certa do turno: o SQL guarda em UTC, então tiro 3 h pra voltar pro horário de Brasília
    // o 22x06 fica como tá: o q é lançado entre 22h e 23h59 já cai no dia em q o turno termina
    DataCerta = Table.AddColumn(Table.RemoveColumns(ComChave, {"Data_Registro"}), "Data_Registro", each if [Data_Hora_Registro] = null then null else if [Turno_Registro] = "22x06" then Date.From([Data_Hora_Registro]) else Date.From([Data_Hora_Registro] - #duration(0, 3, 0, 0)), type nullable date),
    Final = Table.SelectColumns(DataCerta, {"Tipo_Equipamento", "N_Equipamento", "EQUIPAMENTO", "Local_Equipamento", "Local_Veiculo", "Usuario", "Tipo_Registro", "Turno_Registro", "Status_Equipamento", "Observacao", "Sala_Forno", "Data_Registro", "ID", "ID_SQL", "Id_Lista", "Send_SQL", "Dt_Insert", "Modificado", "Modificado_por", "Data_Hora_Registro", "Copias_SQL", "Chave_Equipamento", "Cancelado"}),
    Tipos_Finais=Table.TransformColumnTypes(Final,{{"ID",Int64.Type}, {"ID_SQL",Int64.Type}, {"Id_Lista",Int64.Type}, {"Copias_SQL",Int64.Type}, {"Send_SQL",type datetime}, {"Dt_Insert",type datetime}, {"Modificado",type datetime}, {"Data_Hora_Registro",type datetime}},"pt-BR")
in Tipos_Finais
