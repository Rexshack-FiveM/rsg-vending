Config = {
    UseTarget = true,       -- rsg-target when it runs; otherwise a prompt and the E key
    Distance = 2.5,         -- metres from the player to the spot on the machine they aim at
    PayWith = 'cash',       -- 'cash' or 'bank'
    MaxStock = 10,          -- pieces of each product in a full machine (the game's own machines sell out after 10)
    RefillMinutes = 6,      -- one piece of each product comes back this often
    MaxMachines = 500,      -- machines the server remembers; the one used longest ago is forgotten (and full again) first
    LogSales = true,        -- Discord channel 'vending'
    LogMinimum = 25,        -- only purchases of at least this many dollars
}

-- What each kind of machine sells. price is before the economy's shop multiplier and sales tax.
-- item: any item of rsg-inventory. prop: the model in the hand while taking it out.
local can = 'prop_ld_can_01b'
Config.Machines = {
    ecola = {
        models = { 'prop_vend_soda_01' },
        items = { { item = 'ecola', price = 5, prop = 'prop_ecola_can' }, { item = 'water', price = 6, prop = 'prop_ld_flow_bottle' } },
    },
    sprunk = {
        models = { 'prop_vend_soda_02' },
        items = { { item = 'sprunk', price = 5, prop = can }, { item = 'water', price = 6, prop = 'prop_ld_flow_bottle' } },
    },
    drinks = {
        models = { 'sf_prop_sf_vend_drink_01a', 'm23_2_prop_m32_vend_drink_01a' },
        items = { { item = 'ecola', price = 5, prop = 'prop_ecola_can' }, { item = 'sprunk', price = 5, prop = can }, { item = 'water', price = 6, prop = 'prop_ld_flow_bottle' } },
    },
    water = {
        models = { 'prop_vend_water_01' },
        items = { { item = 'water', price = 6, prop = 'prop_ld_flow_bottle' } },
    },
    coffee = {
        models = { 'prop_vend_coffe_01', 'p_ld_coffee_vend_01', 'p_ld_coffee_vend_s' },
        items = { { item = 'coffee', price = 5, prop = 'p_amb_coffeecup_01' }, { item = 'hot_chocolate', price = 5, prop = 'p_amb_coffeecup_01' } },
    },
    snacks = {
        models = { 'prop_vend_snak_01', 'prop_vend_snak_01_tu' },
        items = { { item = 'crisps', price = 4, prop = 'v_ret_ml_chips2' }, { item = 'chocolate_bar', price = 4, prop = 'prop_choc_ego' }, { item = 'sweets', price = 3, prop = 'prop_candy_pqs' } },
    },
    cigarettes = { -- the pack comes from rsg-smoking, which also opens it
        models = { 'prop_vend_fags_01' },
        items = { { item = 'cigarette_pack', price = 12, prop = 'p_fag_packet_01_s' } },
    },
}

-- Added to rsg-inventory when they are missing. Change them later in the admin menu, not here. Weights in grams.
local drinkCan = { 'mini@sprunk@first_person', 'plyr_buy_drink_pt2', 49 }
local drinkCup = { 'amb@world_human_drinking@coffee@male@idle_a', 'idle_c', 49 }
local eat = { 'mp_player_inteat@burger', 'mp_player_int_eat_burger', 49 }
local none = { x = 0.0, y = 0.0, z = 0.0 }
Config.Items = {
    ecola = { label = 'eCola', weight = 350, stack = 10, description = 'A cold can of cola.',
        use = { thirst = 20, time = 3500, anim = drinkCan, prop = { model = 'prop_ecola_can', bone = 28422, pos = none, rot = none } } },
    sprunk = { label = 'Sprunk', weight = 350, stack = 10, description = 'A cold can of lemon-lime soda.',
        use = { thirst = 20, time = 3500, anim = drinkCan, prop = { model = can, bone = 28422, pos = none, rot = none } } },
    coffee = { label = 'Coffee', weight = 250, stack = 5, description = 'Hot, black and from a machine.',
        use = { thirst = 15, time = 3500, anim = drinkCup, prop = { model = 'p_amb_coffeecup_01', bone = 28422, pos = none, rot = none } } },
    hot_chocolate = { label = 'Hot chocolate', weight = 250, stack = 5, description = 'Hot and sweet.',
        use = { thirst = 12, hunger = 5, time = 3500, anim = drinkCup, prop = { model = 'p_amb_coffeecup_01', bone = 28422, pos = none, rot = none } } },
    crisps = { label = 'Crisps', weight = 50, stack = 10, description = 'A small bag of salted crisps.',
        use = { hunger = 10, time = 3500, anim = drinkCup, prop = { model = 'v_ret_ml_chips2', bone = 28422, pos = { x = 0.01, y = -0.05, z = -0.01 }, rot = { x = 0.0, y = 0.0, z = 90.0 } } } },
    chocolate_bar = { label = 'Chocolate bar', weight = 50, stack = 10, description = 'Chocolate and caramel.',
        use = { hunger = 12, time = 2500, anim = eat, prop = { model = 'prop_choc_ego', bone = 60309, pos = none, rot = none } } },
    sweets = { label = 'Sweets', weight = 45, stack = 10, description = 'A roll of fruity sweets.',
        use = { hunger = 6, time = 2500, anim = eat, prop = { model = 'prop_candy_pqs', bone = 60309, pos = none, rot = none } } },
}
