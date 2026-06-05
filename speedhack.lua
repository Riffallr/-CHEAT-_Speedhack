script_name("speedhack")
script_author("Riffall")
script_description("/sh")


require "lib.moonloader"
local json = require("dkjson")
local imgui = require("ImGui")
local SAMemory = require "SAMemory"
SAMemory.require 'CVehicle'
local vkeys = require "vkeys"

local imguiFontSize = nil
local scriptColor = 0xffff00
local player_vehicle = SAMemory.cast('CVehicle **', SAMemory.player_vehicle)


local scriptName = thisScript().name
local configPath = getWorkingDirectory() .. "\\"..scriptName..".json"
local defaultSettings = {
    speedhack = {
        limit = 1.00, -- max speed
	    mult = 1.02,-- acceleration force
	    button = "Left Alt", -- button
    },
    global = {
        enable = false,
        loadedMessage = true,
    }
}
local function loadSettings()
    local file = io.open(configPath, "r")
    if not file then
        return defaultSettings
    end
    local content = file:read("*a")
    file:close()
    
    local result, pos, err = json.decode(content)
    if err or type(result) ~= "table" then
        return defaultSettings
    end
    
    for key, defaultValue in pairs(defaultSettings) do
        if result[key] == nil then
            result[key] = defaultValue
        end
    end
    return result
end

local function saveSettingsToFile(settingsTable)
    local jsonString = json.encode(settingsTable, { indent = true })
    local file = io.open(configPath, "w")
    if file then
        file:write(jsonString)
        file:close()
    end
end
-- 
local settings = loadSettings()

local window = imgui.ImBool(false)
local loadedMessage = imgui.ImBool(settings.global.loadedMessage)
local enable = imgui.ImBool(settings.global.enable)
local limit = imgui.ImFloat(settings.speedhack.limit)
local mult = imgui.ImFloat(settings.speedhack.mult)
local inputButton = imgui.ImBuffer(settings.speedhack.button, 64)


function main()
    if not isSampLoaded() or not isSampfuncsLoaded() then
        return
    end

    while not isSampAvailable() do
        wait(100)
    end

    loadedMessage.v = settings.global.loadedMessage
    enable.v = settings.global.enable
    limit.v = settings.speedhack.limit
    mult.v = settings.speedhack.mult
    inputButton.v = settings.speedhack.button

    if loadedMessage.v then
        sampAddChatMessage(string.format("%s loaded.", thisScript().name), scriptColor)
    end

    sampRegisterChatCommand("sh", cmd_speedhack)



    while true do
        wait(0)
        if isKeyDown(vkeys.VK_S) and wasKeyPressed(vkeys.VK_H) then
            window.v = not window.v
        end
        imgui.Process = window.v

        if enable.v and isKeyDown(vkeys.name_to_id(settings.speedhack.button or "Left Alt", false)) then
            local veh = player_vehicle[0]
            if veh ~= SAMemory.nullptr then
                while veh ~= SAMemory.nullptr do
                    local newSpeed = veh.vMoveSpeed * settings.speedhack.mult
                    if newSpeed:magnitude() <= settings.speedhack.limit then
                        veh.vMoveSpeed = newSpeed
                    end
                veh = veh.pTrailer
                end
            end
        end
    end
end

local function ApplyTheme()
    local style = imgui.GetStyle()
    local colors = style.Colors
    
    style.WindowPadding = imgui.ImVec2(10, 20)
    style.WindowRounding = 5
    style.FramePadding = imgui.ImVec2(10, 5)
    style.FrameRounding = 2
    style.ItemSpacing = imgui.ImVec2(10, 5)
    style.ItemInnerSpacing = imgui.ImVec2(5, 10)
    style.IndentSpacing = 10
    style.GrabMinSize = 5
    style.WindowTitleAlign = imgui.ImVec2(0.50, 0.50)
    style.ButtonTextAlign = imgui.ImVec2(0.50, 0.50)

    colors[imgui.Col.Text] = imgui.ImVec4(0, 0, 0, 1)
    colors[imgui.Col.WindowBg] = imgui.ImVec4(1.00, 1.00, 1.00, 0.04)
    colors[imgui.Col.TitleBg] = imgui.ImVec4(1.0, 1.0, 0.00, 0.00)
    colors[imgui.Col.TitleBgActive] = imgui.ImVec4(1, 1, 0, 215)
    colors[imgui.Col.SliderGrab] = imgui.ImVec4(255, 0, 0, 255)
    
end

function imgui.BeforeDrawFrame()
    if imguiFontSize == nil then
        imguiFontSize = imgui.GetIO().Fonts:AddFontFromFileTTF(getFolderPath(0x14) .. '\\trebucbd.ttf', 12.0, nil, imgui.GetIO().Fonts:GetGlyphRangesCyrillic())
    end


    settings.global.loadedMessage = loadedMessage.v
    settings.global.enable = enable.v
    settings.speedhack.limit = limit.v
    settings.speedhack.mult = mult.v
    settings.speedhack.button = inputButton.v

    saveSettingsToFile(settings)
end

function imgui.OnDrawFrame()
    ApplyTheme()
    local resX, resY = getScreenResolution()
    if window.v then
        imgui.SetNextWindowSize(imgui.ImVec2(500,250), imgui.Cond.FirstUseEver)
        imgui.SetNextWindowPos(imgui.ImVec2(resX / 2, resY / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.Begin("Speedhack settings", window, imgui.WindowFlags.NoResize + imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoScrollbar)
        imgui.SliderFloat("Mult", mult, 0.001, 2.0)
        imgui.SliderFloat("Limit", limit, 0.01, 1000.0)
        imgui.NewLine()
        imgui.NewLine()
        imgui.NewLine()
        imgui.Checkbox("Enable", enable)
        imgui.SameLine()
        if imgui.InputText("Button", inputButton, imgui.InputTextFlags.EnterReturnsTrue) then
            if vkeys.name_to_id(inputButton.v, false) ~= nil then
                settings.speedhack.button = inputButton.v
            else
                inputButton.v = "Invalid B!"
            end
        end
        imgui.NewLine()
        imgui.Separator()
        imgui.PushFont(imguiFontSize)
        imgui.Text("Author: Riffall")
        imgui.SameLine(350)
        imgui.Checkbox("Loaded Message", loadedMessage)
        imgui.PopFont()
        imgui.End()
    end
end


function cmd_speedhack()
    window.v = not window.v
    imgui.Process = window.v
end