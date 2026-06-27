-- ==============================================
-- Auto Marshmallow + Delete / Return
-- Urutan: Water → E → 30s → Sugar → E → Gelatin → E → 45s → Empty Bag → E → Ulang
-- ==============================================
if not game:IsLoaded() then game.Loaded:Wait() end

-- Services
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Mouse = Players.LocalPlayer:GetMouse()

-- Remove old UI
if CoreGui:FindFirstChild("MSHub") then
    CoreGui.MSHub:Destroy()
    task.wait(0.2)
end

-- Create UI
local MSHub = Instance.new("ScreenGui")
MSHub.Name = "MSHub"
MSHub.ResetOnSpawn = false
MSHub.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MSHub.Parent = CoreGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 350, 0, 430)
Main.Position = UDim2.new(0.5, -175, 0.5, -215)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.ClipsDescendants = true
Main.Parent = MSHub
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

-- Title
local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Position = UDim2.new(0, 0, 0, 5)
Title.BackgroundTransparency = 1
Title.Text = "🍡 Auto MS + 🗑️ Delete / Return"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 20
Title.Font = Enum.Font.SourceSansBold

-- Status
local Status = Instance.new("TextLabel", Main)
Status.Size = UDim2.new(1, -20, 0, 35)
Status.Position = UDim2.new(0, 10, 0, 50)
Status.BackgroundTransparency = 1
Status.Text = "Status: Waiting"
Status.TextColor3 = Color3.fromRGB(240, 210, 80)
Status.TextSize = 16
Status.Font = Enum.Font.SourceSansSemibold

-- Materials
local Materials = Instance.new("TextLabel", Main)
Materials.Size = UDim2.new(1, -20, 0, 80)
Materials.Position = UDim2.new(0, 10, 0, 90)
Materials.BackgroundTransparency = 1
Materials.Text = "Water: 0\nSugar Block Bag: 0\nGelatin: 0\nEmpty Bag: 0"
Materials.TextColor3 = Color3.fromRGB(180, 200, 255)
Materials.TextSize = 15
Materials.Font = Enum.Font.SourceSans

-- Auto Button
local StartBtn = Instance.new("TextButton", Main)
StartBtn.Size = UDim2.new(1, -20, 0, 40)
StartBtn.Position = UDim2.new(0, 10, 0, 180)
StartBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 0)
StartBtn.Text = "Start Auto Cook"
StartBtn.TextColor3 = Color3.new(1, 1, 1)
StartBtn.TextSize = 18
StartBtn.Font = Enum.Font.SourceSansBold
Instance.new("UICorner", StartBtn).CornerRadius = UDim.new(0, 6)

-- Delete Section
local DelTitle = Instance.new("TextLabel", Main)
DelTitle.Size = UDim2.new(1, -20, 0, 25)
DelTitle.Position = UDim2.new(0, 10, 0, 230)
DelTitle.BackgroundTransparency = 1
DelTitle.Text = "🗑️ Object Control"
DelTitle.TextColor3 = Color3.fromRGB(255, 120, 120)
DelTitle.TextSize = 16
DelTitle.Font = Enum.Font.SourceSansBold

-- ✅ Tombol DELETE
local DeleteBtn = Instance.new("TextButton", Main)
DeleteBtn.Size = UDim2.new(0.47, -5, 0, 40)
DeleteBtn.Position = UDim2.new(0, 10, 0, 260)
DeleteBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
DeleteBtn.Text = "Delete"
DeleteBtn.TextColor3 = Color3.new(1, 1, 1)
DeleteBtn.TextSize = 16
DeleteBtn.Font = Enum.Font.SourceSansBold
Instance.new("UICorner", DeleteBtn).CornerRadius = UDim.new(0, 6)

-- ✅ Tombol RETURN
local ReturnBtn = Instance.new("TextButton", Main)
ReturnBtn.Size = UDim2.new(0.47, -5, 0, 40)
ReturnBtn.Position = UDim2.new(0.53, 5, 0, 260)
ReturnBtn.BackgroundColor3 = Color3.fromRGB(40, 90, 150)
ReturnBtn.Text = "Return"
ReturnBtn.TextColor3 = Color3.new(1, 1, 1)
ReturnBtn.TextSize = 16
ReturnBtn.Font = Enum.Font.SourceSansBold
Instance.new("UICorner", ReturnBtn).CornerRadius = UDim.new(0, 6)

-- Variables
local Running = false
local DeleteMode = false
local DeletedObjects = {}
local LocalPlayer = Players.LocalPlayer

-- Get Character
local function GetChar()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

-- Equip Item
local function Equip(name)
    local char = GetChar()
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local bag = LocalPlayer:FindFirstChild("Backpack")
    if not bag then return false end
    if char:FindFirstChild(name) then return true end
    local tool = bag:FindFirstChild(name)
    if not tool then return false end
    hum:EquipTool(tool)
    task.wait(0.3)
    return true
end

-- Press E Function
local function PressE()
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    task.wait(0.1)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    task.wait(0.2)
end

-- Use Stove
local function UseStove()
    local char = GetChar()
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local bestPrompt = nil
    local minDist = math.huge
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            local pos = obj.Parent:IsA("BasePart") and obj.Parent.Position or (obj.Parent.PrimaryPart and obj.Parent.PrimaryPart.Position)
            if pos then
                local dist = (root.Position - pos).Magnitude
                if dist < obj.MaxActivationDistance and dist < minDist then
                    minDist = dist
                    bestPrompt = obj
                end
            end
        end
    end
    if bestPrompt then
        PressE()
        task.wait(bestPrompt.HoldDuration + 0.2)
        return true
    end
    return false
end

-- Save object before delete
local function SaveDeleted(obj)
    if not obj then return end
    local data = {
        Clone = obj:Clone(),
        Parent = obj.Parent,
        CFrame = obj:IsA("BasePart") and obj.CFrame or (obj:IsA("Model") and obj.PrimaryPart and obj.PrimaryPart.CFrame)
    }
    table.insert(DeletedObjects, data)
    if #DeletedObjects > 50 then table.remove(DeletedObjects, 1) end
end

-- Return last deleted object
local function ReturnLast()
    if #DeletedObjects == 0 then
        Status.Text = "⚠️ No object to return"
        return
    end
    local data = table.remove(DeletedObjects)
    data.Clone.Parent = data.Parent
    if data.CFrame then
        if data.Clone:IsA("BasePart") then
            data.Clone.CFrame = data.CFrame
        elseif data.Clone:IsA("Model") and data.Clone.PrimaryPart then
            data.Clone:SetPrimaryPartCFrame(data.CFrame)
        end
    end
    Status.Text = "✅ Object returned"
end

-- Click to delete
Mouse.Button1Down:Connect(function()
    if not DeleteMode or not Mouse.Target then return end
    local model = Mouse.Target:FindFirstAncestorOfClass("Model")
    if model and model == GetChar() then return end -- Don't delete yourself
    SaveDeleted(Mouse.Target)
    pcall(function() Mouse.Target:Destroy() end)
    Status.Text = "🗑️ Object deleted"
end)

-- Update materials count
task.spawn(function()
    while task.wait(0.5) do
        if not MSHub:IsDescendantOf(CoreGui) then break end
        local w, s, g, e = 0, 0, 0, 0
        local function Check(p)
            if not p then return end
            for _, v in ipairs(p:GetChildren()) do
                if v:IsA("Tool") then
                    if v.Name == "Water" then w += 1
                    elseif v.Name == "Sugar Block Bag" then s += 1
                    elseif v.Name == "Gelatin" then g += 1
                    elseif v.Name == "Empty Bag" then e += 1
                    end
                end
            end
        end
        Check(LocalPlayer.Backpack)
        Check(GetChar())
        Materials.Text = string.format("Water: %d\nSugar Block Bag: %d\nGelatin: %d\nEmpty Bag: %d", w, s, g, e)
    end
end)

-- Main Auto Cook Loop
task.spawn(function()
    while task.wait(0.5) do
        if not Running then
            Status.Text = "Status: Waiting"
            continue
        end
        local char = GetChar()
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            Status.Text = "Status: Waiting for character..."
            task.wait(2)
            continue
        end

        -- Step 1: Water + 30s wait
        Status.Text = "➡️ Adding Water"
        if not Equip("Water") then Status.Text = "❌ No Water!"; Running = false; task.wait(2); continue end
        UseStove()
        for d = 30, 1, -1 do if not Running then break end Status.Text = "⏳ Heating: "..d.."s"; task.wait(1) end

        -- Step 2: Sugar
        if not Running then continue end
        Status.Text = "➡️ Adding Sugar Block"
        if not Equip("Sugar Block Bag") then Status.Text = "❌ No Sugar!"; Running = false; task.wait(2); continue end
        UseStove()
        task.wait(0.8)

        -- Step 3: Gelatin
        if not Running then continue end
        Status.Text = "➡️ Adding Gelatin"
        if not Equip("Gelatin") then Status.Text = "❌ No Gelatin!"; Running = false; task.wait(2); continue end
        UseStove()
        task.wait(0.8)

        -- Step 4: 45s wait
        if not Running then continue end
        for d = 45, 1, -1 do if not Running then break end Status.Text = "⏳ Mixing: "..d.."s"; task.wait(1) end

        -- Collect result
        if not Running then continue end
        Status.Text = "➡️ Collecting with Empty Bag"
        if not Equip("Empty Bag") then Status.Text = "❌ No Empty Bag!"; Running = false; task.wait(2); continue end
        UseStove()
        task.wait(2)

        Status.Text = "✅ Done! Restarting..."
        task.wait(1)
    end
end)

-- Button Controls
StartBtn.MouseButton1Click:Connect(function()
    Running = not Running
    StartBtn.BackgroundColor3 = Running and Color3.fromRGB(180, 0, 0) or Color3.fromRGB(0, 160, 0)
    StartBtn.Text = Running and "Stop Auto" or "Start Auto Cook"
end)

DeleteBtn.MouseButton1Click:Connect(function()
    DeleteMode = not DeleteMode
    DeleteBtn.BackgroundColor3 = DeleteMode and Color3.fromRGB(200, 0, 0) or Color3.fromRGB(150, 40, 40)
    Status.Text = DeleteMode and "🖱️ Click object to delete" or "Delete Mode OFF"
end)

ReturnBtn.MouseButton1Click:Connect(ReturnLast)

-- Hide/Show Menu (K key)
UserInputService.InputBegan:Connect(function(i, p)
    if p then return end
    if i.KeyCode == Enum.KeyCode.K then
        Main.Visible = not Main.Visible
    end
end)

print("✅ Updated: Delete + Return ready!")
