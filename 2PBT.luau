if not game:IsLoaded() then
	game.Loaded:Wait()
end

local queue_on_teleport = queue_on_teleport
if queue_on_teleport then
	queue_on_teleport([[
		loadstring(game:HttpGet("https://raw.githubusercontent.com/ItsMe-RiiK/RobloxScripts/refs/heads/main/2PBT.luau"))()
	]])
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VIM = nil
pcall(function()
	VIM = game:GetService("VirtualInputManager")
end)

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera or Workspace:FindFirstChild("CurrentCamera")

local WhitelistedUsers = {
    [8145412664] = true,
    [10148208826] = true,
}

local Controls = nil
local function getControls()
	if Controls then
		return Controls
	end

	pcall(function()
		local PlayerModule = require(LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
		Controls = PlayerModule:GetControls()
	end)
	return Controls
end

local App = {
	State = {
		ESP = false,
		AutoE = false,
		WalkSpeed = false,
		NoClip = false,
		AuraKill = false,
		Bring = false,
		QuickPrompt = false,
		Fly = false,
		View = false,
		DropAllTools = false,
		SafezoneMode = false,
		GhostMode = false,
		BrutalMode = false,
		AntiAfk = false,
	},

	Config = {
		WalkValue = 23,
		FlySpeed = 100,
		AutoEInterval = 0.1,
		AuraRadius = 999999,
		AuraExceptions = "",
		Bring_Dist = 5,
		Bring_Mode = "ALL",
		Bring_TargetName = "", 
		Bring_Exceptions = "",
	},

	Teleport_Coordinats = {
		["Black"] = {
			Spaceship = Vector3.new(177.7, 683.7, 810.2),
			Bunker = Vector3.new(63.9, 3.3, 143.9),
			PrivateIsland = Vector3.new(170.3, 87.5, 699.3),
			Submarine = Vector3.new(61.8, -101.0, 154.9),
			Spawn = Vector3.new(64.1, 72.0, 131.3),
			Safezone = Vector3.new(64.101, 184.000, 196.148),
			Temple1 = Vector3.new(176, -57, 573),
			Temple2 = Vector3.new(176, -57, 673),
		},
		["White"] = {
			Spaceship = Vector3.new(-252.3, 683.7, 810.7),
			Bunker = Vector3.new(-116.3, 3.3, 152.9),
			PrivateIsland = Vector3.new(-259.7, 87.5, 697.9),
			Submarine = Vector3.new(-116.6, -101.0, 151.4),
			Spawn = Vector3.new(-115.7, 72.0, 131.2),
			Safezone = Vector3.new(-116.237, 184.000, 195.994),
			Temple1 = Vector3.new(-254, -57, 573),
			Temple2 = Vector3.new(-254, -57, 682),
		},
		["Purple"] = {
			Spaceship = Vector3.new(-928.3, 683.7, 120.0),
			Bunker = Vector3.new(-263.3, 3.3, 5.7),
			PrivateIsland = Vector3.new(-807.9, 87.5, 112.0),
			Submarine = Vector3.new(-265.1, -101.0, 6.4),
			Spawn = Vector3.new(-240.9, 72.0, 6.2),
			Safezone = Vector3.new(-305.891, 184.000, 4.858),
			Temple1 = Vector3.new(-683, -57, 118),
			Temple2 = Vector3.new(-792, -57, 118),
		},
		["Orange"] = {
			Spaceship = Vector3.new(-922.2, 683.7, -309.5),
			Bunker = Vector3.new(-261.3, 3.3, -173.9),
			PrivateIsland = Vector3.new(-806.2, 87.5, -318.0),
			Submarine = Vector3.new(-266.3, -101.0, -174.2),
			Spawn = Vector3.new(-240.9, 72.0, -174.0),
			Safezone = Vector3.new(-306.049, 184.000, -173.183),
			Temple1 = Vector3.new(-683, -57, -312),
			Temple2 = Vector3.new(-791, -57, -312),
		},
		["Yellow"] = {
			Spaceship = Vector3.new(-230.0, 683.7, -979.7),
			Bunker = Vector3.new(-115.9, 3.3, -317.8),
			PrivateIsland = Vector3.new(-221.8, 87.5, -861.7),
			Submarine = Vector3.new(-115.6, -101.0, -319.6),
			Spawn = Vector3.new(-115.8, 72.0, -299.1),
			Safezone = Vector3.new(-116.371, 184.000, -364.020),
			Temple1 = Vector3.new(-227, -57, -750),
			Temple2 = Vector3.new(-228, -57, -866),
		},
		["Blue"] = {
			Spaceship = Vector3.new(200.2, 683.7, -978.8),
			Bunker = Vector3.new(63.9, 3.3, -316.2),
			PrivateIsland = Vector3.new(207.6, 87.5, -865.2),
			Submarine = Vector3.new(63.9, -101.0, -319.2),
			Spawn = Vector3.new(63.9, 72.0, -298.7),
			Safezone = Vector3.new(64.418, 184.000, -363.178),
			Temple1 = Vector3.new(202, -57, -741),
			Temple2 = Vector3.new(202, -57, -848),
		},
		["Green"] = {
			Spaceship = Vector3.new(867.4, 683.7, -287.6),
			Bunker = Vector3.new(202.8, 3.3, -174.1),
			PrivateIsland = Vector3.new(757.0, 87.5, -279.8),
			Submarine = Vector3.new(211.2, -101.0, -173.9),
			Spawn = Vector3.new(188.5, 72.0, -173.9),
			Safezone = Vector3.new(254.538, 184.000, -173.807),
			Temple1 = Vector3.new(631, -57, -286),
			Temple2 = Vector3.new(738, -57, -287),
		},
		["Red"] = {
			Spaceship = Vector3.new(871.2, 683.7, 141.6),
			Bunker = Vector3.new(204.1, 3.3, 5.9),
			PrivateIsland = Vector3.new(755.4, 87.5, 149.4),
			Submarine = Vector3.new(209.8, -101.0, 6.4),
			Spawn = Vector3.new(188.8, 72.0, 6.1),
			Safezone = Vector3.new(254.320, 183.998, 5.774),
			Temple1 = Vector3.new(631, -57, 144),
			Temple2 = Vector3.new(741, -57, 145),
		},
		["Flag"] = {
			Neutral = Vector3.new(-24.8, 42.3, -83.2),
		},
	},

	Connections = {},
	UI = {},
	Features = {},
	Hotkeys = {
	MainFrame = Enum.KeyCode.LeftAlt,
	},
}

App.AddConnection = function(name, conn)
	if App.Connections[name] then
		App.Connections[name]:Disconnect()
	end
	App.Connections[name] = conn
end


local espObjects = setmetatable({}, { __mode = "k" })
local function getESPColor(p)
	if p.Team and LocalPlayer.Team and p.Team == LocalPlayer.Team then
		return Color3.fromRGB(0, 200, 0)
	else 
		return Color3.fromRGB(200, 0, 40)
	end
end

local function clearESPForPlayer(p)
	if not p then
		return
	end

	local list = espObjects[p]
	if list then
		for _, v in pairs(list) do
			if v and v.Parent then
				pcall(function()
					v:Destroy()
				end)
			end
		end
		espObjects[p] = nil
	end
end

local function createESPForPlayer(p)
	if not p or p == LocalPlayer or not App.State.ESP then
		return
	end

	local char = p.Character
	if not char then
		return
	end

	local head = char:WaitForChild("Head", 5)
	local hum = char:WaitForChild("Humanoid", 5)

	if not head or not hum then
		return
	end

	if hum.Health <= 0 then
		return
	end

	clearESPForPlayer(p)

	local hl = Instance.new("Highlight")
	hl.Name = "ESP"
	hl.Adornee = char
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.OutlineTransparency = 0
	hl.OutlineColor = getESPColor(p)
	hl.FillTransparency = 1 
	hl.FillColor = getESPColor(p) 
	hl.Parent = char

	local bg = nil
	if head then
		bg = Instance.new("BillboardGui")
		bg.Name = "Name"
		bg.Adornee = head
		bg.Size = UDim2.new(0, 200, 0, 50) 
		bg.StudsOffset = Vector3.new(0, 4, 0) 
		bg.AlwaysOnTop = true
		bg.MaxDistance = math.huge
		bg.Parent = PlayerGui

		local lab = Instance.new("TextLabel", bg)
		lab.Size = UDim2.new(1, 0, 1, 0)
		lab.BackgroundTransparency = 1
		lab.TextStrokeTransparency = 0
		lab.TextStrokeColor3 = Color3.new(0,0,0)
		lab.Font = Enum.Font.GothamBold
		lab.TextSize = 13
		lab.TextColor3 = getESPColor(p)

		local function updateText()
			if not hum or not p or not lab.Parent then
				return
			end
			lab.Text = string.format("%s\n[%d/%d]", p.Name, math.floor(hum.Health), math.floor(hum.MaxHealth))
			lab.TextColor3 = getESPColor(p)
		end
		updateText()

		local hpConn = hum.HealthChanged:Connect(updateText)
		App.AddConnection("ESP_HP"..p.UserId, hpConn)
	end

	espObjects[p] = bg and { hl, bg } or { hl }
end

App.Features.ESP = {
	Enable = function()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then
				createESPForPlayer(p)
			end
		end
		
		App.AddConnection("ESP_PlayerAdded", Players.PlayerAdded:Connect(function(p)
			App.AddConnection("ESP_CharAdded_"..p.UserId, p.CharacterAdded:Connect(function()
				task.wait(0.5)
				createESPForPlayer(p)
			end))
		end))
		
		App.AddConnection("ESP_PlayerRemoving", Players.PlayerRemoving:Connect(clearESPForPlayer))
		
		for _, p in ipairs(Players:GetPlayers()) do
			App.AddConnection("ESP_CharAdded_"..p.UserId, p.CharacterAdded:Connect(function()
				task.wait(0.5)
				createESPForPlayer(p)
			end))
		end
	end,
	
	Disable = function()
		for p, _ in pairs(espObjects) do
			clearESPForPlayer(p)
		end

		if App.Connections["ESP_PlayerAdded"] then
			App.Connections["ESP_PlayerAdded"]:Disconnect()
		end

		if App.Connections["ESP_PlayerRemoving"] then
			App.Connections["ESP_PlayerRemoving"]:Disconnect()
		end

		for key, conn in pairs(App.Connections) do
			if string.sub(key, 1, 14) == "ESP_CharAdded_" or string.sub(key, 1, 6) == "ESP_HP" then
				conn:Disconnect()
				App.Connections[key] = nil
			end
		end
	end
}

App.Features.AutoE = {
	Enable = function()
		if not VIM then
			warn("VirtualInputManager tidak tersedia.")
			return
		end

		task.spawn(function()
			while App.State.AutoE do
				pcall(function()
					VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
					VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
				end)
				task.wait(App.Config.AutoEInterval)
			end
		end)
	end,
	Disable = function()
	end
}

local OriginalWalkSpeeds = {}
App.Features.WalkSpeed = {
	Enable = function()
		local char = LocalPlayer.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				if not OriginalWalkSpeeds[char] then
					OriginalWalkSpeeds[char] = hum.WalkSpeed
				end
				hum.WalkSpeed = App.Config.WalkValue
			end
		end
	end,
	
	Disable = function()
		local char = LocalPlayer.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum and OriginalWalkSpeeds[char] then
				hum.WalkSpeed = OriginalWalkSpeeds[char]
			end
		end
	end,
	
	Update = function(dt)
		local char = LocalPlayer.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum and hum.WalkSpeed ~= App.Config.WalkValue then
				if not OriginalWalkSpeeds[char] then
					OriginalWalkSpeeds[char] = hum.WalkSpeed
				end
				hum.WalkSpeed = App.Config.WalkValue
			end
		end
	end
}

local function applyNoClip(char)
	if not char then
		return
	end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			pcall(function()
				part.CanCollide = false
			end)
		end
	end
end

local function restoreNoClip(char)
	if not char then
		return
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if part.Parent:IsA("Accessory") or
			part.Parent:IsA("Tool") or
			part.Parent:IsA("Accoutrement") or
			part.Name == "HumanoidRootPart" then
				pcall(function()
					part.CanCollide = false
				end)
			else
				pcall(function()
					part.CanCollide = true
				end)
			end
		end
	end

	if hum then
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end

App.Features.NoClip = {
	Enable = function()
		App.AddConnection("NoClipStepped", RunService.Stepped:Connect(function()
			if App.State.NoClip then
				applyNoClip(LocalPlayer.Character)
			end
		end))
	end,
	Disable = function()
		if App.Connections["NoClipStepped"] then
			App.Connections["NoClipStepped"]:Disconnect()
		end
		restoreNoClip(LocalPlayer.Character)
	end
}

App.Features.QuickPrompt = {
	Enable = function()
		local function checkAndModify(obj)
			if obj:IsA("ProximityPrompt") then
				local diamondsFolder = Workspace:FindFirstChild("Diamonds")
				local airdropModel = Workspace:FindFirstChild("Airdrop")

				local isDiamond = diamondsFolder and obj:IsDescendantOf(diamondsFolder)
				local isAirdrop = airdropModel and obj:IsDescendantOf(airdropModel)
				
				if isDiamond or isAirdrop then
					obj.HoldDuration = 0
				end
			end
		end

		for _, obj in ipairs(Workspace:GetDescendants()) do
			checkAndModify(obj)
		end

		App.AddConnection("QuickPromptEvent", Workspace.DescendantAdded:Connect(function(desc)
			task.defer(function()
				checkAndModify(desc)
			end)
		end))
	end,
	
	Disable = function()
		if App.Connections["QuickPromptEvent"] then
			App.Connections["QuickPromptEvent"]:Disconnect()
		end
	end
}

App.Features.DropAllTools = function()
	for _, v in pairs(LocalPlayer.Backpack:GetChildren()) do
		if v:IsA("Tool") then
			v.Parent = LocalPlayer.Character
		end
	end
	task.wait()
	local char = LocalPlayer.Character
	if char then
		for _, v in pairs(char:GetChildren()) do
			if v:IsA("Tool") then
				v.Parent = Workspace
			end
		end
	end
end

App.Features.AuraKill = {
	Enable = function()
		local function smartFetchAndEquip()
			task.spawn(function()
				if App.Features.GetRemoteTool then
					App.Features.GetRemoteTool()
				end
				
				task.wait(0.5) 
				
				if VIM then
					pcall(function()
						VIM:SendKeyEvent(true, Enum.KeyCode.Two, false, game)
						task.wait(0.05)
						VIM:SendKeyEvent(false, Enum.KeyCode.Two, false, game)
					end)
				end
			end)
		end

		if LocalPlayer.Character then
			smartFetchAndEquip()
		end

		App.AddConnection("AuraKillRespawn", LocalPlayer.CharacterAdded:Connect(function(char)
			if App.State.AuraKill then
				task.wait(1.5)

				local wasAutoEOn = App.State.AutoE
				if wasAutoEOn then
					App.State.AutoE = false
					task.wait(0.2)
				end

				smartFetchAndEquip()
				
				if wasAutoEOn then
					task.wait(0.5) 
					App.State.AutoE = true
					if App.Features.AutoE and App.Features.AutoE.Enable then
						App.Features.AutoE.Enable()
					end
				end
			end
		end))
	end,
	
	Disable = function()
		if App.Connections["AuraKillRespawn"] then
			App.Connections["AuraKillRespawn"]:Disconnect()
		end
	end,

	Update = function(dt)
		local char = LocalPlayer.Character
		local myRoot = char and char:FindFirstChild("HumanoidRootPart")
		local myTool = char and char:FindFirstChildOfClass("Tool")

		if not (myRoot and myTool and myTool:FindFirstChild("Handle")) then
			return
		end

		local exceptionsLower = string.lower(App.Config.AuraExceptions or "")
		for _, p in ipairs(Players:GetPlayers()) do
            if p == LocalPlayer or WhitelistedUsers[p.UserId] then
				continue
			end

			if p.Character then
				local enemyRoot = p.Character:FindFirstChild("HumanoidRootPart")
				local enemyHum = p.Character:FindFirstChildOfClass("Humanoid")
				local isEnemy = true

				if p.Team and LocalPlayer.Team and p.Team == LocalPlayer.Team then
					isEnemy = false 
				end
				
				if exceptionsLower ~= "" then
					if string.find(exceptionsLower, string.lower(p.Name)) then
						isEnemy = false
					end
				end
				
				if isEnemy and enemyRoot and enemyHum and enemyHum.Health > 0 then
					local dist = (myRoot.Position - enemyRoot.Position).Magnitude
					if dist <= App.Config.AuraRadius then
						myTool:Activate()
						pcall(function()
							firetouchinterest(myTool.Handle, enemyRoot, 0)
							firetouchinterest(myTool.Handle, enemyRoot, 1)
						end)
					end
				end
			end
		end
	end
}

local flyAttachment, flyVelocity, flyGyro
local flyVertical = 0

App.Features.Fly = {
	Enable = function()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end

		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.PlatformStand = true
		end

		local bv = Instance.new("BodyVelocity", root)
		bv.Name = "FlyVelocity"
		bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bv.Velocity = Vector3.new(0, 0, 0)

		local bg = Instance.new("BodyGyro", root)
		bg.Name = "FlyGyro"
		bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		bg.P = 9e4
		bg.CFrame = root.CFrame

		App.AddConnection("FlyInputBegan", UIS.InputBegan:Connect(function(input, gp)
			if gp then
				return
			end

			if input.KeyCode == Enum.KeyCode.Space then
				flyVertical = 1
			elseif input.KeyCode == Enum.KeyCode.LeftControl then
				flyVertical = -1
			end
		end))

		App.AddConnection("FlyInputEnded", UIS.InputEnded:Connect(function(input, gp)
			if gp then
				return
			end

			if input.KeyCode == Enum.KeyCode.Space and flyVertical == 1 then
				flyVertical = 0
			elseif input.KeyCode == Enum.KeyCode.LeftControl and flyVertical == -1 then
				flyVertical = 0
			end
		end))
	end,
	
	Disable = function()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			local bv = root:FindFirstChild("FlyVelocity")
			local bg = root:FindFirstChild("FlyGyro")
			if bv then
				bv:Destroy()
			end
			if bg then
				bg:Destroy()
			end
		end

		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.PlatformStand = false
		end

		if App.Connections["FlyInputBegan"] then
			App.Connections["FlyInputBegan"]:Disconnect()
		end

		if App.Connections["FlyInputEnded"] then
			App.Connections["FlyInputEnded"]:Disconnect()
		end
		flyVertical = 0

		pcall(function()
			UIS.MouseBehavior = Enum.MouseBehavior.Default
		end)
	end,
	
	Update = function(dt)
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end
		
		local bv = root:FindFirstChild("FlyVelocity")
		local bg = root:FindFirstChild("FlyGyro")
		if not (bv and bg) then
			return
		end
		
		local cam = workspace.CurrentCamera
		bg.CFrame = cam.CFrame
		
		local moveVector = Vector3.new(0, 0, 0)
		local moveX, moveZ = 0, 0
		if UIS:IsKeyDown(Enum.KeyCode.W) then
			moveZ = moveZ - 1
		end

		if UIS:IsKeyDown(Enum.KeyCode.S) then
			moveZ = moveZ + 1
		end

		if UIS:IsKeyDown(Enum.KeyCode.A) then
			moveX = moveX - 1
		end

		if UIS:IsKeyDown(Enum.KeyCode.D) then
			moveX = moveX + 1
		end
		
		if moveX ~= 0 or moveZ ~= 0 then
			moveVector = Vector3.new(moveX, 0, moveZ)
		else
			local lastInput = UIS:GetLastInputType()
			if lastInput == Enum.UserInputType.Touch or string.find(lastInput.Name, "Gamepad") then
				local ctrl = getControls()
				local m = ctrl and ctrl:GetMoveVector() or Vector3.new(0, 0, 0)
				moveVector = Vector3.new(m.X, 0, m.Z)
			else
				moveVector = Vector3.new(0, 0, 0)
			end
		end
		
		if moveVector.Magnitude > 0 then
			moveVector = moveVector.Unit
		end

		local newVelocity = (cam.CFrame.RightVector * moveVector.X) + (cam.CFrame.LookVector * -moveVector.Z)
		newVelocity = newVelocity + (Vector3.new(0, 1, 0) * flyVertical)
		
		bv.Velocity = newVelocity * App.Config.FlySpeed
	end
}

App.Features.View = {
	Enable = function()
		local targetPlayer = Players:FindFirstChild(App.Config.Bring_TargetName)
		
		local function resetUIButton()
			for _, v in ipairs(App.UI.Content:GetChildren()) do
				if v:IsA("TextButton") and string.find(v.Text, "View Target") then
					v.Text = "View Target [OFF] (V)"
					v.BackgroundColor3 = Color3.fromRGB(36,36,36)
				end
			end
		end

		if not targetPlayer then
			warn("Target belum dipilih atau tidak ditemukan!")
			App.State.View = false
			resetUIButton()
			return 
		end

		App.AddConnection("View_Render", RunService.RenderStepped:Connect(function()
			if not App.State.View then return end
			
			local cam = workspace.CurrentCamera
			
			if targetPlayer and targetPlayer.Character then
				local targetHum = targetPlayer.Character:FindFirstChild("Humanoid")
				if targetHum then
					if cam.CameraType == Enum.CameraType.Scriptable then
						cam.CameraType = Enum.CameraType.Custom
					end
					
					if cam.CameraSubject ~= targetHum then
						cam.CameraSubject = targetHum
					end
				end
			else
				if cam.CameraType ~= Enum.CameraType.Scriptable then
					cam.CameraType = Enum.CameraType.Scriptable
				end
			end
		end))

		App.AddConnection("ViewTargetLeave", Players.PlayerRemoving:Connect(function(plr)
			if plr == targetPlayer then
				warn("Target keluar dari game. View dimatikan otomatis.")
				App.State.View = false
				App.Features.View.Disable()
				resetUIButton()
			end
		end))
	end,
	
	Disable = function()
		if App.Connections["View_Render"] then App.Connections["View_Render"]:Disconnect() end
		if App.Connections["ViewTargetLeave"] then App.Connections["ViewTargetLeave"]:Disconnect() end

		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Custom

		local myChar = LocalPlayer.Character
		local myHum = myChar and myChar:FindFirstChild("Humanoid")
		if myHum then
			cam.CameraSubject = myHum
		end
	end
}

App.Features.Bring = {
	Enable = function()
	end,
	Disable = function()
	end,

	Update = function(dt)
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end

		local targetCF = cam.CFrame * CFrame.new(0, 0, -App.Config.Bring_Dist)
		local exceptionsLower = string.lower(App.Config.Bring_Exceptions or "")

		if App.Config.Bring_Mode == "ALL" then
			for _, p in ipairs(Players:GetPlayers()) do
				local isExcluded = false
				if exceptionsLower ~= "" then
					if string.find(exceptionsLower, string.lower(p.Name)) then
						isExcluded = true
					end
				end

				if not isExcluded and p ~= LocalPlayer and (not p.Team or not LocalPlayer.Team or p.Team ~= LocalPlayer.Team) then
					if p.Character then
						local root = p.Character:FindFirstChild("HumanoidRootPart")
						if root then
							root.CFrame = targetCF 
							root.AssemblyLinearVelocity = Vector3.new(0,0,0)
						end
					end
				end
			end
		elseif App.Config.Bring_Mode == "SINGLE" and App.Config.Bring_TargetName ~= "" then
			local p = Players:FindFirstChild(App.Config.Bring_TargetName)
			if p and p ~= LocalPlayer and p.Character then
				local root = p.Character:FindFirstChild("HumanoidRootPart")
				if root then
					root.CFrame = targetCF 
					root.AssemblyLinearVelocity = Vector3.new(0,0,0)
				end
			end
		end
	end
}

App.Features.Teleport = {
	LastSafezoneEntry = 0,
	SafezoneRadius = 12,
	SafezoneFixWindow = 0.09,

	GetCurrentTeamSafezone = function()
		local team = LocalPlayer.Team and LocalPlayer.Team.Name
		if team and App.Teleport_Coordinats[team] and App.Teleport_Coordinats[team].Safezone then
			return App.Teleport_Coordinats[team].Safezone
		end
		return nil
	end,

	IsInSafezone = function()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local safezone = App.Features.Teleport.GetCurrentTeamSafezone()
		if root and safezone then
			return (root.Position - safezone).Magnitude <= App.Features.Teleport.SafezoneRadius
		end
		return true
	end,

	Update = function(dt)
		if App.State.SafezoneMode and App.Features.Teleport.IsInSafezone() then
			App.Features.Teleport.LastSafezoneEntry = tick()
		end
	end,

	To = function(vec3, targetPlaceName, targetTeamName)
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end

		if targetPlaceName == "Spawn" then
			local myTeamName = (LocalPlayer.Team and LocalPlayer.Team.Name) or ""
			if myTeamName ~= targetTeamName then
				warn("Tidak bisa teleport ke Spawn tim lain")
				return
			end
		end

		root.AssemblyLinearVelocity = Vector3.new(0,0,0)
		root.AssemblyAngularVelocity = Vector3.new(0,0,0)

		if App.State.SafezoneMode then
			local safezone = App.Features.Teleport.GetCurrentTeamSafezone()
			if not safezone then
				warn("Safezone tim tidak ditemukan!")
				return
			end

			if not App.Features.Teleport.IsInSafezone() then
				root.CFrame = CFrame.new(safezone)
				local t0 = tick()
				while not App.Features.Teleport.IsInSafezone() and tick() - t0 < 1 do
					task.wait(0.03)
				end
				App.Features.Teleport.LastSafezoneEntry = tick()
			end

			local now = tick()
			if App.Features.Teleport.IsInSafezone() or (now - App.Features.Teleport.LastSafezoneEntry <= App.Features.Teleport.SafezoneFixWindow) then
				root.CFrame = CFrame.new(vec3)
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum then
					hum:ChangeState(Enum.HumanoidStateType.Running)
				end
			else
				warn("Teleport dibatalkan: Gagal memvalidasi Safezone.")
			end
		else
			root.CFrame = CFrame.new(vec3)
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum:ChangeState(Enum.HumanoidStateType.Running)
			end
		end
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

App.Features.RecordCoordinates = function()
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		local pos = root.Position
		local coordStr = string.format("Vector3.new(%.1f, %.1f, %.1f)", pos.X, pos.Y, pos.Z)

		if setclipboard then
			setclipboard(coordStr)
			warn("Koordinat berhasil disalin ke clipboard: " .. coordStr)
		else
			warn("Eksekutor kamu tidak mendukung setclipboard! Koordinat: " .. coordStr)
		end
	end
end

App.Features.EmptyServerHop = function()
	local PlaceId = game.PlaceId
	local JobId = game.JobId
	local apiUrl = "https://games.roblox.com/v1/games/" .. tostring(PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
	
	local success, result = pcall(function()
		return game:HttpGet(apiUrl)
	end)

	if not success then
		local proxyUrl = "https://games.roproxy.com/v1/games/" .. tostring(PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
		success, result = pcall(function()
			return game:HttpGet(proxyUrl)
		end)
	end

	if not success then
		warn("Server Hop Gagal: Eksekutor tidak mendukung HTTP Get atau koneksi terblokir.")
		return
	end

	local decoded
	local decodeSuccess = pcall(function()
		decoded = HttpService:JSONDecode(result)
	end)

	if decodeSuccess and decoded and decoded.data then
		for _, server in ipairs(decoded.data) do
			if type(server) == "table" and server.id and server.id ~= JobId then
				if server.playing and server.playing > 0 and server.playing < server.maxPlayers then
					TeleportService:TeleportToPlaceInstance(PlaceId, server.id, LocalPlayer)
					return
				end
			end
		end
		warn("Server Hop: Tidak menemukan server sepi saat ini. Coba lagi sebentar lagi.")
	else
		warn("Server Hop Gagal: Gagal membaca data dari API.")
	end
end

App.Features.FullServerHop = function()
	local PlaceId = game.PlaceId
	local JobId = game.JobId
	local apiUrl = "https://games.roblox.com/v1/games/" .. tostring(PlaceId) .. "/servers/Public?sortOrder=Desc&limit=100"
	
	local success, result = pcall(function()
		return game:HttpGet(apiUrl)
	end)

	if not success then
		local proxyUrl = "https://games.roproxy.com/v1/games/" .. tostring(PlaceId) .. "/servers/Public?sortOrder=Desc&limit=100"
		success, result = pcall(function()
			return game:HttpGet(proxyUrl)
		end)
	end

	if not success then
		warn("Server Hop Gagal: Eksekutor tidak mendukung HTTP Get atau koneksi terblokir.")
		return
	end

	local decoded
	local decodeSuccess = pcall(function()
		decoded = HttpService:JSONDecode(result)
	end)

	if decodeSuccess and decoded and decoded.data then
		local bestServer = nil
		local smallestSlots = math.huge
		local priortySlots = 2

		for _, server in ipairs(decoded.data) do
			if type(server) == "table" and server.id and server.id ~= JobId then
				if server.playing and server.maxPlayers then
					local slotsLeft = server.maxPlayers - server.playing
					if slotsLeft >= priortySlots and slotsLeft < smallestSlots then
						smallestSlots = slotsLeft
						bestServer = server
					end
				end
			end
		end

		if bestServer then
			TeleportService:TeleportToPlaceInstance(PlaceId, bestServer.id, LocalPlayer)
		else
			warn("Server Hop: Tidak menemukan server yang bisa dimasuki saat ini. Coba lagi sebentar lagi.")
		end
	else
		warn("Gagal decode data server")
	end
end

App.Features.GhostMode = {
	SavedCFrame = nil,
	Platform = nil,

	Enable = function()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not char or not root then return end
		
		App.Features.GhostMode.SavedCFrame = root.CFrame

		local plat = Instance.new("Part")
		plat.Name = "GhostPlatform"
		plat.Size = Vector3.new(200, 5, 200)
		plat.CFrame = CFrame.new(root.Position.X, 9994, root.Position.Z)
		plat.Anchored = true
		plat.Transparency = 0.4
		plat.CanCollide = true
		plat.Parent = workspace
		App.Features.GhostMode.Platform = plat

		local skyCFrame = CFrame.new(root.Position.X, 9999, root.Position.Z)
		char:PivotTo(skyCFrame)
		
		root.Anchored = false 
		
		root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
	end,
	
	Disable = function()
		if App.Features.GhostMode.Platform then
			App.Features.GhostMode.Platform:Destroy()
			App.Features.GhostMode.Platform = nil
		end
		
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		
		if char and root and App.Features.GhostMode.SavedCFrame then
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			char:PivotTo(App.Features.GhostMode.SavedCFrame)
		end
	end
}

App.Features.QuickLeave = function()
	LocalPlayer:Kick("Quick Leave.")
end

App.Features.BrutalMode = {
	Platform = nil,
	SafeY = 9994,
	SavedCFrame = nil,

	Enable = function()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			App.Features.BrutalMode.SavedCFrame = root.CFrame
		end

		if not App.Features.BrutalMode.Platform then
			local plat = Instance.new("Part")
			plat.Name = "BrutalPlatform"
			plat.Size = Vector3.new(150, 5, 150)
			plat.CFrame = CFrame.new(0, App.Features.BrutalMode.SafeY, 0)
			plat.Anchored = true
			plat.Transparency = 0.5
			plat.Parent = workspace
			App.Features.BrutalMode.Platform = plat
		end

		local function ascendPlayer(char)
			if not char then return end
			local root = char:WaitForChild("HumanoidRootPart", 5)
			local hum = char:WaitForChild("Humanoid", 5)
			if root and hum then
				root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				char:PivotTo(CFrame.new(0, App.Features.BrutalMode.SafeY + 5, 0))
				
				task.spawn(function()
					task.wait(0.5)
					
					if App.Features.GetRemoteTool then
						App.Features.GetRemoteTool()
					end
					
					task.wait(0.5) 
					
					if VIM then
						pcall(function()
							VIM:SendKeyEvent(true, Enum.KeyCode.Two, false, game)
							task.wait(0.05)
							VIM:SendKeyEvent(false, Enum.KeyCode.Two, false, game)
						end)
					end
				end)
			end
		end

		if LocalPlayer.Character then
			ascendPlayer(LocalPlayer.Character)
		end

		App.AddConnection("Brutal_Respawn", LocalPlayer.CharacterAdded:Connect(function(char)
			if App.State.BrutalMode then
				task.wait(1.5)
				ascendPlayer(char)
			end
		end))

		App.AddConnection("Brutal_Loop", RunService.Heartbeat:Connect(function()
			if not App.State.BrutalMode then return end
			
			local myChar = LocalPlayer.Character
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			local myTool = myChar and myChar:FindFirstChildOfClass("Tool")
			
			if not myRoot then return end

			local killChamberCF = CFrame.new(0, App.Features.BrutalMode.SafeY - 20, 0)
			local exceptionsLower = string.lower(App.Config.AuraExceptions or "")

			for _, p in ipairs(Players:GetPlayers()) do
				if p == LocalPlayer or WhitelistedUsers[p.UserId] then
					continue
				end

				if (not p.Team or not LocalPlayer.Team or p.Team ~= LocalPlayer.Team) then
					
					local isExcluded = false
					if exceptionsLower ~= "" and string.find(exceptionsLower, string.lower(p.Name)) then
						isExcluded = true
					end

					if not isExcluded then
						local enemyChar = p.Character
						local enemyRoot = enemyChar and enemyChar:FindFirstChild("HumanoidRootPart")
						local enemyHum = enemyChar and enemyChar:FindFirstChildOfClass("Humanoid")
						
						if enemyRoot and enemyHum and enemyHum.Health > 0 then
							enemyRoot.CFrame = killChamberCF
							enemyRoot.AssemblyLinearVelocity = Vector3.new(0,0,0)
							
							if myTool and myTool:FindFirstChild("Handle") then
								myTool:Activate()
								pcall(function()
									firetouchinterest(myTool.Handle, enemyRoot, 0)
									firetouchinterest(myTool.Handle, enemyRoot, 1)
								end)
							end
						end
					end
				end
			end
		end))
	end,

	Disable = function()
		if App.Connections["Brutal_Respawn"] then App.Connections["Brutal_Respawn"]:Disconnect() end
		if App.Connections["Brutal_Loop"] then App.Connections["Brutal_Loop"]:Disconnect() end
		
		if App.Features.BrutalMode.Platform then
			App.Features.BrutalMode.Platform:Destroy()
			App.Features.BrutalMode.Platform = nil
		end
		
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		
		if char and root and App.Features.BrutalMode.SavedCFrame then
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			char:PivotTo(App.Features.BrutalMode.SavedCFrame)
		end
	end
}

App.Features.GetRemoteTool = function()
	task.spawn(function()
		pcall(function()
			local args = {
				"Equip"
			}
			game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Loadout"):InvokeServer(unpack(args))
		end)
	end)
end

App.Features.AntiAFK = {
	Enable = function()
		local VirtualUser = game:GetService("VirtualUser")
		
		App.AddConnection("AntiAFK_Event", LocalPlayer.Idled:Connect(function()
			if App.State.AntiAFK then
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new(0, 0))
				warn("[2PBT] Anti-AFK bekerja: Timer 20 menit telah di-reset!")
			end
		end))
	end,
	
	Disable = function()
		if App.Connections["AntiAFK_Event"] then
			App.Connections["AntiAFK_Event"]:Disconnect()
		end
	end
}

--- Separate Between UI and Feature Logic

App.UI.Init = function()
	pcall(function()
		local old = PlayerGui:FindFirstChild("2PBT")
		if old then
			old:Destroy()
		end
	end)

	local MainScreenGui = Instance.new("ScreenGui")
	MainScreenGui.Name = "2PBT"
	MainScreenGui.DisplayOrder = 9999
	MainScreenGui.ResetOnSpawn = false
	MainScreenGui.Parent = PlayerGui

	local MainFrame = Instance.new("Frame", MainScreenGui)
	MainFrame.Name = "MainFrame"
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.Size = UDim2.new(1, -20, 1, -20)
	MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	MainFrame.BackgroundColor3 = Color3.fromRGB(28,28,30)
	MainFrame.BorderSizePixel = 0
	Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0,10)
	
	local uiSizeConstraint = Instance.new("UISizeConstraint", MainFrame)
	uiSizeConstraint.MaxSize = Vector2.new(250, 500)
	
	App.UI.MainFrame = MainFrame

	local OpenBtn = Instance.new("TextButton", MainScreenGui)
	OpenBtn.Name = "OpenUIBtn"
	OpenBtn.Size = UDim2.new(0, 45, 0, 45)
	OpenBtn.Position = UDim2.new(1, -55, 0, 2)
	OpenBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
	OpenBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
	OpenBtn.Font = Enum.Font.GothamBold
	OpenBtn.TextSize = 22
	OpenBtn.Text = "☼"
	Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 8)
	OpenBtn.Visible = false
	App.UI.OpenBtn = OpenBtn

	App.UI.ToggleMainFrame = function()
    	if App.UI.MainFrame and App.UI.OpenBtn then
        	local isVisible = App.UI.MainFrame.Visible
        	App.UI.MainFrame.Visible = not isVisible
        	App.UI.OpenBtn.Visible = isVisible
    	end
	end
	
	OpenBtn.MouseButton1Click:Connect(App.UI.ToggleMainFrame)

	local TitleBar = Instance.new("Frame", MainFrame)
	TitleBar.Size = UDim2.new(1,0,0,36)
	TitleBar.BackgroundTransparency = 1

	local DragHandle = Instance.new("TextLabel", TitleBar)
	DragHandle.Size = UDim2.new(0,28,0,28)
	DragHandle.Position = UDim2.new(0,8,0,4)
	DragHandle.BackgroundTransparency = 1
	DragHandle.Font = Enum.Font.Gotham
	DragHandle.TextSize = 20
	DragHandle.TextColor3 = Color3.fromRGB(200,200,200)
	DragHandle.Text = "≡"

	local TitleLabel = Instance.new("TextLabel", TitleBar)
	TitleLabel.Size = UDim2.new(1,-110,1,0)
	TitleLabel.Position = UDim2.new(0.12,0,0,0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Font = Enum.Font.GothamBold
	TitleLabel.TextSize = 14
	TitleLabel.TextColor3 = Color3.fromRGB(245,245,245)
	TitleLabel.Text = "2PBT"
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

	local MinBtn = Instance.new("TextButton", TitleBar)
	MinBtn.Size = UDim2.new(0,36,0,28)
	MinBtn.Position = UDim2.new(1,-42,0,4)
	MinBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
	MinBtn.Font = Enum.Font.GothamBold
	MinBtn.TextSize = 18
	MinBtn.TextColor3 = Color3.fromRGB(240,240,240)
	MinBtn.Text = "2PBT Gui"
	Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0,6)

	MinBtn.MouseButton1Click:Connect(App.UI.ToggleMainFrame)

	local Content = Instance.new("ScrollingFrame", MainFrame)
	Content.Name = "Content"
	Content.Size = UDim2.new(1,-10,1,-50)
	Content.Position = UDim2.new(0,5,0,44)
	Content.BackgroundTransparency = 1
	Content.ScrollBarThickness = 6
	Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Content.CanvasSize = UDim2.new(0,0,0,0)
	
	local contentPadding = Instance.new("UIPadding", Content)
	contentPadding.PaddingLeft = UDim.new(0, 5)
	contentPadding.PaddingRight = UDim.new(0, 5)
	contentPadding.PaddingTop = UDim.new(0, 5)
	contentPadding.PaddingBottom = UDim.new(0, 5)

	local listLayout = Instance.new("UIListLayout", Content)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0,5)
	
	App.UI.Content = Content

	local dragging, dragInput, dragStart, startPosPixels
	
	local function getScreenSize()
		return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
	end
	
	local function toPixels(udim2)
		local screen = getScreenSize()
		return Vector2.new(udim2.X.Offset + udim2.X.Scale * screen.X, udim2.Y.Offset + udim2.Y.Scale * screen.Y)
	end
	
	local function getInputPos(input)
		return (input and input.Position) and Vector2.new(input.Position.X, input.Position.Y) or UIS:GetMouseLocation()
	end
	
	TitleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragInput = input
			dragStart = getInputPos(input)
			startPosPixels = toPixels(MainFrame.Position)
		end
	end)
	
	App.AddConnection("DragChanged", UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local currentPos = getInputPos(input)
			local delta = currentPos - dragStart
			local frameSize = MainFrame.AbsoluteSize
			local screen = getScreenSize()
			
			local minX, maxX = frameSize.X / 2, screen.X - (frameSize.X / 2)
			local minY, maxY = frameSize.Y / 2, screen.Y - (frameSize.Y / 2)
			
			local newX = math.clamp(startPosPixels.X + delta.X, minX, math.max(minX, maxX))
			local newY = math.clamp(startPosPixels.Y + delta.Y, minY, math.max(minY, maxY))
			
			MainFrame.Position = UDim2.new(0, newX, 0, newY)
		end
	end))
	
	App.AddConnection("DragEnded", UIS.InputEnded:Connect(function(input)
		if input == dragInput then
			dragging = false
		end
	end))

	App.UI.CreateToggle = function(name, stateKey, featureModule, hotkeyStr)
		local btn = Instance.new("TextButton", App.UI.Content)
		btn.Size = UDim2.new(1, 0, 0, 32)
		btn.BackgroundColor3 = Color3.fromRGB(36,36,36)
		btn.TextColor3 = Color3.fromRGB(235,235,235)
		btn.Font = Enum.Font.Gotham
		btn.TextSize = 14
		btn.Text = name .. " [OFF] " .. (hotkeyStr or "")
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)

		local function Toggle()
			App.State[stateKey] = not App.State[stateKey]

			if featureModule then
				if App.State[stateKey] and featureModule.Enable then
					featureModule.Enable()
				end

				if not App.State[stateKey] and featureModule.Disable then
					featureModule.Disable()
				end
			end

			local isActive = App.State[stateKey]
			btn.Text = name .. " [" .. (isActive and "ON" or "OFF") .. "] " .. (hotkeyStr or "")
			btn.BackgroundColor3 = isActive and Color3.fromRGB(80,150,220) or Color3.fromRGB(36,36,36)
		end

		btn.MouseButton1Click:Connect(Toggle)

		if hotkeyStr then
			local keyString = string.match(hotkeyStr, "%((%w+)%)")
			if keyString and Enum.KeyCode[keyString] then
				App.Hotkeys["TOGGLE_"..keyString] = Toggle 
			end
		end

		return btn
	end

    App.UI.CreateSeparator = function(text)
		local lab = Instance.new("TextLabel", App.UI.Content)
		lab.Size = UDim2.new(1,0,0,25)
		lab.BackgroundTransparency = 1
		lab.Font = Enum.Font.Gotham
		lab.TextSize = 12
		lab.TextColor3 = Color3.fromRGB(170,170,170)
		lab.Text = "--------------" .. (text or "") .. "--------------"
		lab.TextXAlignment = Enum.TextXAlignment.Center
		return lab
	end

	App.UI.CreateTextBox = function(placeholder, defaultText, callback)
		local frame = Instance.new("Frame", App.UI.Content)
		frame.Size = UDim2.new(1,0,0,30)
		frame.BackgroundTransparency = 1
		
		local box = Instance.new("TextBox", frame)
		box.Size = UDim2.new(1,0,1,0)
		box.BackgroundColor3 = Color3.fromRGB(40,40,40)
		box.TextColor3 = Color3.fromRGB(255,255,255)
		box.Font = Enum.Font.Gotham
		box.TextSize = 13
		box.PlaceholderText = placeholder
		box.Text = tostring(defaultText)
		Instance.new("UICorner", box).CornerRadius = UDim.new(0,6)
		
		box.FocusLost:Connect(function()
			if callback then
				callback(box.Text)
			end
		end)
		return box
	end

    App.UI.CreatePlayerDropdown = function(placeholder, defaultText, isMultiSelect, callback)
		local container = Instance.new("Frame", App.UI.Content)
		container.Size = UDim2.new(1, 0, 0, 30)
		container.BackgroundTransparency = 1
		container.ClipsDescendants = true
		
		local boxFrame = Instance.new("Frame", container)
		boxFrame.Size = UDim2.new(1, 0, 0, 30)
		boxFrame.BackgroundTransparency = 1
		
		local box = Instance.new("TextBox", boxFrame)
		box.Size = UDim2.new(1, -30, 1, 0)
		box.BackgroundColor3 = Color3.fromRGB(40,40,40)
		box.TextColor3 = Color3.fromRGB(255,255,255)
		box.Font = Enum.Font.Gotham
		box.TextSize = 13
		box.PlaceholderText = placeholder
		box.Text = tostring(defaultText or "")
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.ClearTextOnFocus = false
		local pad = Instance.new("UIPadding", box)
		pad.PaddingLeft = UDim.new(0, 8)
		Instance.new("UICorner", box).CornerRadius = UDim.new(0,6)
		
		local dropBtn = Instance.new("TextButton", boxFrame)
		dropBtn.Size = UDim2.new(0, 26, 0, 26)
		dropBtn.Position = UDim2.new(1, -28, 0, 2)
		dropBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
		dropBtn.TextColor3 = Color3.fromRGB(255,255,255)
		dropBtn.Font = Enum.Font.GothamBold
		dropBtn.Text = "▼"
		Instance.new("UICorner", dropBtn).CornerRadius = UDim.new(0,6)
		
		local listFrame = Instance.new("ScrollingFrame", container)
		listFrame.Size = UDim2.new(1, 0, 0, 120)
		listFrame.Position = UDim2.new(0, 0, 0, 32)
		listFrame.BackgroundColor3 = Color3.fromRGB(35,35,35)
		listFrame.ScrollBarThickness = 4
		Instance.new("UICorner", listFrame).CornerRadius = UDim.new(0,6)
		
		local listLayout = Instance.new("UIListLayout", listFrame)
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		
		local isExpanded = false
		local function toggleDropdown()
			isExpanded = not isExpanded
			if isExpanded then
				for _, c in ipairs(listFrame:GetChildren()) do
					if c:IsA("TextButton") then
						c:Destroy()
					end
				end

				local ySize = 0
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer then
						local pBtn = Instance.new("TextButton", listFrame)
						pBtn.Size = UDim2.new(1, 0, 0, 25)
						pBtn.BackgroundColor3 = Color3.fromRGB(45,45,45)
						pBtn.TextColor3 = Color3.fromRGB(220,220,220)
						pBtn.Font = Enum.Font.Gotham
						pBtn.TextSize = 12
						pBtn.Text = p.Name
						
						pBtn.MouseButton1Click:Connect(function()
							if isMultiSelect then
								local current = box.Text
								if current == "" then
									box.Text = p.Name
								elseif not string.find(current, p.Name) then
									box.Text = current .. ", " .. p.Name
								end
							else
								box.Text = p.Name
							end

							if not isMultiSelect then
								toggleDropdown()
							end
							
							if callback then
								callback(box.Text)
							end
						end)
						ySize = ySize + 25
					end
				end
				listFrame.CanvasSize = UDim2.new(0, 0, 0, ySize)
				local targetHeight = math.min(ySize, 120)
				listFrame.Size = UDim2.new(1, 0, 0, targetHeight)
				container.Size = UDim2.new(1, 0, 0, 32 + targetHeight)
				dropBtn.Text = "▼"
			else
				container.Size = UDim2.new(1, 0, 0, 30)
				dropBtn.Text = "▲"
			end
		end
		
		dropBtn.MouseButton1Click:Connect(toggleDropdown)
		box.FocusLost:Connect(function()
			if callback then
				callback(box.Text)
			end
		end)
		return container
	end

    App.UI.CreateButton = function(name, callback, hotkeyStr)
		local btn = Instance.new("TextButton", App.UI.Content)
		btn.Size = UDim2.new(1, 0, 0, 32)
		btn.BackgroundColor3 = Color3.fromRGB(45,45,45)
		btn.TextColor3 = Color3.fromRGB(235,235,235)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 14
		btn.Text = name .. " " .. (hotkeyStr or "")
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)

		btn.MouseButton1Click:Connect(function()
			if callback then
				callback()
			end
		end)

		if hotkeyStr then
			local keyString = string.match(hotkeyStr, "%((%w+)%)")
			if keyString and Enum.KeyCode[keyString] then
				App.Hotkeys["TOGGLE_"..keyString] = callback
			end
		end

		return btn
	end

	App.UI.CreateToggle("ESP", "ESP", App.Features.ESP, "(F1)")
	App.UI.CreateToggle("Auto Press E", "AutoE", App.Features.AutoE, "(F2)")

	App.UI.CreateSeparator("Walk/Fly Speed Settings")
	App.UI.CreateTextBox("WalkSpeed Value", App.Config.WalkValue, function(text)
		local val = tonumber(text)
		if val then
			App.Config.WalkValue = val 
		end
	end)

	App.UI.CreateTextBox("Fly Speed", App.Config.FlySpeed, function(text)
		local val = tonumber(text)
		if val then
			App.Config.FlySpeed = val
		end
	end)

	App.UI.CreateToggle("WalkSpeed", "WalkSpeed", App.Features.WalkSpeed, "(F3)")
	App.UI.CreateToggle("Fly", "Fly", App.Features.Fly, "(F)")

	App.UI.CreateSeparator("AuraKill Setting")
	App.UI.CreateTextBox("Radius", App.Config.AuraRadius, function(text)
		local val = tonumber(text)
		if val then
			App.Config.AuraRadius = val
		end
	end)

	App.UI.CreatePlayerDropdown("Exceptions", App.Config.AuraExceptions, true, function(text)
		App.Config.AuraExceptions = text
	end)
	App.UI.CreateToggle("AuraKill", "AuraKill", App.Features.AuraKill, "(K)")

	App.UI.CreateSeparator("Bring/View")	
	App.UI.CreatePlayerDropdown("Target", App.Config.Bring_TargetName, false, function(text)
		App.Config.Bring_TargetName = text
	end)

	local modeBtn = App.UI.CreateButton("Mode Bring: " .. App.Config.Bring_Mode, function()
		App.Config.Bring_Mode = (App.Config.Bring_Mode == "ALL") and "SINGLE" or "ALL"
		for _, v in ipairs(App.UI.Content:GetChildren()) do
			if v:IsA("TextButton") and string.find(v.Text, "Mode Bring:") then
				v.Text = "Mode Bring: " .. App.Config.Bring_Mode
			end
		end
	end)
	modeBtn.BackgroundColor3 = Color3.fromRGB(60, 50, 80)

	App.UI.CreateTextBox("Dist", App.Config.Bring_Dist, function(text)
		local val = tonumber(text)
		if val then
			App.Config.Bring_Dist = val
		end
	end)

	App.UI.CreatePlayerDropdown("Exceptions", App.Config.Bring_Exceptions, true, function(text)
		App.Config.Bring_Exceptions = text
	end)
	App.UI.CreateToggle("View Target", "View", App.Features.View, "(V)")
	App.UI.CreateToggle("Enable Bring Target", "Bring", App.Features.Bring, "(B)")

	App.UI.CreateSeparator("MISC")
	App.UI.CreateToggle("Ghost Mode", "GhostMode", App.Features.GhostMode, "(P)")
	App.UI.CreateToggle("NoClip", "NoClip", App.Features.NoClip, "(N)")
	App.UI.CreateToggle("Quick Prompt", "QuickPrompt", App.Features.QuickPrompt, "(Q)")
	App.UI.CreateToggle("Anti AFK", "AntiAFK", App.Features.AntiAFK, "(F4)")
	App.UI.CreateButton("Load Dex Explorer", App.Features.DexExplorer)
	App.UI.CreateButton("Load Simple Spy", App.Features.SimpleSpy)
	App.UI.CreateButton("Copy Coordinates", App.Features.RecordCoordinates)
	App.UI.CreateButton("Server Hop (Find Empty)", App.Features.EmptyServerHop)
	App.UI.CreateButton("Server Hop (Find Crowded)", App.Features.FullServerHop)
	
	App.UI.CreateSeparator("Teleport Map")
	App.UI.CreateToggle("Gunakan Safezone Bypass", "SafezoneMode")
	local teamKeys = {"Black", "Blue", "Green", "Orange", "Purple", "Red", "White", "Yellow"}
	local currentTeamIndex = 1
	local currentTeleportTeam = teamKeys[currentTeamIndex]

	local tpHeader = Instance.new("Frame", App.UI.Content)
	tpHeader.Size = UDim2.new(1,0,0,30)
	tpHeader.BackgroundTransparency = 1

	local teamLabel = Instance.new("TextLabel", tpHeader)
	teamLabel.Size = UDim2.new(0.6,0,1,0)
	teamLabel.BackgroundTransparency = 1
	teamLabel.Font = Enum.Font.GothamBold
	teamLabel.TextSize = 13
	teamLabel.TextColor3 = Color3.fromRGB(220,220,220)
	teamLabel.Text = "Team: " .. currentTeleportTeam
	teamLabel.TextXAlignment = Enum.TextXAlignment.Left

	local btnPrev = Instance.new("TextButton", tpHeader)
	btnPrev.Size = UDim2.new(0.18,0,0.8,0)
	btnPrev.Position = UDim2.new(0.6,0,0.1,0)
	btnPrev.BackgroundColor3 = Color3.fromRGB(60,60,60)
	btnPrev.TextColor3 = Color3.fromRGB(255,255,255)
	btnPrev.Font = Enum.Font.GothamBold
	btnPrev.Text = "<"
	Instance.new("UICorner", btnPrev).CornerRadius = UDim.new(0,6)

	local btnNext = Instance.new("TextButton", tpHeader)
	btnNext.Size = UDim2.new(0.18,0,0.8,0)
	btnNext.Position = UDim2.new(0.8,0,0.1,0)
	btnNext.BackgroundColor3 = Color3.fromRGB(60,60,60)
	btnNext.TextColor3 = Color3.fromRGB(255,255,255)
	btnNext.Font = Enum.Font.GothamBold
	btnNext.Text = ">"
	Instance.new("UICorner", btnNext).CornerRadius = UDim.new(0,6)

	local tpContainer = Instance.new("Frame", App.UI.Content)
	tpContainer.Size = UDim2.new(1,0,0,0)
	tpContainer.AutomaticSize = Enum.AutomaticSize.Y
	tpContainer.BackgroundTransparency = 1
	local tpLayout = Instance.new("UIListLayout", tpContainer)
	tpLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tpLayout.Padding = UDim.new(0,5)

	local activeTpBtns = {}

	local function refreshTeleportButtons()
		for _, b in ipairs(activeTpBtns) do
			b:Destroy()
		end

		activeTpBtns = {}
		local places = App.Teleport_Coordinats[currentTeleportTeam]
		if places then
			for place, pos in pairs(places) do
				if place ~= "Safezone" then
					local btn = Instance.new("TextButton", tpContainer)
					btn.Size = UDim2.new(1,0,0,30)
					btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
					btn.TextColor3 = Color3.fromRGB(235,235,235)
					btn.Font = Enum.Font.Gotham
					btn.TextSize = 13
					btn.Text = place
					Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)
					
					btn.MouseButton1Click:Connect(function()
						App.Features.Teleport.To(pos, place, currentTeleportTeam)
					end)
					table.insert(activeTpBtns, btn)
				end
			end
		end
		
		local flagLabel = Instance.new("TextLabel", tpContainer)
		flagLabel.Size = UDim2.new(1,0,0,20)
		flagLabel.BackgroundTransparency = 1
		flagLabel.Font = Enum.Font.Gotham
		flagLabel.TextSize = 12
		flagLabel.TextColor3 = Color3.fromRGB(170,170,170)
		flagLabel.Text = "Flag"
		table.insert(activeTpBtns, flagLabel)

		for name, pos in pairs(App.Teleport_Coordinats["Flag"]) do
			local btn = Instance.new("TextButton", tpContainer)
			btn.Size = UDim2.new(1,0,0,30)
			btn.BackgroundColor3 = Color3.fromRGB(55,55,55)
			btn.TextColor3 = Color3.fromRGB(240,240,240)
			btn.Font = Enum.Font.Gotham
			btn.TextSize = 13
			btn.Text = name
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)
			
			btn.MouseButton1Click:Connect(function()
				App.Features.Teleport.To(pos, name, "Flag")
			end)
			table.insert(activeTpBtns, btn)
		end
	end

	btnPrev.MouseButton1Click:Connect(function()
		currentTeamIndex = currentTeamIndex - 1
		if currentTeamIndex < 1 then
			currentTeamIndex = #teamKeys
		end
		currentTeleportTeam = teamKeys[currentTeamIndex]
		teamLabel.Text = "Team: " .. currentTeleportTeam
		refreshTeleportButtons()
	end)

	btnNext.MouseButton1Click:Connect(function()
		currentTeamIndex = currentTeamIndex + 1
		if currentTeamIndex > #teamKeys then
			currentTeamIndex = 1
		end
		currentTeleportTeam = teamKeys[currentTeamIndex]
		teamLabel.Text = "Team: " .. currentTeleportTeam
		refreshTeleportButtons()
	end)
	refreshTeleportButtons()

	App.UI.CreateButton("Quick Leave Game", App.Features.QuickLeave, "(L)")
	App.UI.CreateToggle("Aura+Bring+Ghost", "BrutalMode", App.Features.BrutalMode, "(M)")
	App.UI.CreateButton("Fast Loadout", App.Features.GetRemoteTool, "(T)")
    App.UI.CreateButton("DROP ALL TOOLS", App.Features.DropAllTools, "(G)")
end


UIS.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	
	if input.KeyCode == App.Hotkeys.MainFrame then
		if App.UI.ToggleMainFrame then
			App.UI.ToggleMainFrame()
		end
		return
	end
	
	local keyName = input.KeyCode.Name
	local toggleFunc = App.Hotkeys["TOGGLE_"..keyName]
	if toggleFunc and type(toggleFunc) == "function" then
		toggleFunc()
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if App.State.Fly and App.Features.Fly and App.Features.Fly.Update then
		App.Features.Fly.Update(dt)
	end
end)

RunService.Heartbeat:Connect(function(dt)
	if App.State.WalkSpeed and App.Features.WalkSpeed and App.Features.WalkSpeed.Update then
		App.Features.WalkSpeed.Update(dt)
	end
	
	if App.State.AuraKill and App.Features.AuraKill and App.Features.AuraKill.Update then
		App.Features.AuraKill.Update(dt)
	end

    if App.State.Bring and App.Features.Bring and App.Features.Bring.Update then
		App.Features.Bring.Update(dt)
	end

	if App.Features.Teleport and App.Features.Teleport.Update then
		App.Features.Teleport.Update(dt)
	end
end)

App.UI.Init()