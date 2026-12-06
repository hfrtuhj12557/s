local p = game:GetService("Players").LocalPlayer
local pg = p:WaitForChild("PlayerGui")
if pg:FindFirstChild("UltimateUI") then pg.UltimateUI:Destroy() end

local sg = Instance.new("ScreenGui", pg)
sg.Name, sg.IgnoreGuiInset, sg.ResetOnSpawn = "UltimateUI", true, false

-- 极简主窗口
local f = Instance.new("Frame", sg)
f.Size, f.Position, f.BackgroundColor3, f.Active, f.Draggable = UDim2.new(0,200,0,145), UDim2.new(0.5,-100,0.5,-72), Color3.fromRGB(25,25,30), true, true
Instance.new("UICorner", f).CornerRadius = UDim.new(0,6)

local c = Instance.new("TextButton", f)
c.Size, c.Position, c.BackgroundColor3, c.Text, c.TextColor3 = UDim2.new(0,24,0,24), UDim2.new(1,-28,0,4), Color3.fromRGB(200,50,50), "X", Color3.new(1,1,1)
Instance.new("UICorner", c).CornerRadius = UDim.new(0,4)
c.MouseButton1Click:Connect(function() sg:Destroy() end)

local m = Instance.new("TextButton", f)
m.Size, m.Position, m.BackgroundColor3, m.Text, m.TextColor3 = UDim2.new(0,24,0,24), UDim2.new(1,-56,0,4), Color3.fromRGB(80,80,80), "-", Color3.new(1,1,1)
Instance.new("UICorner", m).CornerRadius = UDim.new(0,4)

local function mkBtn(txt, y, height, textSize)
    local b = Instance.new("TextButton", f)
    b.Size, b.Position, b.BackgroundColor3, b.Text, b.TextColor3, b.Font = UDim2.new(1,-20,0,height), UDim2.new(0,10,0,y), Color3.fromRGB(40,40,45), txt, Color3.new(1,1,1), Enum.Font.GothamBold
    b.TextSize = textSize or 12
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,4)
    return b
end

-- 三个功能按钮
local t1 = mkBtn("开启 自动搜刮弩/飞镖", 35, 28, 12)
local t2 = mkBtn("开启 老奶奶透视", 67, 28, 12)
local t3 = mkBtn("开启 自动获得冰冻陷阱", 99, 28, 12)

local onLoot, onESP, onGetTrap = false, false, false

t1.MouseButton1Click:Connect(function()
    onLoot = not onLoot
    t1.Text = onLoot and "自动搜刮中..." or "开启 自动搜刮弩/飞镖"
    t1.BackgroundColor3 = onLoot and Color3.fromRGB(180,50,50) or Color3.fromRGB(40,40,45)
end)

t2.MouseButton1Click:Connect(function()
    onESP = not onESP
    t2.Text = onESP and "透视已开启" or "开启 老奶奶透视"
    t2.BackgroundColor3 = onESP and Color3.fromRGB(180,50,50) or Color3.fromRGB(40,40,45)
    if not onESP then
        for _, v in pairs(game.Workspace:GetDescendants()) do
            if v:IsA("Highlight") and v.Name == "MonsterESP" then v:Destroy() end
        end
    end
end)

t3.MouseButton1Click:Connect(function()
    onGetTrap = not onGetTrap
    t3.Text = onGetTrap and "自动获得中..." or "开启 自动获得冰冻陷阱"
    t3.BackgroundColor3 = onGetTrap and Color3.fromRGB(180,50,50) or Color3.fromRGB(40,40,45)
end)

m.MouseButton1Click:Connect(function() 
    t1.Visible = not t1.Visible; t2.Visible = not t2.Visible; t3.Visible = not t3.Visible
    f.Size = t1.Visible and UDim2.new(0,200,0,145) or UDim2.new(0,200,0,32) 
end)

-- ============================================================
-- 核心逻辑 (完美防多拿版)
-- ============================================================
task.spawn(function()
    while sg.Parent do
        local char = p.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local bp = p:FindFirstChild("Backpack")
        
        if char and hum and hum.Health > 0 and bp then
            
            -- 1. 自动搜刮 (有弩就绝对不拿第二把)
            if onLoot then 
                local hasWeapon = char:FindFirstChild("Crossbow") or bp:FindFirstChild("Crossbow")
                if not hasWeapon then
                    for _, v in pairs(game.Workspace:GetDescendants()) do
                        local name = v.Name:lower()
                        if name:find("crossbow") or name:find("xbow") or name:find("弩") then
                            local prompt = v:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if prompt then pcall(function() fireproximityprompt(prompt) end) end
                            local interact = v:FindFirstChild("InteractRemote", true)
                            if interact and interact:IsA("RemoteEvent") then pcall(function() interact:FireServer(p) end) end
                            if v:IsA("Tool") and v.Parent ~= char then pcall(function() v.Parent = bp end) end
                            break
                        end
                    end
                end
                
                -- 飞镖无限吸
                for _, v in pairs(game.Workspace:GetDescendants()) do
                    local name = v.Name:lower()
                    if name:find("arrow") or name:find("dart") or name:find("bolt") or (v.Name == "InteractRemote" and v.Parent and v.Parent.Parent and v.Parent.Parent.Name == "Ammo") then
                        local prompt = v:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt then pcall(function() fireproximityprompt(prompt) end) end
                        local interact = v:FindFirstChild("InteractRemote", true)
                        if interact and interact:IsA("RemoteEvent") then pcall(function() interact:FireServer(p) end) end
                        if v:IsA("Tool") then pcall(function() v.Parent = bp end) end
                    end
                end
            end
            
            -- 2. 老奶奶透视 (绝对不透视玩家和建筑)
            if onESP then
                for _, v in pairs(game.Workspace:GetDescendants()) do
                    local name = v.Name:lower()
                    if name:find("granny") or name:find("grandma") or name:find("奶奶") then
                        if v:IsA("Model") and not v:FindFirstChild("MonsterESP") then
                            local mHum = v:FindFirstChildOfClass("Humanoid")
                            if mHum and mHum.Health > 0 and v ~= char then
                                local hl = Instance.new("Highlight")
                                hl.Name = "MonsterESP"
                                hl.Adornee = v
                                hl.FillColor = Color3.fromRGB(255, 0, 0) 
                                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                                hl.FillTransparency = 0.5 
                                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop 
                                hl.Parent = v
                            end
                        end
                    end
                end
            end
            
            -- 3. 自动获得冰冻陷阱 (只要空了瞬间补满)
            if onGetTrap then
                if not (bp:FindFirstChild("FreezeTrap") or char:FindFirstChild("FreezeTrap")) then
                    local GeneralItems = game.Workspace:FindFirstChild("General Items")
                    local freezeTrap = GeneralItems and GeneralItems:FindFirstChild("FreezeTrap")
                    local interact = freezeTrap and freezeTrap:FindFirstChild("InteractRemote", true)
                    if interact then pcall(function() interact:FireServer(p) end) end
                end
            end
            
        end
        task.wait(0.15) 
    end
end)
