if not game:IsLoaded() then
    game.Loaded:Wait()
end

local queue_on_teleport = queue_on_teleport
if queue_on_teleport then
	queue_on_teleport([[
		loadstring(game:HttpGet("https://raw.githubusercontent.com/ItsMe-RiiK/RobloxScripts/refs/heads/main/SR.luau"))()
	]])
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local App = {
    State = {
        SpoofWalkSpeed = false,
        SpoofFly = false,
        NoClip = false,
    },
    Config = {
        RWS = 16,
        SWS = 100,
        FlySpeed = 100,
        RTS = Enum.HumanoidStateType.Running,
    },
    Features = {},
    UI = {},
    Connections = {},
    Hotkeys = {
        MainFrame = Enum.KeyCode.LeftAlt
    }
}

local CachedHumanoid = nil
local function UpdateHumanoidCache()
    local char = LocalPlayer.Character
    CachedHumanoid = char and char:WaitForChild("Humanoid", 5)
end

LocalPlayer.CharacterAdded:Connect(UpdateHumanoidCache)
UpdateHumanoidCache()

local oldIndex
oldIndex = hookmetamethod(game, "__index", function(self, key)
    if App.State.SpoofWalkSpeed and not checkcaller() and self == CachedHumanoid and key == "WalkSpeed" then
        return App.Config.RWS
    end
    return oldIndex(self, key)
end)

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if App.State.SpoofFly and not checkcaller() and self == CachedHumanoid and method == "GetState" then
        return App.Config.RTS
    end
    return oldNamecall(self, ...)
end)

App.Features.WalkSpeed = {
    Enable = function()
        if not CachedHumanoid then return end
        CachedHumanoid.WalkSpeed = App.Config.SWS
        
        App.Connections.WSKeep = CachedHumanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if App.State.SpoofWalkSpeed and CachedHumanoid.WalkSpeed ~= App.Config.SWS then
                CachedHumanoid.WalkSpeed = App.Config.SWS
            end
        end)
    end,
    Disable = function()
        if App.Connections.WSKeep then App.Connections.WSKeep:Disconnect() end
        if CachedHumanoid then CachedHumanoid.WalkSpeed = App.Config.RWS end
    end,
    UpdateValue = function(newVal)
        App.Config.SWS = newVal
        if App.State.SpoofWalkSpeed and CachedHumanoid then
            CachedHumanoid.WalkSpeed = newVal
        end
    end
}

App.Features.NoClip = {
    Enable = function()
        App.Connections.NoClip = RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    end,
    Disable = function()
        if App.Connections.NoClip then App.Connections.NoClip:Disconnect() end
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.CanCollide = true
                end
            end
        end
    end
}

local flyVertical = 0
App.Features.Fly = {
    Enable = function()
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not root or not CachedHumanoid then return end
        CachedHumanoid.PlatformStand = true
        
        local bv = Instance.new("BodyVelocity", root)
        bv.Name = "SpoofFlyVelocity"
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Velocity = Vector3.new(0,0,0)

        local bg = Instance.new("BodyGyro", root)
        bg.Name = "SpoofFlyGyro"
        bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bg.P = 9e4
    end,
    Disable = function()
        if CachedHumanoid then CachedHumanoid.PlatformStand = false end
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root then
            if root:FindFirstChild("SpoofFlyVelocity") then root.SpoofFlyVelocity:Destroy() end
            if root:FindFirstChild("SpoofFlyGyro") then root.SpoofFlyGyro:Destroy() end
        end
    end,
    Update = function()
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not root or not App.State.SpoofFly then return end
        
        local bv = root:FindFirstChild("SpoofFlyVelocity")
        local bg = root:FindFirstChild("SpoofFlyGyro")
        if not bv or not bg then return end

        local cam = workspace.CurrentCamera
        bg.CFrame = cam.CFrame

        local moveVector = Vector3.new(0,0,0)
        if UIS:IsKeyDown(Enum.KeyCode.W) then moveVector = moveVector + Vector3.new(0,0,-1) end
        if UIS:IsKeyDown(Enum.KeyCode.S) then moveVector = moveVector + Vector3.new(0,0,1) end
        if UIS:IsKeyDown(Enum.KeyCode.A) then moveVector = moveVector + Vector3.new(-1,0,0) end
        if UIS:IsKeyDown(Enum.KeyCode.D) then moveVector = moveVector + Vector3.new(1,0,0) end

        if UIS:IsKeyDown(Enum.KeyCode.Space) then flyVertical = 1 
        elseif UIS:IsKeyDown(Enum.KeyCode.LeftControl) then flyVertical = -1 
        else flyVertical = 0 end

        local direction = (cam.CFrame.RightVector * moveVector.X) + (cam.CFrame.LookVector * -moveVector.Z)
        bv.Velocity = (direction + Vector3.new(0, flyVertical, 0)).Unit * App.Config.FlySpeed
        if moveVector.Magnitude == 0 and flyVertical == 0 then bv.Velocity = Vector3.new(0,0,0) end
    end
}

App.Features.DexExplorer = function()
	pcall(function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/dex.lua"))()
	end)
end

App.Features.SimpleSpy = function()
	pcall(function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/SimpleSpyV3/main.lua"))()
	end)
end

-- separate UI and Feature
App.UI.Init = function()
    pcall(function()
        if PlayerGui:FindFirstChild("SpoofPanelV3") then
            PlayerGui.SpoofPanelV3:Destroy()
        end
    end)

    local sg = Instance.new("ScreenGui", PlayerGui)
    sg.Name = "SpoofPanelV3"
    sg.ResetOnSpawn = false

    local MobileBtn = Instance.new("TextButton", sg)
    MobileBtn.Size = UDim2.new(0, 45, 0, 45)
    MobileBtn.Position = UDim2.new(1, -55, 0, 10)
    MobileBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    MobileBtn.Text = "âï¸"
    MobileBtn.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", MobileBtn)

    local MainFrame = Instance.new("Frame", sg)
    MainFrame.Size = UDim2.new(0, 220, 0, 340)
    MainFrame.Position = UDim2.new(0.5, -110, 0.5, -170)
    MainFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 30)
    MainFrame.Visible = false
    Instance.new("UICorner", MainFrame)

    local CloseBtn = Instance.new("TextButton", MainFrame)
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -35, 0, 5)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    CloseBtn.Text = "X"
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", CloseBtn)

    local dragging, dragInput, dragStart, startPos
    MainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.AbsolutePosition
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local screen = workspace.CurrentCamera.ViewportSize
            
            local newX = math.clamp(startPos.X + delta.X, 0, screen.X - MainFrame.AbsoluteSize.X)
            local newY = math.clamp(startPos.Y + delta.Y, 0, screen.Y - MainFrame.AbsoluteSize.Y)
            
            MainFrame.Position = UDim2.new(0, newX, 0, newY)
        end
    end)
    UIS.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end end)

    local function ToggleUI()
        MainFrame.Visible = not MainFrame.Visible
        MobileBtn.Visible = not MainFrame.Visible
    end
    MobileBtn.MouseButton1Click:Connect(ToggleUI)
    CloseBtn.MouseButton1Click:Connect(ToggleUI)
    UIS.InputBegan:Connect(function(i, g) if not g and i.KeyCode == App.Hotkeys.MainFrame then ToggleUI() end end)

    local Content = Instance.new("ScrollingFrame", MainFrame)
    Content.Size = UDim2.new(1, -10, 1, -45)
    Content.Position = UDim2.new(0, 5, 0, 40)
    Content.BackgroundTransparency = 1
    Content.ScrollBarThickness = 2
    local layout = Instance.new("UIListLayout", Content)
    layout.Padding = UDim.new(0, 5)

    local function CreateToggle(name, stateKey, feature)
        local btn = Instance.new("TextButton", Content)
        btn.Size = UDim2.new(1, 0, 0, 35)
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 42)
        btn.Text = name .. " [OFF]"
        btn.TextColor3 = Color3.new(1,1,1)
        Instance.new("UICorner", btn)

        btn.MouseButton1Click:Connect(function()
            App.State[stateKey] = not App.State[stateKey]
            btn.Text = name .. (App.State[stateKey] and " [ON]" or " [OFF]")
            btn.BackgroundColor3 = App.State[stateKey] and Color3.fromRGB(80, 150, 220) or Color3.fromRGB(40, 40, 42)
            if feature then
                if App.State[stateKey] and feature.Enable then feature.Enable()
                elseif not App.State[stateKey] and feature.Disable then feature.Disable() end
            end
        end)
    end

    local function CreateInput(placeholder, configKey, updateFunc)
        local box = Instance.new("TextBox", Content)
        box.Size = UDim2.new(1, 0, 0, 35)
        box.BackgroundColor3 = Color3.fromRGB(35, 35, 37)
        box.PlaceholderText = placeholder
        box.Text = tostring(App.Config[configKey])
        box.TextColor3 = Color3.new(1,1,1)
        Instance.new("UICorner", box)
        box.FocusLost:Connect(function() 
            local val = tonumber(box.Text)
            if val then
                if updateFunc then updateFunc(val) else App.Config[configKey] = val end
            else
                box.Text = tostring(App.Config[configKey])
            end
        end)
    end

    CreateToggle("Spoof WalkSpeed", "SpoofWalkSpeed", App.Features.WalkSpeed)
    CreateInput("WalkSpeed Value", "SWS", App.Features.WalkSpeed.UpdateValue)
    CreateToggle("Spoof Fly", "SpoofFly", App.Features.Fly)
    CreateInput("Fly Speed Value", "FlySpeed")
    CreateToggle("NoClip", "NoClip", App.Features.NoClip)
    CreateToggle("Dex Explorer", "DexExplorer", { Enable = App.Features.DexExplorer })
    CreateToggle("Simple Spy", "SimpleSpy", { Enable = App.Features.SimpleSpy })
end

RunService.Heartbeat:Connect(function()
    App.Features.Fly.Update()
end)

App.UI.Init()