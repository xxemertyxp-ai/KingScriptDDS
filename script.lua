-- NOTIFIKASI
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "ZX10R - FINAL FIX",
    Text = "Siap tempur bro! Copas tanpa sisa.",
    Duration = 5
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

-- DATA SETTING
local userBoostPower = 25 
local maxKMH = 300 
local btnSizeVal = 110
local settingSizeVal = 45 
local boosting = false
local isInvisible = false
local lockUI = true 
local currentSeat = nil
local boostConnection = nil

-- FUNGSI DRAG
local function applyDrag(guiObject)
    local dragging, dragStart, startPos
    guiObject.InputBegan:Connect(function(input)
        if not lockUI and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = true; dragStart = input.Position; startPos = guiObject.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            guiObject.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function() dragging = false end)
end

local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.Name = "ZX10R_Stable_Fix"; gui.ResetOnSpawn = false; gui.DisplayOrder = 99999

local boostBtn = Instance.new("TextButton", gui)
boostBtn.Size = UDim2.new(0, btnSizeVal, 0, btnSizeVal); boostBtn.Position = UDim2.new(0.5, -55, 0.7, 0)
boostBtn.BackgroundColor3 = Color3.new(0,0,0); boostBtn.Text = "BOOST"; boostBtn.TextColor3 = Color3.new(1, 1, 1)
boostBtn.Font = Enum.Font.GothamBold; boostBtn.TextScaled = true; boostBtn.Visible = false; boostBtn.ZIndex = 500
Instance.new("UICorner", boostBtn).CornerRadius = UDim.new(1, 0); applyDrag(boostBtn)

local settingsBtn = Instance.new("TextButton", gui)
settingsBtn.Size = UDim2.new(0, settingSizeVal, 0, settingSizeVal); settingsBtn.Position = UDim2.new(0.5, 70, 0.75, 0)
settingsBtn.Text = "⚙️"; settingsBtn.TextScaled = true; settingsBtn.ZIndex = 501; settingsBtn.Visible = false
Instance.new("UICorner", settingsBtn); applyDrag(settingsBtn)

local panel = Instance.new("Frame", gui)
panel.Size = UDim2.new(0, 240, 0, 420); panel.Position = UDim2.new(0.5, -120, 0.15, 0)
panel.BackgroundColor3 = Color3.fromRGB(20, 20, 20); panel.Visible = false; panel.ZIndex = 1000; Instance.new("UICorner", panel)

local function createInput(name, default, y, func)
    local lab = Instance.new("TextLabel", panel)
    lab.Size = UDim2.new(0.5, 0, 0, 30); lab.Position = UDim2.new(0.05, 0, y, 0); lab.Text = name; lab.TextColor3 = Color3.new(1,1,1); lab.BackgroundTransparency = 1; lab.Font = "GothamBold"; lab.TextSize = 13; lab.ZIndex = 1001; lab.TextXAlignment = "Left"
    local box = Instance.new("TextBox", panel)
    box.Size = UDim2.new(0.35, 0, 0, 30); box.Position = UDim2.new(0.55, 0, y, 0); box.Text = tostring(default); box.BackgroundColor3 = Color3.fromRGB(40,40,40); box.TextColor3 = Color3.new(1,1,1); box.ZIndex = 1001; Instance.new("UICorner", box)
    box.FocusLost:Connect(function() local n = tonumber(box.Text) if n then func(n) end end)
end

local closeBtn = Instance.new("TextButton", panel)
closeBtn.Size = UDim2.new(0.9, 0, 0, 35); closeBtn.Position = UDim2.new(0.05, 0, 0.05, 0); closeBtn.Text = "CLOSE"; closeBtn.BackgroundColor3 = Color3.fromRGB(60, 20, 20); closeBtn.TextColor3 = Color3.new(1, 1, 1); closeBtn.ZIndex = 1001; Instance.new("UICorner", closeBtn); closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

local lockBtn = Instance.new("TextButton", panel)
lockBtn.Size = UDim2.new(0.9, 0, 0, 35); lockBtn.Position = UDim2.new(0.05, 0, 0.15, 0); lockBtn.Text = "Lock UI: ON"; lockBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 0); lockBtn.TextColor3 = Color3.new(1, 1, 1); lockBtn.ZIndex = 1001; Instance.new("UICorner", lockBtn)
lockBtn.MouseButton1Click:Connect(function() lockUI = not lockUI; lockBtn.Text = lockUI and "Lock UI: ON" or "Lock UI: OFF"; lockBtn.BackgroundColor3 = lockUI and Color3.fromRGB(0, 100, 0) or Color3.fromRGB(120, 0, 0) end)

local stealthBtn = Instance.new("TextButton", panel)
stealthBtn.Size = UDim2.new(0.9, 0, 0, 35); stealthBtn.Position = UDim2.new(0.05, 0, 0.25, 0); stealthBtn.Text = "Stealth Mode: OFF"; stealthBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50); stealthBtn.TextColor3 = Color3.new(1, 1, 1); stealthBtn.ZIndex = 1001; Instance.new("UICorner", stealthBtn)
stealthBtn.MouseButton1Click:Connect(function() isInvisible = not isInvisible; stealthBtn.Text = isInvisible and "Stealth Mode: ON" or "Stealth Mode: OFF"; local t = isInvisible and 1 or 0; boostBtn.BackgroundTransparency = t; boostBtn.TextTransparency = t; settingsBtn.BackgroundTransparency = t; settingsBtn.TextTransparency = t end)

createInput("Power:", userBoostPower, 0.38, function(v) userBoostPower = v end)
createInput("Max KMH:", maxKMH, 0.50, function(v) maxKMH = v end)
createInput("Boost Size:", btnSizeVal, 0.62, function(v) boostBtn.Size = UDim2.new(0,v,0,v) end)
createInput("Gear Size:", settingSizeVal, 0.74, function(v) settingsBtn.Size = UDim2.new(0,v,0,v) end)

settingsBtn.MouseButton1Click:Connect(function() panel.Visible = not panel.Visible end)

-- LOGIKA BOOST STABIL (RE-CALIBRATED)
boostBtn.InputBegan:Connect(function(input)
    if (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) and currentSeat then
        boosting = true
        local root = currentSeat:FindFirstAncestorOfClass("Model") and currentSeat:FindFirstAncestorOfClass("Model").PrimaryPart or currentSeat
        
        boostConnection = RunService.Heartbeat:Connect(function()
            if not boosting or not currentSeat then if boostConnection then boostConnection:Disconnect() end return end
            
            local lookV = currentSeat.CFrame.LookVector
            -- Pengali ditingkatkan dikit biar tembus limit motor
            local targetVelocity = lookV * (maxKMH * 1.1) 
            
            local currentV = root.AssemblyLinearVelocity
            local diff = targetVelocity - currentV
            
            -- Dorongan lebih berbobot
            root.AssemblyLinearVelocity = currentV + (diff * (userBoostPower / 100))
        end)
    end
end)
boostBtn.InputEnded:Connect(function() boosting = false end)

task.spawn(function()
    while task.wait(0.2) do
        local char = player.Character
        local seat = char and char:FindFirstChild("Humanoid") and char.Humanoid.SeatPart
        if seat and seat:IsA("VehicleSeat") then
            currentSeat = seat; boostBtn.Visible = true; settingsBtn.Visible = true
        else
            currentSeat = nil; boostBtn.Visible = false; settingsBtn.Visible = false; panel.Visible = false; boosting = false
        end
    end
end)
