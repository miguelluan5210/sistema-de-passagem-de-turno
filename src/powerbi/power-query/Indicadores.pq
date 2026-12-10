let
    Instante=DateTimeZone.RemoveZone(DateTimeZone.SwitchZone(DateTimeZone.FixedUtcNow(),-3)),
    Final=#table(type table [Atualizacao=datetime],{{Instante}})
in Final
