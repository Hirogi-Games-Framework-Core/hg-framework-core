-- Item definitions. hg-inventory will consume these once developed.
Items = {
    water = { label = 'Water', weight = 500, stackable = true, usable = true },
    bread = { label = 'Bread', weight = 350, stackable = true, usable = true },
    phone = { label = 'Phone', weight = 700, stackable = false, usable = true },
    lockpick = { label = 'Lockpick', weight = 300, stackable = true, usable = true },
    repairkit = { label = 'Repair Kit', weight = 2500, stackable = true, usable = true },
    bandage = { label = 'Bandage', weight = 200, stackable = true, usable = true },

    -- Recyclable materials (hg-recyclejob payouts; crafting inputs later).
    plastic = { label = 'Plastic', weight = 100, stackable = true, usable = false },
    glass = { label = 'Glass', weight = 200, stackable = true, usable = false },
    rubber = { label = 'Rubber', weight = 150, stackable = true, usable = false },
    metalscrap = { label = 'Metal Scrap', weight = 300, stackable = true, usable = false },
    copper = { label = 'Copper', weight = 250, stackable = true, usable = false },
    aluminum = { label = 'Aluminum', weight = 200, stackable = true, usable = false },

    -- Weed (hg-weed): seed is planted via /use, buds are harvested and
    -- processed into baggies, baggies are sold.
    weed_seed = { label = 'Weed Seed', weight = 10, stackable = true, usable = true },
    weed_bud = { label = 'Weed Bud', weight = 120, stackable = true, usable = false },
    weed_baggy = { label = 'Weed Baggy', weight = 40, stackable = true, usable = false },

    -- Weapons + ammo (hg-weapons): using a weapon item equips/holsters it;
    -- the weapon's ammo lives in that item's metadata, so weapons are
    -- non-stackable by design.
    weapon_knife = { label = 'Knife', weight = 400, stackable = false, usable = true },
    weapon_pistol = { label = 'Pistol', weight = 1100, stackable = false, usable = true },
    weapon_combatpistol = { label = 'Combat Pistol', weight = 1100, stackable = false, usable = true },
    weapon_smg = { label = 'SMG', weight = 2500, stackable = false, usable = true },
    weapon_pumpshotgun = { label = 'Pump Shotgun', weight = 3200, stackable = false, usable = true },
    pistol_ammo = { label = 'Pistol Ammo', weight = 150, stackable = true, usable = true },
    smg_ammo = { label = 'SMG Ammo', weight = 200, stackable = true, usable = true },
    shotgun_ammo = { label = 'Shotgun Shells', weight = 250, stackable = true, usable = true },
}
