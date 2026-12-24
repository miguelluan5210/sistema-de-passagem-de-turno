(v as any) as nullable text =>
    if v = null then null else let t = Text.Trim(Text.From(v, "pt-BR")) in if t = "" then null else t
