--[[
  Hey guys its my first very advanced project, this uses hooks and the game's own functions, thanks for reading hehe
]]

local _PLAYERS = game:GetService("Players")
local _LocalPlayer = _PLAYERS.LocalPlayer

local MCM = {
    NeededFunctions = {
        "getBlock",
        "getNearbyEntities",
        "getSlot",
        "updateInventory"
    },
    PlayerState = {},
    Inventory = {},
    Settings = {
        Killaura = {
            Enabled = true,
            Range = 5,
            Swing = true
        }
    }
}

function getNearestPlayer(radius)
    local closestPlayer = nil
    local shortestDistance = radius
    for _, player in pairs(game.Players:GetPlayers()) do
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player ~= game.Players.LocalPlayer then
            local distance = (player.Character.HumanoidRootPart.Position - workspace.CurrentCamera.CFrame.Position).magnitude
            if distance < shortestDistance then
                shortestDistance = distance
                closestPlayer = player
            end
        end
    end
    return closestPlayer
end

local getinfo = getinfo or debug.getinfo
local Hooked = {}

local Detected, Kill

setthreadidentity(2)

for i, v in getgc(true) do
    if typeof(v) == "table" then
        local DetectFunc = rawget(v, "Detected")
        local KillFunc = rawget(v, "Kill")
    
        if typeof(DetectFunc) == "function" and not Detected then
            Detected = DetectFunc
            
            local Old; Old = hookfunction(Detected, function(Action, Info, NoCrash)
                if Action ~= "_" then end
                
                return true
            end)

            table.insert(Hooked, Detected)
        end

        if rawget(v, "Variables") and rawget(v, "Process") and typeof(KillFunc) == "function" and not Kill then
            Kill = KillFunc
            local Old; Old = hookfunction(Kill, function(Info) end)

            table.insert(Hooked, Kill)
        end
    end
end

local Old; Old = hookfunction(getrenv().debug.info, newcclosure(function(...)
    local LevelOrFunc, Info = ...

    if Detected and LevelOrFunc == Detected then
        return coroutine.yield(coroutine.running())
    end
    
    return Old(...)
end))

setthreadidentity(7)

for i,v in pairs(getgc()) do
    if type(v) == "function" then
        if table.find(MCM.NeededFunctions, getinfo(v).name) then
            MCM[getinfo(v).name] = v
        end
    end
end

MCM.PlayerState = getupvalue(MCM.getNearbyEntities, 3)
MCM.Inventory = getupvalue(MCM.updateInventory, 2)

function MCM.getPos(vec)
    local x, y, z = math.floor(MCM.PlayerState.Pos.X), math.floor(MCM.PlayerState.Pos.Y), math.floor(MCM.PlayerState.Pos.Z)
    return vec and Vector3.new(x, y, z) or x, y, z
    --local CurrentBlock = MCM.getBlock(x, y - 1, z)
end

local old
old = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()

    MCM.PlayerState = getupvalue(MCM.getNearbyEntities, 3)
    MCM.Inventory = getupvalue(MCM.updateInventory, 2)
    

    if method == "InvokeServer" and tostring(self) == "SendState" then
        local args = {...}

        if type(args[1]) == "table" and args[1].iattack ~= nil then
            args[1].iattack = true
        end
        if type(args[1]) == "table" and args[1].iswing ~= nil then
            args[1].iswing = true
        end
        if type(args[1]) == "table" and args[1].targetEntity == nil then
            args[1].targetEntity = MCM.getNearbyEntities()[math.random(1, #MCM.getNearbyEntities())].Player.Name
        end
        return old(self, unpack(args))
    end

    return old(self, ...)
end)
