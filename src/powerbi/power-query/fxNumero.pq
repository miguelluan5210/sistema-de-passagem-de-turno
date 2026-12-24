(v as any) as nullable number =>
    if v = null then null else if Value.Is(v, type number) then Number.From(v)
    else let t = fxTexto(v) in if t = null then null
    else if Text.Contains(t, ",") then (try Number.FromText(t, "pt-BR") otherwise null)
    else (try Number.FromText(t, "en-US") otherwise null)
