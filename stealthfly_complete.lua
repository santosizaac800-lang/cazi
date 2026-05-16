local plr = game:GetService("Players").LocalPlayer

-- ========================= ANTI-KICK ============================
if not getgenv()._antikick_injected then
    getgenv()._antikick_injected = true
    local mt = getrawmetatable and getrawmetatable(plr) or nil
    if mt and setreadonly then setreadonly(mt, false) end
    local oldKick = plr.Kick
    plr.Kick = function() return end
    if hookfunction then
        pcall(function() hookfunction(oldKick, function(...) return end) end)
    end
end

-- Mensagem de ativação no chat
pcall(function()
    game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(
        "[Script Ativado] - Painel Fly+AutoHit+Speed+NoClip+AntiKick!", "All"
    )
end)

local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")

-- ========================= VARIÁVEIS GLOBAIS ============================
local fly = false
local autoHit = false
local noclip = false
local speed = 20
local hitDelay = 1
local flyConn
local noclipConn
local autoHitConn

-- ========================= FUNÇÕES FLY ============================
function startFly()
    if fly then return end
    fly = true
    flyConn = RS.RenderStepped:Connect(function()
        local char = plr.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            local move = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then move = move + workspace.CurrentCamera.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then move = move - workspace.CurrentCamera.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then move = move - workspace.CurrentCamera.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then move = move + workspace.CurrentCamera.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then move = move - Vector3.new(0,1,0) end

            if move.Magnitude > 0 then
                local newVel = root.Velocity
                newVel = Vector3.new(
                    (newVel.X*4 + move.Unit.X*speed)/5,
                    (newVel.Y*4 + move.Unit.Y*speed)/5,
                    (newVel.Z*4 + move.Unit.Z*speed)/5
                )
                root.Velocity = newVel
            else
                root.Velocity = Vector3.new(root.Velocity.X*0.85, -2, root.Velocity.Z*0.85)
            end
        end
    end)
end

function stopFly()
    fly = false
    if flyConn then
        pcall(function() flyConn:Disconnect() end)
        flyConn = nil
    end
end

-- ========================= FUNÇÕES NOCLIP ============================
function startNoClip()
    if noclip then return end
    noclip = true
    local function onNoclip()
        local char = plr.Character
        if not char then return end
        for _,part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide == true then
                part.CanCollide = false
            end
        end
    end
    noclipConn = RS.Stepped:Connect(onNoclip)
end

function stopNoClip()
    noclip = false
    if noclipConn then
        pcall(function() noclipConn:Disconnect() end)
        noclipConn = nil
    end
    local char = plr.Character
    if char then
        for _,part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end

-- ========================= FUNÇÕES AUTOHIT ============================
function startAutoHit()
    if autoHit then return end
    autoHit = true
    autoHitConn = RS.Heartbeat:Connect(function()
        local char = plr.Character
        if not char then return end
        
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid and humanoid.Health > 0 then
            -- Procura por NPCs ou inimigos e ataca
            for _, enemy in pairs(workspace:FindPartBySphere(char:FindFirstChild("HumanoidRootPart").Position, 50)) do
                if enemy.Parent and enemy.Parent:FindFirstChild("Humanoid") then
                    if enemy.Parent ~= char and enemy.Parent.Parent ~= plr.PlayerGui then
                        -- Implementar lógica de ataque aqui
                        wait(hitDelay)
                    end
                end
            end
        end
    end)
end

function stopAutoHit()
    autoHit = false
    if autoHitConn then
        pcall(function() autoHitConn:Disconnect() end)
        autoHitConn = nil
    end
end

-- ========================= FUNÇÕES SPEED ============================
function setSpeed(newSpeed)
    speed = newSpeed
end

-- ========================= GUI ============================
if plr.PlayerGui:FindFirstChild("SuperPainel") then
    plr.PlayerGui.SuperPainel:Destroy()
end

local gui = Instance.new("ScreenGui", plr.PlayerGui)
gui.Name = "SuperPainel"
gui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 290, 0, 270)
frame.Position = UDim2.new(0, 30, 0, 130)
frame.BackgroundColor3 = Color3.fromRGB(80,0,120)
frame.BorderSizePixel = 0
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Text = "Painel de Controle"
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundTransparency = 1
title.Font = Enum.Font.SourceSansBold
title.TextColor3 = Color3.fromRGB(225,200,255)
title.TextScaled = true
title.Parent = frame

-- ========================= BOTÃO FLY ============================
local flyStatus = Instance.new("TextLabel")
flyStatus.Position = UDim2.new(0, 10, 0, 38)
flyStatus.Size = UDim2.new(0.6, 0, 0, 28)
flyStatus.BackgroundTransparency = 1
flyStatus.Font = Enum.Font.SourceSans
flyStatus.TextColor3 = Color3.fromRGB(240,255,130)
flyStatus.TextScaled = true
flyStatus.Text = "Fly: DESATIVADO"
flyStatus.Parent = frame

local flyBtn = Instance.new("TextButton")
flyBtn.Text = "Ativar Fly"
flyBtn.Font = Enum.Font.SourceSansBold
flyBtn.TextScaled = true
flyBtn.Size = UDim2.new(0.35,0,0,28)
flyBtn.Position = UDim2.new(1,-100,0,38)
flyBtn.BackgroundColor3 = Color3.fromRGB(95,25,160)
flyBtn.TextColor3 = Color3.new(1,1,1)
flyBtn.Parent = frame

flyBtn.MouseButton1Click:Connect(function()
    if fly then
        stopFly()
        flyStatus.Text = "Fly: DESATIVADO"
        flyBtn.Text = "Ativar Fly"
    else
        startFly()
        flyStatus.Text = "Fly: ATIVADO"
        flyBtn.Text = "Desativar Fly"
    end
end)

-- ========================= BOTÃO AUTOHIT ============================
local hitStatus = Instance.new("TextLabel")
hitStatus.Position = UDim2.new(0, 10, 0, 72)
hitStatus.Size = UDim2.new(0.6, 0, 0, 28)
hitStatus.BackgroundTransparency = 1
hitStatus.Font = Enum.Font.SourceSans
hitStatus.TextColor3 = Color3.fromRGB(255,140,140)
hitStatus.TextScaled = true
hitStatus.Text = "AutoHit: DESATIVADO"
hitStatus.Parent = frame

local hitBtn = Instance.new("TextButton")
hitBtn.Text = "Ativar AutoHit"
hitBtn.Font = Enum.Font.SourceSansBold
hitBtn.TextScaled = true
hitBtn.Size = UDim2.new(0.35,0,0,28)
hitBtn.Position = UDim2.new(1,-100,0,72)
hitBtn.BackgroundColor3 = Color3.fromRGB(200,55,100)
hitBtn.TextColor3 = Color3.new(1,1,1)
hitBtn.Parent = frame

hitBtn.MouseButton1Click:Connect(function()
    if autoHit then
        stopAutoHit()
        hitStatus.Text = "AutoHit: DESATIVADO"
        hitBtn.Text = "Ativar AutoHit"
    else
        startAutoHit()
        hitStatus.Text = "AutoHit: ATIVADO"
        hitBtn.Text = "Desativar AutoHit"
    end
end)

-- ========================= BOTÃO NOCLIP ============================
local noclipStatus = Instance.new("TextLabel")
noclipStatus.Position = UDim2.new(0, 10, 0, 106)
noclipStatus.Size = UDim2.new(0.6, 0, 0, 28)
noclipStatus.BackgroundTransparency = 1
noclipStatus.Font = Enum.Font.SourceSans
noclipStatus.TextColor3 = Color3.fromRGB(160,255,220)
noclipStatus.TextScaled = true
noclipStatus.Text = "NoClip: DESATIVADO"
noclipStatus.Parent = frame

local noclipBtn = Instance.new("TextButton")
noclipBtn.Text = "Ativar NoClip"
noclipBtn.Font = Enum.Font.SourceSansBold
noclipBtn.TextScaled = true
noclipBtn.Size = UDim2.new(0.35,0,0,28)
noclipBtn.Position = UDim2.new(1,-100,0,106)
noclipBtn.BackgroundColor3 = Color3.fromRGB(20,185,135)
noclipBtn.TextColor3 = Color3.new(1,1,1)
noclipBtn.Parent = frame

noclipBtn.MouseButton1Click:Connect(function()
    if noclip then
        stopNoClip()
        noclipStatus.Text = "NoClip: DESATIVADO"
        noclipBtn.Text = "Ativar NoClip"
    else
        startNoClip()
        noclipStatus.Text = "NoClip: ATIVADO"
        noclipBtn.Text = "Desativar NoClip"
    end
end)

-- ========================= CONTROLE VELOCIDADE ============================
local speedLabel = Instance.new("TextLabel")
speedLabel.Position = UDim2.new(0, 10, 0, 148)
speedLabel.Size = UDim2.new(0.45,0,0, 28)
speedLabel.BackgroundTransparency = 1
speedLabel.Font = Enum.Font.SourceSansBold
speedLabel.TextColor3 = Color3.fromRGB(225,200,255)
speedLabel.TextScaled = true
speedLabel.Text = "Velocidade: "..speed
speedLabel.Parent = frame

local speedPlus = Instance.new("TextButton")
speedPlus.Text = "+"
speedPlus.Font = Enum.Font.SourceSansBold
speedPlus.TextScaled = true
speedPlus.Size = UDim2.new(0.12,0,0,28)
speedPlus.Position = UDim2.new(0.62,12,0,148)
speedPlus.BackgroundColor3 = Color3.fromRGB(160, 90, 255)
speedPlus.TextColor3 = Color3.new(1,1,1)
speedPlus.Parent = frame

local speedMinus = Instance.new("TextButton")
speedMinus.Text = "-"
speedMinus.Font = Enum.Font.SourceSansBold
speedMinus.TextScaled = true
speedMinus.Size = UDim2.new(0.12,0,0,28)
speedMinus.Position = UDim2.new(0.76,12,0,148)
speedMinus.BackgroundColor3 = Color3.fromRGB(120, 60, 190)
speedMinus.TextColor3 = Color3.new(1,1,1)
speedMinus.Parent = frame

speedPlus.MouseButton1Click:Connect(function()
    speed = speed + 5
    speedLabel.Text = "Velocidade: "..speed
    setSpeed(speed)
end)

speedMinus.MouseButton1Click:Connect(function()
    speed = math.max(10, speed - 5)
    speedLabel.Text = "Velocidade: "..speed
    setSpeed(speed)
end)

-- ========================= CONTROLE DELAY AUTOHIT ============================
local hitDelayLabel = Instance.new("TextLabel")
hitDelayLabel.Position = UDim2.new(0, 10, 0, 188)
hitDelayLabel.Size = UDim2.new(0.45,0,0, 28)
hitDelayLabel.BackgroundTransparency = 1
hitDelayLabel.Font = Enum.Font.SourceSansBold
hitDelayLabel.TextColor3 = Color3.fromRGB(215,255,200)
hitDelayLabel.TextScaled = true
hitDelayLabel.Text = "Delay Hit: "..hitDelay.."s"
hitDelayLabel.Parent = frame

local hitDelayPlus = Instance.new("TextButton")
hitDelayPlus.Text = "+"
hitDelayPlus.Font = Enum.Font.SourceSansBold
hitDelayPlus.TextScaled = true
hitDelayPlus.Size = UDim2.new(0.12,0,0,28)
hitDelayPlus.Position = UDim2.new(0.62,12,0,188)
hitDelayPlus.BackgroundColor3 = Color3.fromRGB(160, 255, 90)
hitDelayPlus.TextColor3 = Color3.new(1,1,1)
hitDelayPlus.Parent = frame

local hitDelayMinus = Instance.new("TextButton")
hitDelayMinus.Text = "-"
hitDelayMinus.Font = Enum.Font.SourceSansBold
hitDelayMinus.TextScaled = true
hitDelayMinus.Size = UDim2.new(0.12,0,0,28)
hitDelayMinus.Position = UDim2.new(0.76,12,0,188)
hitDelayMinus.BackgroundColor3 = Color3.fromRGB(60, 190, 120)
hitDelayMinus.TextColor3 = Color3.new(1,1,1)
hitDelayMinus.Parent = frame

hitDelayPlus.MouseButton1Click:Connect(function()
    hitDelay = hitDelay + 0.1
    hitDelay = math.floor(hitDelay*100+0.5)/100
    hitDelayLabel.Text = "Delay Hit: "..hitDelay.."s"
end)

hitDelayMinus.MouseButton1Click:Connect(function()
    hitDelay = math.max(0.1, hitDelay - 0.1)
    hitDelay = math.floor(hitDelay*100+0.5)/100
    hitDelayLabel.Text = "Delay Hit: "..hitDelay.."s"
end)

-- ========================= PAINEL ARRASTÁVEL ============================
local dragging, offset
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        offset = Vector2.new(input.Position.X - frame.Position.X.Offset, input.Position.Y - frame.Position.Y.Offset)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        frame.Position = UDim2.new(0, input.Position.X - offset.X, 0, input.Position.Y - offset.Y)
    end
end)

-- ========================= RESPAWN ============================
plr.CharacterAdded:Connect(function()
    setSpeed(speed)
    if fly then startFly() end
    if noclip then startNoClip() end
    if autoHit then startAutoHit() end
end)

setSpeed(speed)
print("[Script] Painel carregado! Use os botões para ativar/desativar as funções.")
