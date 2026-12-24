(v as any) as nullable number =>
    let t = fxTexto(v), partes = if t = null then {} else Text.Split(t, ":"),
        valores = List.Transform(partes, each try Number.FromText(_,"en-US") otherwise null)
    in if t = null or Text.Contains(t,"*") then null
       else if List.Count(valores) = 3 and List.NonNullCount(valores) = 3 then
           if valores{0}>=0 and valores{1}>=0 and valores{1}<60 and valores{2}>=0 and valores{2}<60 then valores{0} + valores{1}/60 + valores{2}/3600 else null
       else if List.Count(valores) = 2 and List.NonNullCount(valores) = 2 then
           if valores{0}>=0 and valores{1}>=0 and valores{1}<60 then valores{0} + valores{1}/60 else null
       else null
