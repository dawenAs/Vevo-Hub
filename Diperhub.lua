local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local Math = math

local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Settings = {
    FOV = 67, 
    FOVVisible = false,
    Smoothness = 0.95
}

local COLOR_ROJO  = Color3.fromRGB(255, 0, 50)
local COLOR_ROSA  = Color3.fromRGB(255, 60, 170)
local COLOR_MANGO = Color3.fromRGB(255, 180, 40)

local CurrentAnimatedColor = COLOR_ROSA
local CurrentTargetPlayer = nil
local CurrentTargetPart = nil

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VEVO_HUB_UI"
ScreenGui.Parent = CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false

local AimButton = Instance.new("TextButton")
AimButton.Name = "VEVO_HUB_Btn"
AimButton.Parent = ScreenGui
AimButton.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
AimButton.Position = UDim2.new(0.035, 0, 0.12, 0)
AimButton.Size = UDim2.new(0, 160, 0, 42)
AimButton.Font = Enum.Font.GothamBold
AimButton.Text = "VEVO HUB: OFF"
AimButton.TextColor3 = COLOR_ROJO
AimButton.TextSize = 16
AimButton.AutoButtonColor = false

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0.1, 0)
BtnCorner.Parent = AimButton

local FOV = Instance.new("Frame")
FOV.Name = "VEVO_HUB_FOV"
FOV.Parent = ScreenGui
FOV.BackgroundTransparency = 1
FOV.AnchorPoint = Vector2.new(0.5, 0.5)
FOV.Position = UDim2.new(0.5, 0, 0.41, 0)
FOV.Size = UDim2.new(0, Settings.FOV * 2, 0, Settings.FOV * 2)
FOV.Visible = false

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOV

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Thickness = 2.2
FOVStroke.Color = COLOR_ROSA
FOVStroke.Transparency = 0
FOVStroke.Parent = FOV

local function isPartVisible(targetPart)
    local character = LocalPlayer.Character
    if not character then return false end
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = {character, Camera}
    
    local origin = Camera.CFrame.Position
    local direction = targetPart.Position - origin
    
    local raycastResult = workspace:Raycast(origin, direction, raycastParams)
    
    if not raycastResult or raycastResult.Instance:IsDescendantOf(targetPart.Parent) then
        return true
    end
    
    return false
end

local function getLegitBodyPart(character)
    local availableParts = {}
    local bonePool = {"Head", "Torso", "UpperTorso"}
    
    for _, partName in ipairs(bonePool) do
        local part = character:FindFirstChild(partName)
        if part and isPartVisible(part) then
            table.insert(availableParts, part)
        end
    end
    
    if #availableParts > 0 then
        return availableParts[math.random(1, #availableParts)]
    end
    
    return nil
end

local function updateClosestPlayerTarget()
    if CurrentTargetPlayer and CurrentTargetPlayer.Character and CurrentTargetPlayer.Character:FindFirstChild("Humanoid") and CurrentTargetPlayer.Character.Humanoid.Health > 0 and CurrentTargetPart and isPartVisible(CurrentTargetPart) then
        local pos, onScreen = Camera:WorldToViewportPoint(CurrentTargetPart.Position)
        if onScreen then
            local distance = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude
            if distance < Settings.FOV then
                return
            end
        end
    end

    local closestPlayer = nil
    local closestPart = nil
    local shortestDistance = Settings.FOV

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") then
            if player.Character.Humanoid.Health > 0 then
                local head = player.Character:FindFirstChild("Head")
                if head then
                    local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local distance = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude
                        if distance < shortestDistance then
                            local targetPart = getLegitBodyPart(player.Character)
                            if targetPart then
                                closestPlayer = player
                                closestPart = targetPart
                                shortestDistance = distance
                            end
                        end
                    end
                end
            end
        end
    end

    CurrentTargetPlayer = closestPlayer
    CurrentTargetPart = closestPart
end

local function applyDrawingESP(player)
    local boxOutline = Drawing.new("Square")
    local box = Drawing.new("Square")
    local line = Drawing.new("Line")

    boxOutline.Thickness = 3
    boxOutline.Color = Color3.fromRGB(0, 0, 0)
    boxOutline.Filled = false
    boxOutline.Transparency = 0.4
    
    box.Thickness = 1.5
    box.Filled = false
    box.Transparency = 1

    line.Thickness = 1.5
    line.Transparency = 0.7

    local function updater()
        local connection
        connection = RunService.RenderStepped:Connect(function()
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 and player.Parent then
                local rootPart = player.Character.HumanoidRootPart
                local head = player.Character:FindFirstChild("Head")
                
                local rootPos, rootOnScreen = Camera:WorldToViewportPoint(rootPart.Position)
                local headPos, headOnScreen = Camera:WorldToViewportPoint(head and head.Position + Vector3.new(0, 0.5, 0) or rootPart.Position)
                local legPos, legOnScreen = Camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))

                if rootOnScreen and Settings.FOVVisible then
                    local boxHeight = math.abs(headPos.Y - legPos.Y)
                    local boxWidth = boxHeight / 1.5

                    box.Color = CurrentAnimatedColor
                    line.Color = CurrentAnimatedColor

                    box.Size = Vector2.new(boxWidth, boxHeight)
                    box.Position = Vector2.new(rootPos.X - boxWidth / 2, rootPos.Y - boxHeight / 2)
                    box.Visible = true

                    boxOutline.Size = box.Size
                    boxOutline.Position = box.Position
                    boxOutline.Visible = true

                    line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    line.To = Vector2.new(rootPos.X, rootPos.Y)
                    line.Visible = true
                else
                    box.Visible = false
                    boxOutline.Visible = false
                    line.Visible = false
                end
            else
                box.Visible = false
                boxOutline.Visible = false
                line.Visible = false
                if not player.Parent then
                    box:Remove()
                    boxOutline:Remove()
                    line:Remove()
                    connection:Disconnect()
                end
            end
        end)
    end
    coroutine.wrap(updater)()
end

for _, p in pairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then applyDrawingESP(p) end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= LocalPlayer then applyDrawingESP(p) end
end)

AimButton.MouseButton1Click:Connect(function()
    Settings.FOVVisible = not Settings.FOVVisible
    if Settings.FOVVisible then
        AimButton.Text = "VEVO HUB: ON"
        AimButton.TextColor3 = Color3.fromRGB(255, 200, 50)
        FOV.Visible = true
    else
        AimButton.Text = "VEVO HUB: OFF"
        AimButton.TextColor3 = COLOR_ROJO
        FOV.Visible = false
        CurrentTargetPlayer = nil
        CurrentTargetPart = nil
    end
end)

local ColorTime = 0
RunService.RenderStepped:Connect(function(Delta)
    ColorTime = ColorTime + Delta * 0.8
    if ColorTime > 3 then ColorTime = 0 end
    
    local finalColor
    if ColorTime < 1 then
        finalColor = COLOR_ROJO:Lerp(COLOR_ROSA, ColorTime)
    elseif ColorTime < 2 then
        finalColor = COLOR_ROSA:Lerp(COLOR_MANGO, ColorTime - 1)
    else
        finalColor = COLOR_MANGO:Lerp(COLOR_ROJO, ColorTime - 2)
    end
    
    CurrentAnimatedColor = finalColor
    FOVStroke.Color = finalColor

    if Settings.FOVVisible then
        updateClosestPlayerTarget()
        if CurrentTargetPart then
            local targetCFrame = CFrame.new(Camera.CFrame.Position, CurrentTargetPart.Position)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Settings.Smoothness)
        end
    end
end)
