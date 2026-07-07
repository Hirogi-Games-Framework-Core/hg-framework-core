-- hg-framework-core client: caches PlayerData, handles spawn placement, and
-- reports position for persistence.

PlayerData = {}
local isLoaded = false

CreateThread(function()
    while not NetworkIsPlayerActive(PlayerId()) do
        Wait(100)
    end
    -- With hg-multicharacter running, the selection screen triggers loading.
    if GetResourceState('hg-multicharacter') == 'started' then
        return
    end
    TriggerServerEvent('hg-framework:server:playerReady')
end)

RegisterNetEvent('hg-framework:client:setPlayerData', function(data)
    PlayerData = data
    isLoaded = true
end)

RegisterNetEvent('hg-framework:client:moneyUpdated', function(money)
    PlayerData.money = money
end)

RegisterNetEvent('hg-framework:client:jobUpdated', function(job)
    PlayerData.job = job
    lib.notify(('Job updated: %s - %s'):format(job.label, job.gradeLabel))
end)

RegisterNetEvent('hg-framework:client:notify', function(message)
    lib.notify(message)
end)

RegisterNetEvent('hg-framework:client:spawnAt', function(position)
    DoScreenFadeOut(500)
    while not IsScreenFadedOut() do
        Wait(10)
    end

    local ped = PlayerPedId()
    RequestCollisionAtCoord(position.x, position.y, position.z)
    SetEntityCoordsNoOffset(ped, position.x, position.y, position.z, false, false, false)
    SetEntityHeading(ped, position.heading or 0.0)

    local attempts = 0
    while not HasCollisionLoadedAroundEntity(ped) and attempts < 100 do
        Wait(10)
        attempts = attempts + 1
    end

    DoScreenFadeIn(500)
end)

-- Report position for persistence (used for spawn-where-you-left-off).
CreateThread(function()
    while true do
        Wait(Config.positionReportInterval)
        if isLoaded then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            TriggerServerEvent('hg-framework:server:updatePosition', {
                x = coords.x,
                y = coords.y,
                z = coords.z,
                heading = GetEntityHeading(ped),
            })
        end
    end
end)

exports('GetPlayerData', function()
    return PlayerData
end)

exports('IsLoaded', function()
    return isLoaded
end)

-- Shared definitions (loaded via shared_scripts) for other client scripts.
exports('GetShared', function()
    return { Jobs = Jobs, Items = Items }
end)
