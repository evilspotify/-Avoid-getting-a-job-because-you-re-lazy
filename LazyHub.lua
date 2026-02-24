-- ===== GAME ID CHECK =====
local VALID_GAME_ID = 92824720186945
if game.PlaceId ~= VALID_GAME_ID then
    game:GetService("Players").LocalPlayer:Kick("This script is only for 'Avoid getting a job because you're lazy'. Wrong game!")
    return
end

-- ===== EXECUTOR COMPAT =====
local fireProximity = fireproximityprompt or function(p)
    pcall(function() p:FireServer() end)
end
local fireClick = fireclickdetector or function(cd)
    pcall(function() cd.MouseClick:Fire(game.Players.LocalPlayer) end)
end

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer

-- ===== HELPERS =====
local function notify(title, content, duration)
    Rayfield:Notify({ Title = title, Content = content, Duration = duration or 3 })
end

local function getHumanoid(player)
    local char = player and player.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end



-- ===== SPEED LOOP =====
local currentSpeed = 16
local function setSpeed(speed)
    currentSpeed = speed
    local h = getHumanoid(LocalPlayer)
    if h then h.WalkSpeed = speed end
end
task.spawn(function()
    while true do
        pcall(function()
            local h = getHumanoid(LocalPlayer)
            if h and h.WalkSpeed ~= currentSpeed then h.WalkSpeed = currentSpeed end
        end)
        task.wait(0.1)
    end
end)

-- ===== WINDOW =====
local Window = Rayfield:CreateWindow({
    Name = "Avoid getting a job because you're lazy by Evil Spotify",
    LoadingTitle = "Avoid getting a job because you're lazy",
    LoadingSubtitle = "by Evil Spotify",
    ConfigurationSaving = { Enabled = false },
    Discord = { Enabled = false },
    KeySystem = false,
    Theme = "Crimson"
})

local MainTab = Window:CreateTab("Main", nil)

-- ===== SHARED tpAndFire =====
local function tpAndFireHelper(objName, promptName, hrp, humanoid, camera)
    local obj = workspace:WaitForChild(objName, 15)
    if not obj then warn("Could not find " .. objName) return false end

    local part = obj:FindFirstChildWhichIsA("BasePart") or obj
    local prompt
    if promptName then
        for _, v in ipairs(obj:GetDescendants()) do
            if v:IsA("ProximityPrompt") and v.Name == promptName then prompt = v break end
        end
    end
    if not prompt then
        prompt = obj:FindFirstChildOfClass("ProximityPrompt")
        if not prompt then
            for _, v in ipairs(obj:GetDescendants()) do
                if v:IsA("ProximityPrompt") then prompt = v break end
            end
        end
    end
    if not prompt then warn("No prompt on " .. objName) return false end

    camera.CameraType = Enum.CameraType.Scriptable
    hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 0))
    camera.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, 4), part.Position)
    task.wait(0.3)

    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = math.huge
    prompt.HoldDuration = 0

    local angles = {
        CFrame.new(part.Position + Vector3.new(0,  3,  4), part.Position),
        CFrame.new(part.Position + Vector3.new(0,  3, -4), part.Position),
        CFrame.new(part.Position + Vector3.new(4,  3,  0), part.Position),
        CFrame.new(part.Position + Vector3.new(-4, 3,  0), part.Position),
        CFrame.new(part.Position + Vector3.new(0,  6,  0), part.Position),
    }
    for _, camCF in ipairs(angles) do
        if not prompt.Parent then break end
        camera.CFrame = camCF
        hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 0))
        task.wait(0.15) fireProximity(prompt) task.wait(0.3)
    end

    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = humanoid
    task.wait(0.3)
    return true
end

local function safeFirePrompt(objName, label)
    local ok, err = pcall(function()
        local obj = workspace:FindFirstChild(objName)
        if not obj then error("'" .. objName .. "' not found") end
        local prompt = obj:IsA("ProximityPrompt") and obj or obj:FindFirstChildOfClass("ProximityPrompt")
        if not prompt then
            for _, v in ipairs(obj:GetDescendants()) do
                if v:IsA("ProximityPrompt") then prompt = v break end
            end
        end
        if not prompt then error("No ProximityPrompt in '" .. objName .. "'") end
        prompt.RequiresLineOfSight = false
        prompt.MaxActivationDistance = math.huge
        prompt.HoldDuration = 0
        fireProximity(prompt)
    end)
    if ok then notify(label, "Done!", 3)
    else notify(label .. " Failed", tostring(err), 5) warn("[AvoidHub] " .. label .. ": " .. tostring(err)) end
end

-- ===== GUARDS =====
local function isInBed()
    local char = LocalPlayer.Character
    if not char then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local laydown = workspace:FindFirstChild("laydown")
    if not laydown or not hrp then return false end
    local part = laydown:FindFirstChild("Part")
    if not part then return false end
    return (hrp.Position - part.Position).Magnitude < 10
end

local function getOutOfBed()
    -- Delete the touch interest first so jumping doesn't re-trigger bed
    pcall(function()
        local laydown = workspace:FindFirstChild("laydown")
        if laydown then
            local part = laydown:FindFirstChild("Part")
            if part then
                for _, v in ipairs(part:GetChildren()) do
                    if v:IsA("TouchTransmitter") or v.Name == "TouchInterest" then
                        v:Destroy()
                    end
                end
            end
        end
    end)
    local char = LocalPlayer.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.Jump = true
        task.wait(0.3)
        humanoid.Jump = true
    end
    task.wait(0.5)
end

-- Lock/unlock movement
local function lockMovement()
    local char = LocalPlayer.Character
    if not char then return end
    local h = char:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = 0 h.JumpPower = 0 end
end

local function unlockMovement()
    local char = LocalPlayer.Character
    if not char then return end
    local h = char:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = currentSpeed h.JumpPower = 50 end
end

local function isGameNotStarted()
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local bc = playerGui:FindFirstChild("BeginningCutscene")
    if not bc then return false end
    local hf = bc:FindFirstChild("HalfFrame")
    return hf and hf.Visible
end

local function isCutscenePlaying()
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local bc = playerGui:FindFirstChild("BeginningCutscene")
    if not bc then return false end
    local beginning = bc:FindFirstChild("Beginning")
    return beginning and beginning.Visible
end

local function checkGuards()
    if isGameNotStarted() then
        notify("Hold on!", "Please click Play to start the game first.", 4)
        return false
    end
    if isCutscenePlaying() then
        notify("Hold on!", "Beginning cutscene is playing — skip it first!", 4)
        return false
    end
    if isInBed() then
        getOutOfBed()
    end
    return true
end

-- ===========================
-- ===== ENDINGS =====
-- ===========================
MainTab:CreateSection("Endings")

-- ===== RIP ENDING =====
MainTab:CreateButton({
    Name = "RIP Ending",
    Callback = function()
        task.spawn(function()
            if not checkGuards() then return end
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")
            local humanoid = char:WaitForChild("Humanoid")
            local camera = workspace.CurrentCamera
            local ok, err = pcall(function()
                local obj = workspace:WaitForChild("FakeDeathPrompt")
                local part = obj:FindFirstChildWhichIsA("BasePart") or obj
                local prompt = obj:WaitForChild("ProximityPrompt")
                camera.CameraType = Enum.CameraType.Scriptable
                hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 0))
                camera.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, 4), part.Position)
                task.wait(0.3)
                prompt.MaxActivationDistance = math.huge
                prompt.HoldDuration = 0
                prompt.RequiresLineOfSight = false
                fireProximity(prompt)
            end)
            camera.CameraType = Enum.CameraType.Custom
            camera.CameraSubject = humanoid
            if ok then notify("RIP Ending", "Fired!", 3)
            else notify("RIP Ending", "Failed: " .. tostring(err), 5) end
        end)
    end,
})

-- ===== GREAT... ENDING =====
MainTab:CreateButton({
    Name = "Great... Ending",
    Callback = function()
        task.spawn(function()
            if not checkGuards() then return end
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")
            local humanoid = char:WaitForChild("Humanoid")
            local camera = workspace.CurrentCamera
            local ok, err = pcall(function()
                local obj = workspace:WaitForChild("CloseBasement")
                local part = obj:FindFirstChildWhichIsA("BasePart") or obj
                local prompt = obj:WaitForChild("ProximityPrompt")
                camera.CameraType = Enum.CameraType.Scriptable
                hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 0))
                camera.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, 4), part.Position)
                task.wait(0.3)
                prompt.MaxActivationDistance = math.huge
                prompt.HoldDuration = 0
                prompt.RequiresLineOfSight = false
                fireProximity(prompt)
            end)
            camera.CameraType = Enum.CameraType.Custom
            camera.CameraSubject = humanoid
            if ok then notify("Great... Ending", "Fired!", 3)
            else notify("Great... Ending", "Failed: " .. tostring(err), 5) end
        end)
    end,
})

-- ===== DISCIPLINED ENDING =====
MainTab:CreateButton({
    Name = "Disciplined Ending",
    Callback = function()
        task.spawn(function()
            if not checkGuards() then return end
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")
            local humanoid = char:WaitForChild("Humanoid")
            local camera = workspace.CurrentCamera
            local backpack = LocalPlayer:WaitForChild("Backpack")
            local playerGui = LocalPlayer:WaitForChild("PlayerGui")

            lockMovement()
            notify("Disciplined Ending", "Starting sequence...", 3)

            game.ReplicatedStorage.PreventLeavingRage:FireServer()
            task.wait(3)

            local batModel = workspace:WaitForChild("BatNotWorking")
            local batPart = batModel:FindFirstChildWhichIsA("BasePart") or batModel
            camera.CameraType = Enum.CameraType.Scriptable
            hrp.CFrame = CFrame.new(batPart.Position + Vector3.new(0, 2, 0))
            camera.CFrame = CFrame.new(batPart.Position + Vector3.new(0, 3, 4), batPart.Position)
            task.wait(0.3)

            local prompt = batModel:FindFirstChildOfClass("ProximityPrompt")
            if not prompt then
                for _, v in ipairs(batModel:GetDescendants()) do
                    if v:IsA("ProximityPrompt") then prompt = v break end
                end
            end
            if not prompt then
                unlockMovement()
                camera.CameraType = Enum.CameraType.Custom camera.CameraSubject = humanoid return
            end

            prompt.Enabled = true
            prompt.RequiresLineOfSight = false
            prompt.MaxActivationDistance = math.huge
            prompt.HoldDuration = 0

            local function findBat()
                for _, v in ipairs(char:GetChildren()) do
                    if v:IsA("Tool") and v.Name == "Bat" then return v end
                end
                for _, v in ipairs(backpack:GetChildren()) do
                    if v:IsA("Tool") and v.Name == "Bat" then return v end
                end
            end

            local camAngles = {
                CFrame.new(batPart.Position + Vector3.new(0,  3,  4), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(0,  3, -4), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(4,  3,  0), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(-4, 3,  0), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(0,  6,  0), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(3,  2,  3), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(-3, 2, -3), batPart.Position),
            }

            local bat = nil
            for _, camCF in ipairs(camAngles) do
                bat = findBat() if bat then break end
                camera.CFrame = camCF
                hrp.CFrame = CFrame.new(batPart.Position + Vector3.new(0, 2, 0))
                task.wait(0.15) fireProximity(prompt) task.wait(0.3)
            end
            if not bat then
                local timeout = tick()
                repeat fireProximity(prompt) bat = findBat() task.wait(0.2)
                until bat or tick() - timeout > 5
            end
            if not bat then
                unlockMovement()
                camera.CameraType = Enum.CameraType.Custom camera.CameraSubject = humanoid return
            end

            camera.CameraType = Enum.CameraType.Custom
            camera.CameraSubject = humanoid
            task.wait(0.1)
            if bat.Parent ~= char then humanoid:EquipTool(bat) end
            task.wait(0.3)

            local endingTriggered = false
            task.spawn(function()
                local nannyGui = playerGui:WaitForChild("SuperNannyEnding", 60)
                if not nannyGui then return end
                local nanny = nannyGui:WaitForChild("Nanny", 60)
                if not nanny then return end
                nanny:GetPropertyChangedSignal("Visible"):Connect(function()
                    if nanny.Visible then
                        endingTriggered = true
                        notify("Disciplined Ending", "Ending triggered!", 5)
                    end
                end)
                if nanny.Visible then endingTriggered = true end
            end)

            local swingOffsets = {
                Vector3.new(0,3,4), Vector3.new(0,3,-4), Vector3.new(4,3,0),
                Vector3.new(-4,3,0), Vector3.new(3,3,3), Vector3.new(-3,3,-3),
                Vector3.new(3,3,-3), Vector3.new(-3,3,3),
            }

            local function smashUntilSound(modelName)
                if endingTriggered then return end
                local model = workspace:WaitForChild(modelName, 10)
                if not model then return end
                local modelPart = model:FindFirstChildWhichIsA("BasePart") or model
                local soundObj = model:FindFirstChild("Sound")
                local sound = soundObj and soundObj:FindFirstChildOfClass("Sound") or soundObj
                if not sound or not sound:IsA("Sound") then return end
                local soundPlayed = false
                local conn = sound.Played:Connect(function()
                    soundPlayed = true
                end)
                local timeout = tick()
                while not soundPlayed and tick() - timeout < 30 do
                    for _, offset in ipairs(swingOffsets) do
                        if soundPlayed then break end
                        hrp.CFrame = CFrame.new(modelPart.Position + offset, modelPart.Position)
                        task.wait(0.1)
                        if bat.Parent ~= char then humanoid:EquipTool(bat) task.wait(0.2) end
                        pcall(function() bat:Activate() end)
                        pcall(function() bat.Activated:Fire() end)
                        task.wait(0.2)
                    end
                end
                conn:Disconnect()
                task.wait(0.5)
            end

            local attempts = 0
            repeat
                attempts += 1
                smashUntilSound("ClassicTable1")
                smashUntilSound("ClassicTable2")
                smashUntilSound("Couch")
                smashUntilSound("ClassicTVLiving")
                if not endingTriggered then task.wait(1) end
            until endingTriggered or attempts >= 5

            if not endingTriggered then
                notify("Disciplined Ending", "Failed after " .. attempts .. " attempts.", 5)
            end
            unlockMovement()
        end)
    end,
})

-- ===== PARADISE ENDING =====
MainTab:CreateButton({
    Name = "Paradise Ending",
    Callback = function()
        task.spawn(function()
            if not checkGuards() then return end
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")
            local humanoid = char:WaitForChild("Humanoid")
            local playerGui = LocalPlayer:WaitForChild("PlayerGui")

            notify("Paradise Ending", "Teleporting...", 3)

            local noclipConn = RunService.Stepped:Connect(function()
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
                end
            end)

            hrp.CFrame = CFrame.new(-185.05, -11.00, -75.26)

            local center = Vector3.new(-185.05, -11.00, -75.26)
            local radius = 5
            local angle = 0
            local walking = true

            task.spawn(function()
                while walking do
                    angle = angle + 0.3
                    local target = center + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
                    humanoid:MoveTo(target)
                    task.wait(0.3)
                end
            end)

            game:GetService("ReplicatedStorage"):WaitForChild("CouncilEnding").OnClientEvent:Connect(function()
                notify("Paradise Ending", "Ending triggered!", 4)
            end)

            task.spawn(function()
                local brotherhoodEnding = playerGui:WaitForChild("BrotherhoodEnding", 120)
                if not brotherhoodEnding then return end
                local function onChildAdded(obj)
                    if obj.Name == "CouncilFrame3" then
                        walking = false
                        noclipConn:Disconnect()
                        for _, part in pairs(char:GetDescendants()) do
                            if part:IsA("BasePart") then part.CanCollide = true end
                        end
                        humanoid:MoveTo(hrp.Position)
                    end
                end
                for _, v in ipairs(brotherhoodEnding:GetChildren()) do onChildAdded(v) end
                brotherhoodEnding.ChildAdded:Connect(onChildAdded)
            end)
        end)
    end,
})

-- ===== RUN AWAY ENDING =====
MainTab:CreateButton({
    Name = "Run Away Ending",
    Callback = function()
        task.spawn(function()
            if not checkGuards() then return end
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")
            local humanoid = char:WaitForChild("Humanoid")
            local camera = workspace.CurrentCamera
            local playerGui = LocalPlayer:WaitForChild("PlayerGui")

            lockMovement()
            notify("Run Away Ending", "Starting sequence...", 3)

            local function tpAndFire(objName, promptName)
                return tpAndFireHelper(objName, promptName, hrp, humanoid, camera)
            end
            local function waitForWorkspace(name, timeout)
                local t = tick()
                while not workspace:FindFirstChild(name) and tick() - t < (timeout or 30) do task.wait(0.2) end
                return workspace:FindFirstChild(name)
            end

            tpAndFire("Realistic Stone")
            waitForWorkspace("CardPrompt", 30) task.wait(0.5)
            tpAndFire("CardPrompt") task.wait(0.5)
            tpAndFire("BindlePrompt", "ProximityPrompt2") task.wait(0.5)
            tpAndFire("PencilPrompt", "ProximityPrompt2") task.wait(0.5)
            tpAndFire("PaperPrompt", "ProximityPrompt2") task.wait(0.5)
            tpAndFire("LetterPrompt")

            task.spawn(function()
                local gui = playerGui:WaitForChild("RunAwayEnding", 120)
                if gui then notify("Run Away Ending", "Ending triggered!", 4) end
            end)

            unlockMovement()
        end)
    end,
})

-- ===== HIRED ENDING =====
MainTab:CreateButton({
    Name = "Hired Ending",
    Callback = function()
        task.spawn(function()
            if not checkGuards() then return end
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")
            local humanoid = char:WaitForChild("Humanoid")
            local playerGui = LocalPlayer:WaitForChild("PlayerGui")

            lockMovement()
            notify("Hired Ending", "Starting sequence...", 3)

            -- Try firing the BindableEvent directly first
            local ok = pcall(function()
                game.ReplicatedStorage.PlayJobCutscene:Fire()
            end)

            if ok then
                -- Also try activating the cutscene
                pcall(function()
                    local cutscenes = workspace:FindFirstChild("Cutscenes")
                    if cutscenes then
                        local jobEnding = cutscenes:FindFirstChild("JobEnding")
                        if jobEnding then
                            local playButton = jobEnding:FindFirstChild("PlayCutscene", true)
                            if playButton and playButton:IsA("GuiButton") then
                                playButton.MouseButton1Click:Fire()
                            end
                        end
                    end
                end)
                notify("Hired Ending", "Cutscene fired!", 3)
            else
                warn("[Hired] Direct fire failed, trying with CardPrompt sequence...")
                local camera = workspace.CurrentCamera
                local function tpAndFire(objName, promptName)
                    return tpAndFireHelper(objName, promptName, hrp, humanoid, camera)
                end
                local function waitForWorkspace(name, timeout)
                    local t = tick()
                    while not workspace:FindFirstChild(name) and tick() - t < (timeout or 30) do task.wait(0.2) end
                    return workspace:FindFirstChild(name)
                end
                tpAndFire("Realistic Stone")
                waitForWorkspace("CardPrompt", 30) task.wait(0.5)
                tpAndFire("CardPrompt") task.wait(0.5)
                pcall(function() game.ReplicatedStorage.PlayJobCutscene:Fire() end)
            end

            task.spawn(function()
                local chefJob = playerGui:WaitForChild("ChefJob", 120)
                if chefJob then
                    local ending2 = chefJob:WaitForChild("Ending2", 60)
                    if ending2 then notify("Hired Ending", "Ending triggered!", 4) end
                end
            end)

            unlockMovement()
        end)
    end,
})

-- ===== EVIL ENDING =====
MainTab:CreateButton({
    Name = "Evil Ending",
    Callback = function()
        task.spawn(function()
            if not checkGuards() then return end
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")
            local humanoid = char:WaitForChild("Humanoid")
            local camera = workspace.CurrentCamera
            local backpack = LocalPlayer:WaitForChild("Backpack")

            lockMovement()
            notify("Evil Ending", "Starting sequence...", 3)

            local ok = pcall(function()
                local fourthWall = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("FourthWallEnding")
                fourthWall:WaitForChild("DeveloperFrame").Visible = true
            end)
            if ok then
                notify("Evil Ending", "Triggered!", 4)
                unlockMovement() return
            end

            warn("[Evil Ending] GUI shortcut failed, falling back to bat sequence")
            game.ReplicatedStorage.PreventLeavingRage:FireServer()
            task.wait(3)

            local batModel = workspace:WaitForChild("BatNotWorking")
            local batPart = batModel:FindFirstChildWhichIsA("BasePart") or batModel
            camera.CameraType = Enum.CameraType.Scriptable
            hrp.CFrame = CFrame.new(batPart.Position + Vector3.new(0, 2, 0))
            camera.CFrame = CFrame.new(batPart.Position + Vector3.new(0, 3, 4), batPart.Position)
            task.wait(0.3)

            local prompt = batModel:FindFirstChildOfClass("ProximityPrompt")
            if not prompt then
                for _, v in ipairs(batModel:GetDescendants()) do
                    if v:IsA("ProximityPrompt") then prompt = v break end
                end
            end
            if not prompt then
                warn("No prompt on BatNotWorking!")
                unlockMovement()
                camera.CameraType = Enum.CameraType.Custom camera.CameraSubject = humanoid return
            end

            prompt.Enabled = true
            prompt.RequiresLineOfSight = false
            prompt.MaxActivationDistance = math.huge
            prompt.HoldDuration = 0

            local function findBat()
                for _, v in ipairs(char:GetChildren()) do
                    if v:IsA("Tool") and v.Name == "Bat" then return v end
                end
                for _, v in ipairs(backpack:GetChildren()) do
                    if v:IsA("Tool") and v.Name == "Bat" then return v end
                end
            end

            local camAngles = {
                CFrame.new(batPart.Position + Vector3.new(0,  3,  4), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(0,  3, -4), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(4,  3,  0), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(-4, 3,  0), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(0,  6,  0), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(3,  2,  3), batPart.Position),
                CFrame.new(batPart.Position + Vector3.new(-3, 2, -3), batPart.Position),
            }

            local bat = nil
            for _, camCF in ipairs(camAngles) do
                bat = findBat() if bat then break end
                camera.CFrame = camCF
                hrp.CFrame = CFrame.new(batPart.Position + Vector3.new(0, 2, 0))
                task.wait(0.15) fireProximity(prompt) task.wait(0.3)
            end
            if not bat then
                local timeout = tick()
                repeat fireProximity(prompt) bat = findBat() task.wait(0.2)
                until bat or tick() - timeout > 5
            end
            if not bat then
                warn("Bat not found!")
                unlockMovement()
                camera.CameraType = Enum.CameraType.Custom camera.CameraSubject = humanoid return
            end

            camera.CameraType = Enum.CameraType.Custom
            camera.CameraSubject = humanoid
            task.wait(0.1)
            if bat.Parent ~= char then humanoid:EquipTool(bat) end
            task.wait(0.3)

            local momAttack = workspace:WaitForChild("MomAttack")
            local momPart = momAttack:FindFirstChildWhichIsA("BasePart") or momAttack
            local swingOffsets = {
                Vector3.new(-4,3,4), Vector3.new(4,3,4), Vector3.new(0,3,5),
                Vector3.new(-4,3,0), Vector3.new(4,3,0), Vector3.new(0,3,-4),
            }
            for _, offset in ipairs(swingOffsets) do
                hrp.CFrame = CFrame.new(momPart.Position + offset, momPart.Position)
                task.wait(0.15)
                pcall(function() bat:Activate() end)
                pcall(function() bat.Activated:Fire() end)
                task.wait(0.2)
            end

            unlockMovement()
            notify("Evil Ending", "Sequence complete!", 4)
        end)
    end,
})

-- ===== BIG BALLER ENDING =====
MainTab:CreateButton({
    Name = "Big Baller Ending",
    Callback = function()
        task.spawn(function()
            if not checkGuards() then return end
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")
            local humanoid = char:WaitForChild("Humanoid")
            local camera = workspace.CurrentCamera
            local playerGui = LocalPlayer:WaitForChild("PlayerGui")

            -- The ending triggers from RichGuyEnding RemoteEvent firing RichFrame visible
            -- We can set RichFrame visible directly since the whole sequence is client-side
            local ok, err = pcall(function()
                -- Try finding the RichFrame in PlayerGui
                for _, gui in ipairs(playerGui:GetDescendants()) do
                    if gui.Name == "RichFrame" then
                        gui.Visible = true
                        notify("Big Baller Ending", "Triggered!", 4)
                        return
                    end
                end
                -- If not found, tp and fire WizardPrompt to open the UI first
                local obj = workspace:WaitForChild("WizardPrompt", 10)
                local part = obj:FindFirstChildWhichIsA("BasePart") or obj
                local prompt = obj:WaitForChild("ProximityPrompt")
                camera.CameraType = Enum.CameraType.Scriptable
                hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 0))
                camera.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, 4), part.Position)
                task.wait(0.3)
                prompt.MaxActivationDistance = math.huge
                prompt.HoldDuration = 0
                prompt.RequiresLineOfSight = false
                fireProximity(prompt)
                camera.CameraType = Enum.CameraType.Custom
                camera.CameraSubject = humanoid
                notify("Big Baller Ending", "Wizard prompt fired — purchase the gamepass to complete!", 5)
            end)
            if not ok then
                camera.CameraType = Enum.CameraType.Custom
                camera.CameraSubject = humanoid
                notify("Big Baller Ending", "Failed: " .. tostring(err), 5)
            end
        end)
    end,
})

-- ===== UNFORTUNATE ENDING =====
MainTab:CreateButton({
    Name = "Unfortunate Ending",
    Callback = function()
        task.spawn(function()
            if not checkGuards() then return end
            local playerGui = LocalPlayer:WaitForChild("PlayerGui")
            local ok, err = pcall(function()
                local lc = playerGui:WaitForChild("LawyerCutscene", 10)
                if not lc then error("LawyerCutscene not found") end
                lc:WaitForChild("LawyerFrame").Visible = true
            end)
            if ok then notify("Unfortunate Ending", "Triggered!", 4)
            else notify("Unfortunate Ending", "Failed: " .. tostring(err), 5) end
        end)
    end,
})

-- ===========================
-- ===== BADGES =====
-- ===========================
MainTab:CreateSection("Badges")

MainTab:CreateButton({
    Name = "At Least You Tried",
    Callback = function()
        task.spawn(function()
            if not checkGuards() then return end
            local playerGui = LocalPlayer:WaitForChild("PlayerGui")
            local ok, err = pcall(function()
                local lc = playerGui:WaitForChild("LawyerCutscene", 10)
                if not lc then error("LawyerCutscene not found") end
                lc:WaitForChild("PoliceFrame").Visible = true
            end)
            if ok then notify("At Least You Tried", "Badge triggered!", 4)
            else notify("At Least You Tried", "Failed: " .. tostring(err), 5) end
        end)
    end,
})

-- ===========================
-- ===== MOVEMENT =====
-- ===========================
local toggleStates = { fly = false, noclip = false, chat = false }
MainTab:CreateSection("Movement")

MainTab:CreateSlider({
    Name = "Speed",
    Range = {16, 150},
    Increment = 1,
    Suffix = " Speed",
    CurrentValue = 16,
    Flag = "SpeedSlider",
    Callback = function(val) setSpeed(val) end,
})

local FLYING = false
local flyKeyDown = nil
local flyKeyUp = nil
local flySpeed = 1

local function NOFLY()
    FLYING = false
    if flyKeyDown then flyKeyDown:Disconnect() flyKeyDown = nil end
    if flyKeyUp then flyKeyUp:Disconnect() flyKeyUp = nil end
    if LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
    pcall(function() workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end)
end

local function sFLY()
    NOFLY()
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local T = char:FindFirstChild("HumanoidRootPart")
    if not (humanoid and T) then return end

    local CONTROL = {F=0, B=0, L=0, R=0}
    local lCONTROL = {F=0, B=0, L=0, R=0}
    local SPEED = 0

    local BG = Instance.new("BodyGyro")
    local BV = Instance.new("BodyVelocity")
    BG.P = 9e4
    BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    BG.CFrame = T.CFrame
    BG.Parent = T
    BV.Velocity = Vector3.new(0, 0, 0)
    BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    BV.Parent = T

    FLYING = true
    task.spawn(function()
        repeat task.wait()
            local camera = workspace.CurrentCamera
            humanoid.PlatformStand = true
            if CONTROL.L + CONTROL.R ~= 0 or CONTROL.F + CONTROL.B ~= 0 then
                SPEED = 50 * flySpeed
            else
                SPEED = 0
            end
            if SPEED ~= 0 then
                BV.Velocity = ((camera.CFrame.LookVector * (CONTROL.F + CONTROL.B)) + ((camera.CFrame * CFrame.new(CONTROL.L + CONTROL.R, 0, 0).p) - camera.CFrame.p)) * SPEED
                lCONTROL = {F=CONTROL.F, B=CONTROL.B, L=CONTROL.L, R=CONTROL.R}
            elseif lCONTROL.F + lCONTROL.B ~= 0 or lCONTROL.L + lCONTROL.R ~= 0 then
                BV.Velocity = ((camera.CFrame.LookVector * (lCONTROL.F + lCONTROL.B)) + ((camera.CFrame * CFrame.new(lCONTROL.L + lCONTROL.R, 0, 0).p) - camera.CFrame.p)) * SPEED
            else
                BV.Velocity = Vector3.new(0, 0, 0)
            end
            BG.CFrame = camera.CFrame
        until not FLYING
        BG:Destroy() BV:Destroy()
        if humanoid then humanoid.PlatformStand = false end
    end)

    flyKeyDown = UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == Enum.KeyCode.W then CONTROL.F = flySpeed
        elseif input.KeyCode == Enum.KeyCode.S then CONTROL.B = -flySpeed
        elseif input.KeyCode == Enum.KeyCode.A then CONTROL.L = -flySpeed
        elseif input.KeyCode == Enum.KeyCode.D then CONTROL.R = flySpeed end
    end)
    flyKeyUp = UserInputService.InputEnded:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == Enum.KeyCode.W then CONTROL.F = 0
        elseif input.KeyCode == Enum.KeyCode.S then CONTROL.B = 0
        elseif input.KeyCode == Enum.KeyCode.A then CONTROL.L = 0
        elseif input.KeyCode == Enum.KeyCode.D then CONTROL.R = 0 end
    end)
end

MainTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Flag = "Fly",
    Callback = function(val)
        toggleStates.fly = val
        if val then sFLY() notify("Fly", "Enabled. Use WASD.", 3)
        else NOFLY() notify("Fly", "Disabled.", 2) end
    end,
})

MainTab:CreateSlider({
    Name = "Fly Speed",
    Range = {1, 10},
    Increment = 1,
    Suffix = "x",
    CurrentValue = 1,
    Flag = "FlySpeed",
    Callback = function(val) flySpeed = val end,
})

-- ===========================
-- ===== UTILITIES =====
-- ===========================
MainTab:CreateSection("Utilities")

local noclipConnection = nil
local Clip = true
MainTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Flag = "Noclip",
    Callback = function(val)
        toggleStates.noclip = val
        if val then
            Clip = false
            task.wait(0.1)
            noclipConnection = RunService.Stepped:Connect(function()
                if Clip == false and LocalPlayer.Character ~= nil then
                    for _, child in pairs(LocalPlayer.Character:GetDescendants()) do
                        if child:IsA("BasePart") and child.CanCollide == true then
                            child.CanCollide = false
                        end
                    end
                end
            end)
            notify("Noclip", "Enabled.", 2)
        else
            if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
            Clip = true
            notify("Noclip", "Disabled.", 2)
        end
    end,
})

MainTab:CreateToggle({
    Name = "Enable Chat",
    CurrentValue = false,
    Flag = "ChatToggle",
    Callback = function(val)
        toggleStates.chat = val
        pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, val) end)
        notify("Chat", val and "Chat enabled." or "Chat disabled.", 2)
    end,
})

-- ===== CHANGE CLOTHES =====
MainTab:CreateButton({
    Name = "Change Clothes",
    Callback = function()
        task.spawn(function()
            local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")
            local humanoid = char:WaitForChild("Humanoid")
            local camera = workspace.CurrentCamera

            local obj = workspace:WaitForChild("ChangeClothes", 10)
            if not obj then notify("Change Clothes", "ChangeClothes not found.", 4) return end

            local part = obj:FindFirstChildWhichIsA("BasePart") or obj
            local prompt = obj:FindFirstChild("ProximityPrompt")
            if not prompt then notify("Change Clothes", "No ProximityPrompt found.", 4) return end

            prompt.RequiresLineOfSight = false
            prompt.MaxActivationDistance = math.huge
            prompt.HoldDuration = 0

            camera.CameraType = Enum.CameraType.Scriptable
            hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 0))
            camera.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, 4), part.Position)
            task.wait(0.3)

            local function releaseCamera()
                camera.CameraType = Enum.CameraType.Custom
                camera.CameraSubject = humanoid
            end

            local function resetPrompt()
                pcall(function()
                    prompt.MaxActivationDistance = 10
                    prompt.HoldDuration = 0
                    prompt.RequiresLineOfSight = true
                end)
            end

            -- Watch BodyColors — release camera the instant clothes change
            local bodyColors = char:FindFirstChildOfClass("BodyColors")
            local conn
            if bodyColors then
                conn = bodyColors.Changed:Connect(function()
                    if conn then conn:Disconnect() conn = nil end
                    resetPrompt()
                    releaseCamera()
                    notify("Change Clothes", "Done!", 3)
                end)
            end

            fireProximity(prompt)

            -- Safety fallback: release after 2s no matter what
            task.delay(2, function()
                if conn then conn:Disconnect() conn = nil end
                resetPrompt()
                releaseCamera()
            end)
        end)
    end,
})

-- ===== REMOVE BARRIERS =====
MainTab:CreateButton({
    Name = "Remove Barriers",
    Callback = function()
        local count = 0
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Name == "Part" and v.Transparency == 1 then
                v:Destroy()
                count += 1
            end
        end
        notify("Barriers", "Removed " .. count .. " invisible part(s).", 3)
    end,
})

MainTab:CreateButton({
    Name = "Remove Trees",
    Callback = function()
        local count = 0
        for _, v in ipairs(workspace:GetChildren()) do
            if v.Name == "Tree" then v:Destroy() count += 1 end
        end
        notify("Trees", "Removed " .. count .. " tree(s).", 3)
    end,
})

MainTab:CreateButton({
    Name = "Remove Bushes",
    Callback = function()
        local count = 0
        for _, v in ipairs(workspace:GetChildren()) do
            if v.Name == "Studded bush" then v:Destroy() count += 1 end
        end
        notify("Bushes", "Removed " .. count .. " bush(es).", 3)
    end,
})

MainTab:CreateButton({
    Name = "Infinite Yield",
    Callback = function()
        notify("Loading", "Loading Infinite Yield...", 2)
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
    end,
})

-- ===== NPC ESP =====

local espEnabled = false
local espObjects = {}

-- Chef: require BOTH ChefSupreme child AND close to known coords
local function findChef()
    local chefCoords = Vector3.new(128.66, 4.00, -40.18)
    local best, bestDist = nil, math.huge
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("ChefSupreme") then
            local root = v:FindFirstChildWhichIsA("BasePart")
            if root then
                local dist = (root.Position - chefCoords).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    best = v
                end
            end
        end
    end
    -- Only return if within 15 studs of expected position
    if best and bestDist < 15 then return best end
    return nil
end

local function findNPCByChild(childName, fallbackCoords, radius)
    local best, bestDist = nil, math.huge
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild(childName) then
            local root = v:FindFirstChildWhichIsA("BasePart")
            if root and fallbackCoords then
                local dist = (root.Position - fallbackCoords).Magnitude
                if dist < (radius or 20) and dist < bestDist then
                    bestDist = dist
                    best = v
                end
            elseif root then
                return v
            end
        end
    end
    return best
end

local NPC_TARGETS = {
    { name = "Wizard",   model = function() return workspace:FindFirstChild("Wizard") end,                                              color = Color3.fromRGB(138, 43, 226) },
    { name = "Cashier",  model = function() return workspace:FindFirstChild("Cashier") end,                                             color = Color3.fromRGB(0, 200, 255) },
    { name = "Chef",     model = function() return findChef() end,                                                                      color = Color3.fromRGB(255, 165, 0) },
    { name = "Homeless", model = function() return findNPCByChild("zeus", Vector3.new(67.11, 5.00, 23.39), 10) end,                     color = Color3.fromRGB(139, 90, 43) },
    { name = "Mom",      model = function() return workspace:FindFirstChild("MomAttack") end,                                           color = Color3.fromRGB(255, 100, 150) },
}

local function clearESP()
    for _, obj in ipairs(espObjects) do
        pcall(function() obj:Destroy() end)
    end
    espObjects = {}
end

local function applyESP()
    clearESP()
    for _, npc in ipairs(NPC_TARGETS) do
        local model = npc.model()
        if not model then continue end

        pcall(function()
            local old = model:FindFirstChild("HubESP") if old then old:Destroy() end
            local oldBB = model:FindFirstChild("HubESPBB") if oldBB then oldBB:Destroy() end
        end)

        local highlight = Instance.new("Highlight")
        highlight.Name = "HubESP"
        highlight.Adornee = model
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillColor = npc.color
        highlight.FillTransparency = 0.4
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.OutlineTransparency = 0
        highlight.Parent = model
        table.insert(espObjects, highlight)

        local root = model:FindFirstChildWhichIsA("BasePart")
        if not root then continue end

        local bb = Instance.new("BillboardGui")
        bb.Name = "HubESPBB"
        bb.Adornee = root
        bb.AlwaysOnTop = true
        bb.Size = UDim2.new(0, 200, 0, 50)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.Parent = model
        table.insert(espObjects, bb)

        local txt = Instance.new("TextLabel")
        txt.BackgroundTransparency = 1
        txt.Size = UDim2.new(1, 0, 1, 0)
        txt.Font = Enum.Font.GothamBold
        txt.TextColor3 = npc.color
        txt.TextStrokeTransparency = 0
        txt.TextStrokeColor3 = Color3.new(0, 0, 0)
        txt.TextScaled = true
        txt.Parent = bb

        local label = npc.name
        local color = npc.color
        task.spawn(function()
            while espEnabled and bb.Parent do
                pcall(function()
                    local char = LocalPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp and root and root.Parent then
                        local dist = math.floor((hrp.Position - root.Position).Magnitude)
                        txt.Text = label .. "\n" .. dist .. " studs"
                    else
                        txt.Text = label
                    end
                end)
                task.wait(0.1)
            end
        end)
    end
end

MainTab:CreateToggle({
    Name = "NPC ESP",
    CurrentValue = false,
    Flag = "NPCESP",
    Callback = function(val)
        espEnabled = val
        if val then
            applyESP()
            -- Refresh ESP on character respawn
            LocalPlayer.CharacterAdded:Connect(function()
                if espEnabled then
                    task.wait(1) -- wait for workspace to repopulate
                    applyESP()
                end
            end)
            notify("NPC ESP", "Enabled!", 2)
        else
            clearESP()
            notify("NPC ESP", "Disabled.", 2)
        end
    end,
})

-- ===========================
-- ===== TELEPORTS =====
-- ===========================
MainTab:CreateSection("Teleports")

local teleports = {
    { "Teleport to House",       Vector3.new(-14.00,  5.00, -10.50) },
    { "Teleport to Shop",        Vector3.new(-47.62,  4.00, -72.05) },
    { "Teleport to Restaurant",  Vector3.new(103.01,  4.00, -38.45) },
    { "Teleport to Underworld",  Vector3.new(-13.03, -51.50, -35.94) },
}

for _, tp in ipairs(teleports) do
    local label, coords = tp[1], tp[2]
    MainTab:CreateButton({
        Name = label,
        Callback = function()
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = CFrame.new(coords)
                notify(label, "Teleported!", 2)
            end
        end,
    })
end

-- ===========================
-- ===== CREDITS TAB =====
-- ===========================
local CreditsTab = Window:CreateTab("Credits", nil)
CreditsTab:CreateSection("About")
CreditsTab:CreateLabel("Made By Evil Spotify")
CreditsTab:CreateLabel("Discord: evilspotify91")
CreditsTab:CreateLabel("Game: Avoid getting a job because you're lazy")

-- ===========================
-- ===== REJOIN REFRESH =====
-- ===========================
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1) -- wait for character to fully load

    -- Fly
    if toggleStates.fly then
        sFLY()
    end

    -- Noclip
    if toggleStates.noclip then
        if noclipConnection then noclipConnection:Disconnect() end
        Clip = false
        task.wait(0.1)
        noclipConnection = RunService.Stepped:Connect(function()
            if Clip == false and LocalPlayer.Character ~= nil then
                for _, child in pairs(LocalPlayer.Character:GetDescendants()) do
                    if child:IsA("BasePart") and child.CanCollide == true then
                        child.CanCollide = false
                    end
                end
            end
        end)
    end

    -- Chat
    if toggleStates.chat then
        pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true) end)
    end

    -- NPC ESP
    if espEnabled then
        task.wait(0.5)
        applyESP()
    end
end)

-- ===== LOADED =====
notify("Avoid getting a job because you're lazy", "Loaded! by Evil Spotify", 3)
