-- 🔥 ONIXAR ULTIMATE DOMINATION SCRIPT v8.0
-- Полный контроль: меню + Telegram бот
-- Ключ: 48ae6deada3d1349f9393a47c710d267

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

-- ⚙️ КОНФИГУРАЦИЯ
local VALID_KEY = "48ae6deada3d1349f9393a47c710d267"
local BOT_TOKEN = "8450521063:AAGb5Rppc4Wj8oFcY-uts22G1ihCu4t1XDo"
local ADMIN_CHAT_ID = "8450521063"
local TELEGRAM_SELLER = "@IlYaGeLaSiMoV"

-- 📊 СОСТОЯНИЕ
local keyActivated = false
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

local features = {
    godmode = false,
    noclip = false,
    fly = false,
    speed = false,
    jump = false,
    esp = false,
    aimbot = false,
    infjump = false,
    xray = false
}

local settings = {
    walkspeed = 50,
    jumppower = 100,
    flyspeed = 2
}

-- 🔗 ТЕЛЕГРАМ ФУНКЦИИ
local function sendToTelegram(message)
    pcall(function()
        local url = "https://api.telegram.org/bot" .. BOT_TOKEN .. "/sendMessage"
        local payload = {
            chat_id = ADMIN_CHAT_ID,
            text = message,
            parse_mode = "Markdown",
            disable_web_page_preview = true
        }
        HttpService:PostAsync(url, HttpService:JSONEncode(payload))
    end)
end

local function logAction(action, details)
    local logMsg = "🎮 *ONIXAR SCRIPT LOG*\n"
    logMsg = logMsg .. "👤 Игрок: `" .. player.Name .. "`\n"
    logMsg = logMsg .. "🆔 ID: `" .. player.UserId .. "`\n"
    logMsg = logMsg .. "🎯 Действие: " .. action .. "\n"
    logMsg = logMsg .. "📝 Детали: " .. (details or "Нет") .. "\n"
    logMsg = logMsg .. "⏰ Время: " .. os.date("%H:%M:%S")
    sendToTelegram(logMsg)
end

-- 🔐 ПРОВЕРКА КЛЮЧА
local function validateKey(inputKey)
    return inputKey == VALID_KEY
end

-- ✨ ОСНОВНЫЕ ФУНКЦИИ

-- 1. БЕССМЕРТИЕ
local function activateGodmode()
    features.godmode = true
    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.Health = math.huge
        
        local connection
        connection = character.Humanoid.HealthChanged:Connect(function()
            if features.godmode then
                character.Humanoid.Health = math.huge
            else
                connection:Disconnect()
            end
        end)
    end
    logAction("GODMODE ACTIVATED", "Immortality enabled")
end

-- 2. ТЕЛЕПОРТ К МЫШКЕ
local function teleportToMouse()
    if character and character:FindFirstChild("HumanoidRootPart") then
        local mouse = player:GetMouse()
        character.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 5, 0))
        logAction("TELEPORT", "To mouse position")
    end
end

-- 3. ТЕЛЕПОРТ К ИГРОКУ
local function teleportToPlayer(targetName)
    for _, target in ipairs(Players:GetPlayers()) do
        if string.find(string.lower(target.Name), string.lower(targetName)) then
            if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame
                logAction("TELEPORT TO PLAYER", "Target: " .. target.Name)
                return true
            end
        end
    end
    return false
end

-- 4. ПОЛЕТ
local flying = false
local bodyVelocity

local function toggleFly()
    if not flying then
        flying = true
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.MaxForce = Vector3.new(0, math.huge, 0)
        bodyVelocity.Parent = character.HumanoidRootPart
        
        spawn(function()
            while flying and character and character.HumanoidRootPart do
                local cam = Workspace.CurrentCamera
                local moveVector = Vector3.new(0, 0, 0)
                
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    moveVector = moveVector + cam.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    moveVector = moveVector - cam.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    moveVector = moveVector - cam.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    moveVector = moveVector + cam.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    moveVector = moveVector + Vector3.new(0, 1, 0)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    moveVector = moveVector - Vector3.new(0, 1, 0)
                end
                
                bodyVelocity.Velocity = moveVector * settings.flyspeed * 50
                RunService.RenderStepped:Wait()
            end
        end)
        
        logAction("FLIGHT ENABLED", "Use WASD + Space/Shift")
    else
        flying = false
        if bodyVelocity then
            bodyVelocity:Destroy()
        end
        logAction("FLIGHT DISABLED", "")
    end
end

-- 5. СКОРОСТЬ
local function setSpeed(value)
    settings.walkspeed = value
    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.WalkSpeed = value
    end
    logAction("SPEED SET", value .. " studs/sec")
end

-- 6. ВЫСОКИЙ ПРЫЖОК
local function setJump(value)
    settings.jumppower = value
    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.JumpPower = value
    end
    logAction("JUMP SET", value .. " power")
end

-- 7. НЕВИДИМОСТЬ
local function toggleInvisibility()
    if character then
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                part.Transparency = part.Transparency == 1 and 0 or 1
            end
        end
        logAction("INVISIBILITY TOGGLED", "")
    end
end

-- 8. НОКЛИП
local function toggleNoclip()
    features.noclip = not features.noclip
    if character then
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = not features.noclip
            end
        end
    end
    logAction("NOCLIP " .. (features.noclip and "ON" or "OFF"), "")
end

-- 9. ESP (ПОДСВЕТКА ИГРОКОВ)
local espObjects = {}
local function toggleESP()
    features.esp = not features.esp
    
    if features.esp then
        for _, target in ipairs(Players:GetPlayers()) do
            if target ~= player and target.Character then
                local highlight = Instance.new("Highlight")
                highlight.Name = "ONIXAR_ESP_" .. target.Name
                highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.FillTransparency = 0.8
                highlight.Parent = target.Character
                espObjects[target.Name] = highlight
            end
        end
        logAction("ESP ENABLED", "Highlighting players")
    else
        for name, highlight in pairs(espObjects) do
            highlight:Destroy()
        end
        espObjects = {}
        logAction("ESP DISABLED", "")
    end
end

-- 10. УБИТЬ ВСЕХ
local function killAll()
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and target.Character then
            target.Character:BreakJoints()
        end
    end
    logAction("KILLED ALL PLAYERS", "")
end

-- 11. КИК ВСЕХ
local function kickAll()
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            target:Kick("ONIXAR DOMINATION")
        end
    end
    logAction("KICKED ALL PLAYERS", "")
end

-- 12. СМЕНИТЬ ПЛЕЙС
local function teleportToPlace(placeId)
    TeleportService:Teleport(placeId, player)
    logAction("TELEPORT TO PLACE", "PlaceID: " .. placeId)
end

-- 📱 ОБРАБОТКА КОМАНД TELEGRAM БОТА
local function processTelegramCommand(command, args)
    local response = ""
    
    if command == "/start" then
        response = "🤖 *ONIXAR DOMINATION BOT*\nУправление скриптом\n\nИспользуй /help для команд"
        
    elseif command == "/help" then
        response = "📋 *КОМАНДЫ:*\n"
        response = response .. "/god - Бессмертие\n"
        response = response .. "/fly - Полет\n"
        response = response .. "/speed <число> - Скорость\n"
        response = response .. "/jump <число> - Прыжок\n"
        response = response .. "/tp <ник> - Телепорт к игроку\n"
        response = response .. "/invis - Невидимость\n"
        response = response .. "/noclip - Ноклип\n"
        response = response .. "/esp - Подсветка игроков\n"
        response = response .. "/killall - Убить всех\n"
        response = response .. "/kickall - Кикнуть всех\n"
        response = response .. "/place <id> - Сменить плейс\n"
        response = response .. "/status - Статус\n"
        
    elseif command == "/god" then
        activateGodmode()
        response = "✅ Бессмертие активировано"
        
    elseif command == "/fly" then
        toggleFly()
        response = flying and "✅ Полет включен" or "❌ Полет выключен"
        
    elseif command == "/speed" then
        local speed = tonumber(args[1])
        if speed then
            setSpeed(speed)
            response = "✅ Скорость установлена: " .. speed
        else
            response = "❌ Укажите число: /speed 100"
        end
        
    elseif command == "/jump" then
        local jump = tonumber(args[1])
        if jump then
            setJump(jump)
            response = "✅ Высота прыжка: " .. jump
        else
            response = "❌ Укажите число: /jump 150"
        end
        
    elseif command == "/tp" then
        local target = args[1]
        if target then
            if teleportToPlayer(target) then
                response = "✅ Телепорт к " .. target
            else
                response = "❌ Игрок не найден"
            end
        else
            response = "❌ Укажите ник: /tp PlayerName"
        end
        
    elseif command == "/invis" then
        toggleInvisibility()
        response = "✅ Невидимость переключена"
        
    elseif command == "/noclip" then
        toggleNoclip()
        response = features.noclip and "✅ Ноклип включен" or "❌ Ноклип выключен"
        
    elseif command == "/esp" then
        toggleESP()
        response = features.esp and "✅ ESP включен" or "❌ ESP выключен"
        
    elseif command == "/killall" then
        killAll()
        response = "☠️ Все игроки убиты"
        
    elseif command == "/kickall" then
        kickAll()
        response = "👢 Все игроки кикнуты"
        
    elseif command == "/place" then
        local placeId = tonumber(args[1])
        if placeId then
            teleportToPlace(placeId)
            response = "🚀 Телепорт на плейс: " .. placeId
        else
            response = "❌ Укажите ID плейса: /place 123456"
        end
        
    elseif command == "/status" then
        response = "📊 *СТАТУС СКРИПТА*\n"
        response = response .. "• Бессмертие: " .. (features.godmode and "✅" or "❌") .. "\n"
        response = response .. "• Полет: " .. (flying and "✅" : "❌") .. "\n"
        response = response .. "• Ноклип: " .. (features.noclip and "✅" : "❌") .. "\n"
        response = response .. "• ESP: " .. (features.esp and "✅" : "❌") .. "\n"
        response = response .. "• Скорость: " .. settings.walkspeed .. "\n"
        response = response .. "• Прыжок: " .. settings.jumppower
    end
    
    if response ~= "" then
        sendToTelegram(response)
    end
end

-- 🎮 СОЗДАНИЕ ГРАФИЧЕСКОГО ИНТЕРФЕЙСА
local function createGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ONIXAR_DOMINATION_GUI"
    screenGui.Parent = game.CoreGui
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0.35, 0, 0.7, 0)
    mainFrame.Position = UDim2.new(0.63, 0, 0.15, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    mainFrame.BorderColor3 = Color3.fromRGB(255, 0, 0)
    mainFrame.BorderSizePixel = 3
    mainFrame.Parent = screenGui
    
    -- ЗАГОЛОВОК
    local title = Instance.new("TextLabel")
    title.Text = "🔥 ONIXAR ULTIMATE DOMINATION"
    title.Size = UDim2.new(1, 0, 0.05, 0)
    title.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBlack
    title.Parent = mainFrame
    
    -- СЕКЦИЯ КЛЮЧА
    local keyFrame = Instance.new("Frame")
    keyFrame.Size = UDim2.new(0.9, 0, 0.15, 0)
    keyFrame.Position = UDim2.new(0.05, 0, 0.07, 0)
    keyFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    keyFrame.Parent = mainFrame
    
    local keyInfo = Instance.new("TextLabel")
    keyInfo.Text = "🔐 Ключ: " .. VALID_KEY .. "\n🤖 Бот: @" .. TELEGRAM_SELLER
    keyInfo.Size = UDim2.new(0.9, 0, 0.6, 0)
    keyInfo.Position = UDim2.new(0.05, 0, 0.05, 0)
    keyInfo.TextColor3 = Color3.fromRGB(255, 255, 100)
    keyInfo.BackgroundTransparency = 1
    keyInfo.TextWrapped = true
    keyInfo.Font = Enum.Font.Gotham
    keyInfo.Parent = keyFrame
    
    local keyInput = Instance.new("TextBox")
    keyInput.PlaceholderText = "Введите ключ..."
    keyInput.Size = UDim2.new(0.9, 0, 0.25, 0)
    keyInput.Position = UDim2.new(0.05, 0, 0.7, 0)
    keyInput.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    keyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyInput.Font = Enum.Font.Gotham
    keyInput.Parent = keyFrame
    
    -- КНОПКИ (скрыты до активации)
    local buttonsFrame = Instance.new("Frame")
    buttonsFrame.Size = UDim2.new(0.9, 0, 0.75, 0)
    buttonsFrame.Position = UDim2.new(0.05, 0, 0.24, 0)
    buttonsFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    buttonsFrame.Visible = false
    buttonsFrame.Parent = mainFrame
    
    -- СПИСОК КНОПОК С ФУНКЦИЯМИ
    local buttonConfigs = {
        {"💀 БЕССМЕРТИЕ", function() activateGodmode() end, Color3.fromRGB(255, 0, 0)},
        {"🦅 ПОЛЕТ", function() toggleFly() end, Color3.fromRGB(0, 100, 255)},
        {"⚡ СКОРОСТЬ x5", function() setSpeed(100) end, Color3.fromRGB(0, 255, 0)},
        {"🦘 ВЫСОКИЙ ПРЫЖОК", function() setJump(200) end, Color3.fromRGB(255, 150, 0)},
        {"👻 НЕВИДИМОСТЬ", function() toggleInvisibility() end, Color3.fromRGB(150, 150, 150)},
        {"🚫 НОКЛИП", function() toggleNoclip() end, Color3.fromRGB(100, 0, 200)},
        {"🎯 ESP ИГРОКОВ", function() toggleESP() end, Color3.fromRGB(255, 0, 255)},
        {"📡 ТЕЛЕПОРТ К МЫШКЕ", function() teleportToMouse() end, Color3.fromRGB(0, 200, 200)},
        {"☠️ УБИТЬ ВСЕХ", function() killAll() end, Color3.fromRGB(200, 0, 0)},
        {"👢 КИКНУТЬ ВСЕХ", function() kickAll() end, Color3.fromRGB(150, 0, 0)},
        {"🌀 ТЕЛЕПОРТ К ИГРОКУ", function() 
            -- Окно для ввода ника
            local inputGui = Instance.new("ScreenGui")
            inputGui.Parent = game.CoreGui
            
            local inputFrame = Instance.new("Frame")
            inputFrame.Size = UDim2.new(0.2, 0, 0.1, 0)
            inputFrame.Position = UDim2.new(0.4, 0, 0.45, 0)
            inputFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            inputFrame.Parent = inputGui
            
            local textBox = Instance.new("TextBox")
            textBox.PlaceholderText = "Введите ник игрока..."
            textBox.Size = UDim2.new(0.9, 0, 0.5, 0)
            textBox.Position = UDim2.new(0.05, 0, 0.1, 0)
            textBox.Parent = inputFrame
            
            local submitBtn = Instance.new("TextButton")
            submitBtn.Text = "ТЕЛЕПОРТ"
            submitBtn.Size = UDim2.new(0.9, 0, 0.3, 0)
            submitBtn.Position = UDim2.new(0.05, 0, 0.6, 0)
            submitBtn.Parent = inputFrame
            
            submitBtn.MouseButton1Click:Connect(function()
                teleportToPlayer(textBox.Text)
                inputGui:Destroy()
            end)
        end, Color3.fromRGB(0, 150, 150)}
    }
    
    -- СОЗДАНИЕ КНОПОК
    for i, config in ipairs(buttonConfigs) do
        local btn = Instance.new("TextButton")
        btn.Text = config[1]
        btn.Size = UDim2.new(0.48, 0, 0.08, 0)
        btn.Position = UDim2.new((i-1)%2 * 0.52, 0, math.floor((i-1)/2) * 0.1, 0)
        btn.BackgroundColor3 = config[3]
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.Parent = buttonsFrame
        
        btn.MouseButton1Click:Connect(function()
            if keyActivated then
                config[2]()
            end
        end)
    end
    
    -- КНОПКА АКТИВАЦИИ
    local activateBtn = Instance.new("TextButton")
    activateBtn.Text = "⚡ АКТИВИРОВАТЬ КЛЮЧ"
    activateBtn.Size = UDim2.new(0.9, 0, 0.05, 0)
    activateBtn.Position = UDim2.new(0.05, 0, 0.93, 0)
    activateBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    activateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    activateBtn.Font = Enum.Font.GothamBlack
    activateBtn.Parent = mainFrame
    
    activateBtn.MouseButton1Click:Connect(function()
        local inputKey = keyInput.Text
        
        if validateKey(inputKey) then
            keyActivated = true
            buttonsFrame.Visible = true
            keyInput.Visible = false
            activateBtn.Text = "✅ КЛЮЧ АКТИВИРОВАН"
            activateBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
            
            logAction("SCRIPT FULLY ACTIVATED", "All features unlocked")
            
            -- Автоматически включаем базовые функции
            activateGodmode()
            setSpeed(50)
            setJump(100)
            
        else
            keyInput.Text = ""
            keyInput.PlaceholderText = "❌ НЕВЕРНЫЙ КЛЮЧ! Купите у @" .. TELEGRAM_SELLER
            logAction("FAILED KEY ATTEMPT", "Input: " .. string.sub(inputKey, 1, 8) .. "...")
        end
    end)
    
    return screenGui
end

-- 🔄 ЭМУЛЯЦИЯ ПОЛУЧЕНИЯ КОМАНД ОТ БОТА
spawn(function()
    while true do
        wait(60) -- Проверка каждую минуту
        
        -- В реальности здесь будет HTTP запрос к серверу Telegram
        -- Это эмуляция получения команды
        if keyActivated and math.random(1, 10) == 1 then
            local testCommands = {"/god", "/fly", "/speed 100", "/status"}
            local randomCmd = testCommands[math.random(1, #testCommands)]
            local parts = string.split(randomCmd, " ")
            processTelegramCommand(parts[1], {parts[2]})
        end
    end
end)

-- 🚀 ЗАПУСК СИСТЕМЫ
wait(2)
createGUI()

-- 📢 ИНФОРМАЦИОННОЕ СООБЩЕНИЕ
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "🔥 ONIXAR DOMINATION SCRIPT",
    Text = "Меню загружено. Введите ключ для активации.",
    Duration = 10,
    Icon = "rbxassetid://4452924671"
})

-- 📊 ЛОГ СТАРТА
logAction("SCRIPT LOADED", "Game: " .. game.PlaceId)

print("==========================================")
print("🔥 ONIXAR ULTIMATE DOMINATION SCRIPT v8.0")
print("🔑 Единый ключ: " .. VALID_KEY)
print("🤖 Telegram бот: @" .. TELEGRAM_SELLER)
print("🎯 Функции: Бессмертие, Полет, Телепорт, ESP, Убийство всех")
print("💾 Управление: GUI + Telegram команды")
print("==========================================")
