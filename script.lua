local CORRECT_KEY = "217"
local SAVE_FILE = "Delta_R_S_Save.txt"
local coreGui = game:GetService("CoreGui")
local userInput = game:GetService("UserInputService")
local localPlayer = game:GetService("Players").LocalPlayer

-- 重複防止（古いUIを削除）
if coreGui:FindFirstChild("FinalRespawnGui") then
coreGui.FinalRespawnGui:Destroy()
end

-- ベースとなる画面の作成
local sg = Instance.new("ScreenGui")
sg.Name = "FinalRespawnGui"
sg.Parent = coreGui

-- --- 安定版ドラッグ機能 ---
local function makeDraggable(frame)
local dragging, dragStart, startPos
frame.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true
dragStart = input.Position
startPos = frame.Position
end
end)
userInput.InputChanged:Connect(function(input)
if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
local delta = input.Position - dragStart
frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end
end)
frame.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = false
end
end)
end

-- --- 四角いボタン作成関数（黒枠付き） ---
local function createBtn(text, yPos, bgColor, clickAction)
local b = Instance.new("TextButton")
b.Size = UDim2.new(0, 120, 0, 40)
b.Position = UDim2.new(0.1, 0, yPos, 0)
b.BackgroundColor3 = bgColor
b.Text = text
b.TextColor3 = Color3.new(1, 1, 1)
b.Font = Enum.Font.GothamBold
b.TextSize = 16
b.BorderSizePixel = 2            -- 枠線の太さ
b.BorderColor3 = Color3.new(0,0,0) -- ★外側の黒い枠線
b.Visible = false
b.Parent = sg

b.MouseButton1Click:Connect(clickAction)  
makeDraggable(b)  
return b

end

-- メインボタンの登録（ダブルタップ判定付き）
local lastR = 0
local rBtn = createBtn("RSPON", 0.2, Color3.fromRGB(50, 50, 50), function()
if tick() - lastR < 0.4 then
if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") then
localPlayer.Character.Humanoid.Health = 0
end
else
lastR = tick()
end
end)

local lastK = 0
local lBtn = createBtn("KICK", 0.26, Color3.fromRGB(140, 30, 30), function()
if tick() - lastK < 0.4 then
game:Shutdown()
else
lastK = tick()
end
end)

-- --- キー認証画面の作成 ---
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 200, 0, 100)
mainFrame.Position = UDim2.new(0.4, 0, 0.4, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.new(0, 0, 0) -- 黒い外枠
mainFrame.Visible = false
mainFrame.Parent = sg
makeDraggable(mainFrame)

local textBox = Instance.new("TextBox")
textBox.Size = UDim2.new(0, 160, 0, 30)
textBox.Position = UDim2.new(0.1, 0, 0.15, 0)
textBox.PlaceholderText = "KEY: 217"
textBox.Text = ""
textBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
textBox.TextColor3 = Color3.new(1, 1, 1)
textBox.BorderSizePixel = 0
textBox.Parent = mainFrame

local submitBtn = Instance.new("TextButton")
submitBtn.Size = UDim2.new(0, 80, 0, 30)
submitBtn.Position = UDim2.new(0.3, 0, 0.55, 0)
submitBtn.Text = "認証"
submitBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
submitBtn.TextColor3 = Color3.new(1, 1, 1)
submitBtn.BorderSizePixel = 1
submitBtn.BorderColor3 = Color3.new(0, 0, 0)
submitBtn.Parent = mainFrame

-- 画面を開く処理
local function openMenu()
mainFrame.Visible = false
rBtn.Visible = true
lBtn.Visible = true
end

-- 認証ボタンのイベント
submitBtn.MouseButton1Click:Connect(function()
if textBox.Text == CORRECT_KEY then
if writefile then
pcall(function() writefile(SAVE_FILE, CORRECT_KEY) end)
end
openMenu()
end
end)

-- 自動ログインチェックと初期表示
local hasSaved = false
if readfile then
local ok, content = pcall(function() return readfile(SAVE_FILE) end)
if ok and content == CORRECT_KEY then
hasSaved = true
end
end

if hasSaved then
openMenu()
else
mainFrame.Visible = true
end
