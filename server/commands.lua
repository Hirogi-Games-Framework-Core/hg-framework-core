-- Admin/self commands. Admin commands are ACE-restricted:
--   add_ace group.admin command.setjob allow
--   add_ace group.admin command.addmoney allow
--   add_ace group.admin command.removemoney allow

local function getTarget(source, idArg)
    local targetId = tonumber(idArg)
    if not targetId then
        return nil
    end
    local player = HG.Players[targetId]
    if not player and source > 0 then
        HG.Players[source].Notify(('No player with server id %d'):format(targetId))
    end
    return player
end

-- /setjob <id> <job> [grade]
RegisterCommand('setjob', function(source, args)
    local player = getTarget(source, args[1])
    if not player then
        return
    end
    if player.SetJob(args[2], args[3] or 0) then
        player.Notify(('You are now employed as %s - %s'):format(player.job.label, player.job.gradeLabel))
    elseif source > 0 then
        HG.Players[source].Notify(('Invalid job or grade: %s %s'):format(args[2] or '?', args[3] or '0'))
    end
end, true)

-- /addmoney <id> <cash|bank> <amount>
RegisterCommand('addmoney', function(source, args)
    local player = getTarget(source, args[1])
    if not player then
        return
    end
    if player.AddMoney(args[2], args[3]) then
        player.Notify(('$%s added to your %s account'):format(args[3], args[2]))
    end
end, true)

-- /removemoney <id> <cash|bank> <amount>
RegisterCommand('removemoney', function(source, args)
    local player = getTarget(source, args[1])
    if not player then
        return
    end
    if player.RemoveMoney(args[2], args[3]) then
        player.Notify(('$%s removed from your %s account'):format(args[3], args[2]))
    end
end, true)

-- /job - tells the player their current job (anyone can use it).
RegisterCommand('job', function(source)
    if source == 0 then
        return
    end
    local player = HG.Players[source]
    if player then
        player.Notify(('%s - %s'):format(player.job.label, player.job.gradeLabel))
    end
end, false)
