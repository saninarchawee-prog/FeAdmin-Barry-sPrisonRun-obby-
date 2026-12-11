--[[
    Project: Custom Admin GUI with Command Bar + Chat Command + Shared Admin System
    Target: Mobile / Delta Executor Compatible
    Commands: ;cmd, admin, unadmin, killtrap, unkilltrap, punch, unpunch, freeze,
              fire, unfire, esp, unesp, gun, kill, loopkill, unloopkill, fling,
              loopfling, unloopfling, god, speed, jumppower, noclip, fullbright, rejoin
]]

if _G.CustomAdminBarLoaded then
    _G.CustomAdminBarLoaded:Destroy()
end

if _G.LoopKillConnections then
    for _, conn in pairs(_G.LoopKillConnections) do if conn then conn:Disconnect() end end
end
if _G.LoopFlingConnections then
    for _, conn in pairs(_G.LoopFlingConnections) do if conn then conn:Disconnect() end end
end
if _G.ESPConnections then
    for _, conn in pairs(_G.ESPConnections) do if conn then conn:Disconnect() end end
end
if _G.PunchCharConn then
    _G.PunchCharConn:Disconnect()
    _G.PunchCharConn = nil
end
if _G.ChatCmdConn then
    _G.ChatCmdConn:Disconnect()
    _G.ChatCmdConn = nil
end
if _G.AdminChatConns then
    for _, conn in pairs(_G.AdminChatConns) do if conn then conn:Disconnect() end end
end

_G.LoopKillConnections = {}
_G.LoopFlingConnections = {}
_G.ESPConnections = {}
_G.AdminChatConns = {}
_G.AdminUsers = {}
_G.KillTrapParts = _G.KillTrapParts or {}
_G.FireActive = false
_G.FireTargetMode = "other"
_G.FireExcludeSelf = false
_G.ESPEnabled = false
_G.PunchClosed = false

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Create main ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomAdminBarUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

if syn and syn.protect_gui then
    syn.protect_gui(ScreenGui)
    ScreenGui.Parent = game:GetService("CoreGui")
elseif gethui then
    ScreenGui.Parent = gethui()
else
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

_G.CustomAdminBarLoaded = ScreenGui

-- Main command bar frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -175, 0.85, -25)
MainFrame.Size = UDim2.new(0, 350, 0, 45)
MainFrame.Active = true
MainFrame.Draggable = true

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(60, 60, 60)
UIStroke.Thickness = 1
UIStroke.Parent = MainFrame

local PrefixLabel = Instance.new("TextLabel")
PrefixLabel.Parent = MainFrame
PrefixLabel.BackgroundTransparency = 1
PrefixLabel.Position = UDim2.new(0, 10, 0, 0)
PrefixLabel.Size = UDim2.new(0, 30, 1, 0)
PrefixLabel.Font = Enum.Font.GothamBold
PrefixLabel.Text = ">"
PrefixLabel.TextColor3 = Color3.fromRGB(0, 255, 128)
PrefixLabel.TextSize = 16

local CommandBox = Instance.new("TextBox")
CommandBox.Name = "CommandBox"
CommandBox.Parent = MainFrame
CommandBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
CommandBox.BackgroundTransparency = 1
CommandBox.Position = UDim2.new(0, 40, 0, 0)
CommandBox.Size = UDim2.new(1, -90, 1, 0)
CommandBox.ClearTextOnFocus = false
CommandBox.Font = Enum.Font.Gotham
CommandBox.PlaceholderText = "Type in GUI or Chat, e.g. ;cmd, admin other..."
CommandBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
CommandBox.Text = ""
CommandBox.TextColor3 = Color3.fromRGB(255, 255, 255)
CommandBox.TextSize = 14
CommandBox.TextXAlignment = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = MainFrame
CloseBtn.BackgroundTransparency = 1
CloseBtn.Position = UDim2.new(1, -40, 0, 0)
CloseBtn.Size = UDim2.new(0, 40, 1, 0)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
CloseBtn.TextSize = 14

-- ==========================================
-- Get HitRemoteEvent Helper
-- ==========================================
local function GetHitRemote()
    local shopFolder = ReplicatedStorage:FindFirstChild("ShopAssetsFolder")
    local assetRemotes = shopFolder and shopFolder:FindFirstChild("AssetRemotes")
    local batonRemotes = assetRemotes and assetRemotes:FindFirstChild("BatonRemotes")
    return batonRemotes and batonRemotes:FindFirstChild("HitRemote")
end

-- ==========================================
-- KillTrap System (killtrap / unkilltrap)
-- ==========================================
local function KillPlayerWithRemote(targetChar)
    local HitRemoteEvent = GetHitRemote()
    if not HitRemoteEvent or not targetChar then return end

    local hrp = targetChar:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local args = {
        "BasicBaton",
        hrp.CFrame,
        {
            BlockDamage = 15,
            HasIdleVFX = false,
            Damage = math.huge,
            SwingSound = "rbxassetid://9113305619",
            DefaultDamage = 10,
            Force = 25,
            ImpactSound = {
                "rbxassetid://6931263860"
            },
            AnimationName = "WeaponAnimation",
            PassiveAbility = false,
            TargetSound = {
                "rbxassetid://9117969717"
            },
            Name = "BasicBaton",
            PassiveChance = 5,
            SpecialBuildup = 12,
            LoopSound = false
        },
        targetChar,
        false,
        false,
        false
    }
    pcall(function()
        HitRemoteEvent:FireServer(unpack(args))
    end)
end

local function RestoreSingleKillTrap(part)
    local data = _G.KillTrapParts[part]
    if data then
        if data.TouchConn then
            data.TouchConn:Disconnect()
        end
        if part and part.Parent then
            part.Color = data.OriginalColor
            part.Material = data.OriginalMaterial
            part.Transparency = data.OriginalTransparency
        end
        _G.KillTrapParts[part] = nil
    end
end

local function UnKillTrapAll()
    for part, _ in pairs(_G.KillTrapParts) do
        RestoreSingleKillTrap(part)
    end
    _G.KillTrapParts = {}
end

local function SetKillTrapTarget()
    local target = Mouse.Target
    if not target or not target:IsA("BasePart") then return end

    local myChar = LocalPlayer.Character
    if myChar and target:IsDescendantOf(myChar) then return end

    if _G.KillTrapParts[target] then
        RestoreSingleKillTrap(target)
    end

    local originalColor = target.Color
    local originalMaterial = target.Material
    local originalTransparency = target.Transparency

    target.Color = Color3.fromRGB(255, 0, 0)
    target.Material = Enum.Material.Neon
    target.Transparency = 0.25

    local hitCooldown = {}
    local touchConn = target.Touched:Connect(function(hitPart)
        if not hitPart or not hitPart.Parent then return end
        local touchedChar = hitPart:FindFirstAncestorOfClass("Model")
        if not touchedChar then return end

        local touchedPlayer = Players:GetPlayerFromCharacter(touchedChar)
        if not touchedPlayer or touchedPlayer == LocalPlayer then return end

        local hum = touchedChar:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end

        if not hitCooldown[touchedPlayer] then
            hitCooldown[touchedPlayer] = true
            KillPlayerWithRemote(touchedChar)
            task.delay(0.35, function()
                hitCooldown[touchedPlayer] = nil
            end)
        end
    end)

    _G.KillTrapParts[target] = {
        OriginalColor = originalColor,
        OriginalMaterial = originalMaterial,
        OriginalTransparency = originalTransparency,
        TouchConn = touchConn
    }
end

-- ==========================================
-- ESP System (Highlight + Name Tag)
-- ==========================================
local function RemoveESPFromCharacter(char)
    if not char then return end
    local hl = char:FindFirstChild("CustomAdminESP")
    if hl then hl:Destroy() end
    local head = char:FindFirstChild("Head")
    if head then
        local tag = head:FindFirstChild("CustomAdminESPTag")
        if tag then tag:Destroy() end
    end
end

local function ApplyESPToCharacter(player, char)
    if not _G.ESPEnabled or player == LocalPlayer or not char then return end
    RemoveESPFromCharacter(char)

    local highlight = Instance.new("Highlight")
    highlight.Name = "CustomAdminESP"
    highlight.FillColor = Color3.fromRGB(255, 50, 50)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = char
    highlight.Parent = char

    local head = char:WaitForChild("Head", 5)
    if head and _G.ESPEnabled then
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "CustomAdminESPTag"
        billboard.Adornee = head
        billboard.Size = UDim2.new(0, 140, 0, 30)
        billboard.StudsOffset = Vector3.new(0, 2.2, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = head

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Parent = billboard
        nameLabel.BackgroundTransparency = 1
        nameLabel.Size = UDim2.new(1, 0, 1, 0)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.Text = player.DisplayName .. " (@" .. player.Name .. ")"
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.TextStrokeTransparency = 0.2
        nameLabel.TextSize = 12
    end
end

local function DisableESP()
    _G.ESPEnabled = false
    for _, conn in pairs(_G.ESPConnections) do
        if conn then conn:Disconnect() end
    end
    _G.ESPConnections = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            RemoveESPFromCharacter(player.Character)
        end
    end
end

local function EnableESP()
    DisableESP()
    _G.ESPEnabled = true

    local function HookPlayer(player)
        if player == LocalPlayer then return end
        if player.Character then
            task.spawn(ApplyESPToCharacter, player, player.Character)
        end
        local charConn = player.CharacterAdded:Connect(function(newChar)
            task.wait(0.2)
            ApplyESPToCharacter(player, newChar)
        end)
        table.insert(_G.ESPConnections, charConn)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        HookPlayer(player)
    end

    local joinConn = Players.PlayerAdded:Connect(HookPlayer)
    table.insert(_G.ESPConnections, joinConn)
end

-- ==========================================
-- Punch System (R6 & R15 Fling + HitRemote)
-- ==========================================
local function DisablePunch()
    _G.PunchClosed = true
    if _G.PunchCharConn then
        _G.PunchCharConn:Disconnect()
        _G.PunchCharConn = nil
    end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp and bp:FindFirstChild("Punch") then
        bp.Punch:Destroy()
    end
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Punch") then
        char.Punch:Destroy()
    end
end

local function EnablePunch()
    DisablePunch()
    _G.PunchClosed = false

    local PunchTime = 30
    local Power = 50
    local Damage = math.huge

    local function firePunchHitRemote(targetChar, targetHumanoid)
        local HitRemoteEvent = GetHitRemote()
        if not HitRemoteEvent then return end
        if not targetChar or not targetHumanoid or targetHumanoid.Health <= 0 then return end
        local hrp = targetChar:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local args = {
            "BasicBaton",
            hrp.CFrame,
            {
                BlockDamage = 15,
                HasIdleVFX = false,
                Damage = Damage,
                SwingSound = "rbxassetid://9113305619",
                DefaultDamage = 10,
                Force = 25,
                ImpactSound = {
                    "rbxassetid://6931263860"
                },
                AnimationName = "WeaponAnimation",
                PassiveAbility = false,
                TargetSound = {
                    "rbxassetid://9117969717"
                },
                Name = "BasicBaton",
                PassiveChance = 5,
                SpecialBuildup = 12,
                LoopSound = false
            },
            targetChar,
            false,
            false,
            false
        }
        pcall(function()
            HitRemoteEvent:FireServer(unpack(args))
        end)
    end

    local function DoTheThing()
        if _G.PunchClosed then return end
        local Character = LocalPlayer.Character
        if not Character then return end

        local RightArm = (Character:WaitForChild("Right Arm", 1) or Character:WaitForChild("RightLowerArm"))
        local Humanoid = Character:WaitForChild("Humanoid")
        local RigType = Humanoid.RigType

        local bp = LocalPlayer:WaitForChild("Backpack")
        if bp:FindFirstChild("Punch") then bp.Punch:Destroy() end
        if Character:FindFirstChild("Punch") then Character.Punch:Destroy() end

        local PunchTool = Instance.new("Tool", bp)
        PunchTool.RequiresHandle = false
        PunchTool.Name = "Punch"
        PunchTool.ToolTip = "Punch anything really"

        local Punching = false
        local Anim = Instance.new("Animation", PunchTool)
        if RigType == Enum.HumanoidRigType.R6 then
            Anim.AnimationId = "rbxassetid://28156406"
        else
            Anim.AnimationId = "rbxassetid://10717116749"
        end

        local Track = Humanoid:LoadAnimation(Anim)
        local backspaceConn
        backspaceConn = UserInputService.InputBegan:Connect(function(Input, Processed)
            if Processed then return end
            if Input.KeyCode == Enum.KeyCode.Backspace then
                if backspaceConn then backspaceConn:Disconnect() end
                DisablePunch()
                print("Punch Closed")
            end
        end)

        PunchTool.Activated:Connect(function()
            if not Punching and not _G.PunchClosed then
                Punching = true
                Track:Play()
                if RigType == Enum.HumanoidRigType.R6 then
                    task.wait(0.2)
                    Track:AdjustSpeed(3)
                else
                    Track.TimePosition = 1.65
                    Track.Looped = false
                    Track:AdjustSpeed(1.1)
                end

                local Times = 0
                local hitPlayers = {}
                RightArm.CanCollide = true
                for _, Part in RightArm:GetTouchingParts() do
                    local targetChar = Part.Parent
                    if targetChar and not Part:IsDescendantOf(Character) then
                        local targetHumanoid = targetChar:FindFirstChildWhichIsA("Humanoid")
                        if targetHumanoid then
                            if Players:GetPlayerFromCharacter(targetChar) == nil then
                                targetHumanoid.Health -= 50
                                targetHumanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
                            elseif not hitPlayers[targetChar] then
                                hitPlayers[targetChar] = true
                                firePunchHitRemote(targetChar, targetHumanoid)
                            end
                        end
                    end
                end

                repeat
                    RunService.Heartbeat:Wait()
                    RightArm.CanCollide = true
                    for _, Part in RightArm:GetTouchingParts() do
                        local targetChar = Part.Parent
                        if targetChar and not Part:IsDescendantOf(Character) and not hitPlayers[targetChar] then
                            local targetPlayer = Players:GetPlayerFromCharacter(targetChar)
                            if targetPlayer then
                                local targetHumanoid = targetChar:FindFirstChildWhichIsA("Humanoid")
                                if targetHumanoid then
                                    hitPlayers[targetChar] = true
                                    firePunchHitRemote(targetChar, targetHumanoid)
                                end
                            end
                        end
                    end

                    Times += 1
                    local root = Character:FindFirstChild("HumanoidRootPart")
                    local vel, movel = nil, 0.1
                    while not (Character and Character.Parent and root and root.Parent) do
                        RunService.Heartbeat:Wait()
                        root = Character:FindFirstChild("HumanoidRootPart")
                    end
                    vel = root.Velocity
                    root.Velocity = vel * Power + Vector3.new(0, Power, 0)
                    RunService.RenderStepped:Wait()
                    if Character and Character.Parent and root and root.Parent then
                        root.Velocity = vel
                    end
                    RunService.Stepped:Wait()
                    if Character and Character.Parent and root and root.Parent then
                        root.Velocity = vel + Vector3.new(0, movel, 0)
                        movel = movel * -1
                    end
                until Times == PunchTime or _G.PunchClosed

                Punching = false
            end
        end)
    end

    task.spawn(function()
        while not LocalPlayer.Character do task.wait(0.1) end
        DoTheThing()
    end)

    _G.PunchCharConn = LocalPlayer.CharacterAdded:Connect(function()
        if not _G.PunchClosed then
            task.wait(0.2)
            DoTheThing()
        end
    end)
end

-- ==========================================
-- Command List Window (;cmd)
-- ==========================================
local CmdListFrame = Instance.new("Frame")
CmdListFrame.Name = "CmdListFrame"
CmdListFrame.Parent = ScreenGui
CmdListFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
CmdListFrame.BorderSizePixel = 0
CmdListFrame.Position = UDim2.new(0.5, -150, 0.25, 0)
CmdListFrame.Size = UDim2.new(0, 300, 0, 230)
CmdListFrame.Visible = false
CmdListFrame.Active = true
CmdListFrame.Draggable = true

local CmdCorner = Instance.new("UICorner")
CmdCorner.CornerRadius = UDim.new(0, 8)
CmdCorner.Parent = CmdListFrame

local CmdStroke = Instance.new("UIStroke")
CmdStroke.Color = Color3.fromRGB(60, 60, 60)
CmdStroke.Thickness = 1
CmdStroke.Parent = CmdListFrame

local CmdTopBar = Instance.new("Frame")
CmdTopBar.Parent = CmdListFrame
CmdTopBar.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
CmdTopBar.BorderSizePixel = 0
CmdTopBar.Size = UDim2.new(1, 0, 0, 32)

local CmdTopCorner = Instance.new("UICorner")
CmdTopCorner.CornerRadius = UDim.new(0, 8)
CmdTopCorner.Parent = CmdTopBar

local CmdTitle = Instance.new("TextLabel")
CmdTitle.Parent = CmdTopBar
CmdTitle.BackgroundTransparency = 1
CmdTitle.Position = UDim2.new(0, 10, 0, 0)
CmdTitle.Size = UDim2.new(1, -45, 1, 0)
CmdTitle.Font = Enum.Font.GothamBold
CmdTitle.Text = "COMMANDS (;cmd)"
CmdTitle.TextColor3 = Color3.fromRGB(0, 255, 128)
CmdTitle.TextSize = 13
CmdTitle.TextXAlignment = Enum.TextXAlignment.Left

local CmdCloseBtn = Instance.new("TextButton")
CmdCloseBtn.Parent = CmdTopBar
CmdCloseBtn.BackgroundTransparency = 1
CmdCloseBtn.Position = UDim2.new(1, -32, 0, 0)
CmdCloseBtn.Size = UDim2.new(0, 32, 1, 0)
CmdCloseBtn.Font = Enum.Font.GothamBold
CmdCloseBtn.Text = "X"
CmdCloseBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
CmdCloseBtn.TextSize = 13

CmdCloseBtn.MouseButton1Click:Connect(function()
    CmdListFrame.Visible = false
end)

local CmdScroll = Instance.new("ScrollingFrame")
CmdScroll.Parent = CmdListFrame
CmdScroll.Active = true
CmdScroll.BackgroundTransparency = 1
CmdScroll.BorderSizePixel = 0
CmdScroll.Position = UDim2.new(0, 8, 0, 40)
CmdScroll.Size = UDim2.new(1, -16, 1, -48)
CmdScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
CmdScroll.ScrollBarThickness = 4

local CmdLayout = Instance.new("UIListLayout")
CmdLayout.Parent = CmdScroll
CmdLayout.SortOrder = Enum.SortOrder.LayoutOrder
CmdLayout.Padding = UDim.new(0, 5)

CmdLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    CmdScroll.CanvasSize = UDim2.new(0, 0, 0, CmdLayout.AbsoluteContentSize.Y + 8)
end)

local function AddCmdRow(cmdText, descText, fillText)
    local RowBtn = Instance.new("TextButton")
    RowBtn.Parent = CmdScroll
    RowBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
    RowBtn.BorderSizePixel = 0
    RowBtn.Size = UDim2.new(1, 0, 0, 30)
    RowBtn.Font = Enum.Font.GothamSemibold
    RowBtn.Text = "  " .. cmdText .. " - " .. descText
    RowBtn.TextColor3 = Color3.fromRGB(235, 235, 235)
    RowBtn.TextSize = 12
    RowBtn.TextXAlignment = Enum.TextXAlignment.Left

    local RowCorner = Instance.new("UICorner")
    RowCorner.CornerRadius = UDim.new(0, 6)
    RowCorner.Parent = RowBtn

    RowBtn.MouseButton1Click:Connect(function()
        CommandBox.Text = fillText or cmdText
        CommandBox:CaptureFocus()
    end)
end

local function ToggleCmdList()
    CmdListFrame.Visible = not CmdListFrame.Visible
end

-- ==========================================
-- Gun Tool Generator (gun command)
-- ==========================================
local function GiveGun()
    local HitRemoteEvent = GetHitRemote()
    if not HitRemoteEvent then return end

    local c = LocalPlayer.Character
    if not c then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum or hum.RigType ~= Enum.HumanoidRigType.R15 then return end

    local oldBackpackGun = LocalPlayer.Backpack:FindFirstChild("Gun")
    if oldBackpackGun then oldBackpackGun:Destroy() end
    local oldCharGun = c:FindFirstChild("Gun")
    if oldCharGun then oldCharGun:Destroy() end

    local shootingSpeed = 1.3
    local reloadSpeed = 0.8
    local recoilVelocityXfrom = math.rad(25)
    local recoilVelocityXto = math.rad(-5)
    local recoilXcatch = math.rad(220)
    local recoilVelocityYfrom = math.rad(15)
    local recoilVelocityYto = math.rad(-15)
    local recoilYcatch = math.rad(200)

    local min = math.min
    local max = math.max
    local mrandom = math.random
    local angles = CFrame.Angles
    local cam = Workspace.CurrentCamera

    local shootAnim = Instance.new("Animation")
    shootAnim.AnimationId = "rbxassetid://4713811763"
    local shootTrack = hum:LoadAnimation(shootAnim)
    shootTrack.Priority = Enum.AnimationPriority.Action4
    shootTrack.Looped = true

    local reloadAnim = Instance.new("Animation")
    reloadAnim.AnimationId = "rbxassetid://3972131105"
    local reloadTrack = hum:LoadAnimation(reloadAnim)
    reloadTrack.Priority = Enum.AnimationPriority.Action3
    reloadTrack.Looped = false

    local Tool = Instance.new("Tool")
    Tool.Name = "Gun"
    Tool.RequiresHandle = false
    Tool.CanBeDropped = false
    Tool.Parent = LocalPlayer.Backpack

    local equipped = false
    local reloading = false
    local currentRecoilVelocityX = 0
    local currentRecoilVelocityY = 0

    Tool.Equipped:Connect(function()
        equipped = true
        if not reloading and shootTrack and not shootTrack.IsPlaying then
            shootTrack:Play(0.1, 1, shootingSpeed)
        end
    end)

    Tool.Unequipped:Connect(function()
        equipped = false
        reloading = false
        if shootTrack.IsPlaying then shootTrack:Stop(0.1) end
        if reloadTrack.IsPlaying then reloadTrack:Stop(0.1) end
    end)

    local function getTargetCharacter()
        local target = Mouse.Target
        if not target then return nil end

        local model = target.Parent
        if model:IsA("Accessory") or model:IsA("Hat") then
            model = model.Parent
        end

        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local hrp = model:FindFirstChild("HumanoidRootPart")

        if humanoid and hrp and model ~= c and humanoid.Health > 0 then
            return model, hrp
        end

        return nil
    end

    Tool.Activated:Connect(function()
        if not equipped or reloading then return end

        reloading = true

        if shootTrack.IsPlaying then shootTrack:Stop(0.05) end
        currentRecoilVelocityX = currentRecoilVelocityX + (recoilVelocityXfrom + mrandom() * (recoilVelocityXto - recoilVelocityXfrom))
        currentRecoilVelocityY = currentRecoilVelocityY + (recoilVelocityYfrom + mrandom() * (recoilVelocityYto - recoilVelocityYfrom))

        local targetChar, targetHrp = getTargetCharacter()
        if targetChar and targetHrp then
            local args = {
                "BasicBaton",
                targetHrp.CFrame,
                {
                    BlockDamage = 15,
                    HasIdleVFX = false,
                    Damage = math.huge,
                    SwingSound = "rbxassetid://9113305619",
                    DefaultDamage = 10,
                    Force = 25,
                    ImpactSound = {
                        "rbxassetid://6931263860"
                    },
                    AnimationName = "WeaponAnimation",
                    PassiveAbility = false,
                    TargetSound = {
                        "rbxassetid://9117969717"
                    },
                    Name = "BasicBaton",
                    PassiveChance = 5,
                    SpecialBuildup = 12,
                    LoopSound = false
                },
                targetChar,
                false,
                false,
                false
            }
            HitRemoteEvent:FireServer(unpack(args))
        end

        reloadTrack:Play(0.05, 1, reloadSpeed)

        task.delay(reloadSpeed, function()
            if not equipped then return end
            reloading = false
            if reloadTrack.IsPlaying then reloadTrack:Stop(0.1) end

            if equipped and not shootTrack.IsPlaying then
                shootTrack:Play(0.1, 1, shootingSpeed)
            end
        end)
    end)

    local lastsine = os.clock()
    local rendersteppedCon
    rendersteppedCon = RunService.RenderStepped:Connect(function()
        if not c:IsDescendantOf(Workspace) or not Tool.Parent then
            rendersteppedCon:Disconnect()
            if Tool and Tool.Parent then Tool:Destroy() end
            return
        end

        local sine = os.clock()
        local delta = sine - lastsine
        lastsine = sine

        cam.CFrame = cam.CFrame * angles(currentRecoilVelocityX * delta, currentRecoilVelocityY * delta, 0)
        if currentRecoilVelocityX > 0 then
            currentRecoilVelocityX = max(0, currentRecoilVelocityX - recoilXcatch * delta)
        elseif currentRecoilVelocityX < 0 then
            currentRecoilVelocityX = min(0, currentRecoilVelocityX + recoilXcatch * delta)
        end
        if currentRecoilVelocityY > 0 then
            currentRecoilVelocityY = max(0, currentRecoilVelocityY - recoilYcatch * delta)
        elseif currentRecoilVelocityY < 0 then
            currentRecoilVelocityY = min(0, currentRecoilVelocityY + recoilYcatch * delta)
        end
    end)
end

-- ==========================================
-- Target Resolver (supports excludeSelf for delegated admins)
-- ==========================================
local function GetTargets(targetStr, excludeSelf)
    local targets = {}
    if not targetStr or targetStr == "" then return targets end
    targetStr = string.lower(targetStr)

    if targetStr == "all" then
        for _, player in ipairs(Players:GetPlayers()) do
            if not (excludeSelf and player == LocalPlayer) then
                table.insert(targets, player)
            end
        end
    elseif targetStr == "other" or targetStr == "others" then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                table.insert(targets, player)
            end
        end
    elseif targetStr == "me" then
        if not excludeSelf then
            table.insert(targets, LocalPlayer)
        end
    else
        for _, player in ipairs(Players:GetPlayers()) do
            if not (excludeSelf and player == LocalPlayer) then
                local pName = string.lower(player.Name)
                local dName = string.lower(player.DisplayName)
                if string.sub(pName, 1, #targetStr) == targetStr or string.sub(dName, 1, #targetStr) == targetStr then
                    table.insert(targets, player)
                end
            end
        end
    end
    return targets
end

local function FireBatonRemote(targetPlayer, damageAmount)
    local HitRemoteEvent = GetHitRemote()
    if not HitRemoteEvent then return end

    local character = targetPlayer.Character
    if not character then return end

    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local args = {
        "BasicBaton",
        hrp.CFrame,
        {
            BlockDamage = 15,
            HasIdleVFX = false,
            Damage = damageAmount,
            SwingSound = "rbxassetid://9113305619",
            DefaultDamage = 10,
            Force = 25,
            ImpactSound = {
                "rbxassetid://6931263860"
            },
            AnimationName = "WeaponAnimation",
            PassiveAbility = false,
            TargetSound = {
                "rbxassetid://9117969717"
            },
            Name = "BasicBaton",
            PassiveChance = 5,
            SpecialBuildup = 12,
            LoopSound = false
        },
        character,
        false,
        false,
        false
    }
    HitRemoteEvent:FireServer(unpack(args))
end

local function FireFling(targetPlayer)
    local HitRemoteEvent = GetHitRemote()
    if not HitRemoteEvent then return end

    local targetChar = targetPlayer.Character
    if not targetChar then return end

    local args = {
        "JusticeBaton",
        Vector3.new(2555, 2555, 2555),
        {
            SwingSound = "rbxassetid://9113305619",
            HasIdleVFX = false,
            Damage = 0,
            BlockDamage = 40,
            DefaultDamage = 10,
            Force = 12772,
            AnimationName = "WeaponAnimation",
            ImpactSound = {
                "rbxassetid://6815"
            },
            Name = "JusticeBaton",
            TargetSound = {
                "rbxassetid://6875009415"
            },
            PassiveAbility = false,
            PassiveChance = 5,
            SpecialBuildup = 15,
            LoopSound = true
        },
        targetChar,
        false,
        true,
        false
    }
    HitRemoteEvent:FireServer(unpack(args))
end

-- ==========================================
-- Freeze System (IceBow targeting all / other / me / name)
-- ==========================================
local function RunFreeze(targetArg, excludeSelf)
    task.spawn(function()
        local alreadyExecutedFlag = LocalPlayer:FindFirstChild("HasGivenIceBow")
        if not alreadyExecutedFlag then
            alreadyExecutedFlag = Instance.new("BoolValue")
            alreadyExecutedFlag.Name = "HasGivenIceBow"
            alreadyExecutedFlag.Value = true
            alreadyExecutedFlag.Parent = LocalPlayer

            local args = {
                "IceBow",
                true,
                true
            }
            local shopFolder = ReplicatedStorage:FindFirstChild("ShopAssetsFolder")
            local assetRemotes = shopFolder and shopFolder:FindFirstChild("AssetRemotes")
            local sendToolRemote = assetRemotes and assetRemotes:FindFirstChild("SendTool")
            if sendToolRemote then
                sendToolRemote:FireServer(unpack(args))
            end
        else
            local backpack = LocalPlayer:WaitForChild("Backpack")
            local tool = backpack and backpack:FindFirstChild("IceBow")
            if tool then
                tool.Parent = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            end
        end

        local localCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local iceBow = localCharacter:WaitForChild("IceBow", 5)
        if not iceBow then
            local backpack = LocalPlayer:WaitForChild("Backpack")
            iceBow = backpack and backpack:FindFirstChild("IceBow")
            if iceBow then
                iceBow.Parent = localCharacter
            end
        end

        if iceBow then
            local goFolder = iceBow:WaitForChild("go", 5)
            local shootEvent = goFolder and goFolder:WaitForChild("ShootEvent", 5)
            if shootEvent then
                local targets = GetTargets(targetArg or "other", excludeSelf)
                for _, player in ipairs(targets) do
                    if player.Character then
                        shootEvent:FireServer(player.Character)
                    end
                end
            end
        end
    end)
end

-- ==========================================
-- Fire System (FlameBaton targeting all / other / me / name)
-- ==========================================
local function createFlameArgs(position)
    return {
        "FlameBaton",
        position,
        {
            BlockDamage = 13,
            SpecialCooldown = 5,
            HasIdleVFX = true,
            Damage = 15,
            SwingSound = "rbxassetid://9115",
            DefaultDamage = 15,
            Force = 12,
            ImpactSound = {
                "rbxassetid://9112"
            },
            AnimationName = "WeaponAnimation",
            PassiveAbility = true,
            TargetSound = {
                "rbxassetid://119"
            },
            Name = "FlameBaton",
            PassiveChance = 15,
            SpecialBuildup = 14,
            LoopSound = true
        },
        false,
        false,
        false,
        false
    }
end

local function StartFireLoop(targetArg, excludeSelf)
    _G.FireTargetMode = targetArg or "other"
    _G.FireExcludeSelf = excludeSelf or false
    if _G.FireActive then return end
    _G.FireActive = true

    task.spawn(function()
        while _G.FireActive and _G.CustomAdminBarLoaded do
            local hitRemote = GetHitRemote()
            if hitRemote then
                local targets = GetTargets(_G.FireTargetMode, _G.FireExcludeSelf)
                for _, player in ipairs(targets) do
                    local character = player.Character
                    if character and character:FindFirstChild("HumanoidRootPart") then
                        local partsToTarget = {"Head", "UpperTorso", "LeftUpperLeg"}
                        for _, partName in ipairs(partsToTarget) do
                            local part = character:FindFirstChild(partName)
                            if part then
                                local args = createFlameArgs(part.Position)
                                hitRemote:FireServer(unpack(args))
                            end
                        end
                    end
                end
            end
            task.wait()
        end
    end)
end

local function StopFireLoop()
    _G.FireActive = false
end

local function StartLoopKill(targetPlayer)
    if not targetPlayer then return end
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not targetPlayer or not targetPlayer.Parent then
            if conn then conn:Disconnect() end
            return
        end
        FireBatonRemote(targetPlayer, math.huge)
    end)
    table.insert(_G.LoopKillConnections, conn)
end

local function StartLoopFling(targetPlayer)
    if not targetPlayer then return end
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not targetPlayer or not targetPlayer.Parent then
            if conn then conn:Disconnect() end
            return
        end
        FireFling(targetPlayer)
    end)
    table.insert(_G.LoopFlingConnections, conn)
end

-- ==========================================
-- Shared Admin System (admin / unadmin)
-- ==========================================
local OwnerOnlyCommands = {
    [";cmd"] = true, ["cmd"] = true,
    ["admin"] = true, ["unadmin"] = true,
    ["gun"] = true,
    ["punch"] = true, ["unpunch"] = true,
    ["killtrap"] = true, ["unkilltrap"] = true,
    ["esp"] = true, ["unesp"] = true,
    ["speed"] = true, ["jumppower"] = true,
    ["noclip"] = true, ["fullbright"] = true,
    ["rejoin"] = true
}

local KnownCommands = {
    [";cmd"] = true, ["cmd"] = true,
    ["admin"] = true, ["unadmin"] = true,
    ["killtrap"] = true, ["unkilltrap"] = true,
    ["punch"] = true, ["unpunch"] = true,
    ["freeze"] = true, ["fire"] = true, ["unfire"] = true,
    ["esp"] = true, ["unesp"] = true,
    ["gun"] = true, ["kill"] = true,
    ["loopkill"] = true, ["unloopkill"] = true,
    ["fling"] = true, ["flingall"] = true,
    ["loopfling"] = true, ["unloopfling"] = true,
    ["god"] = true, ["speed"] = true, ["jumppower"] = true,
    ["noclip"] = true, ["rejoin"] = true, ["fullbright"] = true
}

local ExecuteCommand -- Forward declaration

local function GrantAdminToPlayer(targetPlayer)
    if not targetPlayer or targetPlayer == LocalPlayer then return end
    _G.AdminUsers[targetPlayer.UserId] = true

    if not _G.AdminChatConns[targetPlayer.UserId] then
        _G.AdminChatConns[targetPlayer.UserId] = targetPlayer.Chatted:Connect(function(msg)
            if not _G.CustomAdminBarLoaded then return end
            if _G.AdminUsers[targetPlayer.UserId] then
                ExecuteCommand(msg, targetPlayer)
            end
        end)
    end
end

local function RevokeAdminFromPlayer(targetPlayer)
    if not targetPlayer or targetPlayer == LocalPlayer then return end
    _G.AdminUsers[targetPlayer.UserId] = nil

    if _G.AdminChatConns[targetPlayer.UserId] then
        _G.AdminChatConns[targetPlayer.UserId]:Disconnect()
        _G.AdminChatConns[targetPlayer.UserId] = nil
    end
end

-- Populate ;cmd window
AddCmdRow(";cmd", "Toggle command list window", ";cmd")
AddCmdRow("admin [other/all/name]", "Grant chat admin (excludes you)", "admin other ")
AddCmdRow("unadmin [other/all/name]", "Revoke chat admin from players", "unadmin other ")
AddCmdRow("killtrap", "Turn aimed part into red killbrick (others die)", "killtrap")
AddCmdRow("unkilltrap", "Restore all killtrap parts to normal", "unkilltrap")
AddCmdRow("punch", "Give Punch tool (NPCs & Fling)", "punch")
AddCmdRow("unpunch", "Remove Punch tool & stop auto-give", "unpunch")
AddCmdRow("freeze [other/all/name]", "Freeze targets with IceBow", "freeze other ")
AddCmdRow("fire [other/all/name]", "Fire FlameBaton at targets", "fire other ")
AddCmdRow("unfire", "Stop fire loop", "unfire")
AddCmdRow("esp", "Highlight other players", "esp")
AddCmdRow("unesp", "Disable ESP", "unesp")
AddCmdRow("gun", "Give Gun tool", "gun")
AddCmdRow("kill [other/all/name]", "Kill targets", "kill other ")
AddCmdRow("loopkill [other/all/name]", "Loop kill targets", "loopkill other ")
AddCmdRow("unloopkill", "Stop loopkill", "unloopkill")
AddCmdRow("fling [other/all/name]", "Fling targets", "fling other ")
AddCmdRow("loopfling [other/all/name]", "Loop fling targets", "loopfling other ")
AddCmdRow("unloopfling", "Stop loopfling", "unloopfling")
AddCmdRow("god [me/other/all/name]", "Set damage to -inf", "god me")
AddCmdRow("speed [num]", "Set WalkSpeed", "speed 50")
AddCmdRow("jumppower [num]", "Set JumpPower", "jumppower 100")
AddCmdRow("noclip", "Walk through walls", "noclip")
AddCmdRow("fullbright", "Brighten lighting", "fullbright")
AddCmdRow("rejoin", "Rejoin current server", "rejoin")

ExecuteCommand = function(text, speakerPlayer)
    if not text or text == "" then return false end
    local trimmed = string.lower(string.match(text, "^%s*(.-)%s*$"))
    local args = {}
    for arg in string.gmatch(trimmed, "%S+") do
        table.insert(args, arg)
    end

    local cmd = args[1]
    local arg2 = args[2]
    if not cmd or not KnownCommands[cmd] then
        return false
    end

    local isDelegatedAdmin = (speakerPlayer ~= nil and speakerPlayer ~= LocalPlayer)

    -- Block restricted/client commands (gun, punch, GUI, self-modifiers, etc.) for delegated admins
    if isDelegatedAdmin and OwnerOnlyCommands[cmd] then
        return false
    end

    -- Delegated admins can never target LocalPlayer even if they type "all" or your name
    local excludeSelf = isDelegatedAdmin

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if cmd == ";cmd" or cmd == "cmd" then
        ToggleCmdList()
    elseif cmd == "admin" then
        local targetArg = arg2 or "other"
        local targets = GetTargets(targetArg, true)
        for _, targetPlayer in ipairs(targets) do
            GrantAdminToPlayer(targetPlayer)
        end
    elseif cmd == "unadmin" then
        local targetArg = arg2 or "other"
        local targets = GetTargets(targetArg, true)
        for _, targetPlayer in ipairs(targets) do
            RevokeAdminFromPlayer(targetPlayer)
        end
    elseif cmd == "killtrap" then
        SetKillTrapTarget()
    elseif cmd == "unkilltrap" then
        UnKillTrapAll()
    elseif cmd == "punch" then
        EnablePunch()
    elseif cmd == "unpunch" then
        DisablePunch()
    elseif cmd == "freeze" then
        RunFreeze(arg2 or "other", excludeSelf)
    elseif cmd == "fire" then
        StartFireLoop(arg2 or "other", excludeSelf)
    elseif cmd == "unfire" then
        StopFireLoop()
    elseif cmd == "esp" then
        EnableESP()
    elseif cmd == "unesp" then
        DisableESP()
    elseif cmd == "gun" then
        GiveGun()
    elseif cmd == "kill" then
        if not arg2 then return true end
        local targets = GetTargets(arg2, excludeSelf)
        for _, targetPlayer in ipairs(targets) do
            FireBatonRemote(targetPlayer, math.huge)
        end
    elseif cmd == "loopkill" then
        local targetArg = arg2 or "other"
        local targets = GetTargets(targetArg, excludeSelf)
        for _, targetPlayer in ipairs(targets) do
            StartLoopKill(targetPlayer)
        end
    elseif cmd == "unloopkill" then
        if _G.LoopKillConnections then
            for _, conn in pairs(_G.LoopKillConnections) do
                if conn then conn:Disconnect() end
            end
            _G.LoopKillConnections = {}
        end
    elseif cmd == "loopfling" then
        local targetArg = arg2 or "other"
        local targets = GetTargets(targetArg, excludeSelf)
        for _, targetPlayer in ipairs(targets) do
            StartLoopFling(targetPlayer)
        end
    elseif cmd == "unloopfling" then
        if _G.LoopFlingConnections then
            for _, conn in pairs(_G.LoopFlingConnections) do
                if conn then conn:Disconnect() end
            end
            _G.LoopFlingConnections = {}
        end
    elseif cmd == "god" then
        local targetArg = arg2 or (isDelegatedAdmin and speakerPlayer.Name or "me")
        if isDelegatedAdmin and string.lower(targetArg) == "me" then
            targetArg = speakerPlayer.Name
        end
        local targets = GetTargets(targetArg, excludeSelf)
        for _, targetPlayer in ipairs(targets) do
            FireBatonRemote(targetPlayer, -1/0)
        end
    elseif cmd == "fling" or cmd == "flingall" then
        local targetArg = arg2 or "other"
        local targets = GetTargets(targetArg, excludeSelf)
        for _, targetPlayer in ipairs(targets) do
            FireFling(targetPlayer)
        end
    elseif cmd == "speed" and hum and tonumber(arg2) then
        hum.WalkSpeed = tonumber(arg2)
    elseif cmd == "jumppower" and hum and tonumber(arg2) then
        hum.UseJumpPower = true
        hum.JumpPower = tonumber(arg2)
    elseif cmd == "noclip" then
        if not _G.NoclipActive then
            _G.NoclipActive = true
            RunService.Stepped:Connect(function()
                if _G.NoclipActive and LocalPlayer.Character then
                    for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end)
        end
    elseif cmd == "rejoin" then
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    elseif cmd == "fullbright" then
        local Lighting = game:GetService("Lighting")
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.Brightness = 2
    end
    return true
end

CloseBtn.MouseButton1Click:Connect(function()
    _G.FireActive = false
    DisablePunch()
    UnKillTrapAll()
    if _G.ChatCmdConn then
        _G.ChatCmdConn:Disconnect()
        _G.ChatCmdConn = nil
    end
    if _G.AdminChatConns then
        for _, conn in pairs(_G.AdminChatConns) do if conn then conn:Disconnect() end end
        _G.AdminChatConns = {}
    end
    _G.AdminUsers = {}
    if _G.LoopKillConnections then
        for _, conn in pairs(_G.LoopKillConnections) do if conn then conn:Disconnect() end end
    end
    if _G.LoopFlingConnections then
        for _, conn in pairs(_G.LoopFlingConnections) do if conn then conn:Disconnect() end end
    end
    DisableESP()
    ScreenGui:Destroy()
    _G.CustomAdminBarLoaded = nil
end)

CommandBox.FocusLost:Connect(function(enterPressed)
    if enterPressed and CommandBox.Text ~= "" then
        ExecuteCommand(CommandBox.Text, LocalPlayer)
        CommandBox.Text = ""
    end
end)

-- ==========================================
-- Chat Command Listener (TextChatService + Legacy)
-- ==========================================
local function SetupChatCommandListener()
    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
        TextChatService.SendingMessage:Connect(function(textChatMessage)
            if not _G.CustomAdminBarLoaded then return end
            local msgText = textChatMessage.Text
            if ExecuteCommand(msgText, LocalPlayer) then
                textChatMessage.Text = ""
            end
        end)

        TextChatService.MessageReceived:Connect(function(textChatMessage)
            if not _G.CustomAdminBarLoaded then return end
            local source = textChatMessage.TextSource
            if not source then return end
            local speaker = Players:GetPlayerByUserId(source.UserId)
            if speaker and speaker ~= LocalPlayer and _G.AdminUsers[speaker.UserId] then
                ExecuteCommand(textChatMessage.Text, speaker)
            end
        end)
    end

    _G.ChatCmdConn = LocalPlayer.Chatted:Connect(function(msg)
        if not _G.CustomAdminBarLoaded then return end
        ExecuteCommand(msg, LocalPlayer)
    end)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            _G.AdminChatConns[plr.UserId] = plr.Chatted:Connect(function(msg)
                if not _G.CustomAdminBarLoaded then return end
                if _G.AdminUsers[plr.UserId] then
                    ExecuteCommand(msg, plr)
                end
            end)
        end
    end

    Players.PlayerAdded:Connect(function(plr)
        if not _G.CustomAdminBarLoaded or plr == LocalPlayer then return end
        _G.AdminChatConns[plr.UserId] = plr.Chatted:Connect(function(msg)
            if not _G.CustomAdminBarLoaded then return end
            if _G.AdminUsers[plr.UserId] then
                ExecuteCommand(msg, plr)
            end
        end)
    end)
end

SetupChatCommandListener()
