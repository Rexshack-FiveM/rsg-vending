-- Finding machines, the page, and taking the product out. The server decides everything that matters.
local page, machine, taking = false, nil, false
local labels = LocaleTable()
local kinds, models = {}, {} -- kinds[model hash] = kind; models = every hash
for kind, m in pairs(Config.Machines) do
    for _, name in ipairs(m.models) do
        kinds[joaat(name)] = kind
        models[#models + 1] = joaat(name)
    end
end

local DICT, ANIM = 'mini@sprunk@first_person', 'plyr_buy_drink_pt1'
local BANK = 'VENDING_MACHINE'
-- From the game's own vending machine script: where the player stands, and when the can is in the hand.
local STAND, IN_HAND, DONE = 0.97, 0.31, 0.95

local function notify(key, kind) exports['rsg-core']:Notify({ description = L(key), type = kind, icon = 'info' }) end
local function useTarget() return Config.UseTarget and GetResourceState('rsg-target') == 'started' end

local function waitFor(ready, ms)
    local till = GetGameTimer() + ms
    while not ready() and GetGameTimer() < till do Wait(20) end
    return ready()
end

---------------------------------------------------------------- the page
local function close()
    if not page then return end
    page = false
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

local function show(res)
    if type(res) ~= 'table' or not res.ok then
        close()
        return notify(type(res) == 'table' and res.err or 'err_generic', 'error')
    end
    SendNUIMessage({ action = 'page', data = res, labels = labels })
    if page then return end
    page = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true) -- keeps push-to-talk working; every other control is off meanwhile
    CreateThread(function()
        while page do
            DisableAllControlActions(0)
            EnableControlAction(0, 249, true)
            local ped = PlayerPedId()
            if IsEntityDead(ped) or #(GetEntityCoords(ped) - machine.pos) > Config.Distance + 2.0 then close() end
            Wait(0)
        end
    end)
end

local function usable(ent)
    return not page and not taking and not IsPedInAnyVehicle(PlayerPedId(), true) and not HasObjectBeenBroken(ent, false)
end

local function open(ent)
    local kind = DoesEntityExist(ent) and kinds[GetEntityModel(ent)]
    if not kind or not usable(ent) then return end
    local pos = GetEntityCoords(ent)
    machine = { ent = ent, pos = pos }
    show(Callback.await('open', kind, pos.x, pos.y, pos.z))
end

---------------------------------------------------------------- taking it out
local function handProp(ped, name)
    local model = name and joaat(name)
    if not model or not IsModelInCdimage(model) then return end
    RequestModel(model)
    if not waitFor(function() return HasModelLoaded(model) end, 1500) then return end
    local c = GetEntityCoords(ped)
    local obj = CreateObjectNoOffset(model, c.x, c.y, c.z, true, false, false)
    SetModelAsNoLongerNeeded(model)
    if obj == 0 then return end
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, 28422), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, false, 2, true)
    return obj
end

local prop
local function dropProp()
    if prop and DoesEntityExist(prop) then DeleteEntity(prop) end
    prop = nil
end

-- Only for the eye: the product is in the pockets already, so nothing is lost when this is cut short.
local function takeOut(name)
    local ped, ent = PlayerPedId(), machine.ent
    if not DoesEntityExist(ent) then return end
    RequestAnimDict(DICT)
    if not waitFor(function() return HasAnimDictLoaded(DICT) end, 2000) then return end
    RequestAmbientAudioBank(BANK, false)
    local heading, spot = GetEntityHeading(ent), GetOffsetFromEntityInWorldCoords(ent, 0.0, -STAND, 0.0)
    local function atSpot()
        local p = GetEntityCoords(ped)
        return #(vector2(p.x, p.y) - vector2(spot.x, spot.y)) < 0.2
    end
    local held = GetSelectedPedWeapon(ped)
    SetCurrentPedWeapon(ped, joaat('WEAPON_UNARMED'), true)
    TaskGoStraightToCoord(ped, spot.x, spot.y, GetEntityCoords(ped).z, 1.0, 2500, heading, 0.1)
    waitFor(atSpot, 2500)
    if atSpot() then
        TaskAchieveHeading(ped, heading, 600)
        Wait(600)
        TaskPlayAnim(ped, DICT, ANIM, 2.0, -4.0, -1, 0, 0.0, false, false, false)
        waitFor(function() return IsEntityPlayingAnim(ped, DICT, ANIM, 3) end, 500)
        local till = GetGameTimer() + 15000
        while IsEntityPlayingAnim(ped, DICT, ANIM, 3) and GetGameTimer() < till do
            local at = GetEntityAnimCurrentTime(ped, DICT, ANIM)
            if IsEntityDead(ped) or IsPedRagdoll(ped) or at >= DONE then break end
            if at >= IN_HAND and not prop then prop = handProp(ped, name) or 0 end
            Wait(0)
        end
        StopAnimTask(ped, DICT, ANIM, -4.0)
    else
        ClearPedTasks(ped)
    end
    dropProp()
    if not IsEntityDead(ped) and HasPedGotWeapon(ped, held, false) then SetCurrentPedWeapon(ped, held, true) end
    RemoveAnimDict(DICT)
    ReleaseAmbientAudioBank()
end

local function play(name)
    taking = true
    CreateThread(function() -- moving, fighting and weapons are off meanwhile; X stops it
        while taking do
            for _, c in ipairs({ 21, 22, 23, 24, 25, 30, 31, 37, 44, 140, 141, 142, 257, 263 }) do DisableControlAction(0, c, true) end
            if IsControlJustPressed(0, 73) or IsDisabledControlJustPressed(0, 73) then ClearPedTasks(PlayerPedId()) end
            Wait(0)
        end
    end)
    local ok, err = pcall(takeOut, name)
    taking = false
    if not ok then dropProp() print(('^1[rsg-vending] %s^0'):format(err)) end
end

RegisterNUICallback('close', function(_, cb) cb({}) close() end)
RegisterNUICallback('buy', function(d, cb)
    cb({})
    if not page or type(d) ~= 'table' then return end
    CreateThread(function()
        local res = Callback.await('buy', d.index, d.count, d.price)
        if type(res) == 'table' and res.bought then
            close()
            return play(res.prop)
        end
        if page then show(res) end
        SendNUIMessage({ action = 'idle' })
    end)
end)

---------------------------------------------------------------- the machines
local function register()
    exports['rsg-target']:addModel(models, { { name = 'vending_machine', label = L('target'), icon = 'fa-solid fa-store', distance = Config.Distance,
        canInteract = usable,
        onSelect = function(d)
            local ent = type(d) == 'table' and d.entity or d
            CreateThread(function() open(ent) end)
        end } })
end
CreateThread(function() if useTarget() then register() end end)
AddEventHandler('onClientResourceStart', function(res) if res == 'rsg-target' and Config.UseTarget then register() end end)

-- Without rsg-target: a prompt at the nearest machine.
local function nearest(pos)
    local best, gap
    for _, model in ipairs(models) do
        local ent = GetClosestObjectOfType(pos.x, pos.y, pos.z, Config.Distance, model, false, false, false)
        if ent ~= 0 then
            local g = #(GetEntityCoords(ent) - pos)
            if not gap or g < gap then best, gap = ent, g end
        end
    end
    return best
end

CreateThread(function()
    while true do
        local wait = 1000
        if not useTarget() then
            local ent = nearest(GetEntityCoords(PlayerPedId()))
            wait = 500
            if ent and usable(ent) then
                local till = GetGameTimer() + 500
                wait = 0
                while GetGameTimer() < till and usable(ent) do
                    BeginTextCommandDisplayHelp('STRING')
                    AddTextComponentSubstringPlayerName(L('prompt'))
                    EndTextCommandDisplayHelp(0, false, true, -1)
                    if IsControlJustPressed(0, 38) then open(ent) break end
                    Wait(0)
                end
            end
        end
        Wait(wait)
    end
end)

AddEventHandler('rsg-core:client:dataChanged', function(data) if not data then close() end end)
AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    close()
    if taking then ClearPedTasks(PlayerPedId()) end
    dropProp()
end)
