local p = game:GetService("Players").LocalPlayer
local pg = p:WaitForChild("PlayerGui")
if pg:FindFirstChild("UltimateUI") then pg.UltimateUI:Destroy() end

local sg = Instance.new("ScreenGui", pg)
sg.Name, sg.IgnoreGuiInset, sg.ResetOnSpawn = "UltimateUI", true, false

-- 主窗口（高度缩小，去除多余空白）
local f = Instance.new("Frame", sg)
f.Size, f.Position, f.BackgroundColor3, f.Active, f.Draggable = UDim2.new(0,200,0,120), UDim2.new(0.5,-100,0.5,-60), Color3.fromRGB(25,25,30), true, true
Instance.new("UICorner", f).CornerRadius = UDim.new(0,6)

-- 关闭按钮 (X)
local c = Instance.new("TextButton", f)
c.Size, c.Position, c.BackgroundColor3, c.Text, c.TextColor3 = UDim2.new(0,24,0,24), UDim2.new(1,-28,0,4), Color3.fromRGB(200,50,50), "X", Color3.new(1,1,1)
Instance.new("UICorner", c).CornerRadius = UDim.new(0,4)
c.MouseButton1Click:Connect(function() sg:Destroy() end)

-- 最小化按钮 (-)
local m = Instance.new("TextButton", f)
m.Size, m.Position, m.BackgroundColor3, m.Text, m.TextColor3 = UDim2.new(0,24,0,24), UDim2.new(1,-56,0,4), Color3.fromRGB(80,80,80), "-", Color3.new(1,1,1)
Instance.new("UICorner", m).CornerRadius = UDim.new(0,4)

-- 密码输入框
local box = Instance.new("TextBox", f)
box.Size, box.Position, box.BackgroundColor3, box.TextColor3, box.PlaceholderText, box.Text = UDim2.new(1,-20,0,28), UDim2.new(0,10,0,36), Color3.fromRGB(40,40,45), Color3.new(1,1,1), "在此输入密码...", ""
Instance.new("UICorner", box).CornerRadius = UDim.new(0,4)
box.Font = Enum.Font.GothamBold
box.TextSize = 14

-- 解锁按钮
local unlockBtn = Instance.new("TextButton", f)
unlockBtn.Size, unlockBtn.Position, unlockBtn.BackgroundColor3, unlockBtn.Text, unlockBtn.TextColor3, unlockBtn.Font = UDim2.new(1,-20,0,28), UDim2.new(0,10,0,72), Color3.fromRGB(0,150,255), "解锁脚本", Color3.new(1,1,1), Enum.Font.GothamBold
Instance.new("UICorner", unlockBtn).CornerRadius = UDim.new(0,4)
unlockBtn.TextSize = 14

-- 功能按钮们（默认隐藏）
local function mkBtn(txt, y)
    local b = Instance.new("TextButton", f)
    b.Size, b.Position, b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize, b.Visible = UDim2.new(1,-20,0,28), UDim2.new(0,10,0,y), Color3.fromRGB(40,40,45), txt, Color3.new(1,1,1), Enum.Font.GothamBold, 12, false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,4)
    return b
end

local t1, t2, t3 = mkBtn("开启 自动搜刮弩/镖", 36), mkBtn("开启 怪物/钥匙透视", 70), mkBtn("开启 无限放地雷", 104)

-- 🚀 解锁逻辑
local isUnlocked = false
local isMinimized = false

unlockBtn.MouseButton1Click:Connect(function()
    if box.Text == "159357" then
        isUnlocked = true
        box.Visible = false
        unlockBtn.Visible = false
        t1.Visible = true; t2.Visible = true; t3.Visible = true
        -- 解锁后调整窗口高度（放得下3个按钮）
        f.Size = UDim2.new(0,200,0,145)
    else
        box.Text = "密码错误！"
        box.TextColor3 = Color3.fromRGB(255,50,50)
        task.wait(1)
        box.Text = ""
        box.TextColor3 = Color3.new(1,1,1)
    end
end)

-- 最小化逻辑
m.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        box.Visible = false
        unlockBtn.Visible = false
        t1.Visible = false; t2.Visible = false; t3.Visible = false
        f.Size = UDim2.new(0,200,0,32)
    else
        if isUnlocked then
            t1.Visible = true; t2.Visible = true; t3.Visible = true
            f.Size = UDim2.new(0,200,0,145)
        else
            box.Visible = true
            unlockBtn.Visible = true
            f.Size = UDim2.new(0,200,0,120)
        end
    end
end)

local onLoot = false
local onESP = false
local onTrap = false

t1.MouseButton1Click:Connect(function()
    onLoot = not onLoot
    t1.Text = onLoot and "自动搜刮中..." or "开启 自动搜刮弩/镖"
    t1.BackgroundColor3 = onLoot and Color3.fromRGB(180,50,50) or Color3.fromRGB(40,40,45)
end)

t2.MouseButton1Click:Connect(function()
    onESP = not onESP
    t2.Text = onESP and "透视已开启" or "开启 怪物/钥匙透视"
    t2.BackgroundColor3 = onESP and Color3.fromRGB(180,50,50) or Color3.fromRGB(40,40,45)
    if not onESP then
        for _, v in pairs(game.Workspace:GetDescendants()) do
            if v:IsA("Highlight") and v.Name == "MonsterESP" then v:Destroy() end
        end
    end
end)

t3.MouseButton1Click:Connect(function()
    onTrap = not onTrap
    t3.Text = onTrap and "地雷运行中..." or "开启 无限放地雷"
    t3.BackgroundColor3 = onTrap and Color3.fromRGB(180,50,50) or Color3.fromRGB(40,40,45)
end)

-- ============================================================
-- 核心主循环
-- ============================================================
task.spawn(function()
    while sg.Parent do
        if isUnlocked and not isMinimized then
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local bp = p:FindFirstChild("Backpack")
            
            if onLoot and char then 
                for _, v in pairs(game.Workspace:GetDescendants()) do
                    local name = v.Name:lower()
                    if name:find("crossbow") or name:find("xbow") or name:find("弩") then
                        local prompt = v:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt then pcall(function() fireproximityprompt(prompt) end) end
                        local interact = v:FindFirstChild("InteractRemote", true)
                        if interact and interact:IsA("RemoteEvent") then pcall(function() interact:FireServer(p) end) end
                        if v:IsA("Tool") and v.Parent ~= char and bp and not bp:FindFirstChild("Crossbow") and not char:FindFirstChild("Crossbow") then pcall(function() v.Parent = bp end) end
                    end
                    if v.Name == "InteractRemote" and v.Parent and v.Parent.Parent and v.Parent.Parent.Name == "Ammo" then
                        pcall(function() v:FireServer(p) end)
                    end
                end
                local crossbow = char:FindFirstChild("Crossbow")
                if crossbow and crossbow:FindFirstChild("Loaded") then pcall(function() crossbow.Loaded:FireServer() end) end
            end
            
            if onESP and hum and hum.Health > 0 then
                for _, v in pairs(game.Workspace:GetDescendants()) do
                    local name = v.Name:lower()
                    if name:find("granny") or name:find("grandma") or name:find("奶奶") or name:find("spider") or name:find("蜘蛛") or name:find("monster") or name:find("npc") or name:find("key") or name:find("钥匙") then
                        if (v:IsA("Model") or v:IsA("BasePart")) and not v:FindFirstChild("MonsterESP") then
                            local mHum = v:FindFirstChildOfClass("Humanoid")
                            if not mHum or mHum.Health > 0 then
                                local hl = Instance.new("Highlight")
                                hl.Name = "MonsterESP"
                                hl.Adornee = v
                                if name:find("key") or name:find("钥匙") then
                                    hl.FillColor = Color3.fromRGB(255, 215, 0) 
                                else
                                    hl.FillColor = Color3.fromRGB(255, 0, 0) 
                                end
                                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                                hl.FillTransparency = 0.5 
                                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop 
                                hl.Parent = v
                            end
                        end
                    end
                end
            end
            
            if onTrap and char and bp then
                local GeneralItems = game.Workspace:FindFirstChild("General Items")
                if GeneralItems then
                    local freezeTrap = GeneralItems:FindFirstChild("FreezeTrap")
                    local hasTrap = bp:FindFirstChild("FreezeTrap") or char:FindFirstChild("FreezeTrap")
                    if not hasTrap then
                        local interact = freezeTrap and freezeTrap:FindFirstChild("InteractRemote", true)
                        if interact then pcall(function() interact:FireServer(p) end) end
                    end
                    local heldTrap = char:FindFirstChild("FreezeTrap")
                    if heldTrap and not heldTrap:FindFirstChild("Hacked") then
                        local tag = Instance.new("BoolValue")
                        tag.Name = "Hacked"
                        tag.Parent = heldTrap
                        heldTrap.AncestryChanged:Connect(function(child, parent)
                            if parent == workspace then
                                local fakeTrap = heldTrap:Clone()
                                fakeTrap.Parent = workspace
                                fakeTrap.Name = "FreezeTrap_Fake"
                                fakeTrap.Anchored = true
                                for _, v in pairs(fakeTrap:GetDescendants()) do
                                    if v:IsA("Script") or v:IsA("LocalScript") then v:Destroy() end
                                end
                                task.spawn(function()
                                    task.wait(0.3)
                                    local interact = freezeTrap and freezeTrap:FindFirstChild("InteractRemote", true)
                                    if interact then pcall(function() interact:FireServer(p) end) end
                                end)
                            end
                        end)
                    end
                end
            end
        end
        task.wait(0.3)
    end
end)
