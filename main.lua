local Luna = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/refs/heads/master/source.lua", true))()

local Window = Luna:CreateWindow({
    Name = "KID HUB",
    Subtitle = nil,
    LogoID = "82795327169782",
    LoadingEnabled = true,
    LoadingTitle = "THANKS FOR USE",
    LoadingSubtitle = "by Nebula Softworks",

    ConfigSettings = {
        RootFolder = nil,
        ConfigFolder = "Big Hub"
    },

    KeySystem = false,
    KeySettings = {
        Title = "IS NOT KEYLESS LOL",
        Subtitle = "KEY ",
        Note = "Best Key System Ever!",
        SaveInRoot = false,
        SaveKey = false,
        Key = {"Roplox7005XD"},
        SecondAction = {
            Enabled = true,
            Type = "Link",
            Parameter = ""
        }
    }
})

-- ================= TAB COMBAT =================
local Tab = Window:CreateTab({
    Name = "Tab Example",
    Icon = "view_in_ar",
    ImageSource = "Material",
    ShowTitle = true
})

getgenv().ObservationToggle = false
getgenv().AttackToggle = false
getgenv().MetalBatToggle = false
getgenv().MetalBatRunning = false
getgenv().YutaM1Toggle = false

-- Observation
Tab:CreateButton({
    Name = "Observation Toggle",
    Callback = function()
        getgenv().ObservationToggle = not getgenv().ObservationToggle
        if getgenv().ObservationToggle then
            task.spawn(function()
                while getgenv().ObservationToggle do
                    game.ReplicatedStorage.Remotes.Serverside:FireServer(
                        "Server","Misc","Observation",1
                    )
                    task.wait(1)
                end
            end)
        end
    end
})

-- Attack
Tab:CreateButton({
    Name = "Attack Toggle",
    Description = "กดเพื่อ เปิด/ปิด การโจมตี",
    Callback = function()
        getgenv().AttackToggle = not getgenv().AttackToggle
        task.spawn(function()
            while getgenv().AttackToggle do
                game.ReplicatedStorage.Remotes.Serverside:FireServer(
                    "Server","Combat","M1s","Combat",1
                )
                task.wait(0.1)
            end
        end)
    end
})

-- Metal Bat
Tab:CreateButton({
    Name = "Metal Bat Auto",
    Callback = function()
        getgenv().MetalBatToggle = not getgenv().MetalBatToggle
        if getgenv().MetalBatToggle and not getgenv().MetalBatRunning then
            getgenv().MetalBatRunning = true
            task.spawn(function()
                local player = game.Players.LocalPlayer
                while getgenv().MetalBatToggle do
                    local char = player.Character
                    local tool = char and char:FindFirstChildOfClass("Tool")
                    if tool and tool.Name == "Metal Bat" then
                        game.ReplicatedStorage.Remotes.Serverside:FireServer(
                            "Server","Sword","Swing","Metal Bat"
                        )
                        game.ReplicatedStorage.Remotes.Serverside:FireServer(
                            "Server","Sword","M1s","Metal Bat",3
                        )
                    end
                    task.wait(0.1)
                end
                getgenv().MetalBatRunning = false
            end)
        end
    end
})

-- Yuta
Tab:CreateButton({
    Name = "Yuta M1 Toggle",
    Callback = function()
        getgenv().YutaM1Toggle = not getgenv().YutaM1Toggle
        task.spawn(function()
            while getgenv().YutaM1Toggle do
                game.ReplicatedStorage.Remotes.Serverside:FireServer(
                    "Server","Sword","M1s","Yuta's Katana",1
                )
                task.wait(0.15)
            end
        end)
    end
})

-- ========== FLY ON ANY MOB ==========
local Tab = Window:CreateTab({
    Name = "Fly on any mob",
    Icon = "view_in_ar",
    ImageSource = "Material",
    ShowTitle = true
})

-- ================= FLY SYSTEM (NEW) =================
-- State
getgenv().FlyLeader = false      -- สำหรับ Bandit Leader
getgenv().FlyNormal = false      -- สำหรับ Bandit ปกติ
getgenv().FlyDistance = 10

local alignLeader, att0Leader, att1Leader
local alignNormal, att0Normal, att1Normal

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- หา Bandit Leader
local function findBanditLeader()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v.Name == "Bandit Leader" then
            if v:FindFirstChild("HumanoidRootPart") then
                return v
            end
        end
    end
end

-- หา Bandit
local function findBandit()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v.Name == "Bandit" then
            if v:FindFirstChild("HumanoidRootPart") then
                return v
            end
        end
    end
end

-- ฟังก์ชันบินทั่วไป
local function enableFlyToTarget(character, targetModel, att0Ref, att1Ref, alignRef)
    if alignRef then return end
    if not targetModel then return end

    local success, err = pcall(function()
        local hrp = character:WaitForChild("HumanoidRootPart")
        local targetHRP = targetModel:FindFirstChild("HumanoidRootPart")
        if not targetHRP then return end

        att0Ref = Instance.new("Attachment", hrp)
        att1Ref = Instance.new("Attachment", targetHRP)
        att1Ref.Position = Vector3.new(0, getgenv().FlyDistance, 0)

        alignRef = Instance.new("AlignPosition")
        alignRef.Attachment0 = att0Ref
        alignRef.Attachment1 = att1Ref
        alignRef.RigidityEnabled = true
        alignRef.MaxForce = 200000
        alignRef.Parent = hrp
    end)

    if not success then
        warn("Enable Fly error:", err)
    end

    return att0Ref, att1Ref, alignRef
end

-- ปิดบินทั่วไป
local function disableFly(att0Ref, att1Ref, alignRef)
    if alignRef then alignRef:Destroy() alignRef = nil end
    if att0Ref then att0Ref:Destroy() att0Ref = nil end
    if att1Ref then att1Ref:Destroy() att1Ref = nil end
end

-- Fly Bandit Leader
Tab:CreateButton({
    Name = "Fly on Bandit Leader",
    Description = "บินไปอยู่บนหัว Bandit Leader",
    Callback = function()
        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local target = findBanditLeader()
        if not target then
            warn("ไม่พบ Bandit Leader")
            return
        end

        getgenv().FlyLeader = not getgenv().FlyLeader
        if getgenv().FlyLeader then
            att0Leader, att1Leader, alignLeader = enableFlyToTarget(character, target, att0Leader, att1Leader, alignLeader)
            print("Fly Leader : ON")
        else
            disableFly(att0Leader, att1Leader, alignLeader)
            att0Leader, att1Leader, alignLeader = nil, nil, nil
            print("Fly Leader : OFF")
        end
    end
})

-- Fly Bandit
Tab:CreateButton({
    Name = "Fly on Bandit",
    Description = "บินไปอยู่บนหัว Bandit ปกติ",
    Callback = function()
        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local target = findBandit()
        if not target then
            warn("ไม่พบ Bandit")
            return
        end

        getgenv().FlyNormal = not getgenv().FlyNormal
        if getgenv().FlyNormal then
            att0Normal, att1Normal, alignNormal = enableFlyToTarget(character, target, att0Normal, att1Normal, alignNormal)
            print("Fly Bandit : ON")
        else
            disableFly(att0Normal, att1Normal, alignNormal)
            att0Normal, att1Normal, alignNormal = nil, nil, nil
            print("Fly Bandit : OFF")
        end
    end
})

-- Slider ปรับระยะ
Tab:CreateSlider({
    Name = "Fly Distance",
    Range = {0, 200},
    Increment = 5,
    CurrentValue = getgenv().FlyDistance,
    Callback = function(Value)
        getgenv().FlyDistance = Value
        if att1Leader then att1Leader.Position = Vector3.new(0, Value, 0) end
        if att1Normal then att1Normal.Position = Vector3.new(0, Value, 0) end
    end
})
