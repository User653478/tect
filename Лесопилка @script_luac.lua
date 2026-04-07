script_name('Лесопилка')
script_author('@noezx')
script_version('1.0')

local imgui = require 'mimgui'
local encoding = require 'encoding'
encoding.default = 'CP1251'
local u8 = encoding.UTF8
local new = imgui.new
local faicons = require 'fAwesome6'
local ev = require 'lib.samp.events'
local inicfg = require 'inicfg'
local ffi = require("ffi")
local effil = require('effil')
local str = ffi.string
local lfs = require 'lfs'
local requests = require 'requests'

local json = {
    parse = function(data)
        local ok, res = pcall(function() return decodeJson(data) end)
        if ok then return res else return nil end
    end
}

local MONET_DPI_SCALE = MONET_DPI_SCALE or 1
local font = renderCreateFont("Arial", 14, 14)
local fontonscreen = renderCreateFont("Arial", 18, 5)
local resx, resy = getScreenResolution()

function ensureFolderExists(path)
    local attr = lfs.attributes(path)
    if not attr then
        lfs.mkdir(path)
    end
end

local folder = getWorkingDirectory() .. '/LesBot'
ensureFolderExists(folder)

local configPath = folder .. '/LesBot.ini'

local f = io.open(configPath, "r")
if f then 
    f:close()
else
    f = io.open(configPath, "w")
    f:write("") 
    f:close()
end

local ini = inicfg.load({
    cfg = {
        len = 0,
        xlopok = 0,
        zarp = 0,
        lensalary = 0,
        xlopoksalary = 0,
        activation = 'les',
        themeindex = 0,
        tracerindex = 3,
        tracer = 8
    },
    telegram = {
        token = "",
        userId = "",
        auto_start = true
    },
    base = {
	    eatautomatic = false,
  	  activeafter = 25,
    	whenhungry = 0
	},
}, configPath)

inicfg.save(ini, configPath)

function save()
	local folder = getWorkingDirectory() .. '/LesBot'
	inicfg.save(ini, folder .. '/LesBot.ini')
end

local otvet_1 = {
       "/b тута я тута",
       "/b шо те?",
       "/b да?",
       "/b уже 5 раз чекают",
       "/b не бот я",
       "/b та тут я",
       "/b у экрана я",
       "/b хд, тут я",
       "/b +++",
       "/b на месте",
       "/b да",
       "/b опять чекают(",
       "/b пр,тут я",
       "/b норм все, я тут",
       "/b не боись , тут",
       "/b у аппарата",
       "/b тут",
       "/b tyt",
       "/b я с мобилки,кнш тут",
       "/b кнш",
       "/b естественно",
       "/b а где ещё?",
       "/b я тут, авы?",
       "/b ну тута",
       "/b туууут",
       "/b daaaa",
       "/b na meste",
       "/b ya tyt",
       "/b а где я могу быть",
       "/b да бля, тут я",
       "/b кто опять реп кинул",
       "/b туууууут",
       "/b яяяяя туууууут",
       "/b чё опять? ваще я тут",
       "/b кнш тут",
       "/b кнш я туууут",
       "/b лол, тута я",
       "/b уже 3 чекаеш, тут",
       "/b  эх, я тут",
       "/b да у меня так аренда кончиться, я тут",
       "/b и так 15 фпс, ещё вы, я тут",
       "/b da tyt",
       "/b na meste ya",
       "/b im tyta",
       "/b ток ливнуть хотел",
       "/b тут я, я наработалася бб",
       "/b ода, ятут ес че",
       "/b это самое, я тут",
       "/b че как часто чекают, ятут",
       "/b ну тут я"
    
    }

local otvet_2 = {
       "/b у мя старый телефон, и игра фризит, ща перезайду",
       "/b я заипался в 15 фармить, бб",
       "/b бля почти телеф сел, бб",
       "/b сорян мама зовёт, ща буду",
       "/b 1%, прощай адм",
       "/b блят экран завис, ща я релог",
       "/b прям 5 сек и приду, с ноута ток задйу",
       "/b братан 16 фпс, ща с ноута зайдк",
       "/b 2%, ща на зарядку постаылю",
       "/b не бот я телефоп бота не потянет",
       "/b какой бот я в 15 фпс катаю",
       "/b ща покушаю и вернусь",
       "/b тут тут,папа зовет помочь позже зайду",
       "/b ща с собакой погуляю и прийду",
       "/b ебал с такими лагами фармить,потом",
       "/b телеф на зарядку кину и вернусь",
       "/b погодь,бабушка звонит потом зайду",
       "/b ща сек, батек звонит, отвечу",
       "/b нет бл где-то шляюсь,мама орет чтоб посуду помыл,в пизду потом пофармлю ",
       "/b батя в магаз шлет,скоро вернусь",
       "/b ладно кент гулять зовет я пойду",
       "/b погоди,тут я только девушка звонит ща отвечу",
       "/b ладно у меня лагает телеф,кенты бухать зовут ",
       "/b ладно один хуй лагает,пойду уроки делать",
       "/b доставка приехала ща открою сек",
       "/b мать домой вернулась ща открою сек"
    }
local otvet_3 = {
       "че те, я работаю не мешай",
       "тут я, не мешайся",
       "да тут",
       "тут, а чо?",
       "xd, tyt",
       "да",
       "da tyt"
    }
    
local LXmenu = new.bool(false)
local InfBar = imgui.new.bool(false)
local tab = 1
local themeIndex = new.int(ini.cfg.themeindex)
local LogMenu = new.bool()
local filter = imgui.ImGuiTextFilter()
local msgon = false
local msgoncheck = new.bool(false)
local exitCheck = new.bool(false)
local unloadCheck = new.bool(false)
local variable = new.bool(false)
local bool = new.bool()

local WinState = imgui.new.bool(false)
local tknField = imgui.new.char[512](ini.telegram.token)
local uIdField = imgui.new.char[128](ini.telegram.userId)
local sendField = imgui.new.char[512]()
local listenerEnabled = false

local buffers = {
    lensalary = new.int(ini.cfg.lensalary),
    xlopoksalary = new.int(ini.cfg.xlopoksalary)
}

local schitat = new.bool(false)
local zpfull = new.bool(false)
local xlg = new.bool(false)
local xlgt = new.bool(false)
local leng = new.bool(false)
local lengt = new.bool(false)
local activation = new.char[255](u8(ini.cfg.activation))

local fbotmenu = new.bool(false)
local fbot_checkbox = imgui.new.bool(false)
local isLien = false
local isLienInt = new.int(isLien and 0 or 1)
local tracerWidth = new.int(ini.cfg.tracer)
local tracerIndex = new.int(ini.cfg.tracerIndex or 0)

local botActive = false
local stopFlag = false
local array = {}
local stopRun = false

function downloadFile(url, path)
    local folder = path:match("^(.*)/[^/]+$")
    if folder then ensureFolderExists(folder) end

    local response = requests.get(url)
    if response.status_code == 200 then
        os.remove(path)
        local f = assert(io.open(path, 'wb'))
        f:write(response.text)
        f:close()
    else
        print("Ошибка скачивания файла: " .. tostring(url))
    end
end

function imgui.CenterText(text)
    imgui.SetCursorPosX(imgui.GetWindowSize().x / 2 - imgui.CalcTextSize(text).x / 2)
    imgui.Text(text)
end

local function superbusya(n)
    local s = tostring(n)
    local left, num, right = string.match(s, '^([^%d]*%d)(%d*)(.-)$')
    if not left then return s end
    return left..(num:reverse():gsub('(%d%d%d)','%1.'):reverse())..right
end

local function msg(text) sampAddChatMessage("{4089ff}[LesBot]{FFFFFF} " .. text, -1) end

imgui.OnInitialize(function()
    local config = imgui.ImFontConfig()
    config.MergeMode = true
    config.PixelSnapH = true
    local iconRanges = imgui.new.ImWchar[3](faicons.min_range, faicons.max_range, 0)
    imgui.GetIO().Fonts:AddFontFromMemoryCompressedBase85TTF(faicons.get_font_data_base85('solid'), 25, config, iconRanges)
    imgui.GetIO().IniFilename = nil
    
    local folder = getWorkingDirectory() .. '/LesBot'
    ensureFolderExists(folder)

    local logoPath = folder .. '/fblogolight.png'
    local logoPath2 = folder .. ' logoblack.png'

    if not doesFileExist(logoPath) then
        downloadFile("https://radika1.link/2025/10/25/4e89fb067ee427af092fa0c0e25e23e0-no-bg-preview-carve.photos73b44ed31420b8bd.png", logoPath)
    end
    
    if not doesFileExist(logoPath2) then
        downloadFile("https://radika1.link/2025/10/25/4e89fb067ee427af092fa0c0e25e23e0-no-bg-preview-carve.photos73b44ed31420b8bd.png", logoPath2)
    end

    image = imgui.CreateTextureFromFile(logoPath)
    image2 = imgui.CreateTextureFromFile(logoPath2)
    
    if ini.cfg.themeindex == 0 then
        theme_dark()
    else
        theme_light()
    end
end)

local function requestRunner()
    return effil.thread(function(u, a)
        local https = require 'ssl.https'
        local ok, result = pcall(https.request, u, a)
        if ok then
            return {true, result}
        else
            return {false, tostring(result)}
        end
    end)
end

local function threadHandle(runner, url, args, resolve, reject)
    local t = runner(url, args)
    local r = t:get(0)
    while not r do
        r = t:get(0)
        wait(0)
    end
    local status = t:status()
    if status == 'completed' then
        local ok, result = r[1], r[2]
        if ok then
            if resolve then resolve(result) end
        else
            if reject then reject(result) end
        end
    elseif status == 'canceled' then
        if reject then reject("canceled") end
    else
        if reject then reject("unknown_status:"..tostring(status)) end
    end
    t:cancel(0)
end

local function async_http_request(url, args, resolve, reject)
    local runner = requestRunner()
    if not reject then reject = function() end end
    lua_thread.create(function()
        threadHandle(runner, url, args, resolve, reject)
    end)
end

local function encodeUrl(str)
    if not str then return "" end
    str = tostring(str)
    str = str:gsub(" ", "%%20")
    str = str:gsub("\n", "%%0A")
    return u8:encode(str, 'CP1251')
end

local function urlencode_utf8(str)
    if not str then return "" end
    local s = tostring(str)
    s = s:gsub("\n", "%%0A")
    s = s:gsub(" ", "%%20")
    s = s:gsub("([^%w%-_%.~%%])", function(c)
        return string.format("%%%02X", string.byte(c))
    end)
    return s
end

local function sendToTelegram(text)
    if not ini or not ini.telegram then
        msg("Конфиг не загружен")
        return
    end

    if ini.telegram.token == "" or ini.telegram.userId == "" then
        msg("Введите токен/юзер ID")
        return
    end

    local utf8_text
    if type(u8) == "table" and u8.encode then
        pcall(function() utf8_text = u8:decode(text) end)
        if not utf8_text then utf8_text = tostring(text) end
    else
        utf8_text = tostring(text)
    end

    local msg = urlencode_utf8(utf8_text)
    local url = string.format("https://api.telegram.org/bot%s/sendMessage?chat_id=%s&text=%s",
        ini.telegram.token, ini.telegram.userId, msg)

    async_http_request(url, "", function(res)
        local okjson = json.parse(res)
        if okjson and okjson.ok then
        else
            sampAddChatMessage("Telegram API error. Response saved to log.", -1)
            print("TG response: " .. tostring(res))
        end
    end, function(err)
        sampAddChatMessage("Ошибка отправки в Telegram: "..tostring(err), -1)
        print("TG error: "..tostring(err))
    end)
end

local update_offset = nil
local function getLastUpdate(callback)
    if ini.telegram.token == "" or ini.telegram.userId == "" then
        if callback then callback(nil) end
        return
    end
    local url = string.format("https://api.telegram.org/bot%s/getUpdates?limit=1", ini.telegram.token)
    async_http_request(url, "", function(result)
        if result then
            local tbl = json.parse(result)
            if tbl and tbl.ok and #tbl.result > 0 then
                update_offset = tbl.result[#tbl.result].update_id
            else
                update_offset = -1
            end
        else
            update_offset = -1
        end
        if callback then callback(update_offset) end
    end, function(err)
        update_offset = -1
        if callback then callback(nil) end
    end)
end
function press(sync_type, keysData)
    local dataa = samp_create_sync_data(sync_type)
    local x, y, z = getCharCoordinates(PLAYER_PED)

    wait(2)
    dataa.keysData = keysData
    dataa.position = { x, y, z }
    dataa.send()
end

function ALT()
    press('player', 1024)
end

function samp_create_sync_data(sync_type, copy_from_player)
    local ffi = require 'ffi'
    local sampfuncs = require 'sampfuncs'
    local raknet = require 'samp.raknet'
    require 'samp.synchronization'

    copy_from_player = copy_from_player or true
    local sync_traits = {
        player = { 'PlayerSyncData', raknet.PACKET.PLAYER_SYNC, sampStorePlayerOnfootData },
        vehicle = { 'VehicleSyncData', raknet.PACKET.VEHICLE_SYNC, sampStorePlayerIncarData },
        passenger = { 'PassengerSyncData', raknet.PACKET.PASSENGER_SYNC, sampStorePlayerPassengerData },
        aim = { 'AimSyncData', raknet.PACKET.AIM_SYNC, sampStorePlayerAimData },
        trailer = { 'TrailerSyncData', raknet.PACKET.TRAILER_SYNC, sampStorePlayerTrailerData },
        unoccupied = { 'UnoccupiedSyncData', raknet.PACKET.UNOCCUPIED_SYNC, nil },
        bullet = { 'BulletSyncData', raknet.PACKET.BULLET_SYNC, nil },
        spectator = { 'SpectatorSyncData', raknet.PACKET.SPECTATOR_SYNC, nil }
    }
    local sync_info = sync_traits[sync_type]
    local data_type = 'struct ' .. sync_info[1]
    local data = ffi.new(data_type, {})
    local raw_data_ptr = tonumber(ffi.cast('uintptr_t', ffi.new(data_type .. '*', data)))

    if copy_from_player then
        local copy_func = sync_info[3]
        if copy_func then
            local _, player_id
            if copy_from_player == true then
                _, player_id = sampGetPlayerIdByCharHandle(PLAYER_PED)
            else
                player_id = tonumber(copy_from_player)
            end
            copy_func(player_id, raw_data_ptr)
        end
    end

    local func_send = function()
        local bs = raknetNewBitStream()
        raknetBitStreamWriteInt8(bs, sync_info[2])
        raknetBitStreamWriteBuffer(bs, raw_data_ptr, ffi.sizeof(data))
        raknetSendBitStreamEx(bs, sampfuncs.HIGH_PRIORITY, sampfuncs.UNRELIABLE_SEQUENCED, 1)
        raknetDeleteBitStream(bs)
    end

    local mt = {
        __index = function(t, index)
            return data[index]
        end,
        __newindex = function(t, index, value)
            data[index] = value
        end
    }
    return setmetatable({ send = func_send }, mt)
end


local function processing_telegram_messages(result)
    if not result then return end
    local proc_table = json.parse(result)
    if not proc_table or not proc_table.ok then return end
    if #proc_table.result == 0 then return end

    for i = 1, #proc_table.result do
        local res = proc_table.result[i]
        if res and res.update_id then
            update_offset = res.update_id
            local msg = res.message
            if msg and msg.text then
                local from = msg.from and (msg.from.username or msg.from.first_name or "user") or "user"
                local text = u8:decode(msg.text)
                local mmcmd = text:match("^/mm%s*(.*)")
                local toSend = nil

                if mmcmd and mmcmd ~= "" then
                    toSend = mmcmd
                elseif not text:match("^/") then
                    toSend = text
                else
                    if text:match("^/status") then
    sendToTelegram("Скрипт TG активен ")
end
                end

                if toSend and toSend ~= "" then
                    sampProcessChatInput(toSend .. " ")
                    sampAddChatMessage("{4089ff}[TG] from "..from..": {FFFFFF}"..toSend, -1)
                end
            end
        end
    end
end

local cp1251_table = {
    0x0402,0x0403,0x201A,0x0453,0x201E,0x2026,0x2020,0x2021,
    0x20AC,0x2030,0x0409,0x2039,0x040A,0x040C,0x040B,0x040F,
    0x0452,0x2018,0x2019,0x201C,0x201D,0x2022,0x2013,0x2014,
    0x0000,0x2122,0x0459,0x203A,0x045A,0x045C,0x045B,0x045F,
    0x00A0,0x040E,0x045E,0x0408,0x00A4,0x0490,0x00A6,0x00A7,
    0x0401,0x00A9,0x0404,0x00AB,0x00AC,0x00AD,0x00AE,0x0407,
    0x00B0,0x00B1,0x0406,0x0456,0x0491,0x00B5,0x00B6,0x00B7,
    0x0451,0x2116,0x0454,0x00BB,0x0458,0x0405,0x0455,0x0457,
    0x0410,0x0411,0x0412,0x0413,0x0414,0x0415,0x0416,0x0417,
    0x0418,0x0419,0x041A,0x041B,0x041C,0x041D,0x041E,0x041F,
    0x0420,0x0421,0x0422,0x0423,0x0424,0x0425,0x0426,0x0427,
    0x0428,0x0429,0x042A,0x042B,0x042C,0x042D,0x042E,0x042F,
    0x0430,0x0431,0x0432,0x0433,0x0434,0x0435,0x0436,0x0437,
    0x0438,0x0439,0x043A,0x043B,0x043C,0x043D,0x043E,0x043F,
    0x0440,0x0441,0x0442,0x0443,0x0444,0x0445,0x0446,0x0447,
    0x0448,0x0449,0x044A,0x044B,0x044C,0x044D,0x044E,0x044F,
}

local function codepoint_to_utf8(n)
    if n < 0x80 then
        return string.char(n)
    elseif n < 0x800 then
        return string.char(0xC0 + math.floor(n / 0x40),
                           0x80 + (n % 0x40))
    else
        return string.char(0xE0 + math.floor(n / 0x1000),
                           0x80 + (math.floor(n / 0x40) % 0x40),
                           0x80 + (n % 0x40))
    end
end

local function cp1251_to_utf8(s)
    if not s then return s end
    local out = {}
    for i = 1, #s do
        local b = s:byte(i)
        if b < 128 then
            out[#out+1] = string.char(b)
        else
            local cp = cp1251_table[b - 127]
            if cp == 0x0000 then
                out[#out+1] = "?"
            else
                out[#out+1] = codepoint_to_utf8(cp)
            end
        end
    end
    return table.concat(out)
end

local function looks_like_utf8(s)
    return s and s:match("[%194-%244]") ~= nil
end

local cp1251_translit = {
    [192]="A",[193]="B",[194]="V",[195]="G",[196]="D",[197]="E",[168]="Yo",[198]="Zh",
    [199]="Z",[200]="I",[201]="Y",[202]="K",[203]="L",[204]="M",[205]="N",[206]="O",
    [207]="P",[208]="R",[209]="S",[210]="T",[211]="U",[212]="F",[213]="Kh",[214]="Ts",
    [215]="Ch",[216]="Sh",[217]="Shch",[218]="",[219]="Y",[220]="",[221]="E",[222]="Yu",[223]="Ya",
    [224]="a",[225]="b",[226]="v",[227]="g",[228]="d",[229]="e",[184]="yo",[230]="zh",
    [231]="z",[232]="i",[233]="y",[234]="k",[235]="l",[236]="m",[237]="n",[238]="o",
    [239]="p",[240]="r",[241]="s",[242]="t",[243]="u",[244]="f",[245]="kh",[246]="ts",
    [247]="ch",[248]="sh",[249]="shch",[250]="",[251]="y",[252]="",[253]="e",[254]="yu",[255]="ya",
}

local function translit_cp1251_to_latin(s)
    if not s then return "" end
    local out = {}
    for i = 1, #s do
        local b = s:byte(i)
        if cp1251_translit[b] then
            out[#out+1] = cp1251_translit[b]
        elseif b < 128 then
            out[#out+1] = string.char(b)
        else
            out[#out+1] = "?"
        end
    end
    return table.concat(out)
end

function create_logs_for_month()
    local lfs = require("lfs")
    
    if not lfs.attributes("LesBot/logs") then
        lfs.mkdir("LesBot/logs")
    end

    for day = 1, 31 do
        local filename = string.format("%d.log", day)
        local file_path = "LesBot/logs/" .. filename
        
        local file = io.open(file_path, "r")
        if not file then
            file = io.open(file_path, "w")
            if file then
                print(u8"Создан новый лог: " .. filename)
                file:close()
            else
                print(u8"Не удалось создать файл: " .. filename)
            end
        else
            file:close()
        end
    end
end

function save_log(logtext)
    local current_day = tonumber(os.date("%d"))
    local filename = string.format("%d.log", current_day)
    local file_path = "LesBot/logs/" .. filename

    local file = io.open(file_path, "a")
    if file then
        local current_time = os.date("%H:%M:%S")
        local text = current_time, logtext

        file:write(u8:decode(text))
        file:close()
    else
        print(u8"Ошибка при открытии файла для записи: " .. file_path)
    end
end

create_logs_for_month()
local sizeX, sizeY = getScreenResolution()   
imgui.OnFrame(function() return LXmenu[0] end,
function()
    local sw, sh = getScreenResolution()
    imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 1.9), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
    imgui.SetNextWindowSize(imgui.ImVec2(900, 500))
    local flags = imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize
    imgui.Begin('##Window', WinState, imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar)
    
    if ini.cfg.themeindex == 0 then
		imgui.SetCursorPos(imgui.ImVec2(20, 10))
        imgui.Image(image, imgui.ImVec2(165, 120))
    else
 	   imgui.SetCursorPos(imgui.ImVec2(20, 10))
        imgui.Image(image2, imgui.ImVec2(165, 120))
    end
        
    imgui.SetCursorPos(imgui.ImVec2(10, 145))
    if imgui.Button(u8'Главная', imgui.ImVec2(181, 40)) then tab = 1 end
    imgui.SetCursorPos(imgui.ImVec2(10, 190))
    if imgui.Button(u8'Бот', imgui.ImVec2(181, 40)) then tab = 6 end
    imgui.SetCursorPos(imgui.ImVec2(10, 235))
    if imgui.Button(u8'Телеграм', imgui.ImVec2(181, 40)) then tab = 3 end
    imgui.SetCursorPos(imgui.ImVec2(10, 280))
    if imgui.Button(u8'Логирование', imgui.ImVec2(181, 40)) then tab = 5 end
    imgui.SetCursorPos(imgui.ImVec2(10, 325))
    if imgui.Button(u8'Настройки', imgui.ImVec2(181, 40)) then tab = 2 end

    imgui.SetCursorPos(imgui.ImVec2(200, 10))
    if imgui.BeginChild('main_child', imgui.ImVec2(-1, -1), true) then

        if tab == 1 then
        imgui.SetWindowFontScale(1.320)
            imgui.ToggleButton(u8'Wh на дерево', leng)

            imgui.ToggleButton(u8'Трейсер дерево', lengt)

            

            imgui.ToggleButton(u8'Подсчёт прибыли ' .. faicons.CALCULATOR, InfBar)
            

            if InfBar[0] then
                imgui.SetNextItemWidth(imgui.GetFontSize() * 10)
                if imgui.InputInt(u8'Дерево ' .. faicons.DOLLAR_SIGN, buffers.lensalary, 1, 10) then
                    ini.cfg.lensalary = buffers.lensalary[0]; save()
                end

                imgui.SetNextItemWidth(imgui.GetFontSize() * 10)
                
            end
			imgui.SetWindowFontScale(1)
        elseif tab == 2 then
            if imgui.Button(faicons('ROTATE_RIGHT') .. "", imgui.ImVec2(323, 33 * MONET_DPI_SCALE)) then script_reload() end
            imgui.SameLine()
            if imgui.Button(faicons('POWER_OFF') .. "", imgui.ImVec2(320, 33 * MONET_DPI_SCALE)) then script_unload() end

            imgui.SetNextItemWidth(imgui.GetFontSize() * 18.8)
            imgui.SetCursorPos(imgui.ImVec2(15, 90))
            imgui.InputTextWithHint(u8"Активация", u8"(без слеша)", activation, 256)
            if imgui.Button(faicons('CHECK') .. u8" Сохранить", imgui.ImVec2(-1, 50)) then
                ini.cfg.activation = u8:decode(str(activation)); save()
                msg("Сохранено! Активация - /"..ini.cfg.activation)
                script_reload()
            end
            
            imgui.CenterText(u8'Настройки темы')
            if imgui.RadioButtonIntPtr(u8"Тёмная тема", themeIndex, 0) then
                theme_dark()
                ini.cfg.themeindex = 0
                save()
            end
            imgui.SameLine()
            if imgui.RadioButtonIntPtr(u8"Светлая тема", themeIndex, 1) then
                theme_light()
                ini.cfg.themeindex = 1
                save()
            end
            
              imgui.CenterText(u8'Настройки трейсеров')
	  imgui.SetNextItemWidth(imgui.GetFontSize() * 15.8)
		if imgui.SliderInt(u8"Ширина трейсера", tracerWidth, 0, 15) then
		    ini.cfg.tracer = tracerWidth[0] 
		    save()
		end
		
		local tracerColors = { u8"Зелёный", u8"Синий", u8"Белый" }
local tracerList = imgui.new["const char*"][#tracerColors](tracerColors)
		imgui.SetNextItemWidth(imgui.GetFontSize() * 17.3)
if imgui.Combo(u8"Цвет трассера", tracerIndex, tracerList, #tracerColors) then
    ini.cfg.tracerIndex = tracerIndex[0]
    save()
end
            
            
			
			
			elseif tab == 3 then
			
			imgui.Separator()
			imgui.CenterText(u8"Привязка телеграм бота")
  		  imgui.Separator()
  		  imgui.SetNextItemWidth(imgui.GetFontSize() * 20)
  		  imgui.InputText("Token", tknField, 512)
    		imgui.SetNextItemWidth(imgui.GetFontSize() * 20)
			imgui.InputText("User ID", uIdField, 128)

if imgui.Button(u8"Сохранить", imgui.ImVec2(-1, 50)) then
        ini.telegram.token = u8:decode(ffi.string(tknField))
        ini.telegram.userId = tostring(ffi.string(uIdField))
        inicfg.save(ini, configPath)
        msg("Настройки успешно сохранены!")
        getLastUpdate()
    end
    
    imgui.Separator()
	imgui.CenterText(u8"Отправить себе сообщение")
    imgui.Separator()
    imgui.SetNextItemWidth(imgui.GetFontSize() * 23.6)
    imgui.InputText("## Send to TG (text)", sendField, 512)
    
    if imgui.Button(u8"Отправить", imgui.ImVec2(323, -1)) then
    local txt = ffi.string(sendField)
    if txt and txt ~= "" then
        sendToTelegram(u8:decode(txt))
        msg("Сообщение отправлено в телеграм!")
    end
end

imgui.SameLine()
if imgui.Button(u8"Тестовое сообщение", imgui.ImVec2(320, -1)) then
	msg("Тестовое сообщение отправлено в телеграм!")
	sendToTelegram('Test message')
	end
    
    elseif tab == 5 then
    
    if imgui.Button(u8'Выбрать день для просмотра лога', imgui.ImVec2(-1, 50)) then
    if not LogMenu[0] then
        Param = nil
    end
    LogMenu[0] = not LogMenu[0]
end

if Param then
    imgui.CenterText(u8'Лог за день номер: ' .. Param)
    imgui.Separator()

    imgui.SetWindowFontScale(0.6)

    local logFilePath = string.format("LesBot/logs/%d.log", Param)
    local logFile = io.open(logFilePath, "r")

    if logFile then
        local logContent = logFile:read("*all")
        logFile:close()

        LogMenu[0] = false

        local commands = {}
        for line in logContent:gmatch("[^\r\n]+") do
            table.insert(commands, line)
        end

        for i, line in ipairs(commands) do
            if filter:PassFilter(u8(line)) then
                imgui.Text(u8(line))
            end
        end
    else
        imgui.CenterText(u8"Лог за этот день не найден!")
    end

    imgui.SetWindowFontScale(1.0)
end
    	
    	elseif tab == 6 then
    		
    		
            
        
			if imgui.ToggleButton(u8'Меню бота', fbot_checkbox) then
 			   if fbot_checkbox[0] then
       			 fbotmenu[0] = true
 			   else
   			     fbotmenu[0] = false
   			 end
			end
			
  		  imgui.ToggleButton(u8"Сообщения в тг", msgoncheck)
		  imgui.ToggleButton(u8"Антипроверка", unloadCheck)
			if imgui.ToggleButton(u8'Авто-еда', new.bool(ini.base.eatautomatic)) then
  			  ini.base.eatautomatic = not ini.base.eatautomatic
 			   save()
			end

			if ini.base.eatautomatic then
 			   imgui.SetNextItemWidth(imgui.GetFontSize() * 9.8)
    			local foodOptions = { u8'Мясо', u8'Рыба', u8'Чипсы', u8'Мешок с мясом' }
    			local foodType = imgui.new.int(ini.base.whenhungry)
   			 local foodList = imgui.new["const char*"][#foodOptions](foodOptions)
   				 if imgui.Combo(u8'Тип еды', foodType, foodList, #foodOptions) then
     				   ini.base.whenhungry = foodType[0]
     				   save()
  				  end

  		  imgui.SetNextItemWidth(imgui.GetFontSize() * 9.8)
		    local satnumb = imgui.new.int(ini.base.activeafter)
  		  if imgui.InputInt(u8'Кушать если сытость дойдет до', satnumb, 0, 0) then
    		    if satnumb[0] < 1 then satnumb[0] = 1 end
   			     if satnumb[0] > 99 then satnumb[0] = 99 end
      			  ini.base.activeafter = satnumb[0]
     			   save()
 		   end
		end
       
		
    		
        end
        imgui.EndChild()
    end
    imgui.End()
end)

imgui.OnFrame(function() return LogMenu[0] end, function(oknoochko)
    	local sw, sh = getScreenResolution()
    	local logsFiles = {}
        imgui.SetNextWindowPos(imgui.ImVec2(sw / 2, sh / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(300, 500))
  	  imgui.Begin(u8'LXmenuLogs', LogMenu, imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoResize)
		
		if imgui.Button(u8"Закрыть", imgui.ImVec2(-1, 50)) then
		LogMenu[0] = false
		end
		
for i = 1, 31 do
    if imgui.Button(u8"Логи дня " .. i) then
    
        Param = i
        local filePath = getWorkingDirectory() .. "/LesBot/logs/" .. i .. ".log"
        
        local openlog = io.open(filePath, 'r')
        
        if not openlog then
            print(u8"Не удалось открыть файл: " .. filePath)
            return
        end
        
        local textlog = openlog:read("*a")
        
        if not textlog or textlog == "" then
        	
            msg("Файл пустой или нет содержимого")
            openlog:close()
            return
        end
        
        commands = {textlog}
        
        openlog:close()
    end
end
		
        imgui.End()
    end)
    
imgui.OnFrame(function() return fbotmenu[0] end, function()
    local sw, sh = getScreenResolution()
    imgui.SetNextWindowPos(imgui.ImVec2(sw / 2, sh / 2), imgui.Cond.FirstUseEver)
    imgui.SetNextWindowSize(imgui.ImVec2(400, 255))
    local flags = imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoResize
    imgui.Begin("BotMenu", fbotmenu, flags)

    imgui.CenterText(u8"Меню управления ботом")
    imgui.Separator()
    imgui.Dummy(imgui.ImVec2(0, 10))
    
local btnColor = botActive and imgui.ImVec4(0.8, 0.1, 0.1, 1.0) or imgui.ImVec4(0.1, 0.8, 0.1, 1.0)
local btnLabel = botActive and u8"STOP BOT" or u8"START BOT"

imgui.PushStyleColor(imgui.Col.Button, btnColor)
imgui.PushStyleColor(imgui.Col.ButtonHovered, imgui.ImVec4(btnColor.x + 0.1, btnColor.y + 0.1, btnColor.z + 0.1, 1.0))
imgui.PushStyleColor(imgui.Col.ButtonActive, btnColor)

if imgui.Button(btnLabel, imgui.ImVec2(-1, 60)) then
    botActive = not botActive
    stopRun = not botActive
    array = {}

    if botActive then
        showNotification(u8"Бот включен", "ok", 6)
    else
        showNotification(u8"Бот выключен", "error", 6)
    end
end

imgui.PopStyleColor(3)
    
    local isl = isLien and u8'Дерево'

if imgui.RadioButtonIntPtr(u8"Собирать Дерево", isLienInt, 0) then
    isLien = true
end


    imgui.End()
end)

local lastLogLinen = ini.cfg.len or 0
local lastLogCotton = ini.cfg.xlopok or 0

function ev.onDisplayGameText(style, time, text)
    local added = 0

    if text == "linen + 1" then added = 1
    elseif text == "linen + 2" then added = 2
    elseif text == "linen + 3" then added = 3
    elseif text == "linen + 4" then added = 4
    elseif text == "linen + 5" then added = 5
    elseif text == "cotton + 1" then added = 1
    elseif text == "cotton + 2" then added = 2
    elseif text == "cotton + 3" then added = 3
    elseif text == "cotton + 4" then added = 4
    elseif text == "cotton + 5" then added = 5
    end

    if added > 0 then
        if text:find("Древесина") then
            ini.cfg.len = ini.cfg.len + added
            if ini.cfg.len - lastLogLinen >= 10 then
                save_log(u8"Собрано древесины за сессию: " .. ini.cfg.len .. u8" (древесина)")
                lastLogLinen = ini.cfg.len
            end
        
        
        save()
    end
end
end

imgui.OnFrame(function() return InfBar[0] end, function()
    local sw, sh = getScreenResolution()
    imgui.SetNextWindowPos(imgui.ImVec2(sw / 2, sh / 2), imgui.Cond.FirstUseEver)
    imgui.SetNextWindowSize(imgui.ImVec2(300, 160))
    local flags = imgui.WindowFlags.NoTitleBar + imgui.WindowFlags.NoResize
    imgui.Begin("InfBar", InfBar, flags)

    local zpfully = ini.cfg.zarp + ini.cfg.len * ini.cfg.lensalary + ini.cfg.xlopok * ini.cfg.xlopoksalary
    imgui.Text(u8'Собрано льна: '..superbusya(ini.cfg.len))
	imgui.Text(u8'Собрано хлопка: '..superbusya(ini.cfg.xlopok))
	imgui.Text(u8'Заработано: '..superbusya(zpfully)..'$')

    imgui.SetCursorPos(imgui.ImVec2(6, 110))
    
    if imgui.Button(u8'Очистить', imgui.ImVec2(-1, -1)) then
        ini.cfg.len = 0; ini.cfg.xlopok = 0; ini.cfg.zarp = 0; lastLogLinen = 0; lastLogCotton = 0; save()
    end

    imgui.End()
end)

local function draw3dInfo()
    for id = 0, 2048 do
        if sampIs3dTextDefined(id) then
            local text, color, posX, posY, posZ = sampGet3dTextInfoById(id)
            local wposX, wposY = convert3DCoordsToScreen(posX, posY, posZ)
            local resX, resY = getScreenResolution()

            if wposX < resX and wposY < resY and isPointOnScreen(posX, posY, posZ, 1) then
                local x2, y2, z2 = getCharCoordinates(PLAYER_PED)
                local x10, y10 = convert3DCoordsToScreen(x2, y2, z2)

                if text:match("Срубить дерево") then
                    local colortracer = 0xFF00FF00
                                    if tracerIndex[0] == 1 then
                                        colortracer = 0xFF0000FF
                                    elseif tracerIndex[0] == 2 then
                                        colortracer = 0xFFFFFFFF
                                    end

                        if leng[0] then
                            renderFontDrawText(font, text, wposX, wposY, color)
                        end
                        if lengt[0] then
                            renderDrawLine(x10, y10, wposX, wposY, tracerWidth[0], colortracer)
                        end
                    end



                        if xlg[0] then
                            renderFontDrawText(font, text, wposX, wposY, color)
                        end
                        if xlgt[0] then
                            renderDrawLine(x10, y10, wposX, wposY, tracerWidth[0], colortracer)
                        end
                    

            end
        end
    end
end

local function SendCollectPacket()
    local bs = raknetNewBitStream()
    raknetBitStreamWriteInt8(bs, 220)
    raknetBitStreamWriteInt8(bs, 63)
    raknetBitStreamWriteInt8(bs, 8)
    raknetBitStreamWriteInt32(bs, 7)
    raknetBitStreamWriteInt32(bs, -1)
    raknetBitStreamWriteInt32(bs, 0)
    raknetBitStreamWriteString(bs, "")
    raknetSendBitStreamEx(bs, 1, 7, 1)
    raknetDeleteBitStream(bs)
end

local function sortByType(tbl)
    if #tbl > 0 then
        table.sort(tbl, function(a, b) return a.type > b.type end)
        return true, tbl
    end
    return false
end

local function sortByType2(tbl)
    local tb1, tb2 = {}, {}
    for _, v in ipairs(tbl) do
        if v.type == 2 then table.insert(tb1, v) else table.insert(tb2, v) end
    end
    return tb1, tb2
end

local function GetNearestCoords(tbl1, tbl2)
    if #tbl1 > 0 then
        table.sort(tbl1, function(a,b) return a.distance < b.distance end)
        return true, tbl1[1].position
    elseif #tbl2 > 0 then
        table.sort(tbl2, function(a,b) return a.distance < b.distance end)
        return true, tbl2[1].position
    else
        return false
    end
end
--[[
label      - Текст при значении переменной false (Опционально)
label_true - Текст при значении переменной true (Опционально)
bool       - Переменная, которую будет менять кнопка (Требуется)
a_speed    - Скорость анимации (Опционально)
--]]
function imgui.ToggleButton(label, bool, a_speed)
    local p  = imgui.GetCursorScreenPos()
    local dl = imgui.GetWindowDrawList()
 
    local bebrochka = false

    local label      = label or ""                          -- Текст false
    local label_true = label or ""                     -- Текст true
    local h          = imgui.GetTextLineHeightWithSpacing() -- Высота кнопки
    local w          = h * 2                              -- Ширина кнопки
    local r          = h / 2                               -- Радиус кружка
    local s          = a_speed or 0.2                       -- Скорость анимации
 
    local function ImSaturate(f)
        return f < 0.0 and 0.0 or (f > 1.0 and 1.0 or f)
    end
 
    local x_begin = bool[0] and 1.0 or 0.0
    local t_begin = bool[0] and 0.0 or 1.0
 
    if LastTime == nil then
        LastTime = {}
    end
    if LastActive == nil then
        LastActive = {}
    end
 
    if imgui.InvisibleButton(label, imgui.ImVec2(w, h)) then
        bool[0] = not bool[0]
        LastTime[label] = os.clock()
        LastActive[label] = true
        bebrochka = true
    end

    if LastActive[label] then
        local time = os.clock() - LastTime[label]
        if time <= s then
            local anim = ImSaturate(time / s)
            x_begin = bool[0] and anim or 1.0 - anim
            t_begin = bool[0] and 1.0 - anim or anim
        else
            LastActive[label] = false
        end
    end
 
    local bg_color = imgui.ImVec4(x_begin * 0.3, x_begin * 0.4, x_begin * 1, imgui.IsItemHovered(0) and 0.7 or 0.9) -- Цвет прямоугольника
    local t_color  = imgui.ImVec4(1, 1, 1, x_begin) -- Цвет текста при false
    local t2_color = imgui.ImVec4(1, 1, 1, t_begin)  -- Цвет текста при true
 
    dl:AddRectFilled(imgui.ImVec2(p.x, p.y), imgui.ImVec2(p.x + w, p.y + h), imgui.GetColorU32Vec4(bg_color), r)
    dl:AddCircleFilled(imgui.ImVec2(p.x + r + x_begin * (w - r * 2), p.y + r), t_begin < 0.5 and x_begin * r or t_begin * r, imgui.GetColorU32Vec4(imgui.ImVec4(0.9, 0.9, 0.9, 1.0)), r + 5)
    dl:AddText(imgui.ImVec2(p.x + w + r, p.y + r - (r / 2) - (imgui.CalcTextSize(label).y / 4)), imgui.GetColorU32Vec4(t_color), label_true)
    dl:AddText(imgui.ImVec2(p.x + w + r, p.y + r - (r / 2) - (imgui.CalcTextSize(label).y / 4)), imgui.GetColorU32Vec4(t2_color), label)
    return bebrochka
end
local function Draw3DCircle(x, y, z, radius, color)
    local screen_x_line_old, screen_y_line_old;
    for rot=0, 360 do
        local rot_temp = math.rad(rot)
        local lineX, lineY, lineZ = radius * math.cos(rot_temp) + x, radius * math.sin(rot_temp) + y, z
        local screen_x_line, screen_y_line = convert3DCoordsToScreen(lineX, lineY, lineZ)
        if screen_x_line ~= nil and screen_x_line_old ~= nil and isPointOnScreen(lineX, lineY, lineZ,1) then
            renderDrawLine(screen_x_line, screen_y_line, screen_x_line_old, screen_y_line_old, 3, color)
        end
        screen_x_line_old, screen_y_line_old = screen_x_line, screen_y_line
    end
end

local function lookFor3dText()
    if stopFlag then return end
    array = {}
    for i = 0, 2048 do
        if stopFlag then return end
        if sampIs3dTextDefined(i) then
            local text, color, x, y, z = sampGet3dTextInfoById(i)
            local myX, myY, myZ = getCharCoordinates(PLAYER_PED)
            local distance = getDistanceBetweenCoords3d(myX, myY, myZ, x, y, z)
            if text:find('Срубить дерево') then
                
                    table.insert(array, {position = {x, y, z}, distance = distance, type = 2})
                
            end
        end
    end
end

local function runToPoint(tox, toy, z1)
    local x, y, z = getCharCoordinates(PLAYER_PED)
    local angle = getHeadingFromVector2d(tox - x, toy - y)
    stopRun = false
    local targetType = isLien

    while getDistanceBetweenCoords2d(x, y, tox, toy) > 1.5 do
        Draw3DCircle(tox, toy, z1 - 0.1, 3, 0xFF4089ff)
        setGameKeyState(1, -255)
        wait(1)
        x, y, z = getCharCoordinates(PLAYER_PED)
        angle = getHeadingFromVector2d(tox - x, toy - y)
        setCameraPositionUnfixed(0, math.rad(angle - 90))

        if stopRun then stopRun = false; break end

        if targetType ~= isLien then
            msg("Изменён тип сбора — бот перенаправляется к новым кустам.")
            stopRun = true
            break
        end
    end
end


local function bot_loop()
    while true do
        wait(0)
        draw3dInfo()
        if not botActive or stopFlag then
            array = {}; isRandom = false; stopRun = true
            if stopFlag then
                botActive = false; fbot_checkbox[0] = false; stopFlag = false
                msg("Бот полностью остановлен")
            end
            goto continue
        end

        lookFor3dText()
if #array > 0 then
    local res, tbl = sortByType(array)
    if res then
        local tb1, tb2 = sortByType2(tbl)
        local result, position = GetNearestCoords(tb1, tb2)
        if result then
            local x, y, z = position[1], position[2], position[3]
            local px, py, pz = getCharCoordinates(PLAYER_PED)
            local valid = false
            local treeOccupied = false
            local id = 0
            for i = 0, 2048 do
                if sampIs3dTextDefined(i) then
                    local text, color, bx, by, bz = sampGet3dTextInfoById(i)
                    if getDistanceBetweenCoords3d(x, y, z, bx, by, bz) < 2.0 then
                        if text:find("Срубить дерево") then
                            valid = true
                            id = i
                            break
                        end
                    end
                end
            end

            lua_thread.create(function()
                repeat 
                    if not sampIs3dTextDefined(id) then
                        valid = false
                        array = {}
                      end
                  wait(0)
               until #array == 0
           end)

            if not valid then
                print("[BOT] Цель недействительна — дерево уже собрано.")
                wait(200)
                goto continue
            end

            for _, handle in ipairs(getAllChars()) do
                if handle ~= PLAYER_PED then
                    local cx, cy, cz = getCharCoordinates(handle)
                    if getDistanceBetweenCoords3d(x, y, z, cx, cy, cz) < 3.0 then
                        if isCharPlayingAnim(handle, "CHAINSAW") or 
                           isCharPlayingAnim(handle, "SWORD_BLOCK") or
                           getDistanceBetweenCoords3d(x, y, z, cx, cy, cz) < 1.5 then
                            treeOccupied = true
                            print("[BOT] Дерево занято другим игроком, ищу другое...")
                            break
                        end
                    end
                end
            end

            if treeOccupied then
                table.remove(array, 1)
                wait(200)
                goto continue
            end

            if getDistanceBetweenCoords3d(px, py, pz, x, y, z) > 2 then
                runToPoint(-513.4, -170.8, 76.2)               
                local x1, y1, z1 = getCharCoordinates(PLAYER_PED)
                                  if x ~= x1 and y ~= y1 and z ~=z1 then
                                  array = {}
                                  runToPoint(x,y,z)
                                    else
                                  runToPoint(x,y,z)
                                end
                wait(1500)
                ALT()
                wait(3000)
                runToPoint(-513.4, -160.8, 76.2)
                runToPoint(-512.4, -191.8, 78.3)
                wait(1500)
                ALT()
                wait(3000)
                array = {}
            else
                SendCollectPacket()
                wait(200)
            end
        else
            renderFontDrawText(fontonscreen, 'Куст не найден', resx / 2 + 150, resy / 2, -1, false)
        end
    end
else
    renderFontDrawText(fontonscreen, 'Куст не найден', resx / 2 + 150, resy / 2, -1, false)
end

::continue::
end
end

local sw, sh = getScreenResolution()

local banner = {
    visible = false,
    startTime = 0,
    duration = 7
}

function showIntro()
    wait(5000)
     banner.visible = true
    banner.startTime = os.clock()
end

local function getAlpha(t, duration)
    if t < 1 then
        return t
    elseif t > duration - 1 then
        return 1 - (t - (duration - 1))
    else
        return 1
    end
end

imgui.OnFrame(
    function() return banner.visible end,
    function()
        local t = os.clock() - banner.startTime
        local alpha = getAlpha(t, banner.duration)

        if t > banner.duration then
            banner.visible = false
            return
        end

        imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, alpha)

        local windowWidth, windowHeight = sw, 250
        local posX, posY = 0, (sh / 2) - (windowHeight / 2)

        imgui.SetNextWindowPos(imgui.ImVec2(posX, posY))
        imgui.Begin("intro_center", nil,
            imgui.WindowFlags.NoTitleBar +
            imgui.WindowFlags.NoResize +
            imgui.WindowFlags.NoScrollbar +
            imgui.WindowFlags.NoBackground
        )

        local text1 = "Lesbot"
        local text2 = "by: @noezx"

        local size1 = imgui.CalcTextSize(text1)
        local size2 = imgui.CalcTextSize(text2)

        imgui.SetWindowFontScale(2.5)
        imgui.SetCursorPosX((windowWidth - size1.x * 2.5) / 2)
        imgui.SetCursorPosY((windowHeight / 2) - 50)
        imgui.TextColored(imgui.ImVec4(1, 1, 1, 1), text1)

        imgui.SetWindowFontScale(1.8)
        imgui.SetCursorPosX((windowWidth - size2.x * 1.8) / 2)
        imgui.SetCursorPosY((windowHeight / 2) + 10)
        imgui.TextColored(imgui.ImVec4(0.2, 0.4 , 1.0, 1.0), text2)

        imgui.SetWindowFontScale(1.0)
        imgui.End()
        imgui.PopStyleVar()
    end
)

local notifications = {}
local screenW, screenH = getScreenResolution()

local colors = {
    info  = {back = imgui.ImVec4(0.2, 0.6, 1.0, 1), text = imgui.ImVec4(1, 1, 1, 1), icon = faicons.CIRCLE_INFO},
    ok    = {back = imgui.ImVec4(0.1, 0.75, 0.25, 1), text = imgui.ImVec4(1, 1, 1, 1), icon = faicons.CHECK},
    warn  = {back = imgui.ImVec4(0.6, 0, 0, 1), text = imgui.ImVec4(1, 1, 1, 1), icon = faicons.EXCLAMATION},
    error = {back = imgui.ImVec4(0.6, 0, 0, 1), text = imgui.ImVec4(1, 1, 1, 1), icon = faicons.XMARK}
}

function showNotification(text, type, time)
    type = type or "info"
    time = time or 4
    table.insert(notifications, {
        text = text,
        type = type,
        start = os.clock(),
        time = time,
        alpha = 0
    })
end

local function animateEaseOut(from, to, start_time, duration)
    local t = (os.clock() - start_time) / duration
    if t < 0 then t = 0 end
    if t > 1 then t = 1 end
    t = 1 - (1 - t) * (1 - t)
    return from + (to - from) * t
end

local NOTIF_WIDTH = 700
local NOTIF_HEIGHT = 120
local TEXT_SIZE = 36
local SPACING = 12

imgui.OnFrame(
    function() return #notifications > 0 end,
    function()
        local offsetX = 0
        if #notifications > 0 then
            local last = notifications[#notifications]
            local t = os.clock() - last.start
            if t < 0.5 then
                offsetX = animateEaseOut(2000, 0, last.start, 0.5)
            elseif t > last.time - 0.5 then
                offsetX = animateEaseOut(0, 300, last.start + last.time - 0.5, 0.5)
            end
        end

        imgui.SetNextWindowPos(imgui.ImVec2(screenW - NOTIF_WIDTH - 30 + offsetX, screenH * 0.35))
        imgui.Begin("notif_window", nil,
            imgui.WindowFlags.NoTitleBar +
            imgui.WindowFlags.NoResize +
            imgui.WindowFlags.NoScrollbar +
            imgui.WindowFlags.AlwaysAutoResize +
            imgui.WindowFlags.NoBackground
        )

        for i, notif in ipairs(notifications) do
            local t = os.clock() - notif.start
            if t < 0.5 then
                notif.alpha = animateEaseOut(0, 1, notif.start, 0.5)
            elseif t > notif.time - 0.5 then
                notif.alpha = animateEaseOut(1, 0, notif.start + notif.time - 0.5, 0.5)
            else
                notif.alpha = 1
            end

            if t >= notif.time then
                table.remove(notifications, i)
            else
                local col = colors[notif.type]
                imgui.PushStyleVarFloat(imgui.StyleVar.Alpha, notif.alpha)
                imgui.PushStyleColor(imgui.Col.ChildBg, col.back)

                imgui.BeginChild("notif" .. i, imgui.ImVec2(NOTIF_WIDTH, NOTIF_HEIGHT), true)

                imgui.PushStyleColor(imgui.Col.Text, col.text)
                imgui.SetWindowFontScale(1.4)

                imgui.SetCursorPosY((NOTIF_HEIGHT - TEXT_SIZE) / 3)
                imgui.Text((colors[notif.type].icon or "") .. " " .. notif.text)

                imgui.PopStyleColor()
                imgui.SetWindowFontScale(1.0)
                imgui.EndChild()
                imgui.PopStyleColor()
                imgui.PopStyleVar()

                imgui.Dummy(imgui.ImVec2(0, SPACING))
            end
        end

        imgui.End()
    end
)

function main()
    if not isSampfuncsLoaded() or not isSampLoaded() then return end
    while not isSampAvailable() do wait(100) end
    while not sampIsLocalPlayerSpawned() do wait(2000) end
	math.randomseed(os.time())
    
	showIntro()
    sampRegisterChatCommand("les", function() LXmenu[0] = not LXmenu[0] end)
    msg("LesBot успешно загружен! /les")

    lua_thread.create(function()
        wait(500)
        bot_loop()
    end)

    while true do wait(1000) end
end

lua_thread.create(function()
    wait(5000)
    local lastCheck = 0
    while true do
        wait(100)
        if ini.base.eatautomatic then
            local now = os.time() * 1000
            if now - lastCheck >= 60 * 1000 then
                lastCheck = now
                sampSendChat('/satiety')
            end
        end
    end
end)

local angry = 0
local nonrpchat = nil
local times = os.clock()
local state = false

local otveti_1 = {'что надо?', 'шьо?', '?', 'шо', 'да?', 'а', 'что?', 'ась??', 'м?'}
local otveti_2 = {'да тут я', 'я тут задолбали', 'ДА ОТСТАНЬ', 'отстаньте уже', 'опять ты?'}
local otveti_3 = {'ЧЕЛ Я ТУТТТ', 'ХАРЕ КИДАТЬ', 'НУ ХВАТИТ УЖЕ', 'хватит донимать!', 'да бля я рил устал'}

math.randomseed(os.time() - os.clock() * 1000)

function AutoOtvetButton()
    if imgui.Button(u8(state and "Авто-ответчик: Включен" or "Авто-ответчик: Выключен"), imgui.ImVec2(-1, -1)) then
        state = not state
        if state then
            showNotification(u8"Авто-ответчик включен", "ok", 5)
        else
            showNotification(u8"Авто-ответчик выключен", "error", 5)
        end
    end
end

local adminTriggers = {
    "Администратор",
    "телепортировал вас на координаты",
    "ответил вам:",
}

local function isAdminMessage(text)
    for _, word in ipairs(adminTriggers) do
        if text:find(word) then
            return true
        end
    end
    return false
end

local function sendAutoReply(isNonRp)
    angry = angry + 1
    wait(math.random(3200, 4000))
    local mesg
    if angry == 1 then
        mesg = otveti_1[math.random(#otveti_1)]
    elseif angry == 2 then
        mesg = otveti_2[math.random(#otveti_2)]
    else
        mesg = otveti_3[math.random(#otveti_3)]
        angry = 0
    end

    if isNonRp then
        sampSendChat("/b " .. mesg)
    else
        sampSendChat(mesg)
    end
	
	local function msg(text) sampAddChatMessage("{4089ff}[FermaBot]{FFFFFF} " .. text, -1) end
	
    lua_thread.create(function()
        sendToTelegram("Otpravleniy otvet: " .. translit_cp1251_to_latin(mesg))
        msg("Ответ админу отправлен в телеграм")
    end)
    
    times = os.clock()
end

lua_thread.create(function()
    while true do
        wait(0)
        if state then
            if sampIsDialogActive() then
                if os.clock() - times > 5 then
                    sendAutoReply(nonrpchat ~= nil)
                end
            end
        end
    end
end)

function ev.onServerMessage(color, text)
   if unloadCheck[0] and  (text:find("Администратор") and text:find("ответил вам:")  or text:find("телепортировал вас на координаты") or text:find("вызвал вас на собеседование") or text:find("заспавнил")) then
        lua_thread.create(function()
            
            stopRun = true
            botActive = false
            wait(math.random(2000,4000))
            sampSendChat(otvet_1[math.random(1, #otvet_1)])
            wait(math.random(9000,12000))
             sampSendChat(otvet_2[math.random(1, #otvet_2)])
            wait(3000)
            os.exit(1)
            
            
            
        end)
       elseif text:find('Администратор ') and text:find('ответил вам:') and text:find("2+2") then
        lua_thread.create(function()
            
            stopRun = true
            botActive = false
            wait(math.random(2000,4000))
            sampSendChat("4 будет, лол")
            wait(math.random(2000,4000))
            os.exit(1)
            
            
            
        end)
    
    elseif text:find('Администратор ') and text:find('ответил вам:') and text:find("1+1") then
        lua_thread.create(function()
            
            stopRun = true
            botActive = false
            wait(math.random(2000,4000))
            sampSendChat("2 лол")
            wait(math.random(2000,4000))
            os.exit(1)
            
            
            
        end)
    
    elseif text:find('Администратор ') and text:find('ответил вам:') and text:find("52+52") then
        lua_thread.create(function()
            
            stopRun = true
            botActive = false
            wait(math.random(2000,4000))
            sampSendChat("104 будет")
            wait(math.random(2000,4000))
            os.exit(1)
            
            
            
        end)
    
    elseif text:find('Администратор ') and text:find('ответил вам:') and text:find("+") then
        lua_thread.create(function()
            
            stopRun = true
            botActive = false
            wait(math.random(2000,4000))
            sampSendChat("мать, зовёт секу")
            wait(math.random(2000,4000))
            os.exit(1)
            
            
            
        end)
    
    elseif text:find('Администратор ') and text:find('ответил вам:') and text:find("-") then
        lua_thread.create(function()
            
            stopRun = true
            botActive = false
            wait(math.random(2000,4000))
            sampSendChat("да дверь открою, сек")
            wait(math.random(2000,4000))
            os.exit(1)
            
            
            
        end)
      if text:find("Это дерево уже кто-то рубит") then
                array = {}
                runToPoint(x, y, z)
               end
               
    end
end

function ev.onShowDialog(id, style, title, button1, button2, text)
    if unloadCheck[0] and  (text:find("Администратор") or text:find("ответил вам:") or text:find("+") or text:find("-")) then
        lua_thread.create(function()
            
            stopRun = true
            botActive = false
            wait(math.random(4000,8000))
            sampSendChat(otvet_1[math.random(1, #otvet_1)])
            wait(math.random(9000,12000))
             sampSendChat(otvet_2[math.random(1, #otvet_2)])
            wait(3000)
            os.exit(1)
            
            
            
        end)
    end    
	if ini.base.eatautomatic then
	if string.find(text, 'Пополнить сытость можно в любой закусочной штата') then
    local eatnot = tonumber(string.match(text, "(%d+)%."))
    sampSendDialogResponse(id, 1, 0, nil)
    if eatnot and eatnot <= ini.base.activeafter then
        local w = ini.base.whenhungry
        if w == 0 then
            sampSendChat('/jmeat')
        elseif w == 1 then
            sampSendChat('/jfish')
        elseif w == 2 then
            sampSendChat('/cheeps')
        elseif w == 3 then
            sampSendChat('/meatbag')
        end
    end
    return false
end
end

    if msgoncheck[0] and not string.find(text, 'Пополнить сытость можно в любой закусочной штата') then
        if ini and ini.telegram and ini.telegram.token ~= "" and ini.telegram.userId ~= "" then
            lua_thread.create(function()
                sendToTelegram("ADMIN DIALOG")
                msg("Сообщение про диалог отправлено в телеграм")
            end)
        end
    end

if exitCheck[0] and not string.find(text, 'Пополнить сытость можно в любой закусочной штата') then
    lua_thread.create(function()
        msg("Открыт диалог - выполняется выход из игры!")
        wait(1000)
        sampSendChat("/q")
        thisScript():unload()
        os.exit()
    end)
end

if unloadCheck[0] and not string.find(text, 'Пополнить сытость можно в любой закусочной штата') then
    lua_thread.create(function()
        msg("Открыт диалог - бот остановлен!")
        botActive = false
        stopRun = true
        showNotification(u8"Бот остановлен (диалог открыт)", "error", 5)
    end)
end
    
    if state and not string.find(text, 'Пополнить сытость можно в любой закусочной штата') then
		lua_thread.create(function()
			nonrpchat = text:match('/b')
			wait(3000)
			sampSendDialogResponse(id, 1, 0, "")
		end)
	end
end

function script_unload()
    lua_thread.create(function()
        msg("Скрипт будет отключен через 3 секунды!")
        wait(1000); msg("1..."); wait(1000); msg("2..."); wait(1000); msg("3...")
        wait(200); msg("Отключение..."); wait(500)
        thisScript():unload()
    end)
end

function script_reload()
    lua_thread.create(function()
        msg("Скрипт будет перезагружен через 3 секунды!")
        wait(1000); msg("1..."); wait(1000); msg("2..."); wait(1000); msg("3...")
        wait(200); msg("Перезагрузка..."); wait(500)
        thisScript():reload()
    end)
end

function isMonetLoader() return MONET_VERSION ~= nil end
if isMonetLoader() then
gta = ffi.load('GTASA') 
ffi.cdef[[
    void _Z12AND_OpenLinkPKc(const char* link);
]] end

function openLink(link)
    gta._Z12AND_OpenLinkPKc(link)
end

function theme_dark()
imgui.SwitchContext()
    local style = imgui.GetStyle()
  
    style.WindowPadding = imgui.ImVec2(15, 15)
    style.WindowRounding = 2.0
    style.ChildRounding = 2.0
    style.FramePadding = imgui.ImVec2(8, 7)
    style.FrameRounding = 20.0
    style.ItemSpacing = imgui.ImVec2(8, 8)
    style.ItemInnerSpacing = imgui.ImVec2(10, 6)
    style.IndentSpacing = 25.0
    style.ScrollbarSize = 30.0
    style.ScrollbarRounding = 20.0
    style.GrabMinSize = 10.0
    style.GrabRounding = 6.0
    style.PopupRounding = 20
    style.WindowTitleAlign = imgui.ImVec2(0.5, 0.5)
    style.ButtonTextAlign = imgui.ImVec2(0.5, 0.5)

    style.Colors[imgui.Col.Text]                   = imgui.ImVec4(0.90, 0.90, 0.93, 1.00)
    style.Colors[imgui.Col.TextDisabled]           = imgui.ImVec4(0.40, 0.40, 0.45, 1.00)
    style.Colors[imgui.Col.WindowBg]               = imgui.ImVec4(0.12, 0.12, 0.14, 1.00)
    style.Colors[imgui.Col.ChildBg]                = imgui.ImVec4(0.18, 0.20, 0.22, 0.30)
    style.Colors[imgui.Col.PopupBg]                = imgui.ImVec4(0.13, 0.13, 0.15, 1.00)
    style.Colors[imgui.Col.Border]                 = imgui.ImVec4(0.30, 0.30, 0.35, 1.00)
    style.Colors[imgui.Col.BorderShadow]           = imgui.ImVec4(0.00, 0.00, 0.00, 0.00)
    style.Colors[imgui.Col.FrameBg]                = imgui.ImVec4(0.18, 0.18, 0.20, 1.00)
    style.Colors[imgui.Col.FrameBgHovered]         = imgui.ImVec4(0.25, 0.25, 0.28, 1.00)
    style.Colors[imgui.Col.FrameBgActive]          = imgui.ImVec4(0.30, 0.30, 0.34, 1.00)
    style.Colors[imgui.Col.TitleBg]                = imgui.ImVec4(0.15, 0.15, 0.17, 1.00)
    style.Colors[imgui.Col.TitleBgCollapsed]       = imgui.ImVec4(0.10, 0.10, 0.12, 1.00)
    style.Colors[imgui.Col.TitleBgActive]          = imgui.ImVec4(0.15, 0.15, 0.17, 1.00)
    style.Colors[imgui.Col.MenuBarBg]              = imgui.ImVec4(0.12, 0.12, 0.14, 1.00)
    style.Colors[imgui.Col.ScrollbarBg]            = imgui.ImVec4(0.12, 0.12, 0.14, 1.00)
    style.Colors[imgui.Col.ScrollbarGrab]          = imgui.ImVec4(0.30, 0.30, 0.35, 1.00)
    style.Colors[imgui.Col.ScrollbarGrabHovered]   = imgui.ImVec4(0.40, 0.40, 0.45, 1.00)
    style.Colors[imgui.Col.ScrollbarGrabActive]    = imgui.ImVec4(0.50, 0.50, 0.55, 1.00)
    style.Colors[imgui.Col.CheckMark]              = imgui.ImVec4(0.70, 0.70, 0.90, 1.00)
    style.Colors[imgui.Col.SliderGrab]             = imgui.ImVec4(0.70, 0.70, 0.90, 1.00)
    style.Colors[imgui.Col.SliderGrabActive]       = imgui.ImVec4(0.80, 0.80, 0.90, 1.00)
    style.Colors[imgui.Col.Button]                 = imgui.ImVec4(0.18, 0.18, 0.20, 0.00)
    style.Colors[imgui.Col.ButtonHovered]          = imgui.ImVec4(0.60, 0.60, 0.90, 1.00)
    style.Colors[imgui.Col.ButtonActive]           = imgui.ImVec4(0.60, 0.60, 0.90, 1.00)
    style.Colors[imgui.Col.Header]                 = imgui.ImVec4(0.20, 0.20, 0.23, 1.00)
    style.Colors[imgui.Col.HeaderHovered]          = imgui.ImVec4(0.25, 0.25, 0.28, 1.00)
    style.Colors[imgui.Col.HeaderActive]           = imgui.ImVec4(0.30, 0.30, 0.34, 1.00)
    style.Colors[imgui.Col.Separator]              = imgui.ImVec4(0.40, 0.40, 0.45, 1.00)
    style.Colors[imgui.Col.SeparatorHovered]       = imgui.ImVec4(0.50, 0.50, 0.55, 1.00)
    style.Colors[imgui.Col.SeparatorActive]        = imgui.ImVec4(0.60, 0.60, 0.65, 1.00)
    style.Colors[imgui.Col.ResizeGrip]             = imgui.ImVec4(0.20, 0.20, 0.23, 1.00)
    style.Colors[imgui.Col.ResizeGripHovered]      = imgui.ImVec4(0.25, 0.25, 0.28, 1.00)
    style.Colors[imgui.Col.ResizeGripActive]       = imgui.ImVec4(0.30, 0.30, 0.34, 1.00)
    style.Colors[imgui.Col.PlotLines]              = imgui.ImVec4(0.61, 0.61, 0.64, 1.00)
    style.Colors[imgui.Col.PlotLinesHovered]       = imgui.ImVec4(0.70, 0.70, 0.75, 1.00)
    style.Colors[imgui.Col.PlotHistogram]          = imgui.ImVec4(0.61, 0.61, 0.64, 1.00)
    style.Colors[imgui.Col.PlotHistogramHovered]   = imgui.ImVec4(0.70, 0.70, 0.75, 1.00)
    style.Colors[imgui.Col.TextSelectedBg]         = imgui.ImVec4(0.30, 0.30, 0.34, 1.00)
    style.Colors[imgui.Col.ModalWindowDimBg]       = imgui.ImVec4(0.10, 0.10, 0.12, 0.80)
    style.Colors[imgui.Col.Tab]                    = imgui.ImVec4(0.18, 0.20, 0.22, 1.00)
    style.Colors[imgui.Col.TabHovered]             = imgui.ImVec4(0.60, 0.60, 0.90, 1.00)
    style.Colors[imgui.Col.TabActive]              = imgui.ImVec4(0.28, 0.56, 0.96, 1.00)
end

function theme_light()
    imgui.SwitchContext()
    local style = imgui.GetStyle()

    style.WindowPadding = imgui.ImVec2(15, 15)
    style.WindowRounding = 2.0
    style.ChildRounding = 2.0
    style.FramePadding = imgui.ImVec2(8, 7)
    style.FrameRounding = 12.0
    style.ItemSpacing = imgui.ImVec2(8, 8)
    style.ItemInnerSpacing = imgui.ImVec2(10, 6)
    style.IndentSpacing = 25.0
    style.ScrollbarSize = 30.0
    style.ScrollbarRounding = 12.0
    style.GrabMinSize = 10.0
    style.GrabRounding = 8.0
    style.PopupRounding = 12
    style.WindowTitleAlign = imgui.ImVec2(0.5, 0.5)
    style.ButtonTextAlign = imgui.ImVec2(0.5, 0.5)
	
	-- Цвета заголовка окна (title bar)
    style.Colors[imgui.Col.TitleBg]           = imgui.ImVec4(1.00, 1.00, 1.00, 1.00) -- Белый
    style.Colors[imgui.Col.TitleBgActive]     = imgui.ImVec4(0.98, 0.98, 0.98, 1.00) -- Почти белый при активном окне
    style.Colors[imgui.Col.TitleBgCollapsed]  = imgui.ImVec4(0.95, 0.95, 0.95, 1.00) -- Светло-серый при свёрнутом

    -- Цвет текста (заголовка и контента)
    style.Colors[imgui.Col.Text]              = imgui.ImVec4(0.10, 0.10, 0.10, 1.00) -- Тёмно-серый / почти чёрный
    
    -- ======= Цвета ======= --
    style.Colors[imgui.Col.Text]                   = imgui.ImVec4(0.15, 0.15, 0.15, 1.00)
    style.Colors[imgui.Col.TextDisabled]           = imgui.ImVec4(0.60, 0.60, 0.60, 1.00)
    style.Colors[imgui.Col.WindowBg]               = imgui.ImVec4(0.93, 0.93, 0.93, 1.00)
    style.Colors[imgui.Col.ChildBg]                = imgui.ImVec4(0.90, 0.90, 0.90, 1.00)
    style.Colors[imgui.Col.PopupBg]                = imgui.ImVec4(0.92, 0.92, 0.92, 1.00)
    style.Colors[imgui.Col.Border]                 = imgui.ImVec4(0.75, 0.75, 0.75, 1.00)

    -- Кнопки и фреймы — слегка серые
    style.Colors[imgui.Col.FrameBg]                = imgui.ImVec4(0.82, 0.82, 0.82, 1.00)
    style.Colors[imgui.Col.FrameBgHovered]         = imgui.ImVec4(0.76, 0.76, 0.76, 1.00)
    style.Colors[imgui.Col.FrameBgActive]          = imgui.ImVec4(0.70, 0.70, 0.70, 1.00)

    style.Colors[imgui.Col.Button]                 = imgui.ImVec4(0.78, 0.78, 0.78, 0.00)
    style.Colors[imgui.Col.ButtonHovered]          = imgui.ImVec4(0.70, 0.70, 0.70, 1.00)
    style.Colors[imgui.Col.ButtonActive]           = imgui.ImVec4(0.62, 0.62, 0.62, 1.00)

    style.Colors[imgui.Col.CheckMark]              = imgui.ImVec4(0.30, 0.30, 0.30, 1.00)
    style.Colors[imgui.Col.SliderGrab]             = imgui.ImVec4(0.45, 0.45, 0.45, 1.00)
    style.Colors[imgui.Col.SliderGrabActive]       = imgui.ImVec4(0.35, 0.35, 0.35, 1.00)

    style.Colors[imgui.Col.Header]                 = imgui.ImVec4(0.80, 0.80, 0.80, 1.00)
    style.Colors[imgui.Col.HeaderHovered]          = imgui.ImVec4(0.72, 0.72, 0.72, 1.00)
    style.Colors[imgui.Col.HeaderActive]           = imgui.ImVec4(0.65, 0.65, 0.65, 1.00)

    style.Colors[imgui.Col.Tab]                    = imgui.ImVec4(0.82, 0.82, 0.82, 1.00)
    style.Colors[imgui.Col.TabHovered]             = imgui.ImVec4(0.70, 0.70, 0.70, 1.00)
    style.Colors[imgui.Col.TabActive]              = imgui.ImVec4(0.75, 0.75, 0.75, 1.00)

    style.Colors[imgui.Col.ResizeGrip]             = imgui.ImVec4(0.55, 0.55, 0.55, 1.00)
    style.Colors[imgui.Col.ResizeGripHovered]      = imgui.ImVec4(0.45, 0.45, 0.45, 1.00)
    style.Colors[imgui.Col.ResizeGripActive]       = imgui.ImVec4(0.35, 0.35, 0.35, 1.00)

    style.Colors[imgui.Col.TextSelectedBg]         = imgui.ImVec4(0.80, 0.80, 0.80, 1.00)
end