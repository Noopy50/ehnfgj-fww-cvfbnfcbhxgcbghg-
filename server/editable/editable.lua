-- ============================================
-- More exclusive content you will find here:
-- Cleaned and working - hot scripts and more.
--
-- https://unlocknow.net/releases
-- https://discord.gg/unlocknoww
-- ============================================



POLICY = {
    CanPlayerOpenEditor = function(player)
        return IsPlayerAceAllowed(player, 'command')
    end,
    CanPlayerDeleteShells = function(player)
        return IsPlayerAceAllowed(player, 'command')
    end,
    CanPlayerSeeAllShells = function(player, shellId)
        return Config.permissions.showShellsOfOtherUsers and IsPlayerAceAllowed(player, 'command')
    end,
    CanPlayerCreateShells = function(player)
        return IsPlayerAceAllowed(player, 'command')
    end,
    CanPlayerCreateShell = function(player, shellData)
        return IsPlayerAceAllowed(player, 'command')
    end,
    CanPlayerUpdateShell = function(player, shellId)
        return IsPlayerAceAllowed(player, 'command')
    end,
    CanPlayerMoveShell = function(player, shellId, newCoords)
        return IsPlayerAceAllowed(player, 'command')
    end,
    CanPlayerManageTeleporters = function(player, shellId)
        return IsPlayerAceAllowed(player, 'command')
    end,
}
local function GetClientShellPolicies(player, shellId)
    local shellData = GetShellById(shellId)
    return {
        view = POLICY.CanPlayerSeeAllShells(player) or (shellData.user and shellData.user.id == GetPlayerIdentifierByType(player, 'license')),
        update = POLICY.CanPlayerUpdateShell(player, shellId),
        move = POLICY.CanPlayerMoveShell(player, shellId),
        teleports = POLICY.CanPlayerManageTeleporters(player, shellId),
        delete = POLICY.CanPlayerDeleteShells(player),
    }
end
local function GetClientPoliciesForAllShells(player)
    local shells = {}
    for k, id in pairs(GetAllShellIds()) do
        shells[id] = GetClientShellPolicies(player, id)
    end
    return shells
end
RegisterCommand(Config.command or 'shellcreator', function(player)
    if not POLICY.CanPlayerOpenEditor(player) then
        TriggerClientEvent('kq_link:client:notify', player, 'You do not have the permissions to use the Shell Creator', 'error')
        return
    end
    TriggerClientEvent('kq_shellbuilder:client:openEditor', player, {
        canCreate = POLICY.CanPlayerCreateShells(player),
        shells = GetClientPoliciesForAllShells(player),
    })
end, true)