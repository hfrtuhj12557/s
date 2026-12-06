local p = game:GetService("Players").LocalPlayer
local pg = p:WaitForChild("PlayerGui")
if pg:FindFirstChild("UltimateUI") then pg.UltimateUI:Destroy() end

local sg = Instance.new("ScreenGui", pg)
sg.Name, sg.IgnoreGuiInset, sg.ResetOnSpawn = "UltimateUI", true, false

local f = Instance.new("Frame", sg)
f.Size, f.Position, f.BackgroundColor3, f.Active, f.Draggable = UDim2.new(0,200,0,175), UDim2.new(0.5,-100,0.5,-87), Color3.fromRGB(25,25,30), true, true
Instance.new("UICorner", f).CornerRadius = UDim.new(0,6)

local c = Instance.new("TextButton", f)
c.Size, c.Position, c.BackgroundColor3, c.Text, c.TextColor3 = UDim2.new(0,24,0,24), UDim2.new(1,-28,0,4), Color3.fromRGB(200,50,50), "X", Color3.new(1,1,1)
Instance.new("UICorner", c).CornerRadius = UDim.new(0,4)

local m = Instance.new("TextButton", f)
m.Size, m.Position, m.BackgroundColor3, m.Text, m.TextColor3 = UDim2.new(0,24,0,24), UDim2.new(1,-56,0,4), Color3.fromRGB(80,80,80), "-", Color3.new(1,1,1)
Instance.new("UICorner", m).CornerRadius = UDim.new(0,4)

local t1 = Instance.new("TextButton", f)
t1.Size, t1.Position, t1.BackgroundColor3, t1.Text, t1.TextColor3, t1.Font = UDim2.new(1,-20,0,28), UDim2.new(0,10,0,30), Color3.fromRGB(40,40,45), "开启 自动搜刮弩/镖", Color3.new(1,1,1), Enum.Font.GothamBold
t1.TextSize = 12
Instance.new("UICorner", t1).CornerRadius = UDim.new(0,4)

local t2 = Instance.new("TextButton", f)
t2.Size, t2.Position, t2.BackgroundColor3, t2.Text, t2.TextColor3, t2.Font = UDim2.new(1,-20,0,28), UDim2.new(0,10,0,60), Color3.fromRGB(40,40,45), "开启 怪物/钥匙透视", Color3.new(1,1,1), Enum.Font.GothamBold
t2.TextSize = 12
Instance.new("UICorner", t2).CornerRadius = UDim.new(0,4)

local t3 = Instance.new("TextButton", f)
t3.Size, t3.Position, t3.BackgroundColor3, t3.Text, t3.TextColor3, t3.Font = UDim2.new(1,-20,0,28), UDim2.new(0,10,0,90), Color3.fromRGB(40,40,45), "开启 无限放地雷", Color3.new(1,1,1), Enum.Font.GothamBold
t3.TextSize = 12
Instance.new("UICorner", t3).CornerRadius = UDim.new(0,4)

-- 🚀 新增：一键获取大门道具
local t4 = Instance.new("TextButton", f)
t4.Size, t4.Position, t4.BackgroundColor3, t4.Text, t4.TextColor3, t4.Font = UDim2.new(1,-20,0,28), UDim2.new(0,10,0,120), Color3.fromRGB(0,100,200), "一键获取开门道具", Color3.new(1,1,1), Enum.Font.GothamBold
t4.TextSize = 12
Instance.new("UICorner", t4).CornerRadius = UDim.new(0,4)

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

-- 🚀 一键开门道具点击事件
t4.MouseButton1Click:Connect(function()
    local char = p.Character
    local bp = p:FindFirstChild("Backpack")
    if char and bp then
        t4.Text = "正在全图搜寻..."
        local items = {"hammer", "masterkey", "master key", "padlock", "padlockkey", "padlock key", "battery", "screwdriver"}
        local foundCount = 0
        
        for _, v in pairs(game.Workspace:GetDescendants()) do
            if v:IsA("Tool") or v:IsA("Model") then
                local name = v.Name:lower()
                for _, targetName in ipairs(items) do
                    if name:find(targetName) then
                        -- 如果是实体工具，强行塞进背包
                        if v:IsA("Tool") then
                            pcall(function() v.Parent = bp; foundCount = foundCount + 1 end)
                        else
                            -- 如果是柜子里的，尝试触发交互
                            local prompt = v:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if prompt then pcall(function() fireproximityprompt(prompt) end) end
                            local interact = v:FindFirstChild("InteractRemote", true)
                            if interact and interact:IsA("RemoteEvent") then pcall(function() interact:FireServer(p) end) end
                        end
                        break
                    end
                end
            end
        end
        t4.Text = "已获取 "..foundCount.." 件道具"
        task.wait(3)
        t4.Text = "一键获取开门道具"
    end
end)

c.MouseButton1Click:Connect(function() sg:Destroy() end)
m.MouseButton1Click:Connect(function() 
    t1.Visible = not t1.Visible; t2.Visible = not t2.Visible; t3.Visible = not t3.Visible; t4.Visible = not t4.Visible
    f.Size = t1.Visible and UDim2.new(0,200,0,175) or UDim2.new(0,200,0,32) 
end)

task.spawn(function()
    while sg.Parent do
        local char = p.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local bp = p:FindFirstChild("Backpack")
        
        -- 1. 自动搜刮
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
        
        -- 2. 透视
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
        
        -- 3. 地雷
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
        task.wait(0.3)
    end
end)
