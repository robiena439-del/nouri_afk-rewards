local ESX = nil
local hasOxInventory = false
local hasOxCore = false

CreateThread(function()
    -- Detecteer ox_inventory
    if GetResourceState('ox_inventory') == 'started' then
        hasOxInventory = true
    end

    -- Detecteer ox_core (optioneel)
    if GetResourceState('ox_core') == 'started' then
        hasOxCore = true
    end

    -- Detecteer ESX
    if GetResourceState('es_extended') == 'started' then
        ESX = exports['es_extended']:getSharedObject()
    end
end)

-- ==========================================
--  HELPERS
-- ==========================================
local function AddMoney(src, type, amount)
    if hasOxCore then
        -- ox_core bank/cash
        local account = (type == 'bank') and 'bank' or 'money'
        exports['ox_core']:AddPlayerMoney(src, account, amount)
    elseif ESX then
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return end
        if type == 'bank' then
            xPlayer.addAccountMoney('bank', amount)
        else
            xPlayer.addMoney(amount)
        end
    end
end

local function AddItem(src, item, amount)
    if hasOxInventory then
        exports['ox_inventory']:AddItem(src, item, amount)
    elseif ESX then
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            xPlayer.addInventoryItem(item, amount)
        end
    end
end

local function PlayerExists(src)
    if hasOxCore then
        return exports['ox_core']:GetPlayer(src) ~= nil
    elseif ESX then
        return ESX.GetPlayerFromId(src) ~= nil
    end
    return true -- standalone: altijd doorgaan
end

local function AddWeapon(src, weapon, ammo, components)
    local weaponHash = joaat(weapon)
    if hasOxInventory then
        -- ox_inventory: geef wapen als item met metadata
        local meta = {}
        if ammo and ammo > 0 then meta.ammo = ammo end
        if components and #components > 0 then meta.components = components end
        exports['ox_inventory']:AddItem(src, weapon, 1, meta)
    elseif ESX then
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            xPlayer.addWeapon(weapon, ammo or 0)
            -- Voeg componenten toe indien opgegeven
            if components then
                for _, comp in ipairs(components) do
                    TriggerClientEvent('esx:addWeaponComponent', src, weaponHash, comp)
                end
            end
        end
    else
        -- Standalone: via native
        TriggerClientEvent('nouri_afk-rewards:giveWeaponClient', src, weapon, ammo or 0, components or {})
    end
end

-- ==========================================
--  REWARD UITDELEN
-- ==========================================
RegisterNetEvent('nouri_afk-rewards:giveReward', function()
    local src = source

    if not PlayerExists(src) then return end

    -- Kies random beloning
    local reward = Config.Rewards[math.random(#Config.Rewards)]
    if not reward then return end

    if reward.type == 'bank' then
        AddMoney(src, 'bank', reward.amount)
    elseif reward.type == 'cash' then
        AddMoney(src, 'cash', reward.amount)
    elseif reward.type == 'item' then
        AddItem(src, reward.item, reward.amount)
    elseif reward.type == 'weapon' then
        AddWeapon(src, reward.weapon, reward.ammo, reward.components)
    end

    -- Stuur beloning info terug naar client
    TriggerClientEvent('nouri_afk-rewards:rewardReceived', src, reward)
end)
