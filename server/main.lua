-- Stock, prices and sales. The machines are part of the map, which the server cannot see: the player's game says which machine it is,
-- and the server checks that the player stands next to that place and that the kind of machine sells the product.
local core, inv = exports['rsg-core'], exports['rsg-inventory']
local machines = {} -- { kind, pos, used, stock = { [index] = { left, at } } }
local using, busy = {}, {} -- the machine whose page a player has open; one request at a time
local MERGE = 0.4 -- metres: two games can place the same machine a hair apart

local function fail(err) return { ok = false, err = err } end

local function log(event, src, title, fields)
    core:Log('vending', event, { src = src, title = title, level = 'info', fields = fields })
end

local function cuffed(src)
    if GetResourceState('rsg-police') ~= 'started' then return false end
    local ok, yes = pcall(function() return exports['rsg-police']:IsCuffed(src) end)
    return ok and yes == true
end

-- Is the player on their feet next to this place?
local function near(src, pos)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or core:IsDead(src) ~= false or GetVehiclePedIsIn(ped, false) ~= 0 or cuffed(src) then return false end
    return #(GetEntityCoords(ped) - pos) <= Config.Distance + 2.0
end

-- The machine at this place. A machine nobody bought from yet is full, and is only remembered (keep) from the first purchase on.
local function machineAt(kind, pos, keep)
    local oldest
    for i, m in ipairs(machines) do
        if m.kind == kind and #(m.pos - pos) <= MERGE then return m end
        if not oldest or m.used < machines[oldest].used then oldest = i end
    end
    local m = { kind = kind, pos = pos, used = os.time(), stock = {} }
    if keep then
        if oldest and #machines >= Config.MaxMachines then table.remove(machines, oldest) end
        machines[#machines + 1] = m
    end
    return m
end

-- Pieces left of one product, after what was refilled meanwhile.
local function left(m, index)
    local s, now = m.stock[index], os.time()
    if not s then return Config.MaxStock end
    local step = math.max(1, math.floor(Config.RefillMinutes * 60))
    local back = (now - s.at) // step
    if back > 0 then s.left, s.at = s.left + back, s.at + back * step end
    if s.left >= Config.MaxStock then
        m.stock[index] = nil
        return Config.MaxStock
    end
    return s.left
end

local function take(m, index, count)
    local now = left(m, index)
    local s = m.stock[index]
    if s then s.left = now - count else m.stock[index] = { left = now - count, at = os.time() } end
end

local function price(p) return Economy.Price('shop', p.price, p.item) end

local function label(name, def)
    local key = 'item_' .. name
    local text = L(key)
    return text ~= key and text or def.label
end

local function view(src, m, err)
    local defs, list = inv:Items(), {}
    for i, p in ipairs(Config.Machines[m.kind].items) do
        local def = defs[p.item]
        if def then
            local use = def.use or {}
            list[#list + 1] = { index = i, item = p.item, label = label(p.item, def), image = def.image, price = price(p), left = left(m, i),
                hunger = use.hunger, thirst = use.thirst }
        end
    end
    return { ok = true, err = err, kind = m.kind, money = core:GetMoney(src, Config.PayWith) or 0, max = Config.MaxStock, items = list }
end

local function guarded(name, fn)
    Callback.register(name, function(src, ...)
        if busy[src] or not core:GetCitizenId(src) then return fail('err_generic') end
        busy[src] = true
        local ok, res = pcall(fn, src, ...)
        busy[src] = nil
        if not ok then print(('^1[rsg-vending] %s failed: %s^0'):format(name, res)) return fail('err_generic') end
        return res
    end)
end

guarded('open', function(src, kind, x, y, z)
    if type(kind) ~= 'string' or not Config.Machines[kind] or type(x) ~= 'number' or type(y) ~= 'number' or type(z) ~= 'number' then return fail('err_generic') end
    local pos = vector3(x + 0.0, y + 0.0, z + 0.0)
    if not near(src, pos) then return fail('err_far') end
    using[src] = { kind = kind, pos = pos }
    return view(src, machineAt(kind, pos))
end)

-- seen: the price of one piece on the player's page. A price that went up meanwhile is shown first.
guarded('buy', function(src, index, count, seen)
    index, count = math.tointeger(index), math.tointeger(count)
    local u = using[src]
    if not u or not index or not count or count < 1 or count > Config.MaxStock then return fail('err_generic') end
    local p = Config.Machines[u.kind].items[index]
    if not p or not inv:Items(p.item) then return fail('err_generic') end
    if not near(src, u.pos) then return fail('err_far') end
    local m = machineAt(u.kind, u.pos)
    if left(m, index) < count then return view(src, m, 'err_stock') end
    local each = price(p)
    if type(seen) ~= 'number' or each > seen then return view(src, m, 'err_price') end
    if not inv:CanCarryItem(src, p.item, count) then return view(src, m, 'err_carry') end
    local total = each * count
    if not core:RemoveMoney(src, Config.PayWith, total, 'shop:vending') then return view(src, m, 'err_money') end
    if not inv:AddItem(src, p.item, count) then
        core:AddMoney(src, Config.PayWith, total, 'refund:vending')
        return view(src, m, 'err_carry')
    end
    m = machineAt(u.kind, u.pos, true)
    m.used = os.time()
    take(m, index, count)
    Economy.Collect(total, 'sales tax: vending')
    Economy.Demand(p.item, count)
    if Config.LogSales and total >= Config.LogMinimum then
        log('purchase', src, 'Vending machine purchase', { { name = 'Item', value = p.item }, { name = 'Count', value = tostring(count) }, { name = 'Price', value = '$' .. total } })
    end
    return { ok = true, bought = true, prop = p.prop }
end)

---------------------------------------------------------------- items
local function addItems()
    for _ = 1, 60 do
        if GetResourceState('rsg-inventory') == 'started' then
            local ok, have = pcall(function() return inv:Items() end)
            if ok and type(have) == 'table' and next(have) then
                for name, def in pairs(Config.Items) do
                    if not have[name] then
                        local added, err = inv:AddItemDefinition(name, def)
                        if not added then print(('^1[rsg-vending] item %s was not added: %s^0'):format(name, tostring(err))) end
                    end
                end
                return
            end
        end
        Wait(1000)
    end
    print('^1[rsg-vending] rsg-inventory did not start: the vending items were not added^0')
end
CreateThread(addItems)

local function gone(src) using[src], busy[src] = nil, nil end
AddEventHandler('rsg-core:server:playerUnloaded', gone)
AddEventHandler('playerDropped', function() gone(source) end)
