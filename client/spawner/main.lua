-- ============================================
-- More exclusive content you will find here:
-- Cleaned and working - hot scripts and more.
--
-- https://unlocknow.net/releases
-- https://discord.gg/unlocknoww
-- ============================================



Spawner = {
    shells = {},
    inside = false,
    archetypes = {}
}
function Spawner.init()
    local globalShells = GetGlobalShells()
    for _, shellData in pairs(globalShells) do
        if shellData.spawnData and shellData.coords then
            local shellInstance = Shell.init(shellData)
            table.insert(Spawner.shells, shellInstance)
        end
    end
    return globalShells
end
function Spawner.refreshSpawns()
    if Builder.active then return end
    local playerPed = PlayerPedId()
    local camCoords = GetCamCoord(GetRenderingCam())
    local playerCoords = GetEntityCoords(playerPed)
    local currentlyInsideShell = false
    for _, shell in ipairs(Spawner.shells) do
        local distToPlayer = #(playerCoords - shell.coords)
        local distToCam = #(camCoords - shell.coords)
        if distToPlayer <= 40.0 or distToCam <= 40.0 then
            shell:spawn()
            currentlyInsideShell = shell
        else
            shell:despawn()
        end
    end
    local wasInside = Spawner.inside
    Spawner.inside = currentlyInsideShell
    if currentlyInsideShell and not wasInside then
        Spawner.applyIndoorModifiers(currentlyInsideShell)
    elseif not currentlyInsideShell and wasInside then
        Spawner.applyOutdoorModifiers(currentlyInsideShell)
    end
    return currentlyInsideShell
end
function Spawner.teleportersThread()
    if Builder.active or IsPlayerUnreachable() then
        return false
    end
    local isNearTeleporter = false
    for _, shell in ipairs(Spawner.shells) do
        if shell:teleportersThread() then
            Debug("Near a shell", shell.id)
            isNearTeleporter = true
        end
    end
    return isNearTeleporter
end
function Spawner.findShellById(shellId)
    for _, shell in ipairs(Spawner.shells) do
        if shell.id == shellId then
            return shell
        end
    end
    return nil
end
function Spawner.teleportToShell(shellId)
    local shell = Spawner.findShellById(shellId)
    if not shell then
        print(string.format("^1Shell not found: %s", shellId))
        return
    end
    shell:teleport()
end
function Spawner.updateCoords(shellId, coords)
    TriggerServerEvent("kq_shellbuilder:server:setCoords", shellId, coords)
end
function Spawner.updateTeleporter(shellId, isActive, coords, allowVehicles)
    TriggerServerEvent("kq_shellbuilder:server:setTeleporter", shellId, isActive, coords, allowVehicles)
end
function Spawner.applyIndoorModifiers(shell)
    SetRainLevel(0.0)
end
function Spawner.applyOutdoorModifiers(shell)
    SetRainLevel(-1.0) -- Resets to default weather behavior
end
function Spawner.decodeSpawnData(spawnData)
    if not spawnData then return {} end
    local function parseVectorString(str)
        if not str or str == 0 then return vec3(0, 0, 0) end
        local parts = {}
        for part in string.gmatch(str, "([^,]+)") do
            table.insert(parts, tonumber(part))
        end
        return vec3(parts[1] or 0, parts[2] or 0, parts[3] or 0)
    end
    local decoded = {}
    for _, propData in ipairs(spawnData) do
        table.insert(decoded, {
            model = tonumber(propData[1]),
            color = tonumber(propData[2] or 0),
            pos = parseVectorString(propData[3]),
            rot = parseVectorString(propData[4]),
            frozen = propData[5] or false
        })
    end
    return decoded
end
function IsInsideIPL()
    Debug("External script called: IsInsideIPL")
    return Spawner.inside ~= false
end
exports("IsInsideIPL", IsInsideIPL)
exports("isInsideIPL", IsInsideIPL) -- Common alias
AddStateBagChangeHandler(CONSTS.SHELL_IDS_STATE_KEY, nil, function(bagName, key, value)
    Citizen.SetTimeout(500, function()
        local globalShells = GetGlobalShells()
        for _, shellData in pairs(globalShells) do
            if shellData.spawnData and shellData.coords then
                if not Spawner.findShellById(shellData.id) then
                    local shellInstance = Shell.init(shellData)
                    table.insert(Spawner.shells, shellInstance)
                end
            end
        end
    end)
end)
CreateThread(function()
    local lastPlayerCoords = vec3(0, 0, 0)
    local teleportThreshold = 20.0
    CreateThread(function()
        while true do
            Citizen.Wait(50)
            local currentCoords = GetEntityCoords(PlayerPedId())
            if #(currentCoords - lastPlayerCoords) > teleportThreshold then
                Debug("Player has teleported")
                Spawner.refreshSpawns()
            end
            lastPlayerCoords = currentCoords
        end
    end)
    CreateThread(function()
        while true do
            Citizen.Wait(2000)
            Spawner.refreshSpawns()
        end
    end)
    CreateThread(function()
        while true do
            local sleep = 2000
            if Spawner.teleportersThread() then
                sleep = 1
            end
            Citizen.Wait(sleep)
        end
    end)
end)
Spawner.init()