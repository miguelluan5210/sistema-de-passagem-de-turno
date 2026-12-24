(v as any) as nullable text =>
    let t = fxTexto(v), u = if t = null then null else Text.Upper(t)
    in if u = null then null else if List.Contains({"NOK", "NÃO OK", "NAO OK", "NÃO_OK", "NAO_OK"},u) then "NOK"
       else if u = "PENDÊNCIA" or u = "PENDENCIA" then "PENDENTE" else u
