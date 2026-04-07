local isAFK = false
local afkStartTime = 0
local rewardsActive = false
local lastRewardTime = 0
local afkPosition = nil
local uiVisible = false
local currentNextReward = nil

-- ==========================================
--  BLIP AANMAKEN
-- ==========================================
CreateThread(function()
    if Config.Blip and Config.Blip.Enabled then
        local blip = AddBlipForCoord(Config.AFKLocation.x, Config.AFKLocation.y, Config.AFKLocation.z)
        SetBlipSprite(blip, Config.Blip.Sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.Blip.Scale)
        SetBlipColour(blip, Config.Blip.Color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentSubstringPlayerName(Config.Blip.Label)
        EndTextCommandSetBlipName(blip)
    end
end)

-- ==========================================
--  HELPERS
-- ==========================================
local function SendNUI(data)
    SendNUIMessage(data)
end

local function ShowUI()
    if not uiVisible then
        SendNUI({action = 'show'})
        uiVisible = true
    end
end

local function HideUI()
    if uiVisible then
        SendNUI({action = 'hide'})
        uiVisible = false
    end
end

local function GetDistanceToAFKZone()
    local playerCoords = GetEntityCoords(PlayerPedId())
    return #(playerCoords - Config.AFKLocation)
end

local function IsInAFKZone()
    return GetDistanceToAFKZone() <= Config.AFKRadius
end

local function PickRandomReward()
    if not Config.Rewards or #Config.Rewards == 0 then return nil end
    return Config.Rewards[math.random(#Config.Rewards)]
end

local function StopAFK()
    if not isAFK then return end
    isAFK = false
    rewardsActive = false
    afkPosition = nil
    currentNextReward = nil
    HideUI()

    -- Greenzone uit
    if Config.Greenzone.Enabled then
        local ped = PlayerPedId()
        SetEntityInvincible(ped, false)
        SetEntityCanBeDamaged(ped, true)
    end
end

-- ==========================================
--  NOTIFY HELPER (raytrix_store style: title + message)
-- ==========================================
local function Notify(notifType, title, message)
    SendNUI({action = 'notify', notifType = notifType, title = title, message = message})
end

-- ==========================================
--  /afk COMMAND
-- ==========================================
RegisterCommand('afk', function()
    if isAFK then
        -- Stop AFK
        StopAFK()
        Notify('info', 'AFK Gestopt', Config.UI.StoppedText)
        return
    end

    if not IsInAFKZone() then
        Notify('error', 'AFK Zone', Config.UI.NotInZoneText)
        return
    end

    -- Start AFK
    isAFK = true
    afkStartTime = GetGameTimer()
    rewardsActive = false
    afkPosition = GetEntityCoords(PlayerPedId())
    currentNextReward = PickRandomReward()

    ShowUI()

    -- Toon initieel wacht scherm
    SendNUI({
        action = 'startAFK',
        initialWait = Config.InitialWaitTime,
        rewardInterval = Config.RewardInterval,
        title = Config.UI.Title,
        progressLabel = Config.UI.ProgressLabel,
        nextRewardText = Config.UI.NextRewardText,
        nextReward = currentNextReward,
    })

    Notify('info', 'AFK Systeem', 'Je bent nu AFK! Blijf in de zone.')

    -- Greenzone aan
    if Config.Greenzone.Enabled then
        local ped = PlayerPedId()
        if Config.Greenzone.Invincible then
            SetEntityInvincible(ped, true)
        end
    end
end, false)

-- ==========================================
--  AFK LOOP - CIRKEL, GREENZONE, REWARDS
-- ==========================================
CreateThread(function()
    while true do
        if isAFK then
            local ped = PlayerPedId()
            local playerCoords = GetEntityCoords(ped)

            -- Check of speler buiten de cirkel is
            if afkPosition then
                local dist = #(playerCoords - afkPosition)
                if dist > Config.CircleRadius then
                    StopAFK()
                    ShowUI()
                    Notify('warning', 'AFK Gestopt', Config.UI.ZoneLeftText)
                    Wait(4000)
                    if not isAFK then HideUI() end
                    goto continue
                end
            end

            -- Teken cirkel op de grond (GROOT en HOOG)
            if afkPosition then
                DrawMarker(
                    1,                                          -- type (cilinder)
                    afkPosition.x, afkPosition.y, afkPosition.z - 1.0,
                    0.0, 0.0, 0.0,                            -- dir
                    0.0, 0.0, 0.0,                            -- rot
                    Config.CircleRadius * 2.0, Config.CircleRadius * 2.0, Config.CircleHeight, -- scale
                    Config.CircleColor.r, Config.CircleColor.g, Config.CircleColor.b, Config.CircleColor.a,
                    false, false, 2, nil, nil, false
                )
            end

            -- Greenzone: blokkeer aanvallen
            if Config.Greenzone.Enabled and Config.Greenzone.DisableAttack then
                DisableControlAction(0, 24, true)  -- Attack
                DisableControlAction(0, 25, true)  -- Aim
                DisableControlAction(0, 47, true)  -- Weapon
                DisableControlAction(0, 58, true)  -- Weapon
                DisableControlAction(0, 140, true) -- Melee attack
                DisableControlAction(0, 141, true) -- Melee attack 2
                DisableControlAction(0, 142, true) -- Melee attack alt
                DisableControlAction(0, 263, true) -- Melee attack
                DisableControlAction(0, 264, true) -- Melee attack
            end

            -- Timer logica
            local elapsed = (GetGameTimer() - afkStartTime) / 1000

            if not rewardsActive then
                -- Wacht fase (eerste X seconden)
                local waitProgress = math.min((elapsed / Config.InitialWaitTime) * 100, 100)
                local remaining = math.max(Config.InitialWaitTime - elapsed, 0)

                SendNUI({
                    action = 'updateProgress',
                    progress = waitProgress,
                    timeRemaining = math.ceil(remaining),
                    phase = 'waiting',
                })

                if elapsed >= Config.InitialWaitTime then
                    rewardsActive = true
                    lastRewardTime = GetGameTimer()
                    currentNextReward = PickRandomReward()
                    SendNUI({
                        action = 'rewardsStarted',
                        rewardInterval = Config.RewardInterval,
                        nextReward = currentNextReward,
                    })
                    Notify('success', 'AFK Beloningen', Config.UI.StartedText)
                    if currentNextReward then
                        Notify('info', 'Volgende Beloning', 'Je volgende beloning: ' .. currentNextReward.label)
                    end
                end
            else
                -- Rewards fase
                local timeSinceLastReward = (GetGameTimer() - lastRewardTime) / 1000
                local rewardProgress = math.min((timeSinceLastReward / Config.RewardInterval) * 100, 100)
                local remaining = math.max(Config.RewardInterval - timeSinceLastReward, 0)

                SendNUI({
                    action = 'updateProgress',
                    progress = rewardProgress,
                    timeRemaining = math.ceil(remaining),
                    phase = 'rewarding',
                })

                if timeSinceLastReward >= Config.RewardInterval then
                    lastRewardTime = GetGameTimer()
                    TriggerServerEvent('nouri_afk-rewards:giveReward')
                end
            end

            Wait(0) -- Elke frame voor de marker + controls
        else
            Wait(500) -- Als niet AFK, minder vaak checken
        end
        ::continue::
    end
end)

-- ==========================================
--  REWARD ONTVANGEN EVENT
-- ==========================================
RegisterNetEvent('nouri_afk-rewards:rewardReceived', function(reward)
    if not isAFK then return end
    -- Kies volgende reward voor preview
    currentNextReward = PickRandomReward()
    SendNUI({
        action = 'rewardReceived',
        reward = reward,
        nextReward = currentNextReward,
    })
    -- Extra notify voor de komende beloning
    if currentNextReward then
        Wait(3000)
        if isAFK then
            Notify('info', 'Volgende Beloning', 'Je volgende beloning: ' .. currentNextReward.label)
        end
    end
end)

-- ==========================================
--  NUI CALLBACKS
-- ==========================================
RegisterNUICallback('closeAFK', function(data, cb)
    StopAFK()
    cb('ok')
end)

-- ==========================================
--  RESOURCE STOP CLEANUP
-- ==========================================
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        StopAFK()
    end
end)

-- ==========================================
--  STANDALONE WAPEN GEVEN (fallback zonder ESX/ox)
-- ==========================================
RegisterNetEvent('nouri_afk-rewards:giveWeaponClient', function(weapon, ammo, components)
    local ped = PlayerPedId()
    local weaponHash = joaat(weapon)
    GiveWeaponToPed(ped, weaponHash, ammo or 0, false, true)
    if components then
        for _, comp in ipairs(components) do
            GiveWeaponComponentToPed(ped, weaponHash, joaat(comp))
        end
    end
end)
