let
    Fonte = Sql.Database(Servidor_SQL, Banco_SQL, [CreateNavigationProperties=false]),
    Tabela_SQL = Fonte{[Schema="dbo", Item="tbGestaoPessoal"]}[Data],
    Base = fxBaseTT(Tabela_SQL, "tbGestaoPessoal", {"Nome_Usuario", "Matricula_Usuario", "Turno_Registro", "Sala_Forno", "Faltas", "Ferias", "Folgas", "Afastados", "QTD_Supervisor", "QTD_Tecnico", "QTD_Limpeza_sob_sala", "QTD_Ponte", "QTD_Minicarregadeira", "QTD_Op_anodo", "QTD_Op_piso", "QTD_Rodao", "QTD_Alimentador", "QTD_Encostamento", "QTD_cqc", "QTD_Empilhadeira", "QTD_Medicao", "QTD_Assopracao", "QTD_Treinamento", "QTD_Operador_Grupo_A", "QTD_Operador_Grupo_B", "QTD_Operador_Grupo_C", "QTD_Operador_Grupo_DE", "QTD_Alimentador_Silo", "Data_Registro"}),
    Tipos = Table.TransformColumns(Base, {{"Nome_Usuario",fxTexto,type nullable text},{"Matricula_Usuario",fxTexto,type nullable text},{"Turno_Registro",fxTexto,type nullable text},{"Faltas",fxNumero,type nullable number},{"Ferias",fxNumero,type nullable number},{"Folgas",fxNumero,type nullable number},{"Afastados",fxNumero,type nullable number},{"QTD_Supervisor",fxNumero,type nullable number},{"QTD_Tecnico",fxNumero,type nullable number},{"QTD_Limpeza_sob_sala",fxNumero,type nullable number},{"QTD_Ponte",fxNumero,type nullable number},{"QTD_Minicarregadeira",fxNumero,type nullable number},{"QTD_Op_anodo",fxNumero,type nullable number},{"QTD_Op_piso",fxNumero,type nullable number},{"QTD_Rodao",fxNumero,type nullable number},{"QTD_Alimentador",fxNumero,type nullable number},{"QTD_Encostamento",fxNumero,type nullable number},{"QTD_cqc",fxNumero,type nullable number},{"QTD_Empilhadeira",fxNumero,type nullable number},{"QTD_Medicao",fxNumero,type nullable number},{"QTD_Assopracao",fxNumero,type nullable number},{"QTD_Treinamento",fxNumero,type nullable number},{"QTD_Operador_Grupo_A",fxNumero,type nullable number},{"QTD_Operador_Grupo_B",fxNumero,type nullable number},{"QTD_Operador_Grupo_C",fxNumero,type nullable number},{"QTD_Operador_Grupo_DE",fxNumero,type nullable number},{"QTD_Alimentador_Silo",fxNumero,type nullable number}}),
    // uma parte do efetivo entrou no SQL com dia e mês trocados
    // só destroco quando a data não faz sentido (depois do dia em q entrou ou antes do app existir) e a trocada faz
    DataCerta = Table.AddColumn(Table.RemoveColumns(Tipos, {"Data_Registro"}), "Data_Registro", each
        let
            Dia = if [Data_Hora_Registro] = null then null else Date.From([Data_Hora_Registro]),
            Entrou = if [Dt_Insert] = null then null else Date.From([Dt_Insert]),
            Inicio = #date(2026, 8, 12),
            Trocada = if Dia = null or Date.Day(Dia) > 12 then null else #date(Date.Year(Dia), Date.Day(Dia), Date.Month(Dia))
        in
            if Dia = null or Entrou = null or Trocada = null then Dia
            else if (Dia > Date.AddDays(Entrou, 1) or Dia < Inicio) and Trocada >= Inicio and Trocada <= Entrou then Trocada
            else Dia, type nullable date),
    Final = Table.SelectColumns(DataCerta, {"Nome_Usuario", "Matricula_Usuario", "Turno_Registro", "Sala_Forno", "Faltas", "Ferias", "Folgas", "Afastados", "QTD_Supervisor", "QTD_Tecnico", "QTD_Limpeza_sob_sala", "QTD_Ponte", "QTD_Minicarregadeira", "QTD_Op_anodo", "QTD_Op_piso", "QTD_Rodao", "QTD_Alimentador", "QTD_Encostamento", "QTD_cqc", "QTD_Empilhadeira", "QTD_Medicao", "QTD_Assopracao", "QTD_Treinamento", "QTD_Operador_Grupo_A", "QTD_Operador_Grupo_B", "QTD_Operador_Grupo_C", "QTD_Operador_Grupo_DE", "QTD_Alimentador_Silo", "Data_Registro", "ID", "ID_SQL", "Id_Lista", "Send_SQL", "Dt_Insert", "Modificado", "Modificado_por", "Data_Hora_Registro", "Copias_SQL", "Cancelado"}),
    Tipos_Finais=Table.TransformColumnTypes(Final,{{"ID",Int64.Type}, {"ID_SQL",Int64.Type}, {"Id_Lista",Int64.Type}, {"Copias_SQL",Int64.Type}, {"Send_SQL",type datetime}, {"Dt_Insert",type datetime}, {"Modificado",type datetime}, {"Data_Hora_Registro",type datetime}},"pt-BR")
in Tipos_Finais
