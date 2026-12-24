(v as any) as text =>
    let t = fxTexto(v), u = if t = null then "" else Text.Upper(t),
        s = List.Accumulate({"SALA FORNO", "SALAFORNO", "SALA", "SF", "-", "_", " "}, u, (a,b) => Text.Replace(a,b,"")),
        n = try Number.FromText(s) otherwise null
    in if List.Contains({"02/04", "2/4", "04/02", "4/2"},s) then "S02/S04"
       else if List.Contains({"05A","05B","5A","5B"},s) then "S05"
       else if List.Contains({1,2,3,4,5,6,7},n) then "SF-" & Text.PadStart(Text.From(n),2,"0")
       else "Não informado"
