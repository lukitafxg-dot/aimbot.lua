local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera
local runService = game:GetService("RunService")
local players = game:GetService("Players")

local FOV = 70
local checkTeam = true

local aimbotActive = false
local connection = nil

local function isEnemy(targetPlayer)
    if not checkTeam then return true end
    if targetPlayer == player then return false end
    
    local myTeam = player.Team
    local targetTeam = targetPlayer.Team
    
    if myTeam and targetTeam then
        return myTeam ~= targetTeam
    end
    return true
end

local function isValidTarget(targetPlayer)
    if not targetPlayer then return false end
    if targetPlayer == player then return false end
    if not targetPlayer.Character then return false end
    
    local character = targetPlayer.Character
    local humanoid = character:FindFirstChild("Humanoid")
    local head = character:FindFirstChild("Head")
    
    if not humanoid or not head then return false end
    if humanoid.Health <= 0 then return false end
    if not isEnemy(targetPlayer) then return false end
    
    return true
end

local function getTarget()
    local closestTarget = nil
    local closestDistance = FOV
    local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    
    for _, otherPlayer in ipairs(players:GetPlayers()) do
        if isValidTarget(otherPlayer) then
            local head = otherPlayer.Character.Head
            local screenPos, onScreen = camera:WorldToViewportPoint(head.Position)
            
            if onScreen then
                local distance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                if distance < closestDistance then
                    closestDistance = distance
                    closestTarget = otherPlayer
                end
            end
        end
    end
    
    return closestTarget
end

local function aimbotLoop()
    if aimbotActive then
        local target = getTarget()
        if target and target.Character then
            local head = target.Character:FindFirstChild("Head")
            if head then
                local direction = (head.Position - camera.CFrame.Position).Unit
                camera.CFrame = CFrame.lookAt(camera.CFrame.Position, camera.CFrame.Position + direction)
            end
        end
    end
end

mouse.Button2Down:Connect(function()
    aimbotActive = true
    if not connection then
        connection = runService.RenderStepped:Connect(aimbotLoop)
    end
end)

mouse.Button2Up:Connect(function()
    aimbotActive = false
end)
