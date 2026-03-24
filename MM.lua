local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local VirtualUser = game:GetService("VirtualUser")

_G.AutoFarm = false
_G.NoTraffic = false

LocalPlayer.Idled:Connect(function()
	VirtualUser:CaptureController()
	VirtualUser:ClickButton2(Vector2.new())
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.CoreGui

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 250, 0, 180)
Frame.Position = UDim2.new(0.5, -125, 0.1, 0)
Frame.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
Frame.BorderColor3 = Color3.fromRGB(0, 255, 0)
Frame.BorderSizePixel = 2
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local GlowEffect = Instance.new("ImageLabel")
GlowEffect.Size = UDim2.new(1, 30, 1, 30)
GlowEffect.Position = UDim2.new(0, -15, 0, -15)
GlowEffect.BackgroundTransparency = 1
GlowEffect.Image = "rbxasset://textures/ui/Glow.png"
GlowEffect.ImageColor3 = Color3.fromRGB(0, 255, 0)
GlowEffect.ImageTransparency = 0.7
GlowEffect.ScaleType = Enum.ScaleType.Slice
GlowEffect.SliceCenter = Rect.new(12, 12, 12, 12)
GlowEffect.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
Title.BorderSizePixel = 0
Title.Text = "[ GEAR FARM ]"
Title.TextColor3 = Color3.fromRGB(0, 255, 0)
Title.Font = Enum.Font.Code
Title.TextSize = 16
Title.Parent = Frame

local TitleBorder = Instance.new("Frame")
TitleBorder.Size = UDim2.new(1, 0, 0, 2)
TitleBorder.Position = UDim2.new(0, 0, 1, 0)
TitleBorder.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
TitleBorder.BorderSizePixel = 0
TitleBorder.Parent = Title

local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(1, -20, 0, 20)
StatusText.Position = UDim2.new(0, 10, 0, 45)
StatusText.BackgroundTransparency = 1
StatusText.Text = "> STATUS: IDLE"
StatusText.TextColor3 = Color3.fromRGB(255, 50, 50)
StatusText.Font = Enum.Font.Code
StatusText.TextSize = 12
StatusText.TextXAlignment = Enum.TextXAlignment.Left
StatusText.Parent = Frame

local Button = Instance.new("TextButton")
Button.Size = UDim2.new(1, -30, 0, 40)
Button.Position = UDim2.new(0, 15, 0, 75)
Button.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Button.BorderColor3 = Color3.fromRGB(0, 255, 0)
Button.BorderSizePixel = 1
Button.Text = "[ START ]"
Button.TextColor3 = Color3.fromRGB(0, 255, 0)
Button.Font = Enum.Font.Code
Button.TextSize = 14
Button.Parent = Frame

local TrafficButton = Instance.new("TextButton")
TrafficButton.Size = UDim2.new(1, -30, 0, 35)
TrafficButton.Position = UDim2.new(0, 15, 0, 128)
TrafficButton.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
TrafficButton.BorderColor3 = Color3.fromRGB(0, 255, 0)
TrafficButton.BorderSizePixel = 1
TrafficButton.Text = "[ TRAFFIC: ON ]"
TrafficButton.TextColor3 = Color3.fromRGB(0, 255, 0)
TrafficButton.Font = Enum.Font.Code
TrafficButton.TextSize = 13
TrafficButton.Parent = Frame

local trafficConnection: RBXScriptConnection? = nil

local TRAFFIC_KEYWORDS = {
	"car", "truck", "vehicle", "traffic", "sedan", "bus",
	"taxi", "police", "van", "suv", "pickup", "npc"
}

local function isTrafficModel(model: Instance): boolean
	for _, player in Players:GetPlayers() do
		if player.Character == model then
			return false
		end
		local char = player.Character
		if char then
			for _, seat in model:GetDescendants() do
				if (seat:IsA("VehicleSeat") or seat:IsA("Seat")) and seat.Occupant then
					if seat.Occupant.Parent == char then
						return false
					end
				end
			end
		end
	end
	local name = model.Name:lower()
	for _, keyword in TRAFFIC_KEYWORDS do
		if name:find(keyword) then
			return true
		end
	end
	if model:IsA("Model") then
		for _, child in model:GetDescendants() do
			if child:IsA("VehicleSeat") or child:IsA("Vehicle") then
				local charCheck = model:FindFirstChildOfClass("Humanoid")
				if not charCheck then
					return true
				end
			end
		end
	end
	return false
end

local function hideTrafficModel(model: Instance)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.Transparency = 1
		end
		if part:IsA("Decal") or part:IsA("Texture") then
			(part :: Decal).Transparency = 1
		end
	end
end

local function showTrafficModel(model: Instance)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide = true
			part.Transparency = 0
		end
		if part:IsA("Decal") or part:IsA("Texture") then
			(part :: Decal).Transparency = 0
		end
	end
end

local function applyNoTrafficToAll()
	for _, obj in workspace:GetDescendants() do
		if obj:IsA("Model") and isTrafficModel(obj) then
			hideTrafficModel(obj)
		end
	end
end

local function revertTrafficAll()
	for _, obj in workspace:GetDescendants() do
		if obj:IsA("Model") and isTrafficModel(obj) then
			showTrafficModel(obj)
		end
	end
end

local function startNoTraffic()
	applyNoTrafficToAll()
	trafficConnection = workspace.DescendantAdded:Connect(function(obj)
		if not _G.NoTraffic then return end
		task.wait()
		if obj:IsA("Model") and isTrafficModel(obj) then
			hideTrafficModel(obj)
		end
	end)
end

local function stopNoTraffic()
	if trafficConnection then
		trafficConnection:Disconnect()
		trafficConnection = nil
	end
	revertTrafficAll()
end

Button.MouseEnter:Connect(function()
	TweenService:Create(Button, TweenInfo.new(0.2), {
		BackgroundColor3 = Color3.fromRGB(0, 255, 0),
		TextColor3 = Color3.fromRGB(0, 0, 0)
	}):Play()
end)

Button.MouseLeave:Connect(function()
	if not _G.AutoFarm then
		TweenService:Create(Button, TweenInfo.new(0.2), {
			BackgroundColor3 = Color3.fromRGB(15, 15, 15),
			TextColor3 = Color3.fromRGB(0, 255, 0)
		}):Play()
	end
end)

Button.MouseButton1Click:Connect(function()
	_G.AutoFarm = not _G.AutoFarm
	if _G.AutoFarm then
		Button.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
		Button.TextColor3 = Color3.fromRGB(0, 0, 0)
		Button.Text = "[ FARMING ]"
		StatusText.Text = "> STATUS: ACTIVE"
		StatusText.TextColor3 = Color3.fromRGB(0, 255, 0)
	else
		Button.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
		Button.TextColor3 = Color3.fromRGB(0, 255, 0)
		Button.Text = "[ START ]"
		StatusText.Text = "> STATUS: IDLE"
		StatusText.TextColor3 = Color3.fromRGB(255, 50, 50)
	end
end)

TrafficButton.MouseButton1Click:Connect(function()
	_G.NoTraffic = not _G.NoTraffic
	if _G.NoTraffic then
		TrafficButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
		TrafficButton.TextColor3 = Color3.fromRGB(0, 0, 0)
		TrafficButton.Text = "[ TRAFFIC: OFF ]"
		startNoTraffic()
	else
		TrafficButton.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
		TrafficButton.TextColor3 = Color3.fromRGB(0, 255, 0)
		TrafficButton.Text = "[ TRAFFIC: ON ]"
		stopNoTraffic()
	end
end)

local lastWheelieTime = 0
local xPos = 0

RunService.Heartbeat:Connect(function()
	if _G.AutoFarm then
		local char = LocalPlayer.Character
		if char then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp then
				xPos = xPos + 3
				if xPos > 400 then xPos = -400 end

				hrp.CFrame = CFrame.new(xPos, 250, 0) * CFrame.Angles(0, math.rad(90), 0)
				hrp.AssemblyLinearVelocity = Vector3.new(165, 0, 0)
				hrp.AssemblyAngularVelocity = Vector3.zero

				for _, part in pairs(char:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CanCollide = false
					end
				end

				for _, v in pairs(char:GetDescendants()) do
					if v:IsA("VehicleSeat") then
						v.ThrottleFloat = 1
						v.SteerFloat = 0
						if tick() - lastWheelieTime > 2 then
							game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode.Space, false, game)
							wait(0.1)
							game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode.Space, false, game)
							lastWheelieTime = tick()
						end
					end
				end
			end
		end
	end
end)

UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Insert then
		Frame.Visible = not Frame.Visible
	end
end)
