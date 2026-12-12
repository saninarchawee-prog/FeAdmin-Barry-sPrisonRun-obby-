--[[
    Project: Destruct Style Admin GUI (Full Restored Command Buttons + Fart + Goto/View/UnView + Gamepass)
    Target: Mobile / Delta Executor Compatible
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

if CoreGui:FindFirstChild("destruct") then
    CoreGui.destruct:Destroy()
end
if CoreGui:FindFirstChild("dstc") then
    CoreGui.dstc:Destroy()
end
if _G.DestructAdminCleanup then
    pcall(_G.DestructAdminCleanup)
end

local loopKillTargets = {}
local loopFlingTargets = {}
local viewingTargets = {}
local fireActive = false
local fireTargetFilter = "others"
local noclipActive = false
local noclipConn = nil
local espEnabled = false
local espConnections = {}
local punchClosed = false
local punchCharConn = nil
local killTrapParts = {}
local adminUsers = {}
local adminChatConns = {}
local activeTargetMode = "all"

local function GetHitRemote()
    local shopFolder = ReplicatedStorage:FindFirstChild("ShopAssetsFolder")
    local assetRemotes = shopFolder and shopFolder:FindFirstChild("AssetRemotes")
    local batonRemotes = assetRemotes and assetRemotes:FindFirstChild("BatonRemotes")
    return batonRemotes and batonRemotes:FindFirstChild("HitRemote")
end

local function GetSendToolRemote()
    local shopFolder = ReplicatedStorage:FindFirstChild("ShopAssetsFolder")
    local assetRemotes = shopFolder and shopFolder:FindFirstChild("AssetRemotes")
    return assetRemotes and assetRemotes:FindFirstChild("SendTool")
end

local function GiveGamepassItems()
    local sendToolRemote = GetSendToolRemote()
    if not sendToolRemote then return end

    local items = {
        "Box", "ToiletPaper", "Katana", "FireExtinguisher", "WaterBalloon",
        "FoodZooka", "Segway", "Pillow", "PaintCan", "FlameSword",
        "JetPack", "Grapple", "SpeedCola", "GravityCola", "Taser",
        "GodBlaster", "Telekineses", "GodMode", "SkiBarry", "IceBow",
        "PlayerVacuum", "ClassicBoom", "SuperFoodZooka", "DohZooka",
        "FlyingCarpet", "GhostMode", "OfficerNugget", "MonsterTrolley", "BlackHole"
    }

    task.spawn(function()
        for _, name in ipairs(items) do
            local args = {
                name,
                true,
                false
            }
            pcall(function()
                sendToolRemote:FireServer(unpack(args))
            end)
            task.wait(0.05)
        end
    end)
end

local function GetPlayersByFilter(filterStr, excludeSelf)
    local result = {}
    if not filterStr or filterStr == "" then return result end
    local lowerFilter = string.lower(filterStr)

    if lowerFilter == "all" then
        for _, plr in ipairs(Players:GetPlayers()) do
            if not (excludeSelf and plr == LocalPlayer) then
                table.insert(result, plr)
            end
        end
    elseif lowerFilter == "others" or lowerFilter == "other" then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                table.insert(result, plr)
            end
        end
    elseif lowerFilter == "me" then
        if not excludeSelf then
            table.insert(result, LocalPlayer)
        end
    elseif lowerFilter == "random" then
        local pool = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if not (excludeSelf and plr == LocalPlayer) then
                table.insert(pool, plr)
            end
        end
        if #pool > 0 then
            table.insert(result, pool[math.random(1, #pool)])
        end
    else
        for _, plr in ipairs(Players:GetPlayers()) do
            if not (excludeSelf and plr == LocalPlayer) then
                local pName = string.lower(plr.Name)
                local dName = string.lower(plr.DisplayName)
                if string.sub(pName, 1, #lowerFilter) == lowerFilter or string.sub(dName, 1, #lowerFilter) == lowerFilter then
                    table.insert(result, plr)
                end
            end
        end
    end

    return result
end

local function GotoPlayer(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return end
    local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if targetHRP and myHRP then
        myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 0, -5)
    end
end

local function ViewPlayers(targetFilter, excludeSelf)
    table.clear(viewingTargets)
    for _, plr in ipairs(GetPlayersByFilter(targetFilter or activeTargetMode, excludeSelf)) do
        if plr.Character and plr.Character:FindFirstChild("Humanoid") then
            table.insert(viewingTargets, plr)
        end
    end
end

local function UnViewPlayers()
    table.clear(viewingTargets)
    local cam = Workspace.CurrentCamera
    local myChar = LocalPlayer.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if cam and myHum then
        cam.CameraSubject = myHum
    end
end

local function FireBatonDamage(targetPlayer, damageAmount)
    local hitRemote = GetHitRemote()
    if not hitRemote or not targetPlayer or not targetPlayer.Character then return end
    local hrp = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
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
        targetPlayer.Character,
        false,
        false,
        false
    }
    pcall(function()
        hitRemote:FireServer(unpack(args))
    end)
end

local function FireBatonFling(targetPlayer)
    local hitRemote = GetHitRemote()
    if not hitRemote or not targetPlayer or not targetPlayer.Character then return end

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
        targetPlayer.Character,
        false,
        true,
        false
    }
    pcall(function()
        hitRemote:FireServer(unpack(args))
    end)
end

local function FireFart(targetPlayer)
    local hitRemote = GetHitRemote()
    if not hitRemote or not targetPlayer or not targetPlayer.Character then return end
    local hrp = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local behindPosition = hrp.Position - hrp.CFrame.LookVector * 3.8
    local args = {
        "BaconBaton",
        behindPosition,
        {
            BlockDamage = 10,
            SpecialCooldown = 5,
            HasIdleVFX = false,
            Damage = 13,
            SwingSound = "rbxassetid://116062165012558",
            DefaultDamage = 13,
            Force = 1,
            ImpactSound = {
                "rbxassetid://4809574295"
            },
            AnimationName = "WeaponAnimation",
            PassiveAbility = true,
            TargetSound = {
                "rbxassetid://17083832840"
            },
            Name = "BaconBaton",
            PassiveChance = 5,
            SpecialBuildup = 6,
            LoopSound = true
        },
        false,
        false,
        false,
        false
    }
    pcall(function()
        hitRemote:FireServer(unpack(args))
    end)
end

local function RunFreeze(targetFilter, excludeSelf)
    task.spawn(function()
        local flag = LocalPlayer:FindFirstChild("HasGivenIceBow")
        if not flag then
            flag = Instance.new("BoolValue")
            flag.Name = "HasGivenIceBow"
            flag.Value = true
            flag.Parent = LocalPlayer

            local sendToolRemote = GetSendToolRemote()
            if sendToolRemote then
                pcall(function()
                    sendToolRemote:FireServer("IceBow", true, true)
                end)
            end
        else
            local backpack = LocalPlayer:FindFirstChild("Backpack")
            local tool = backpack and backpack:FindFirstChild("IceBow")
            if tool and LocalPlayer.Character then
                tool.Parent = LocalPlayer.Character
            end
        end

        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local iceBow = char:WaitForChild("IceBow", 5)
        if not iceBow then
            local backpack = LocalPlayer:FindFirstChild("Backpack")
            iceBow = backpack and backpack:FindFirstChild("IceBow")
            if iceBow then
                iceBow.Parent = char
            end
        end

        if iceBow then
            local goFolder = iceBow:WaitForChild("go", 5)
            local shootEvent = goFolder and goFolder:WaitForChild("ShootEvent", 5)
            if shootEvent then
                for _, plr in ipairs(GetPlayersByFilter(targetFilter or "others", excludeSelf)) do
                    if plr.Character then
                        pcall(function()
                            shootEvent:FireServer(plr.Character)
                        end)
                    end
                end
            end
        end
    end)
end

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

local function StartFire(targetFilter, excludeSelf)
    fireTargetFilter = targetFilter or "others"
    if fireActive then return end
    fireActive = true

    task.spawn(function()
        while fireActive do
            local hitRemote = GetHitRemote()
            if hitRemote then
                for _, plr in ipairs(GetPlayersByFilter(fireTargetFilter, excludeSelf)) do
                    local char = plr.Character
                    if char and char:FindFirstChild("HumanoidRootPart") then
                        for _, partName in ipairs({"Head", "UpperTorso", "LeftUpperLeg"}) do
                            local part = char:FindFirstChild(partName)
                            if part then
                                pcall(function()
                                    hitRemote:FireServer(unpack(createFlameArgs(part.Position)))
                                end)
                            end
                        end
                    end
                end
            end
            task.wait()
        end
    end)
end

local function StopFire()
    fireActive = false
end

local function GiveGun()
    local hitRemote = GetHitRemote()
    if not hitRemote then return end

    local c = LocalPlayer.Character
    if not c then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum or hum.RigType ~= Enum.HumanoidRigType.R15 then return end

    if LocalPlayer.Backpack:FindFirstChild("Gun") then
        LocalPlayer.Backpack.Gun:Destroy()
    end
    if c:FindFirstChild("Gun") then
        c.Gun:Destroy()
    end

    local shootingSpeed = 1.3
    local reloadSpeed = 0.8
    local recoilVelocityXfrom = math.rad(25)
    local recoilVelocityXto = math.rad(-5)
    local recoilXcatch = math.rad(220)
    local recoilVelocityYfrom = math.rad(15)
    local recoilVelocityYto = math.rad(-15)
    local recoilYcatch = math.rad(200)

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
        if not reloading and not shootTrack.IsPlaying then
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
        if model and (model:IsA("Accessory") or model:IsA("Hat")) then
            model = model.Parent
        end
        if not model then return nil end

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
        currentRecoilVelocityX = currentRecoilVelocityX + (recoilVelocityXfrom + math.random() * (recoilVelocityXto - recoilVelocityXfrom))
        currentRecoilVelocityY = currentRecoilVelocityY + (recoilVelocityYfrom + math.random() * (recoilVelocityYto - recoilVelocityYfrom))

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
            pcall(function()
                hitRemote:FireServer(unpack(args))
            end)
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

    local lastClock = os.clock()
    local rsConn
    rsConn = RunService.RenderStepped:Connect(function()
        if not c:IsDescendantOf(Workspace) or not Tool.Parent then
            rsConn:Disconnect()
            if Tool and Tool.Parent then Tool:Destroy() end
            return
        end

        local now = os.clock()
        local delta = now - lastClock
        lastClock = now

        cam.CFrame = cam.CFrame * angles(currentRecoilVelocityX * delta, currentRecoilVelocityY * delta, 0)
        if currentRecoilVelocityX > 0 then
            currentRecoilVelocityX = math.max(0, currentRecoilVelocityX - recoilXcatch * delta)
        elseif currentRecoilVelocityX < 0 then
            currentRecoilVelocityX = math.min(0, currentRecoilVelocityX + recoilXcatch * delta)
        end
        if currentRecoilVelocityY > 0 then
            currentRecoilVelocityY = math.max(0, currentRecoilVelocityY - recoilYcatch * delta)
        elseif currentRecoilVelocityY < 0 then
            currentRecoilVelocityY = math.min(0, currentRecoilVelocityY + recoilYcatch * delta)
        end
    end)
end

local function DisablePunch()
    punchClosed = true
    if punchCharConn then
        punchCharConn:Disconnect()
        punchCharConn = nil
    end
    if LocalPlayer.Backpack:FindFirstChild("Punch") then
        LocalPlayer.Backpack.Punch:Destroy()
    end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Punch") then
        LocalPlayer.Character.Punch:Destroy()
    end
end

local function EnablePunch()
    DisablePunch()
    punchClosed = false

    local punchTime = 30
    local power = 50
    local damage = math.huge

    local function doPunchTool()
        if punchClosed or not LocalPlayer.Character then return end
        local character = LocalPlayer.Character
        local rightArm = character:FindFirstChild("Right Arm") or character:FindFirstChild("RightLowerArm")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not rightArm or not humanoid then return end

        local rigType = humanoid.RigType
        local bp = LocalPlayer:WaitForChild("Backpack")
        if bp:FindFirstChild("Punch") then bp.Punch:Destroy() end
        if character:FindFirstChild("Punch") then character.Punch:Destroy() end

        local punchTool = Instance.new("Tool")
        punchTool.Name = "Punch"
        punchTool.ToolTip = "Punch anything really"
        punchTool.RequiresHandle = false
        punchTool.Parent = bp

        local punching = false
        local anim = Instance.new("Animation", punchTool)
        anim.AnimationId = (rigType == Enum.HumanoidRigType.R6) and "rbxassetid://28156406" or "rbxassetid://10717116749"
        local track = humanoid:LoadAnimation(anim)

        local bsConn
        bsConn = UserInputService.InputBegan:Connect(function(input, processed)
            if processed then return end
            if input.KeyCode == Enum.KeyCode.Backspace then
                if bsConn then bsConn:Disconnect() end
                DisablePunch()
            end
        end)

        punchTool.Activated:Connect(function()
            if punching or punchClosed then return end
            punching = true
            track:Play()
            if rigType == Enum.HumanoidRigType.R6 then
                task.wait(0.2)
                track:AdjustSpeed(3)
            else
                track.TimePosition = 1.65
                track.Looped = false
                track:AdjustSpeed(1.1)
            end

            local hitPlayers = {}
            local times = 0
            rightArm.CanCollide = true

            local function checkTouching()
                for _, part in ipairs(rightArm:GetTouchingParts()) do
                    local targetChar = part.Parent
                    if targetChar and not part:IsDescendantOf(character) then
                        local targetHum = targetChar:FindFirstChildWhichIsA("Humanoid")
                        if targetHum then
                            local targetPlr = Players:GetPlayerFromCharacter(targetChar)
                            if targetPlr == nil then
                                targetHum.Health -= 50
                                targetHum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
                            elseif not hitPlayers[targetChar] then
                                hitPlayers[targetChar] = true
                                FireBatonDamage(targetPlr, damage)
                            end
                        end
                    end
                end
            end

            checkTouching()
            repeat
                RunService.Heartbeat:Wait()
                rightArm.CanCollide = true
                checkTouching()
                times += 1

                local root = character:FindFirstChild("HumanoidRootPart")
                if root then
                    local vel = root.Velocity
                    local movel = 0.1
                    root.Velocity = vel * power + Vector3.new(0, power, 0)
                    RunService.RenderStepped:Wait()
                    if root.Parent then root.Velocity = vel end
                    RunService.Stepped:Wait()
                    if root.Parent then
                        root.Velocity = vel + Vector3.new(0, movel, 0)
                        movel = movel * -1
                    end
                end
            until times == punchTime or punchClosed

            punching = false
        end)
    end

    task.spawn(doPunchTool)
    punchCharConn = LocalPlayer.CharacterAdded:Connect(function()
        if not punchClosed then
            task.wait(0.2)
            doPunchTool()
        end
    end)
end

local function RemoveESPFromChar(char)
    if not char then return end
    if char:FindFirstChild("DestructESP") then char.DestructESP:Destroy() end
    local head = char:FindFirstChild("Head")
    if head and head:FindFirstChild("DestructESPTag") then
        head.DestructESPTag:Destroy()
    end
end

local function ApplyESPToChar(plr, char)
    if not espEnabled or plr == LocalPlayer or not char then return end
    RemoveESPFromChar(char)

    local hl = Instance.new("Highlight")
    hl.Name = "DestructESP"
    hl.FillColor = Color3.fromRGB(255, 60, 60)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = char
    hl.Parent = char

    local head = char:WaitForChild("Head", 5)
    if head and espEnabled then
        local bg = Instance.new("BillboardGui")
        bg.Name = "DestructESPTag"
        bg.Adornee = head
        bg.Size = UDim2.new(0, 140, 0, 28)
        bg.StudsOffset = Vector3.new(0, 2.2, 0)
        bg.AlwaysOnTop = true
        bg.Parent = head

        local lbl = Instance.new("TextLabel")
        lbl.Parent = bg
        lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.Font = Enum.Font.RobotoBold
        lbl.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        lbl.TextStrokeTransparency = 0.2
        lbl.TextSize = 12
    end
end

local function DisableESP()
    espEnabled = false
    for _, conn in ipairs(espConnections) do
        if conn then conn:Disconnect() end
    end
    table.clear(espConnections)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            RemoveESPFromChar(plr.Character)
        end
    end
end

local function EnableESP()
    DisableESP()
    espEnabled = true

    local function hookPlr(plr)
        if plr == LocalPlayer then return end
        if plr.Character then
            task.spawn(ApplyESPToChar, plr, plr.Character)
        end
        table.insert(espConnections, plr.CharacterAdded:Connect(function(newChar)
            task.wait(0.2)
            ApplyESPToChar(plr, newChar)
        end))
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        hookPlr(plr)
    end
    table.insert(espConnections, Players.PlayerAdded:Connect(hookPlr))
end

local function UnKillTrapAll()
    for part, data in pairs(killTrapParts) do
        if data.TouchConn then data.TouchConn:Disconnect() end
        if part and part.Parent then
            part.Color = data.OriginalColor
            part.Material = data.OriginalMaterial
            part.Transparency = data.OriginalTransparency
        end
    end
    table.clear(killTrapParts)
end

local function SetKillTrapTarget()
    local target = Mouse.Target
    if not target or not target:IsA("BasePart") then return end
    if LocalPlayer.Character and target:IsDescendantOf(LocalPlayer.Character) then return end

    if killTrapParts[target] then
        local data = killTrapParts[target]
        if data.TouchConn then data.TouchConn:Disconnect() end
        target.Color = data.OriginalColor
        target.Material = data.OriginalMaterial
        target.Transparency = data.OriginalTransparency
        killTrapParts[target] = nil
    end

    local origColor = target.Color
    local origMat = target.Material
    local origTrans = target.Transparency

    target.Color = Color3.fromRGB(255, 0, 0)
    target.Material = Enum.Material.Neon
    target.Transparency = 0.25

    local hitCooldown = {}
    local touchConn = target.Touched:Connect(function(hitPart)
        if not hitPart or not hitPart.Parent then return end
        local touchedChar = hitPart:FindFirstAncestorOfClass("Model")
        if not touchedChar then return end
        local touchedPlr = Players:GetPlayerFromCharacter(touchedChar)
        if not touchedPlr or touchedPlr == LocalPlayer then return end
        local hum = touchedChar:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end

        if not hitCooldown[touchedPlr] then
            hitCooldown[touchedPlr] = true
            FireBatonDamage(touchedPlr, math.huge)
            task.delay(0.35, function()
                hitCooldown[touchedPlr] = nil
            end)
        end
    end)

    killTrapParts[target] = {
        OriginalColor = origColor,
        OriginalMaterial = origMat,
        OriginalTransparency = origTrans,
        TouchConn = touchConn
    }
end

local function SetSpeed(val)
    local num = tonumber(val) or 50
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = num
    end
end

local function SetJumpPower(val)
    local num = tonumber(val) or 100
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = num
    end
end

local function ToggleNoclip()
    noclipActive = not noclipActive
    if noclipActive and not noclipConn then
        noclipConn = RunService.Stepped:Connect(function()
            if noclipActive and LocalPlayer.Character then
                for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    end
end

local function ApplyFullbright()
    Lighting.Ambient = Color3.new(1, 1, 1)
    Lighting.Brightness = 2
end

local function RejoinServer()
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end

-- ==========================================
-- Build Destruct GUI (Without Note Box)
-- ==========================================
local destruct = Instance.new("ScreenGui")
destruct.Name = "destruct"
destruct.Parent = CoreGui
destruct.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local main = Instance.new("Frame")
main.Name = "main"
main.Parent = destruct
main.BackgroundColor3 = Color3.fromRGB(76, 76, 76)
main.BackgroundTransparency = 0.3
main.BorderSizePixel = 0
main.Position = UDim2.new(0.268847764, 0, 0.372854918, 0)
main.Size = UDim2.new(0, 325, 0, 270)
main.Active = true

local titleLabel = Instance.new("TextLabel")
titleLabel.Parent = main
titleLabel.BackgroundTransparency = 1
titleLabel.BorderSizePixel = 0
titleLabel.Position = UDim2.new(0.292307675, 0, 0, 0)
titleLabel.Size = UDim2.new(0, 134, 0, 25)
titleLabel.Font = Enum.Font.Roboto
titleLabel.Text = "Destructed_Hex's GUI"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 17

local headerIcon = Instance.new("ImageLabel")
headerIcon.Parent = main
headerIcon.BackgroundTransparency = 1
headerIcon.BorderSizePixel = 0
headerIcon.Position = UDim2.new(0.184615389, 0, 0, 0)
headerIcon.Size = UDim2.new(0, 25, 0, 25)
headerIcon.Image = "http://www.roblox.com/asset/?id=8388262491"
headerIcon.ScaleType = Enum.ScaleType.Fit

local line = Instance.new("Frame")
line.Name = "line"
line.Parent = main
line.BackgroundColor3 = Color3.fromRGB(84, 84, 84)
line.BorderSizePixel = 0
line.Position = UDim2.new(0, 0, 0.106986806, 0)
line.Size = UDim2.new(0, 325, 0, 3)

local scripts = Instance.new("ScrollingFrame")
scripts.Name = "scripts"
scripts.Parent = main
scripts.Active = true
scripts.BackgroundTransparency = 1
scripts.BorderSizePixel = 0
scripts.Position = UDim2.new(0, 0, 0.134782612, 0)
scripts.Size = UDim2.new(0, 325, 0, 173)
scripts.CanvasSize = UDim2.new(0, 0, 0.5, 0)
scripts.ScrollBarThickness = 0

local UIGridLayout = Instance.new("UIGridLayout")
UIGridLayout.Parent = scripts
UIGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIGridLayout.CellSize = UDim2.new(0, 104, 0, 30)

UIGridLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    scripts.CanvasSize = UDim2.new(0, 0, 0, 0.5 + UIGridLayout.AbsoluteContentSize.Y)
end)

local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "status"
statusLabel.Parent = main
statusLabel.BackgroundTransparency = 1
statusLabel.BorderSizePixel = 0
statusLabel.Position = UDim2.new(0, 0, 0.779999971, 0)
statusLabel.Size = UDim2.new(0, 325, 0, 25)
statusLabel.Font = Enum.Font.Roboto
statusLabel.Text = "Target: all"
statusLabel.TextColor3 = Color3.fromRGB(152, 152, 152)
statusLabel.TextSize = 14
statusLabel.TextScaled = true
statusLabel.TextWrapped = true

local playerBtn = Instance.new("TextButton")
playerBtn.Name = "player"
playerBtn.Parent = main
playerBtn.BackgroundColor3 = Color3.fromRGB(85, 85, 85)
playerBtn.BorderSizePixel = 0
playerBtn.Position = UDim2.new(0.0246153846, 0, 0.870292902, 0)
playerBtn.Size = UDim2.new(0, 310, 0, 23)
playerBtn.Font = Enum.Font.SourceSans
playerBtn.Text = "all"
playerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
playerBtn.TextSize = 14
playerBtn.TextXAlignment = Enum.TextXAlignment.Right
playerBtn.AutoButtonColor = false

local plrlist = Instance.new("ScrollingFrame")
plrlist.Name = "plrlist"
plrlist.Parent = main
plrlist.Visible = false
plrlist.Active = true
plrlist.BackgroundColor3 = Color3.fromRGB(85, 85, 85)
plrlist.BorderSizePixel = 0
plrlist.Position = UDim2.new(0.0246153846, 0, 0.970292902, 0)
plrlist.Size = UDim2.new(0, 310, 0, 93)
plrlist.ScrollBarThickness = 0

local plrsgrid = Instance.new("UIGridLayout")
plrsgrid.Parent = plrlist
plrsgrid.SortOrder = Enum.SortOrder.LayoutOrder
plrsgrid.CellSize = UDim2.new(0, 310, 0, 20)
plrsgrid.CellPadding = UDim2.new(0, 5, 0, 0)

plrsgrid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    plrlist.CanvasSize = UDim2.new(0, 0, 0, 0.5 + plrsgrid.AbsoluteContentSize.Y)
end)

local dragging, dragInput, dragStart, startPos
main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

main.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        main:TweenPosition(
            UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y),
            Enum.EasingDirection.InOut,
            Enum.EasingStyle.Sine,
            0.05,
            true
        )
    end
end)

local function updatePlrList(opt, nameVal)
    if opt == "Add" then
        if plrlist:FindFirstChild(nameVal) then return end
        local holder = Instance.new("TextButton")
        holder.Name = nameVal
        holder.Parent = plrlist
        holder.BackgroundColor3 = Color3.fromRGB(53, 53, 53)
        holder.BorderSizePixel = 0
        holder.Font = Enum.Font.Roboto
        holder.Text = nameVal
        holder.TextColor3 = Color3.fromRGB(255, 255, 255)
        holder.TextSize = 14
        holder.AutoButtonColor = false
        holder.MouseButton1Click:Connect(function()
            playerBtn.Text = nameVal
            activeTargetMode = nameVal
            statusLabel.Text = "Target: " .. nameVal
            playerBtn.BorderSizePixel = 0
            plrlist.Visible = false
        end)
    elseif opt == "Remove" then
        if plrlist:FindFirstChild(nameVal) then
            plrlist[nameVal]:Destroy()
        end
    end
end

updatePlrList("Add", "all")
updatePlrList("Add", "others")
updatePlrList("Add", "random")
updatePlrList("Add", "me")

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then
        updatePlrList("Add", plr.Name)
    end
end

Players.PlayerAdded:Connect(function(plr)
    if plr ~= LocalPlayer then
        updatePlrList("Add", plr.Name)
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    updatePlrList("Remove", plr.Name)
    loopKillTargets[plr.UserId] = nil
    loopFlingTargets[plr.UserId] = nil
    adminUsers[plr.UserId] = nil
    for i = #viewingTargets, 1, -1 do
        if viewingTargets[i] == plr then
            table.remove(viewingTargets, i)
        end
    end
    if #viewingTargets == 0 then
        UnViewPlayers()
    end
    if adminChatConns[plr.UserId] then
        adminChatConns[plr.UserId]:Disconnect()
        adminChatConns[plr.UserId] = nil
    end
end)

playerBtn.MouseButton1Click:Connect(function()
    plrlist.Visible = not plrlist.Visible
    playerBtn.BorderSizePixel = plrlist.Visible and 1 or 0
end)

local commands = {}
local ownerOnlyCommands = {
    ["gun"] = true,
    ["punch"] = true,
    ["unpunch"] = true,
    ["esp"] = true,
    ["unesp"] = true,
    ["speed"] = true,
    ["jumppower"] = true,
    ["noclip"] = true,
    ["fullbright"] = true,
    ["rejoin"] = true,
    ["killtrap"] = true,
    ["unkilltrap"] = true,
    ["goto"] = true,
    ["view"] = true,
    ["unview"] = true,
    ["gamepass"] = true,
    ["admin"] = true,
    ["unadmin"] = true,
    ["cmd"] = true
}

local function AddCommandButton(labelName, cmdKey, callback)
    commands[string.lower(cmdKey)] = callback

    local btn = Instance.new("TextButton")
    btn.Name = cmdKey
    btn.Parent = scripts
    btn.BackgroundColor3 = Color3.fromRGB(53, 53, 53)
    btn.BorderSizePixel = 0
    btn.Size = UDim2.new(0, 104, 0, 30)
    btn.Font = Enum.Font.Roboto
    btn.Text = labelName
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.AutoButtonColor = false

    btn.MouseButton1Click:Connect(function()
        callback({cmdKey, activeTargetMode}, LocalPlayer)
        TweenService:Create(btn, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(70, 70, 70),
            TextColor3 = Color3.fromRGB(170, 170, 170)
        }):Play()
        task.wait(0.2)
        TweenService:Create(btn, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(53, 53, 53),
            TextColor3 = Color3.fromRGB(255, 255, 255)
        }):Play()
    end)
end

local ExecuteParsedCommand

local function grantAdmin(targetPlr)
    if not targetPlr or targetPlr == LocalPlayer then return end
    adminUsers[targetPlr.UserId] = true
    if not adminChatConns[targetPlr.UserId] then
        adminChatConns[targetPlr.UserId] = targetPlr.Chatted:Connect(function(msg)
            if adminUsers[targetPlr.UserId] then
                ExecuteParsedCommand(msg, targetPlr)
            end
        end)
    end
end

local function revokeAdmin(targetPlr)
    if not targetPlr or targetPlr == LocalPlayer then return end
    adminUsers[targetPlr.UserId] = nil
    if adminChatConns[targetPlr.UserId] then
        adminChatConns[targetPlr.UserId]:Disconnect()
        adminChatConns[targetPlr.UserId] = nil
    end
end

AddCommandButton("Gun", "gun", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    GiveGun()
end)

AddCommandButton("Punch", "punch", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    EnablePunch()
end)

AddCommandButton("UnPunch", "unpunch", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    DisablePunch()
end)

AddCommandButton("Kill", "kill", function(args, speaker)
    local isDelegated = (speaker ~= nil and speaker ~= LocalPlayer)
    local targetFilter = args[2] or activeTargetMode
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, isDelegated)) do
        FireBatonDamage(plr, math.huge)
    end
end)

AddCommandButton("Loopkill", "loopkill", function(args, speaker)
    local isDelegated = (speaker ~= nil and speaker ~= LocalPlayer)
    local targetFilter = args[2] or activeTargetMode
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, isDelegated)) do
        loopKillTargets[plr.UserId] = plr
    end
end)

AddCommandButton("UnLoopkill", "unloopkill", function(args, speaker)
    local isDelegated = (speaker ~= nil and speaker ~= LocalPlayer)
    local targetFilter = args[2] or activeTargetMode
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, isDelegated)) do
        loopKillTargets[plr.UserId] = nil
    end
end)

AddCommandButton("Fling", "fling", function(args, speaker)
    local isDelegated = (speaker ~= nil and speaker ~= LocalPlayer)
    local targetFilter = args[2] or activeTargetMode
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, isDelegated)) do
        FireBatonFling(plr)
    end
end)

AddCommandButton("Loopfling", "loopfling", function(args, speaker)
    local isDelegated = (speaker ~= nil and speaker ~= LocalPlayer)
    local targetFilter = args[2] or activeTargetMode
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, isDelegated)) do
        loopFlingTargets[plr.UserId] = plr
    end
end)

AddCommandButton("UnLoopfling", "unloopfling", function(args, speaker)
    local isDelegated = (speaker ~= nil and speaker ~= LocalPlayer)
    local targetFilter = args[2] or activeTargetMode
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, isDelegated)) do
        loopFlingTargets[plr.UserId] = nil
    end
end)

AddCommandButton("Fart", "fart", function(args, speaker)
    local isDelegated = (speaker ~= nil and speaker ~= LocalPlayer)
    local targetFilter = args[2] or activeTargetMode
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, isDelegated)) do
        FireFart(plr)
    end
end)

AddCommandButton("Fire", "fire", function(args, speaker)
    local isDelegated = (speaker ~= nil and speaker ~= LocalPlayer)
    local targetFilter = args[2] or activeTargetMode
    StartFire(targetFilter, isDelegated)
end)

AddCommandButton("UnFire", "unfire", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    StopFire()
end)

AddCommandButton("Freeze", "freeze", function(args, speaker)
    local isDelegated = (speaker ~= nil and speaker ~= LocalPlayer)
    local targetFilter = args[2] or activeTargetMode
    RunFreeze(targetFilter, isDelegated)
end)

AddCommandButton("God", "god", function(args, speaker)
    local isDelegated = (speaker ~= nil and speaker ~= LocalPlayer)
    local targetFilter = args[2] or (isDelegated and speaker.Name or activeTargetMode)
    if isDelegated and string.lower(targetFilter) == "me" then
        targetFilter = speaker.Name
    end
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, isDelegated)) do
        FireBatonDamage(plr, -1/0)
    end
end)

AddCommandButton("Admin", "admin", function(args, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    local targetFilter = args[2] or activeTargetMode
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, true)) do
        grantAdmin(plr)
    end
end)

AddCommandButton("UnAdmin", "unadmin", function(args, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    local targetFilter = args[2] or activeTargetMode
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, true)) do
        revokeAdmin(plr)
    end
end)

AddCommandButton("ESP", "esp", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    EnableESP()
end)

AddCommandButton("UnESP", "unesp", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    DisableESP()
end)

AddCommandButton("Speed", "speed", function(args, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    SetSpeed(args[2] or 50)
end)

AddCommandButton("JumpPower", "jumppower", function(args, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    SetJumpPower(args[2] or 100)
end)

AddCommandButton("Noclip", "noclip", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    ToggleNoclip()
end)

AddCommandButton("Fullbright", "fullbright", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    ApplyFullbright()
end)

AddCommandButton("Rejoin", "rejoin", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    RejoinServer()
end)

AddCommandButton("KillTrap", "killtrap", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    SetKillTrapTarget()
end)

AddCommandButton("UnKillTrap", "unkilltrap", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    UnKillTrapAll()
end)

AddCommandButton("Goto", "goto", function(args, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    local targetFilter = args[2] or activeTargetMode
    for _, plr in ipairs(GetPlayersByFilter(targetFilter, false)) do
        if plr ~= LocalPlayer then
            GotoPlayer(plr)
            break
        end
    end
end)

AddCommandButton("View", "view", function(args, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    local targetFilter = args[2] or activeTargetMode
    ViewPlayers(targetFilter, false)
end)

AddCommandButton("UnView", "unview", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    UnViewPlayers()
end)

AddCommandButton("Gamepass", "gamepass", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    GiveGamepassItems()
end)

AddCommandButton("Cmd", "cmd", function(_, speaker)
    if speaker and speaker ~= LocalPlayer then return end
    main.Visible = not main.Visible
end)

local hbConn = RunService.Heartbeat:Connect(function()
    for userId, plr in pairs(loopKillTargets) do
        if plr and plr.Parent then
            FireBatonDamage(plr, math.huge)
        else
            loopKillTargets[userId] = nil
        end
    end

    for userId, plr in pairs(loopFlingTargets) do
        if plr and plr.Parent then
            FireBatonFling(plr)
        else
            loopFlingTargets[userId] = nil
        end
    end

    if #viewingTargets > 0 then
        local cam = Workspace.CurrentCamera
        for i = #viewingTargets, 1, -1 do
            local plr = viewingTargets[i]
            if not plr or not plr.Parent then
                table.remove(viewingTargets, i)
            elseif plr.Character and plr.Character:FindFirstChild("Humanoid") and cam then
                cam.CameraSubject = plr.Character.Humanoid
                break
            end
        end
        if #viewingTargets == 0 then
            UnViewPlayers()
        end
    end
end)

ExecuteParsedCommand = function(rawText, speakerPlr)
    if not rawText or rawText == "" then return false end
    local cleaned = string.lower(string.match(rawText, "^%s*(.-)%s*$"))
    local parts = string.split(cleaned, " ")
    local cmdName = parts[1]
    local fn = commands[cmdName]
    if not fn then return false end

    local isDelegated = (speakerPlr ~= nil and speakerPlr ~= LocalPlayer)
    if isDelegated and ownerOnlyCommands[cmdName] then
        return false
    end

    if parts[2] and not isDelegated then
        activeTargetMode = parts[2]
        playerBtn.Text = parts[2]
        statusLabel.Text = "Target: " .. parts[2]
    end

    fn(parts, speakerPlr)
    return true
end

local localChatConn = LocalPlayer.Chatted:Connect(function(msg)
    ExecuteParsedCommand(msg, LocalPlayer)
end)

local sendingConn
if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
    sendingConn = TextChatService.SendingMessage:Connect(function(textChatMessage)
        if ExecuteParsedCommand(textChatMessage.Text, LocalPlayer) then
            textChatMessage.Text = ""
        end
    end)
end

_G.DestructAdminCleanup = function()
    fireActive = false
    noclipActive = false
    UnViewPlayers()
    if noclipConn then noclipConn:Disconnect() end
    DisablePunch()
    DisableESP()
    UnKillTrapAll()
    if hbConn then hbConn:Disconnect() end
    if localChatConn then localChatConn:Disconnect() end
    if sendingConn then sendingConn:Disconnect() end
    for _, conn in pairs(adminChatConns) do
        if conn then conn:Disconnect() end
    end
end
