-- =====================================================================
-- ROCKYLAB // PRO SHIFTLOCK & AIM-CAM EDITION (v1.0)
-- Created by Casper (fall-debug) | #ROCKYLAB
-- Features: Mobile Shiftlock Toggle, Draggable Button, Crosshair, Camera Offset
-- =====================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Bersihkan UI lama jika dieksekusi ulang
local oldGui = CoreGui:FindFirstChild("RockyLabShiftlock") or LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("RockyLabShiftlock")
if oldGui then oldGui:Destroy() end

-- =====================================================================
-- 1. STATE & KONFIGURASI
-- =====================================================================
local State = {
    Enabled = false,
    CameraOffset = Vector3.new(1.75, 0.2, 0),
    ShowCrosshair = true,
    ShowMiniPanel = false
}

-- =====================================================================
-- 2. PEMBUATAN UI (#ROCKYLAB DARK-RED EDITION)
-- =====================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RockyLabShiftlock"
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Crosshair di tengah layar (Muncul saat Shiftlock ON)
local CrosshairFrame = Instance.new("Frame")
CrosshairFrame.Name = "Crosshair"
CrosshairFrame.Size = UDim2.new(0, 20, 0, 20)
CrosshairFrame.Position = UDim2.new(0.5, -10, 0.5, -10)
CrosshairFrame.BackgroundTransparency = 1
CrosshairFrame.Visible = false
CrosshairFrame.Parent = ScreenGui

local Dot = Instance.new("Frame")
Dot.Size = UDim2.new(0, 4, 0, 4)
Dot.Position = UDim2.new(0.5, -2, 0.5, -2)
Dot.BackgroundColor3 = Color3.fromRGB(235, 45, 45)
Dot.BorderSizePixel = 0
Dot.Parent = CrosshairFrame
Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

local Ring = Instance.new("Frame")
Ring.Size = UDim2.new(0, 18, 0, 18)
Ring.Position = UDim2.new(0.5, -9, 0.5, -9)
Ring.BackgroundTransparency = 1
Ring.Parent = CrosshairFrame
Instance.new("UICorner", Ring).CornerRadius = UDim.new(1, 0)
local RingStroke = Instance.new("UIStroke", Ring)
RingStroke.Color = Color3.fromRGB(255, 255, 255)
RingStroke.Transparency = 0.35
RingStroke.Thickness = 1.2

-- Tombol Utama Shiftlock (Bisa digeser bebas di layar HP)
local ShiftBtn = Instance.new("TextButton")
ShiftBtn.Name = "ShiftlockToggleBtn"
ShiftBtn.Size = UDim2.new(0, 56, 0, 56)
ShiftBtn.Position = UDim2.new(1, -135, 0.55, -28)
ShiftBtn.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
ShiftBtn.Text = ""
ShiftBtn.Active = true
ShiftBtn.Draggable = true
ShiftBtn.Parent = ScreenGui
Instance.new("UICorner", ShiftBtn).CornerRadius = UDim.new(1, 0)

local BtnStroke = Instance.new("UIStroke", ShiftBtn)
BtnStroke.Color = Color3.fromRGB(210, 40, 40)
BtnStroke.Thickness = 2

local IconLabel = Instance.new("TextLabel")
IconLabel.Size = UDim2.new(1, 0, 0, 26)
IconLabel.Position = UDim2.new(0, 0, 0, 6)
IconLabel.BackgroundTransparency = 1
IconLabel.Text = "SL"
IconLabel.TextColor3 = Color3.fromRGB(235, 50, 50)
IconLabel.Font = Enum.Font.GothamBlack
IconLabel.TextSize = 16
IconLabel.Parent = ShiftBtn

local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(1, 0, 0, 16)
StatusText.Position = UDim2.new(0, 0, 1, -20)
StatusText.BackgroundTransparency = 1
StatusText.Text = "OFF"
StatusText.TextColor3 = Color3.fromRGB(170, 170, 180)
StatusText.Font = Enum.Font.GothamBold
StatusText.TextSize = 10
StatusText.Parent = ShiftBtn

-- Tombol Kecil Pengaturan (Gear) di samping tombol SL
local GearBtn = Instance.new("TextButton")
GearBtn.Name = "SettingsGear"
GearBtn.Size = UDim2.new(0, 26, 0, 26)
GearBtn.Position = UDim2.new(0, -10, 0, -6)
GearBtn.BackgroundColor3 = Color3.fromRGB(26, 26, 30)
GearBtn.Text = "+"
GearBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
GearBtn.Font = Enum.Font.GothamBold
GearBtn.TextSize = 14
GearBtn.Parent = ShiftBtn
Instance.new("UICorner", GearBtn).CornerRadius = UDim.new(1, 0)
local GearStroke = Instance.new("UIStroke", GearBtn)
GearStroke.Color = Color3.fromRGB(80, 80, 90)
GearStroke.Thickness = 1

-- Panel Pengaturan Mini
local MiniPanel = Instance.new("Frame")
MiniPanel.Name = "MiniPanel"
MiniPanel.Size = UDim2.new(0, 260, 0, 175)
MiniPanel.Position = UDim2.new(0.5, -130, 0.5, -87)
MiniPanel.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
MiniPanel.BorderSizePixel = 0
MiniPanel.Active = true
MiniPanel.Draggable = true
MiniPanel.Visible = false
MiniPanel.Parent = ScreenGui
Instance.new("UICorner", MiniPanel).CornerRadius = UDim.new(0, 8)
local PanelStroke = Instance.new("UIStroke", MiniPanel)
PanelStroke.Color = Color3.fromRGB(210, 40, 40)
PanelStroke.Thickness = 1.5

local PanelHeader = Instance.new("TextLabel")
PanelHeader.Size = UDim2.new(1, -35, 0, 30)
PanelHeader.Position = UDim2.new(0, 10, 0, 0)
PanelHeader.BackgroundTransparency = 1
PanelHeader.Text = "ROCKYLAB // SHIFTLOCK"
PanelHeader.TextColor3 = Color3.fromRGB(240, 240, 245)
PanelHeader.Font = Enum.Font.Code
PanelHeader.TextSize = 12
PanelHeader.TextXAlignment = Enum.TextXAlignment.Left
PanelHeader.Parent = MiniPanel

local ClosePanel = Instance.new("TextButton")
ClosePanel.Size = UDim2.new(0, 22, 0, 22)
ClosePanel.Position = UDim2.new(1, -26, 0, 4)
ClosePanel.BackgroundColor3 = Color3.fromRGB(185, 35, 35)
ClosePanel.Text = "X"
ClosePanel.TextColor3 = Color3.fromRGB(255, 255, 255)
ClosePanel.Font = Enum.Font.GothamBold
ClosePanel.TextSize = 11
ClosePanel.Parent = MiniPanel
Instance.new("UICorner", ClosePanel).CornerRadius = UDim.new(0, 5)

GearBtn.MouseButton1Click:Connect(function()
    MiniPanel.Visible = not MiniPanel.Visible
end)
ClosePanel.MouseButton1Click:Connect(function()
    MiniPanel.Visible = false
end)

-- Opsi di dalam Mini Panel
local SideBtn = Instance.new("TextButton")
SideBtn.Size = UDim2.new(1, -16, 0, 30)
SideBtn.Position = UDim2.new(0, 8, 0, 36)
SideBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
SideBtn.Text = "Posisi Bahu: Kanan (1.75)"
SideBtn.TextColor3 = Color3.fromRGB(235, 235, 240)
SideBtn.Font = Enum.Font.GothamSemibold
SideBtn.TextSize = 11
SideBtn.Parent = MiniPanel
Instance.new("UICorner", SideBtn).CornerRadius = UDim.new(0, 5)

local offsetMode = 1
SideBtn.MouseButton1Click:Connect(function()
    offsetMode = (offsetMode % 3) + 1
    if offsetMode == 1 then
        State.CameraOffset = Vector3.new(1.75, 0.2, 0)
        SideBtn.Text = "Posisi Bahu: Kanan (1.75)"
    elseif offsetMode == 2 then
        State.CameraOffset = Vector3.new(-1.75, 0.2, 0)
        SideBtn.Text = "Posisi Bahu: Kiri (-1.75)"
    else
        State.CameraOffset = Vector3.new(0, 0.5, 0)
        SideBtn.Text = "Posisi Bahu: Tengah TPS (0)"
    end
end)

local CrossBtn = Instance.new("TextButton")
CrossBtn.Size = UDim2.new(1, -16, 0, 30)
CrossBtn.Position = UDim2.new(0, 8, 0, 72)
CrossBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
CrossBtn.Text = "Crosshair Tengah: ON"
CrossBtn.TextColor3 = Color3.fromRGB(235, 235, 240)
CrossBtn.Font = Enum.Font.GothamSemibold
CrossBtn.TextSize = 11
CrossBtn.Parent = MiniPanel
Instance.new("UICorner", CrossBtn).CornerRadius = UDim.new(0, 5)

CrossBtn.MouseButton1Click:Connect(function()
    State.ShowCrosshair = not State.ShowCrosshair
    CrossBtn.Text = "Crosshair Tengah: " .. (State.ShowCrosshair and "ON" or "OFF")
    CrosshairFrame.Visible = State.Enabled and State.ShowCrosshair
end)

local InfoHint = Instance.new("TextLabel")
InfoHint.Size = UDim2.new(1, -16, 0, 55)
InfoHint.Position = UDim2.new(0, 8, 0, 108)
InfoHint.BackgroundTransparency = 1
InfoHint.Text = "Tips: Geser tombol bulat 'SL' ke area layar yang paling nyaman buat jempolmu!"
InfoHint.TextColor3 = Color3.fromRGB(165, 165, 175)
InfoHint.Font = Enum.Font.Gotham
InfoHint.TextSize = 10
InfoHint.TextWrapped = true
InfoHint.Parent = MiniPanel

-- =====================================================================
-- 3. LOGIKA SHIFTLOCK REAL-TIME
-- =====================================================================
local function UpdateShiftlockVisual()
    if State.Enabled then
        BtnStroke.Color = Color3.fromRGB(45, 220, 95)
        IconLabel.TextColor3 = Color3.fromRGB(45, 220, 95)
        StatusText.Text = "ON"
        StatusText.TextColor3 = Color3.fromRGB(45, 220, 95)
        CrosshairFrame.Visible = State.ShowCrosshair
    else
        BtnStroke.Color = Color3.fromRGB(210, 40, 40)
        IconLabel.TextColor3 = Color3.fromRGB(235, 50, 50)
        StatusText.Text = "OFF"
        StatusText.TextColor3 = Color3.fromRGB(170, 170, 180)
        CrosshairFrame.Visible = false

        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.AutoRotate = true
            hum.CameraOffset = Vector3.zero
        end
    end
end

ShiftBtn.MouseButton1Click:Connect(function()
    State.Enabled = not State.Enabled
    UpdateShiftlockVisual()
end)

RunService.RenderStepped:Connect(function()
    if not State.Enabled then return end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")

    if hum and root and hum.Health > 0 then
        hum.AutoRotate = false
        hum.CameraOffset = hum.CameraOffset:Lerp(State.CameraOffset, 0.25)

        local camLook = Camera.CFrame.LookVector
        local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
        if flatLook.Magnitude > 0.001 then
            local targetCF = CFrame.lookAt(root.Position, root.Position + flatLook)
            root.CFrame = root.CFrame:Lerp(targetCF, 0.45)
        end
    end
end)
