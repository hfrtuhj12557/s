local p = game:GetService("Players").LocalPlayer
local pg = p:WaitForChild("PlayerGui")
if pg:FindFirstChild("UltimateUI") then pg.UltimateUI:Destroy() end

local sg = Instance.new("ScreenGui", pg)
sg.Name, sg.IgnoreGuiInset, sg.ResetOnSpawn = "UltimateUI", true, false

local f = Instance.new("Frame", sg)
f.Size, f.Position, f.BackgroundColor3, f.Active, f.Draggable = UDim2.new(0,200,0,140), UDim2.new(0.5,-100,0.5,-70), Color3.fromRGB(25,25,30), true, true
Instance.new("UICorner", f).CornerRadius = UDim.new(0,6)

local c = Instance.new("TextButton", f)
c.Size, c.Position, c.BackgroundColor3, c.Text, c.TextColor3 = UDim2.new(0,24,0,24), UDim2.new(1,-28,0,4), Color3.fromRGB(200,50,50), "X", Color3.new(1,1,1)
Instance.new("UICorner", c).CornerRadius = UDim.new(0,4)

local m = Instance.new("TextButton", f)
m.Size, m.Position, m.BackgroundColor3, m.Text, m.TextColor3 = UDim2.new(0,24,0,24), UDim2.new(1,-56,0,4), Color3.fromRGB(80,80,80), "-", Color3.new(1,1,1)
Instance.new("UICorner", m).CornerRadius = UDim.new(0,4)

local t1 = Instance.new("TextButton", f)
t1.Size, t1.Position, t1.BackgroundColor3, t1.Text, t1.TextColor3, t1.Font = UDim2.new(1,-20,0,28), UDim2.new(0,10,0,35), Color3.fromRGB(40,40,45), "开启 自动搜刮弩/镖", Color3.new(1,1,1), Enum.Font.GothamBold
t1.TextSize = 12
Instance.new("UICorner", t1).CornerRadius = UDim.new(0,4)

local t2 = Instance.new("TextButton", f)
t2.Size, t2.Position, t2.BackgroundColor3, t2.Text, t2.TextColor3, t2.Font = UDim2.new(1,-20,0,28), UDim2.new(0,10,0,67), Color3.fromRGB(40,40,45), "开启 怪物透视", Color3.new(1,1,1), Enum.Font.GothamBold
t2.TextSize = 12
Instance.new("UICorner", t2).CornerRadius = UDim.new(0,4)

local t3 = Instance.new("TextButton", f)
t3.Size, t3.Position, t3.BackgroundColor3, t3.Text, t3.TextColor3, t3.Font = UDim2.new(1,-20,0,28), UDim2.new(0,10,0,99), Color3.fromRGB(40,40,45), "开启 无限放地雷", Color3.new(1,1,1), Enum.Font.GothamBold
t3.TextSize = 12
Instance.new("UICorner", t3).CornerRadius = UDim.new(0,4)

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
    t2.Text = onESP and "透视已开启" or "开启 怪物透视"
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

c.MouseButton1Click:Connect(function() sg:Destroy() end)
m.MouseButton1Click:Connect(function() 
    t1.Visible = not t1.Visible; t2.Visible = not t2.Visible; t3.Visible = not t3.Visible
    f.Size = t1.Visible and UDim2.new(0,200,0,140) or UDim2.new(0,200,0,32) 
end)

-- ==========================================
-- 🚀 核心主循环 (彻底解决冲突)
-- ==========================================
task.spawn(function()
    while sg.Parent do
        local char = p.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local bp = p:FindFirstChild("Backpack")
        
        -- 【第一优先级】 1. 搜刮弩弓/飞镖 (修复了判定)
        if onLoot and char then 
            for _, v in pairs(game.Workspace:GetDescendants()) do
                local name = v.Name:lower()
                -- 搜刮弩弓
                if name:find("crossbow") or name:find("xbow") or name:find("弩") then
                    -- A: 如果有 ProximityPrompt 交互 (柜子里的)
                    local prompt = v:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt then pcall(function() fireproximityprompt(prompt) end) end
                    
                    -- B: 如果有 InteractRemote 交互 (直接发包)
                    local interact = v:FindFirstChild("InteractRemote", true)
                    if interact and interact:IsA("RemoteEvent") then 
                        pcall(function() interact:FireServer(p) end) 
                    end
                    
                    -- C: 如果它本身就是掉在地上的实体 Tool
                    if v:IsA("Tool") and v.Parent ~= char and bp then 
                        pcall(function() v.Parent = bp end) 
                    e
