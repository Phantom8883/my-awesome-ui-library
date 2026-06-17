--[[
    ESP-скрипт для Roblox с пулом объектов и интеграцией UI.
    Принимает объект Library из ui_library.lua.
]]

return function(Lib)
    if not Lib then
        warn("[ESP] Library not provided")
        return
    end

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local Camera = workspace.CurrentCamera
    local UserInputService = game:GetService("UserInputService")

    -- Настройки
    local CONFIG = {
        Enabled = false,
        SquadColor = Color3.new(1, 1, 1),   -- white
        EnemyColor = Color3.new(1, 0, 0),   -- red
        LineColor = Color3.new(1, 1, 1),
        BoxSize = Vector2.new(40, 50),
        ShowDistance = true,
        ShowLine = true,
        ToggleKey = Enum.KeyCode.Z
    }

    -- Создание UI
    local UI = Lib:Create{ Theme = "Dark", Size = UDim2.new(0, 555, 0, 400) }
    local mainTab = UI:Tab{ Name = "ESP" }
    local div = mainTab:Divider{ Name = "Настройки ESP" }

    -- Toggle для включения
    local espToggle = div:Toggle{
        Name = "ESP включён",
        State = CONFIG.Enabled,
        Callback = function(state)
            CONFIG.Enabled = state
            if not state then resetPool() end
        end
    }

    -- Кнопка для смены цвета врагов (можно расширить)
    div:Button{
        Name = "Сменить цвет врагов",
        Callback = function()
            CONFIG.EnemyColor = Color3.new(math.random(), math.random(), math.random())
        end
    }

    -- Пул объектов Drawing
    local DrawingPool = {
        Squares = {},
        Lines = {},
        Text = {}
    }

    local function getObjectFromPool(type)
        local pool = DrawingPool[type]
        for _, obj in ipairs(pool) do
            if not obj.Visible then
                obj.Visible = true
                return obj
            end
        end
        local newObj = Drawing.new(type)
        table.insert(pool, newObj)
        return newObj
    end

    local function resetPool()
        for _, pool in pairs(DrawingPool) do
            for _, obj in ipairs(pool) do
                obj.Visible = false
            end
        end
    end

    local function updateESP()
        resetPool()
        local localPlayer = Players.LocalPlayer
        if not localPlayer or not localPlayer.Character then return end

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                local char = player.Character
                if not char then continue end
                local head = char:FindFirstChild("Head")
                if not head then continue end

                local pos, onScreen = Camera:WorldToScreenPoint(head.Position)
                if not onScreen then continue end

                local color = (player.Team == localPlayer.Team) and CONFIG.SquadColor or CONFIG.EnemyColor

                -- Box
                local box = getObjectFromPool("Square")
                if box then
                    box.Size = CONFIG.BoxSize
                    box.Position = Vector2.new(pos.X - CONFIG.BoxSize.X/2, pos.Y - CONFIG.BoxSize.Y)
                    box.Color = color
                    box.Thickness = 1
                    box.Filled = false
                end

                -- Line to center
                if CONFIG.ShowLine then
                    local line = getObjectFromPool("Line")
                    if line then
                        line.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                        line.To = Vector2.new(pos.X, pos.Y)
                        line.Color = CONFIG.LineColor
                        line.Thickness = 1
                    end
                end

                -- Distance
                if CONFIG.ShowDistance then
                    local dist = (head.Position - Camera.CFrame.Position).Magnitude
                    local label = getObjectFromPool("Text")
                    if label then
                        label.Text = string.format("%.1f m", dist)
                        label.Position = Vector2.new(pos.X, pos.Y - CONFIG.BoxSize.Y - 20)
                        label.Color = color
                        label.Size = 14
                        label.Center = true
                        label.Outline = true
                        label.OutlineColor = Color3.new(0, 0, 0)
                    end
                end
            end
        end
    end

    -- Main loop
    RunService.RenderStepped:Connect(function()
        if CONFIG.Enabled then
            updateESP()
        else
            resetPool()
        end
    end)

    -- Cleanup on character change
    local function resetOnCharacter()
        resetPool()
    end
    Players.LocalPlayer:GetPropertyChangedSignal("Character"):Connect(resetOnCharacter)

    -- Hotkey toggle
    UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == CONFIG.ToggleKey and not UserInputService.TextBoxFocused then
            CONFIG.Enabled = not CONFIG.Enabled
            espToggle:SetState(CONFIG.Enabled)
        end
    end)

    -- Destroy everything when UI is destroyed
    return {
        Destroy = function()
            resetPool()
            UI:Destroy()
        end
    }
end