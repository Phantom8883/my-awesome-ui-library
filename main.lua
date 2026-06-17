--[[
    Загрузчик для UI Library + ESP.
    Заменяет ссылки на свои raw-URL-адреса на GitHub.
]]

local UI_URL = "https://raw.githubusercontent.com/ТВОЙ_ЛОГИН/НАЗВАНИЕ_РЕПО/ветка/ui_library.lua"
local ESP_URL = "https://raw.githubusercontent.com/ТВОЙ_ЛОГИН/НАЗВАНИЕ_РЕПО/ветка/esp.lua"

-- Загружаем UI-библиотеку
local Lib = loadstring(game:HttpGet(UI_URL))()

-- Загружаем ESP и передаём ему Lib
local esp = loadstring(game:HttpGet(ESP_URL))()
esp(Lib)