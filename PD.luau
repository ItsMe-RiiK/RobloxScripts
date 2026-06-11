if not game:IsLoaded() then
	game.Loaded:Wait()
end

local queue_on_teleport = queue_on_teleport
if queue_on_teleport then
	queue_on_teleport([[
		loadstring(game:HttpGet("https://raw.githubusercontent.com/ItsMe-RiiK/RobloxScripts/refs/heads/main/PD.luau"))()
	]])
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local App = {
	State = {
		AntiAFK = false,
		AutoChat = false,
	},

	Config = {
		ChatInterval = 210, -- Detik
		ChatMessage = "Hello, i just released my game. Raising for ad credits rn", -- Default chat message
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

-- FEATURES
App.Features.AntiAFK = {
	Enable = function()
		App.AddConnection("AntiAFK_Event", LocalPlayer.Idled:Connect(function()
			if App.State.AntiAFK then
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new(0, 0))
				print("Anti AFK Activated")
			end
		end))
	end,
	
	Disable = function()
		if App.Connections["AntiAFK_Event"] then
			App.Connections["AntiAFK_Event"]:Disconnect()
		end
	end
}

App.Features.AutoChat = {
	ActiveThread = nil,
	
	Enable = function()
		if App.Features.AutoChat.ActiveThread then
			task.cancel(App.Features.AutoChat.ActiveThread)
		end
		
		App.Features.AutoChat.ActiveThread = task.spawn(function()
			while App.State.AutoChat do
				local msg = App.Config.ChatMessage
				if msg and msg ~= "" then
					pcall(function()
						game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(msg, "All")
					end)
					
					pcall(function()
						game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync(msg)
					end)
				end
				task.wait(App.Config.ChatInterval)
			end
		end)
	end,
	
	Disable = function()
		if App.Features.AutoChat.ActiveThread then
			task.cancel(App.Features.AutoChat.ActiveThread)
			App.Features.AutoChat.ActiveThread = nil
		end
	end
}

-- UI
App.UI.Init = function()
	pcall(function()
		local old = PlayerGui:FindFirstChild("PDUI")
		if old then
			old:Destroy()
		end
	end)

	local MainScreenGui = Instance.new("ScreenGui")
	MainScreenGui.Name = "PDUI"
	MainScreenGui.DisplayOrder = 9999
	MainScreenGui.ResetOnSpawn = false
	MainScreenGui.Parent = PlayerGui

	local MainFrame = Instance.new("Frame", MainScreenGui)
	MainFrame.Name = "MainFrame"
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.Size = UDim2.new(0, 250, 0, 300)
	MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	MainFrame.BackgroundColor3 = Color3.fromRGB(28,28,30)
	MainFrame.BorderSizePixel = 0
	Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0,10)
	
	App.UI.MainFrame = MainFrame

	local OpenBtn = Instance.new("TextButton", MainScreenGui)
	OpenBtn.Name = "OpenUIBtn"
	OpenBtn.Size = UDim2.new(0, 45, 0, 45)
	OpenBtn.Position = UDim2.new(1, -55, 0, 2)
	OpenBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
	OpenBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
	OpenBtn.Font = Enum.Font.GothamBold
	OpenBtn.TextSize = 22
	OpenBtn.Text = "âï¸"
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
	DragHandle.Text = "â¡"

	local TitleLabel = Instance.new("TextLabel", TitleBar)
	TitleLabel.Size = UDim2.new(1,-110,1,0)
	TitleLabel.Position = UDim2.new(0.12,0,0,0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Font = Enum.Font.GothamBold
	TitleLabel.TextSize = 14
	TitleLabel.TextColor3 = Color3.fromRGB(245,245,245)
	TitleLabel.Text = "PDUI"
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

	local MinBtn = Instance.new("TextButton", TitleBar)
	MinBtn.Size = UDim2.new(0,36,0,28)
	MinBtn.Position = UDim2.new(1,-42,0,4)
	MinBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
	MinBtn.Font = Enum.Font.GothamBold
	MinBtn.TextSize = 18
	MinBtn.TextColor3 = Color3.fromRGB(240,240,240)
	MinBtn.Text = "-"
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

	local dragging, dragInput, dragStart, startPos
	TitleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position
			
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	
	UIS.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	
	RunService.RenderStepped:Connect(function()
		if dragging and dragInput then
			local delta = dragInput.Position - dragStart
			MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	App.UI.CreateSeparator = function(text)
		local lab = Instance.new("TextLabel", App.UI.Content)
		lab.Size = UDim2.new(1,0,0,25)
		lab.BackgroundTransparency = 1
		lab.Font = Enum.Font.Gotham
		lab.TextSize = 12
		lab.TextColor3 = Color3.fromRGB(170,170,170)
		lab.Text = "âââ " .. (text or "") .. " âââ"
		lab.TextXAlignment = Enum.TextXAlignment.Center
		return lab
	end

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
		box.ClearTextOnFocus = false
		Instance.new("UICorner", box).CornerRadius = UDim.new(0,6)
		
		box.FocusLost:Connect(function()
			if callback then
				callback(box.Text)
			end
		end)
		return box
	end

	App.UI.CreateSeparator("General Settings")
	App.UI.CreateToggle("Anti AFK", "AntiAFK", App.Features.AntiAFK, "(F1)")

	App.UI.CreateSeparator("Auto Chat Settings")
	App.UI.CreateTextBox("Chat Message", App.Config.ChatMessage, function(text)
		App.Config.ChatMessage = text
	end)
	
	App.UI.CreateTextBox("Interval (Seconds)", App.Config.ChatInterval, function(text)
		local val = tonumber(text)
		if val then
			App.Config.ChatInterval = val 
		end
	end)

	App.UI.CreateToggle("Auto Chat", "AutoChat", App.Features.AutoChat, "(F2)")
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

App.UI.Init()