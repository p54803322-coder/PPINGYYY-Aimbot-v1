-- [[ PPINGYYY V1 - OFFICIAL BUGFIXED BUILD ]] --

local Players = game:GetService("Players")
local RunService = game:GetService("RunService") or game:FindService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- สร้าง ScreenGui หลัก
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)

local AimbotEnabled = false
local ESPEnabled = false
local espObjects = {}

-- ==========================================
-- [1. หน้าต่างใส่ KEY]
-- ==========================================
local KeyFrame = Instance.new("Frame", ScreenGui)
KeyFrame.Size = UDim2.new(0, 200, 0, 180)
KeyFrame.Position = UDim2.new(0.5, -100, 0.5, -90)
KeyFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
KeyFrame.BorderSizePixel = 0

local KeyTitle = Instance.new("TextLabel", KeyFrame)
KeyTitle.Size = UDim2.new(1, 0, 0, 30)
KeyTitle.Text = "PPINGYYY V1"
KeyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyTitle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
KeyTitle.Font = Enum.Font.SourceSansBold
KeyTitle.TextSize = 16
KeyTitle.Parent = KeyFrame

local KeyInput = Instance.new("TextBox", KeyFrame)
KeyInput.Size = UDim2.new(0, 180, 0, 30)
KeyInput.Position = UDim2.new(0.5, -90, 0.25, 0)
KeyInput.PlaceholderText = "Enter Key..."
KeyInput.Text = ""
KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInput.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
KeyInput.Parent = KeyFrame

local SubmitBtn = Instance.new("TextButton", KeyFrame)
SubmitBtn.Size = UDim2.new(0, 180, 0, 30)
SubmitBtn.Position = UDim2.new(0.5, -90, 0.55, 0)
SubmitBtn.Text = "SUBMIT"
SubmitBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SubmitBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
SubmitBtn.Font = Enum.Font.SourceSansBold
SubmitBtn.TextSize = 14
SubmitBtn.Parent = KeyFrame

local InfoText = Instance.new("TextLabel", KeyFrame)
InfoText.Size = UDim2.new(1, 0, 0, 40)
InfoText.Position = UDim2.new(0, 0, 0.78, 0)
InfoText.Text = "ไปดูในscriptboxเด้อ (See more in scriptbox)"
InfoText.TextColor3 = Color3.fromRGB(200, 200, 200)
InfoText.BackgroundTransparency = 1
InfoText.Font = Enum.Font.SourceSans
InfoText.TextSize = 12
InfoText.Parent = KeyFrame

-- ==========================================
-- [2. หน้าต่างหลัก HUB]
-- ==========================================
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 180, 0, 140)
MainFrame.Position = UDim2.new(0.5, -90, 0.15, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "PPINGYYY V1"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 22
Title.Parent = MainFrame

local AimBtn = Instance.new("TextButton", MainFrame)
AimBtn.Size = UDim2.new(0, 160, 0, 35)
AimBtn.Position = UDim2.new(0.5, -80, 0.35, 0)
AimBtn.Text = "AIMBOT: OFF"
AimBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
AimBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
AimBtn.Font = Enum.Font.SourceSansBold
AimBtn.TextSize = 14
AimBtn.Parent = MainFrame

local ESPBtn = Instance.new("TextButton", MainFrame)
ESPBtn.Size = UDim2.new(0, 160, 0, 35)
ESPBtn.Position = UDim2.new(0.5, -80, 0.65, 0)
ESPBtn.Text = "ESP: OFF"
ESPBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ESPBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
ESPBtn.Font = Enum.Font.SourceSansBold
ESPBtn.TextSize = 14
ESPBtn.Parent = MainFrame

AimBtn.MouseButton1Click:Connect(function()
    AimbotEnabled = not AimbotEnabled
    AimBtn.Text = AimbotEnabled and "AIMBOT: ON" or "AIMBOT: OFF"
    AimBtn.BackgroundColor3 = AimbotEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 255, 255)
end)

ESPBtn.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    ESPBtn.Text = ESPEnabled and "ESP: ON" or "ESP: OFF"
    ESPBtn.BackgroundColor3 = ESPEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 255, 255)
end)

-- ==========================================
-- [3. ระบบสร้างฟังก์ชัน ESP (Drawing API)]
-- ==========================================
local function createESP(player)
    if not Drawing then return end
    local box = Drawing.new("Square"); box.Visible = false; box.Filled = false; box.Thickness = 1
    local tracer = Drawing.new("Line"); tracer.Visible = false; tracer.Thickness = 1
    local hpBar = Drawing.new("Square"); hpBar.Visible = false; hpBar.Filled = true
    espObjects[player] = {box = box, tracer = tracer, hp = hpBar}
end

for _, p in pairs(Players:GetPlayers()) do if p ~= LocalPlayer then createESP(p) end end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(function(p) 
    if espObjects[p] then 
        for _, v in pairs(espObjects[p]) do v:Remove() end 
        espObjects[p] = nil 
    end 
end)

-- ==========================================
-- [4. ฟังก์ชันประมวลผลลูปหลัก (แก้บั๊ก Wall Check)]
-- ==========================================
local function UpdateLoop()
    -- [ระบบทำงาน ESP]
    for player, objs in pairs(espObjects) do
        if ESPEnabled and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") then
            local pos, on = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
            if on then
                local headPos = Camera:WorldToViewportPoint(player.Character.Head.Position)
                local size = (Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position - Vector3.new(0, 3, 0)).Y - headPos.Y)
                local w = size / 2
                
                objs.box.Size = Vector2.new(w, size); objs.box.Position = Vector2.new(pos.X - w/2, headPos.Y)
                objs.box.Color = Color3.new(1, 1, 1); objs.box.Visible = true
                
                objs.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y); objs.tracer.To = Vector2.new(pos.X, pos.Y); objs.tracer.Visible = true
                
                local humanoid = player.Character.Humanoid
                local hp = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
                objs.hp.Size = Vector2.new(2, size * hp)
                objs.hp.Position = Vector2.new(pos.X - w/2 - 5, headPos.Y + (size * (1 - hp)))
                objs.hp.Color = Color3.fromRGB(255 * (1 - hp), 255 * hp, 0)
                objs.hp.Visible = true
            else
                objs.box.Visible = false; objs.tracer.Visible = false; objs.hp.Visible = false
            end
        else
            if objs.box then objs.box.Visible = false; objs.tracer.Visible = false; objs.hp.Visible = false end
        end
    end

    -- [ระบบทำงาน AIMBOT - อัปเกรดตัวกรองกำแพงล่องหน]
    if AimbotEnabled then
        local closest = nil
        local maxFOV = 250 -- รัศมีวงกลมจับเป้า
        
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
                local head = v.Character.Head
                local pos, on = Camera:WorldToViewportPoint(head.Position)
                
                if on then
                    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                    local fovDistance = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
                    
                    if fovDistance < maxFOV then
                        -- ใช้ระบบ RaycastParams แบบใหม่เพื่อข้ามสิ่งล่องหนและข้ามตัวผู้เล่น
                        local raycastParams = RaycastParams.new()
                        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                        raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, v.Character, workspace.CurrentCamera}
                        raycastParams.IgnoreWater = true
                        
                        local origin = Camera.CFrame.Position
                        local direction = (head.Position - origin)
                        local raycastResult = workspace:Raycast(origin, direction, raycastParams)
                        
                        -- ถ้าเลเซอร์ไม่ชนอะไรเลย หรือถ้าชนแต่ชิ้นส่วนนั้นทะลุผ่านได้ (CanCollide = false) ให้ถือว่ามองเห็นศัตรู!
                        if not raycastResult or (raycastResult and raycastResult.Instance.CanCollide == false) then
                            maxFOV = fovDistance
                            closest = head
                        end
                    end
                end
            end
        end
        if closest then 
            -- ล็อกแน่นหนึบสู้มือ 95% ยิงสวนคมๆ
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, closest.Position), 0.95) 
        end
    end
end

-- ระบบลูปสำรอง
if RunService then
    RunService.RenderStepped:Connect(UpdateLoop)
else
    task.spawn(function()
        while true do
            task.wait()
            UpdateLoop()
        end
    end)
end

-- ==========================================
-- [5. ระบบตรวจสอบปุ่ม SUBMIT KEY]
-- ==========================================
SubmitBtn.MouseButton1Click:Connect(function()
    if KeyInput.Text == "PPINGYYY XD" then 
        KeyFrame:Destroy()
        MainFrame.Visible = true
    else 
        KeyInput.Text = "WRONG KEY!"
        task.wait(1)
        KeyInput.Text = ""
    end
end)
