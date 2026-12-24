(v as any) as nullable datetime =>
    if v = null then null else
    if Value.Is(v, type datetimezone) then DateTimeZone.RemoveZone(v)
    else try DateTime.From(v, "pt-BR") otherwise null
