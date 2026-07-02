loadstring(game:HttpGet(("https://raw.githubusercontent.com/daucobonhi/Ui-Redz-V2/refs/heads/main/UiREDzV2.lua")))()

local Window = MakeWindow({
    Hub = {
        Title = "long Aimbot Pro",
        Animation = "menu Aimbot"
    },
    Key = {
        KeySystem = false,
        Title = "Key System",
        Description = "",
        KeyLink = "",
        Keys = {"1234"},
        Notifi = {
            Notifications = true,
            CorrectKey = "Running the Script...",
            Incorrectkey = "The key is incorrect",
            CopyKeyLink = "Copied to Clipboard"
        }
    }
})

MinimizeButton({
    Image = "http://www.roblox.com/asset/?id=83190276951914",
    Size = {60, 60},
    Color = Color3.fromRGB(10, 10, 10),
    Corner = true,
    Stroke = false,
    StrokeColor = Color3.fromRGB(255, 0, 0)
})

-- ==================== TẠO TAB ====================
local TabAimbot = MakeTab({Name = "🔫 Aimbot"})

-- ============================================
-- BIẾN
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local AimbotEnabled = false
local AimbotConnection = nil
local TeamCheck = false
local WallCheck = false
local AutoFire = false
local AimPart = "Head"
local Smoothness = 0.3
local MaxDistance = 500
local IgnoreGodMode = true

-- Lưu trạng thái bất tử
local GodModePlayers = {}

-- ============================================
-- KIỂM TRA BẤT TỬ
-- ============================================
local function IsPlayerGodMode(player)
    if not player or not player.Character then return false end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return true end
    
    local health = humanoid.Health
    local maxHealth = humanoid.MaxHealth
    
    -- Kiểm tra các dấu hiệu bất tử
    if health >= maxHealth and maxHealth > 0 then
        GodModePlayers[player.UserId] = {isGod = true, time = tick()}
        return true
    end
    
    if humanoid.BreakJointsOnDeath == false then
        GodModePlayers[player.UserId] = {isGod = true, time = tick()}
        return true
    end
    
    if humanoid:FindFirstChild("GodMode") then
        GodModePlayers[player.UserId] = {isGod = true, time = tick()}
        return true
    end
    
    if player.Character:FindFirstChild("ForceField") then
        GodModePlayers[player.UserId] = {isGod = true, time = tick()}
        return true
    end
    
    -- Không bất tử
    GodModePlayers[player.UserId] = {isGod = false, time = tick()}
    return false
end

-- ============================================
-- THEO DÕI BẤT TỬ
-- ============================================
local function MonitorGodMode()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            IsPlayerGodMode(player)
        end
    end
end

game:GetService("RunService").Heartbeat:Connect(function()
    if AimbotEnabled then
        MonitorGodMode()
    end
end)

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(char)
        wait(0.5)
        IsPlayerGodMode(player)
    end)
end)

-- ============================================
-- LẤY MỤC TIÊU - ƯU TIÊN NGƯỜI KHÔNG BẤT TỬ
-- ============================================
local function GetClosestTarget()
    if not LocalPlayer.Character then return nil end
    
    local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end
    
    local myTeam = LocalPlayer.Team
    local bestTarget = nil
    local bestDist = MaxDistance
    local bestPriority = 0  -- 0: bất tử, 1: thường, 2: ưu tiên đặc biệt
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            
            -- Bỏ qua đồng đội
            if TeamCheck and player.Team == myTeam then continue end
            
            local targetPart = player.Character:FindFirstChild(AimPart)
            local humanoid = player.Character:FindFirstChild("Humanoid")
            
            if not targetPart or not humanoid or humanoid.Health <= 0 then
                continue
            end
            
            -- Kiểm tra tường
            if WallCheck then
                local head = LocalPlayer.Character:FindFirstChild("Head")
                if head then
                    local params = RaycastParams.new()
                    params.FilterDescendantsInstances = {LocalPlayer.Character, player.Character}
                    params.FilterType = Enum.RaycastFilterType.Blacklist
                    local result = workspace:Raycast(head.Position, (targetPart.Position - head.Position), params)
                    if result then
                        continue
                    end
                end
            end
            
            -- Tính khoảng cách
            local dist = (targetPart.Position - myRoot.Position).Magnitude
            if dist > MaxDistance then continue end
            
            -- ==== XÁC ĐỊNH ĐỘ ƯU TIÊN ====
            local priority = 0
            
            -- Nếu đang bất tử -> ưu tiên thấp nhất
            if IgnoreGodMode and GodModePlayers[player.UserId] and GodModePlayers[player.UserId].isGod then
                priority = 0
            else
                -- Không bất tử -> ưu tiên cao
                priority = 1
                
                -- Nếu máu thấp -> ưu tiên cao hơn
                if humanoid.Health < humanoid.MaxHealth * 0.3 then
                    priority = 2
                end
            end
            
            -- So sánh với mục tiêu hiện tại
            if priority > bestPriority or (priority == bestPriority and dist < bestDist) then
                bestTarget = player
                bestDist = dist
                bestPriority = priority
            end
        end
    end
    
    return bestTarget
end

-- ============================================
-- AIMBOT LOOP
-- ============================================
local function StartAimbot()
    if AimbotConnection then AimbotConnection:Disconnect() end
    
    AimbotConnection = RunService.RenderStepped:Connect(function()
        if not AimbotEnabled then return end
        if not LocalPlayer.Character then return end
        
        local target = GetClosestTarget()
        
        if target and target.Character then
            local targetPart = target.Character:FindFirstChild(AimPart)
            if targetPart then
                -- Xoay camera
                local targetCFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)
                if Smoothness > 0 then
                    Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Smoothness)
                else
                    Camera.CFrame = targetCFrame
                end
                
                -- Tự động bắn
                if AutoFire then
                    pcall(function()
                        local mouse = LocalPlayer:GetMouse()
                        if mouse then
                            -- Kiểm tra xem target có bất tử không
                            local isGod = GodModePlayers[target.UserId] and GodModePlayers[target.UserId].isGod
                            
                            if isGod and IgnoreGodMode then
                                -- Không bắn người bất tử
                                return
                            end
                            
                            -- Bắn nhiều phát nếu máu thấp
                            local humanoid = target.Character:FindFirstChild("Humanoid")
                            if humanoid and humanoid.Health < humanoid.MaxHealth * 0.3 then
                                for i = 1, 5 do
                                    mouse.Button1Down:Fire()
                                    wait(0.02)
                                    mouse.Button1Up:Fire()
                                    wait(0.02)
                                end
                            else
                                mouse.Button1Down:Fire()
                                wait(0.05)
                                mouse.Button1Up:Fire()
                            end
                        end
                    end)
                end
            end
        end
    end)
end

-- ============================================
-- GIỮ TRẠNG THÁI EQUIP
-- ============================================
local player = game.Players.LocalPlayer

player.CharacterAdded:Connect(function(char)
    wait(0.5)
    local humanoid = char:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.Equipped:Connect(function(tool)
            if tool then
                tool.RequiresHandle = true
            end
        end)
    end
end)

-- ============================================
-- MENU
-- ============================================

AddToggle(TabAimbot, {
    Name = "🔫 Bật Aimbot",
    Default = false,
    Callback = function(State)
        AimbotEnabled = State
        if State then
            StartAimbot()
            print("✅ Aimbot ON")
            print("🎯 Ưu tiên người KHÔNG bất tử")
        else
            if AimbotConnection then 
                AimbotConnection:Disconnect() 
                AimbotConnection = nil
            end
            print("❌ Aimbot OFF")
        end
    end
})

AddToggle(TabAimbot, {
    Name = "🚀 Tự động bắn",
    Default = false,
    Callback = function(State)
        AutoFire = State
        print(State and "✅ Auto Fire ON" or "❌ Auto Fire OFF")
    end
})

AddToggle(TabAimbot, {
    Name = "🚫 Không aimbot đồng đội",
    Default = false,
    Callback = function(State)
        TeamCheck = State
        print(State and "✅ Team Check ON" or "❌ Team Check OFF")
    end
})

AddToggle(TabAimbot, {
    Name = "🧱 Không aimbot qua tường",
    Default = false,
    Callback = function(State)
        WallCheck = State
        print(State and "✅ Wall Check ON" or "❌ Wall Check OFF")
    end
})

AddToggle(TabAimbot, {
    Name = "🛡️ Không aimbot người bất tử",
    Default = true,
    Callback = function(State)
        IgnoreGodMode = State
        print(State and "✅ Bỏ qua người bất tử" or "❌ Aimbot cả người bất tử")
    end
})

AddDropdown(TabAimbot, {
    Name = "🎯 Bộ phận aimbot",
    Options = {"Head", "UpperTorso", "HumanoidRootPart"},
    Default = "Head",
    Callback = function(Value)
        AimPart = Value
        print("✅ Đã chọn: " .. Value)
    end
})

AddSlider(TabAimbot, {
    Name = "📏 Khoảng cách tối đa",
    Min = 100,
    Max = 1000,
    Default = 500,
    Callback = function(Value)
        MaxDistance = Value
        print("✅ Khoảng cách: " .. Value)
    end
})

AddSlider(TabAimbot, {
    Name = "🔄 Độ mượt camera",
    Min = 0,
    Max = 10,
    Default = 3,
    Callback = function(Value)
        Smoothness = Value / 10
        print("✅ Smoothness: " .. Smoothness)
    end
})

-- ============================================
-- SET TOOL REQUIRESHANDLE
-- ============================================
for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
    if tool:IsA("Tool") then
        tool.RequiresHandle = true
    end
end

LocalPlayer.CharacterAdded:Connect(function(char)
    wait(0.5)
    for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") then
            tool.RequiresHandle = true
        end
    end
end)

-- ============================================
print("========================================")
print("✅ AIMBOT ĐÃ SẴN SÀNG!")
print("🎯 ƯU TIÊN NGƯỜI KHÔNG BẤT TỬ")
print("🛡️ BỎ QUA NGƯỜI ĐANG BẤT TỬ")
print("🔴 ƯU TIÊN NGƯỜI MÁU THẤP")
print("========================================")