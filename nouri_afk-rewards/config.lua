Config = {}

-- ==========================================
--  AFK LOCATIE
-- ==========================================
Config.AFKLocation = vec3(-1662.458252, -237.533615, 53.925980)
Config.AFKRadius = 30.0 -- Straal rondom de locatie waarbinnen je /afk mag doen

-- ==========================================
--  AFK ZONE CIRKEL
-- ==========================================
Config.CircleRadius = 15.0 -- Straal van de cirkel om je heen wanneer je AFK bent
Config.CircleHeight = 8.0  -- Hoogte van de cilinder (hoe hoger, hoe beter zichtbaar)
Config.CircleColor = {r = 1, g = 100, b = 200, a = 80} -- Kleur van de cirkel

-- ==========================================
--  TIJDEN (in seconden)
-- ==========================================
Config.InitialWaitTime = 10 -- Hoe lang je AFK moet staan voordat rewards beginnen (seconden)
Config.RewardInterval = 10  -- Elke X seconden krijg je een beloning (seconden)

-- ==========================================
--  BELONINGEN
-- ==========================================
-- Elke interval krijg je een random beloning uit deze lijst
-- type: "bank", "cash", "item"
Config.Rewards = {
    {
        type = "bank",
        amount = 5000,
        label = "€5.000 Bank",
    },
    {
        type = "bank",
        amount = 10000,
        label = "€10.000 Bank",
    },
    {
        type = "cash",
        amount = 2500,
        label = "€2.500 Contant",
    },
    {
        type = "item",
        item = "bread",
        amount = 3,
        label = "3x Brood",
    },
    -- Wapen voorbeeld (ox_inventory én ESX ondersteund)
    -- components is optioneel: voeg weapon attachments toe
    -- {
    --     type = "weapon",
    --     weapon = "WEAPON_PISTOL",
    --     ammo = 50,
    --     components = {},   -- bv. {"COMPONENT_PISTOL_CLIP_02"}
    --     label = "Pistool + 50 kogels",
    -- },
}

-- ==========================================
--  GREENZONE INSTELLINGEN
-- ==========================================
Config.Greenzone = {
    Enabled = true,         -- Greenzone aan/uit
    Invincible = true,      -- Speler kan niet dood gaan
    DisableAttack = true,   -- Speler kan niemand slaan/schieten
}

-- ==========================================
--  UI TEKSTEN
-- ==========================================
Config.UI = {
    Title = "AFK Systeem",
    ProgressLabel = "VOORTGANG NAAR BELONING",
    NextRewardText = "Volgende beloning over",
    StartedText = "Je verdient nu beloningen!",
    StoppedText = "Je bent niet meer AFK.",
    NotInZoneText = "Je bent niet in de AFK zone!",
    ZoneLeftText = "Je hebt de AFK zone verlaten!",
    WaitPhaseLabel = "EVEN WACHTEN...",
    WaitTimerLabel = "AFK begint over",
}

-- ==========================================
--  BLIP INSTELLINGEN (optioneel)
-- ==========================================
Config.Blip = {
    Enabled = true,
    Sprite = 489,
    Color = 2,
    Scale = 1.4,
    Label = "AFK Zone",
}

-- ==========================================
--  UI TEKSTEN
-- ==========================================
Config.UI = {
    Title = "AFK Systeem",
    ProgressLabel = "VOORTGANG NAAR BELONING",
    NextRewardText = "Volgende beloning over",
    WaitingText = "Even wachten...",
    StartedText = "AFK beloningen gestart!",
    StoppedText = "Je bent niet meer AFK.",
    NotInZoneText = "Je bent niet in de AFK zone!",
    AlreadyAFKText = "Je bent al AFK!",
}
