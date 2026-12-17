local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- ตั้งค่าเปิด/ปิด และระยะเวลาหน่วงต่อรอบ (วินาที) สำหรับรับเควส
getgenv().AutoQuest_ExperienceIsPower = true
local clickDelay = 1.5

-- ==========================================
-- 1. ลูปรัวกดรับเควส Experience Is Power
-- ==========================================
local function getExperienceClickDetector()
	local questModel = Workspace:FindFirstChild("Experience Is Power")
	if not questModel then return nil end

	local clickPart = questModel:FindFirstChild("ClickPart")
	if not clickPart then return nil end

	return clickPart:FindFirstChildOfClass("ClickDetector")
end

task.spawn(function()
	while task.wait(clickDelay) do
		if not getgenv().AutoQuest_ExperienceIsPower then continue end
		if type(fireclickdetector) ~= "function" then
			warn("[AutoQuest] Executor ไม่รองรับ fireclickdetector")
			break
		end

		local detector = getExperienceClickDetector()
		if detector then
			pcall(function()
				fireclickdetector(detector, 100)
			end)
		end
	end
end)

-- ==========================================
-- 2. ฟังก์ชันวาร์ปทีละครั้งตามจุดที่เลือก
-- ==========================================
local TeleportCoords = {
	fuse = Vector3.new(1587, 951, -1466),
	kira = Vector3.new(1106, 875, -1092),
	quest = Vector3.new(1895, 875, -214),
	ultimate_dummy = Vector3.new(833, 1031, -1228)
}

local function getExperienceQuestCFrame()
	local questModel = Workspace:FindFirstChild("Experience Is Power")
	if not questModel then return nil end

	local clickPart = questModel:FindFirstChild("ClickPart")
	if clickPart and clickPart:IsA("BasePart") then
		return clickPart.CFrame * CFrame.new(0, 2, 0)
	end
	return nil
end

getgenv().TP = function(targetName)
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return false end

	local key = tostring(targetName):lower()
	local targetCF = nil

	if key == "exp_quest" or key == "experience" then
		targetCF = getExperienceQuestCFrame()
	elseif TeleportCoords[key] then
		targetCF = CFrame.new(TeleportCoords[key] + Vector3.new(0, 2, 0))
	end

	if targetCF then
		root.CFrame = targetCF
		return true
	end
	return false
end

-- ==========================================
-- 3. GUI ปุ่มกดวาร์ปทีละครั้ง (ย่อ/ขยายได้)
-- ==========================================
local UI_Parent = (pcall(function() return CoreGui.Name end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")
if UI_Parent:FindFirstChild("QuickTP_GUI") then
	UI_Parent.QuickTP_GUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "QuickTP_GUI"
ScreenGui.Parent = UI_Parent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 180, 0, 225)
MainFrame.Position = UDim2.new(0, 20, 0.5, -110)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 6)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 30)
TopBar.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 6)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -36, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Text = "📍 Quick TP"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 24, 0, 24)
MinBtn.Position = UDim2.new(1, -27, 0, 3)
MinBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Text = "-"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 4)

local isMinimized = false
MinBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		MainFrame:TweenSize(UDim2.new(0, 180, 0, 30), "Out", "Quad", 0.15, true)
		MinBtn.Text = "+"
	else
		MainFrame:TweenSize(UDim2.new(0, 180, 0, 225), "Out", "Quad", 0.15, true)
		MinBtn.Text = "-"
	end
end)

local ListHolder = Instance.new("Frame")
ListHolder.Size = UDim2.new(1, -12, 1, -38)
ListHolder.Position = UDim2.new(0, 6, 0, 34)
ListHolder.BackgroundTransparency = 1
ListHolder.Parent = MainFrame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 4)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = ListHolder

local Buttons = {
	{ label = "Fuse", key = "fuse" },
	{ label = "Kira", key = "kira" },
	{ label = "Quest", key = "quest" },
	{ label = "Exp Quest (ClickPart)", key = "exp_quest" },
	{ label = "Ultimate Dummy", key = "ultimate_dummy" }
}

for i, info in ipairs(Buttons) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.LayoutOrder = i
	btn.BackgroundColor3 = Color3.fromRGB(42, 42, 50)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = "TP: " .. info.label
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 11
	btn.Parent = ListHolder
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

	btn.MouseButton1Click:Connect(function()
		getgenv().TP(info.key)
	end)
end
