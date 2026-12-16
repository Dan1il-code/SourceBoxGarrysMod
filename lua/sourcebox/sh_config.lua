SB = SB or {}

SB.Version = "1.4.0"
SB.Title = "SOURCEBOX"
SB.EntityClass = "sent_sourcebox"
SB.EntityModel = "models/hunter/blocks/cube025x025x025.mdl"
SB.FallbackModel = "models/props_junk/wood_crate001a.mdl"
SB.EntityScale = 2
SB.Network = {
    Action = "sb_action",
    Result = "sb_result",
    PulseFX = "sb_pulse_fx"
}

SB.Actions = {
    Spawn = 1,
    TogglePull = 2,
    RemoveOwned = 3,
    Pulse = 4
}

SB.Palette = {
    Background = Color(6, 10, 16),
    Panel = Color(12, 21, 29),
    PanelAlt = Color(17, 30, 40),
    Line = Color(39, 78, 91),
    Accent = Color(83, 218, 237),
    AccentDim = Color(34, 112, 130),
    Text = Color(220, 237, 241),
    Muted = Color(119, 151, 160),
    Green = Color(118, 224, 172),
    Warning = Color(255, 151, 100),
    Error = Color(239, 103, 112)
}
