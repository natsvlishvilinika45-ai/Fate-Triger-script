local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- // CONFIG
local Config = {
    Esp = false,
    Hitbox = false,
    Aimbot = false,
    WallShot = false,
    Size = Vector3.new(15, 15, 15) -- Even bigger for mobile testing
}

-- // UI SETUP
local ScreenGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
ScreenGui.ResetOnSpawn = false

-- AWP Icon
local Awp = Instance.new("ImageButton", ScreenGui)
Awp.Size = UDim2.new(0, 65, 0, 65)
Awp.Position = UDim2.new(0.05, 0, 0.45, 0)
Awp.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Awp.Image = "rbxassetid://13115456108"
Instance.new("UICorner", Awp).CornerRadius = UDim.new(1, 0)

-- Main Menu
local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 220, 0, 300)
Main.Position = UDim2.new(0.5, -110, 0.5, -150)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Main.Visible = false
Instance.new("UICorner", Main)

Awp.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

-- // REFRESH FUNCTION (This fixes the "Not Working" issue)
local function refreshHacks()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local char = p.Character
            local hrp = char:FindFirstChild("HumanoidRootPart")
            
            -- Fix Hitbox
            if hrp then
                hrp.Size = Config.Hitbox and Config.Size or Vector3.new(2, 2, 1)
                hrp.Transparency = Config.Hitbox and 0.65 or 1
                hrp.CanCollide = false -- Important for hits to register
            end

            -- Fix ESP (Mobile Workaround)
            local highlight = char:FindFirstChild("NikasESP")
            if Config.Esp then
                if not highlight then
                    highlight = Instance.new("Highlight", char)
                    highlight.Name = "NikasESP"
                end
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.FillTransparency = 0.5 -- Mobile needs some transparency to show
                highlight.OutlineTransparency = 0
            elseif highlight then
                highlight:Destroy()
            end
        end
    end
end

-- Create Buttons
local function createBtn(text, y, configKey)
    local b = Instance.new("TextButton", Main)
    b.Size = UDim2.new(0.9, 0, 0, 40)
    b.Position = UDim2.new(0.05, 0, 0, y)
    b.Text = text .. ": OFF"
    b.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    b.TextColor3 = Color3.new(1, 1, 1)
    Instance.new("UICorner", b)

    b.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        b.Text = text .. ": " .. (Config[configKey] and "ON" or "OFF")
        b.BackgroundColor3 = Config[configKey] and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(180, 50, 50)
        refreshHacks() -- Force update immediately
    end)
end

createBtn("ESP", 60, "Esp")
createBtn("Hitbox", 110, "Hitbox")
createBtn("Aim Lock", 160, "Aimbot")
createBtn("Wall Shot", 210, "WallShot")

-- // AIMBOT LOGIC
RunService.RenderStepped:Connect(function()
    if Config.Aimbot then
        local target = nil
        local dist = math.huge
        
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                local head = p.Character.Head
                local mag = (head.Position - Camera.CFrame.Position).Magnitude
                if mag < dist then
                    -- Wall Check
                    local ray = workspace:Raycast(Camera.CFrame.Position, head.Position - Camera.CFrame.Position)
                    if Config.WallShot or not ray or ray.Instance:IsDescendantOf(p.Character) then
                        target = head
                        dist = mag
                    end
                end
            end
        end
        
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

-- Auto-refresh when new players join
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(1) -- Wait for character to load
        refreshHacks()
    end)
end)
