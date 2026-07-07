-- hg-framework-core server: the HG core object, database schema, and the
-- player connect/ready/save/drop lifecycle.

HG = {
    Players = {}, -- [source] = player object (see server/player.lua)
    Shared = {
        Jobs = Jobs,
        Items = Items,
    },
}

local loaded = false

CreateThread(function()
    while GetResourceState('hgpostgresql') ~= 'started' do
        Wait(100)
    end

    -- Same schema as hg-core's persistence layer, so both stay compatible.
    PostgreSQL.update.await([[
        CREATE TABLE IF NOT EXISTS players (
            identifier VARCHAR(64) PRIMARY KEY,
            name VARCHAR(100) NOT NULL,
            money INTEGER NOT NULL DEFAULT 500,
            bank INTEGER NOT NULL DEFAULT 0,
            job VARCHAR(50) NOT NULL DEFAULT 'unemployed',
            job_grade INTEGER NOT NULL DEFAULT 0,
            position JSONB,
            last_seen TIMESTAMPTZ NOT NULL DEFAULT now(),
            created_at TIMESTAMPTZ NOT NULL DEFAULT now()
        )
    ]], {})

    loaded = true
    print('^2[hg-framework-core]^7 database ready')
end)

-- Reject connections we can't identify; everything else loads on playerReady.
AddEventHandler('playerConnecting', function(_, _, deferrals)
    local src = source
    deferrals.defer()
    Wait(0)
    local identifier = GetPlayerIdentifierByType(src, 'license')
    if not identifier then
        deferrals.done('Could not determine your license identifier.')
    else
        deferrals.done()
    end
end)

RegisterNetEvent('hg-framework:server:playerReady', function()
    local src = source
    if HG.Players[src] then
        return
    end

    while not loaded do
        Wait(100)
    end

    local identifier = GetPlayerIdentifierByType(src, 'license')
    if not identifier then
        DropPlayer(src, 'Could not determine your license identifier.')
        return
    end

    local row = PostgreSQL.single.await('SELECT * FROM players WHERE identifier = $1', { identifier })
    if not row then
        row = PostgreSQL.single.await(
            'INSERT INTO players (identifier, name, money, bank) VALUES ($1, $2, $3, $4) RETURNING *',
            { identifier, GetPlayerName(src), Config.startingCash, Config.startingBank }
        )
    end
    if not row then
        DropPlayer(src, 'Failed to load your character.')
        return
    end

    local player = CreatePlayer(src, identifier, row)
    HG.Players[src] = player

    player.Sync()
    TriggerClientEvent('hg-framework:client:spawnAt', src, player.position or Config.defaultSpawn)
    TriggerEvent('hg-framework:server:playerLoaded', src, player)
end)

AddEventHandler('playerDropped', function()
    local src = source
    local player = HG.Players[src]
    if player then
        player.Save()
        HG.Players[src] = nil
        TriggerEvent('hg-framework:server:playerUnloaded', src)
    end
end)

RegisterNetEvent('hg-framework:server:updatePosition', function(position)
    local player = HG.Players[source]
    if player and type(position) == 'table' then
        player.position = position
    end
end)

CreateThread(function()
    while true do
        Wait(Config.autosaveInterval)
        for _, player in pairs(HG.Players) do
            player.Save()
        end
    end
end)

-- Other resources: local HG = exports['hg-framework-core']:GetCoreObject()
exports('GetCoreObject', function()
    return HG
end)

exports('GetPlayer', function(source)
    return HG.Players[source]
end)

exports('GetPlayerData', function(source)
    local player = HG.Players[source]
    return player and player.GetData() or nil
end)

exports('GetPlayers', function()
    local sources = {}
    for src in pairs(HG.Players) do
        sources[#sources + 1] = src
    end
    return sources
end)
