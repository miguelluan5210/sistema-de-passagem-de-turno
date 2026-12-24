(v as any) as logical =>
let
    Texto = if v = null then "" else Text.Lower(Text.Trim(Text.From(v,"en-US"))),
    Valor = if v = null then false else if Value.Is(v,type logical) then v
        else if List.Contains({"1","true","sim"},Texto) then true
        else if List.Contains({"0","false","não","nao",""},Texto) then false
        else error Error.Record("Cancelado inválido","Esperado um valor lógico, 0/1 ou Sim/Não.",v)
in Valor
