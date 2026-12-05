getgenv().RAYFIELD_ANALYTICS = false
getgenv().DISABLE_RAYFIELD_REQUESTS = true
do
    local ok, h = pcall(function() return gethui and gethui() or nil end)
    if ok and h then
        for _, d in ipairs(h:GetDescendants()) do
            if d:IsA("ScreenGui") and d.Name == "Rayfield" then
                pcall(function() d:Destroy() end)
            end
        end
    end
end
local Rayfield
do
    local ok, lib = pcall(function()













local secureMode = false
if getgenv then
	local ok, result = pcall(function() return getgenv().RAYFIELD_SECURE end)
	if ok and result then secureMode = true end
end



local warn, print, error, assert = warn, print, error, assert
if secureMode then
	local rawError = error
	local rawAssert = assert
	warn = function(...) end
	print = function(...) end
	error = function(_, level) rawError("", level) end
	assert = function(v, ...) return rawAssert(v) end
end

if debugX then
	warn('Initialising Rayfield')
end



local function getService(name)
	local service = game:GetService(name)
	return if cloneref then cloneref(service) else service
end




local RAYFIELD_COMMIT = "de3d86ad723d4b268c707e18c88350269bcaebe9" 
local RAYFIELD_RAW = "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/" .. RAYFIELD_COMMIT .. "/"


local UserInputService = getService("UserInputService")
local TweenService = getService("TweenService")
local Players = getService("Players")
local CoreGui = getService("CoreGui")


local function cancelThread(thread: thread)
	if task.cancel then
		pcall(task.cancel, thread)
	end
end



local function loadWithTimeout(url: string, timeout: number?): ...any
	assert(type(url) == "string", "Expected string, got " .. type(url))
	timeout = timeout or 5
	local requestCompleted = false
	local success, result = false, nil

	local requestThread = task.spawn(function()
		local fetchSuccess, fetchResult = pcall(game.HttpGet, game, url) 
		
		if not fetchSuccess or #fetchResult == 0 then
			if #fetchResult == 0 then
				fetchResult = "Empty response" 
			end
			success, result = false, fetchResult
			requestCompleted = true
			return
		end
		local content = fetchResult 
		local execSuccess, execResult = pcall(function()
			return loadstring(content)()
		end)
		success, result = execSuccess, execResult
		requestCompleted = true
	end)

	local timeoutThread = task.delay(timeout, function()
		if not requestCompleted then
			warn("Request for " .. url .. " timed out after " .. tostring(timeout) .. " seconds")
			cancelThread(requestThread)
			result = "Request timed out"
			requestCompleted = true
		end
	end)

	
	while not requestCompleted do
		task.wait()
	end
	
	if coroutine.status(timeoutThread) ~= "dead" then
		cancelThread(timeoutThread)
	end
	if not success then
		warn("Failed to process " .. tostring(url) .. ": " .. tostring(result))
	end
	return if success then result else nil
end

local requestsDisabled = false
local analyticsOptOut = false 
local customAssetId = nil
if getgenv then
	local ok, result = pcall(function() return getgenv().DISABLE_RAYFIELD_REQUESTS end)
	if ok and result then requestsDisabled = true end
	local ok2, result2 = pcall(function() return getgenv().RAYFIELD_ASSET_ID end)
	if ok2 and type(result2) == "number" then customAssetId = result2 end
	local ok3, result3 = pcall(function() return getgenv().RAYFIELD_ANALYTICS end)
	if ok3 and result3 == false then analyticsOptOut = true end
end

local secureWarnings = {}
local customAssets = {}

local function secureNotify(wType, title, content)
	if secureWarnings[wType] then return end
	secureWarnings[wType] = true
	task.spawn(function()
		while not RayfieldLibrary or not RayfieldLibrary.Notify do task.wait(0.5) end
		RayfieldLibrary:Notify({
			Title = title,
			Content = content,
			Duration = 8,
		})
	end)
end
local InterfaceBuild = 'UU2NX'
local Release = "Build 1.762"
local RayfieldFolder = "Rayfield"
local ConfigurationFolder = RayfieldFolder.."/Configurations"
local ConfigurationExtension = ".rfld"
local settingsTable = {
	General = {
		
		rayfieldOpen = {Type = 'bind', Value = 'K', Name = 'Rayfield Keybind'},
		
		

	},
	System = {
		usageAnalytics = {
			Type = 'toggle',
			Value = true,
			Name = 'Usage analytics',
			Description = 'Sends anonymous counts of which parts of this window are used. Never your name, what you type or your messages. sirius.menu/privacy',
		},
	}
}



local overriddenSettings: { [string]: any } = {} 
local function overrideSetting(category: string, name: string, value: any)
	overriddenSettings[category .. "." .. name] = value
end

local function getSetting(category: string, name: string): any
	if overriddenSettings[category .. "." .. name] ~= nil then
		return overriddenSettings[category .. "." .. name]
	elseif settingsTable[category][name] ~= nil then
		return settingsTable[category][name].Value
	end
end



if requestsDisabled or analyticsOptOut then
	overrideSetting("System", "usageAnalytics", false)
end

local HttpService = getService('HttpService')
local RunService = getService('RunService')


local useStudio = RunService:IsStudio() or false

local settingsCreated = false
local settingsInitialized = false 
local requestFunc = (syn and syn.request) or (fluxus and fluxus.request) or (http and http.request) or http_request or request




local function callSafely(func, ...)
	if func then
		local success, result = pcall(func, ...)
		if not success then
			warn("Rayfield | Function failed with error: ", result)
			return false
		else
			return result
		end
	end
end


local function ensureFolder(folderPath)
	if isfolder and not callSafely(isfolder, folderPath) then
		callSafely(makefolder, folderPath)
	end
end




local function stripTraversal(text: string): string
	local previous
	repeat
		previous = text
		text = string.gsub(text, "%.%.", "")
	until text == previous
	return text
end


local function sanitizeFolderName(value: any): string
	local text = string.gsub(string.gsub(tostring(value), "\\", "/"), "[:%c]", "")
	text = string.gsub(stripTraversal(text), "/+", "/")
	return (string.gsub(text, "^/+", ""))
end


local function sanitizeFileName(value: any): string
	local text = string.gsub(tostring(value), "[/\\%c]", "")
	return stripTraversal(text)
end

local function loadSettings()
	local file = nil

	local success, result =	pcall(function()
		if callSafely(isfolder, RayfieldFolder) then
			if callSafely(isfile, RayfieldFolder..'/settings'..ConfigurationExtension) then
				file = callSafely(readfile, RayfieldFolder..'/settings'..ConfigurationExtension)
			end
		end

		
		if useStudio then
			file = [[
	{"General":{"rayfieldOpen":{"Value":"K","Type":"bind","Name":"Rayfield Keybind","Element":{"HoldToInteract":false,"Ext":true,"Name":"Rayfield Keybind","Set":null,"CallOnChange":true,"Callback":null,"CurrentKeybind":"K"}}},"System":{"usageAnalytics":{"Value":false,"Type":"toggle","Name":"Usage analytics","Element":{"Ext":true,"Name":"Usage analytics","Set":null,"CurrentValue":false,"Callback":null}}}}
]]
		end

		if file then
			local decodeSuccess, decodedFile = pcall(function() return HttpService:JSONDecode(file) end)
			if decodeSuccess then
				file = decodedFile
			else
				file = {}
			end
		else
			file = {}
		end


		if not settingsCreated then
			return
		end

		
		if next(file) ~= nil then
			
			for categoryName, categoryTable in file do
				for settingName, setting in categoryTable do
					local default = settingsTable[categoryName] and settingsTable[categoryName][settingName]
					if not default then continue end 
					local settingType = typeof(default.Value)
					
					if not (settingType == typeof(setting.Value)) then
						warn("Rayfield | Error parsing settings file. '"..settingName.."' must be a "..settingType)
						continue
					end
					default.Value = setting.Value
				end
			end
		end
		
		for categoryName, categoryTable in settingsTable do
			for settingName, setting in categoryTable do
				if setting.Element then
					setting.Element:Set(getSetting(categoryName, settingName))
				end
			end
		end
		settingsInitialized = true
	end)

	if not success then 
		if writefile then
			warn('Rayfield had an issue accessing configuration saving capability.')
		end
	end
end

if debugX then
	warn('Now Loading Settings Configuration')
end

loadSettings()

if debugX then
	warn('Settings Loaded')
end

local ANALYTICS_TOKEN = "05de7f9fd320d3b8428cd1c77014a337b85b6c8efee2c5914f5ab5700c354b9a"




local reporter = nil
local reporterLoaded = false
local function loadReporter()
	if reporterLoaded then return reporter end
	reporterLoaded = true
	if requestsDisabled or useStudio then return nil end

	local fetchSuccess, fetchResult = pcall((game :: any).HttpGet, game, RAYFIELD_RAW .. "reporter.lua")
	if fetchSuccess and #fetchResult > 0 then
		local execSuccess, Analytics = pcall(function()
			return (loadstring(fetchResult) :: any)()
		end)
		if execSuccess and Analytics then
			pcall(function()
				reporter = Analytics.new({
					url          = "https://rayfield-collect.sirius-software-ltd.workers.dev",
					token        = ANALYTICS_TOKEN,
					product_name = "Rayfield",
					category     = "UILibrary",
				})
			end)
		end
	end
	return reporter
end





local function analyticsAllowed(): boolean
	if requestsDisabled or analyticsOptOut or useStudio then return false end
	if not getSetting("System", "usageAnalytics") then return false end
	return settingsInitialized or not (isfile and readfile)
end





local SIA_TOKEN = "sia_rayfield_bd0f30653a58a75bac2987e3"

local sia = nil
local siaState = "off" 
local siaQueue = {} 
local siaElements = {} 
local siaScript = nil 
local siaLoads = 0 

local function savedAnalyticsChoice(): boolean?
	local ok, value = pcall(function()
		local path = RayfieldFolder .. "/settings" .. ConfigurationExtension
		if not (isfile and readfile and isfile(path)) then return nil end
		return HttpService:JSONDecode(readfile(path)).System.usageAnalytics.Value
	end)
	return if ok and type(value) == "boolean" then value else nil
end

local function siaAllowed(): boolean
	if requestsDisabled or analyticsOptOut or useStudio then return false end
	if not getSetting("System", "usageAnalytics") then return false end
	return settingsInitialized or savedAnalyticsChoice() ~= false
end


local function siaRun(fn: (any) -> ())
	if siaState == "on" and sia then
		pcall(fn, sia)
	elseif siaState == "loading" and #siaQueue < 500 then
		table.insert(siaQueue, fn)
	end
end

local function siaId(client: any, handle: any): string?
	handle.id = handle.id or client:element(handle.kind, handle.name, handle.tab)
	return handle.id
end

local function siaStart(info: { name: string?, id: any?, token: any?, theme: string? })
	siaScript = info
	if siaState ~= "off" or not siaAllowed() then return end
	siaState = "loading"
	siaLoads += 1
	local load = siaLoads
	task.spawn(function()
		local client = nil
		local fetched, source = pcall((game :: any).HttpGet, game, RAYFIELD_RAW .. "sia.lua")
		if fetched and type(source) == "string" and #source > 0 then
			pcall(function()
				local SIA = (loadstring(source) :: any)()
				client = SIA.new({ token = SIA_TOKEN, lib = "gen1", libVersion = Release, script = info, theme = info.theme })
			end)
		end
		
		if load ~= siaLoads then return end
		if not client or siaState ~= "loading" then
			siaState, siaQueue = "off", {}
			return
		end
		sia, siaState = client, "on"
		for _, handle in siaElements do
			pcall(function()
				local id = siaId(client, handle)
				if handle.value then client:state(id, handle.value) end
			end)
		end
		local queued = siaQueue
		siaQueue = {}
		for _, fn in queued do
			pcall(fn, client)
		end
	end)
end

local function siaStop()
	if sia then pcall(sia.disable, sia) end
	sia, siaState, siaQueue = nil, "off", {}
end

local siaCurrentTab = nil 




local function siaElement(kind: string, name: any, tab: number?): any
	
	tab = tab or 0
	local handle = { kind = kind, name = tostring(name), tab = tab }
	table.insert(siaElements, handle)
	siaRun(function(client)
		siaId(client, handle)
		if tab == siaCurrentTab then client:tab(tab) end
	end)
	return handle
end


local function siaUsed(handle: any, action: string, value: number?)
	if not handle then return end
	siaRun(function(client) client:used(siaId(client, handle), action, value) end)
end


local function siaSetState(handle: any, value: number)
	if not handle then return end
	handle.value = value 
	siaRun(function(client) client:state(siaId(client, handle), value) end)
end

local function siaError(handle: any)
	if not handle then return end
	siaRun(function(client) client:error(siaId(client, handle)) end)
end

local function siaCall(method: string, ...: any)
	local args = table.pack(...)
	siaRun(function(client) client[method](client, table.unpack(args, 1, args.n)) end)
end

if debugX then
	warn('Moving on to continue initialisation')
end

local RayfieldLibrary = {
	Flags = {},
	Theme = {
		Default = {
			TextColor = Color3.fromRGB(240, 240, 240),

			Background = Color3.fromRGB(25, 25, 25),
			Topbar = Color3.fromRGB(34, 34, 34),
			Shadow = Color3.fromRGB(20, 20, 20),

			NotificationBackground = Color3.fromRGB(20, 20, 20),
			NotificationActionsBackground = Color3.fromRGB(230, 230, 230),

			TabBackground = Color3.fromRGB(80, 80, 80),
			TabStroke = Color3.fromRGB(85, 85, 85),
			TabBackgroundSelected = Color3.fromRGB(210, 210, 210),
			TabTextColor = Color3.fromRGB(240, 240, 240),
			SelectedTabTextColor = Color3.fromRGB(50, 50, 50),

			ElementBackground = Color3.fromRGB(35, 35, 35),
			ElementBackgroundHover = Color3.fromRGB(40, 40, 40),
			SecondaryElementBackground = Color3.fromRGB(25, 25, 25),
			ElementStroke = Color3.fromRGB(50, 50, 50),
			SecondaryElementStroke = Color3.fromRGB(40, 40, 40),

			SliderBackground = Color3.fromRGB(50, 138, 220),
			SliderProgress = Color3.fromRGB(50, 138, 220),
			SliderStroke = Color3.fromRGB(58, 163, 255),

			ToggleBackground = Color3.fromRGB(30, 30, 30),
			ToggleEnabled = Color3.fromRGB(0, 146, 214),
			ToggleDisabled = Color3.fromRGB(100, 100, 100),
			ToggleEnabledStroke = Color3.fromRGB(0, 170, 255),
			ToggleDisabledStroke = Color3.fromRGB(125, 125, 125),
			ToggleEnabledOuterStroke = Color3.fromRGB(100, 100, 100),
			ToggleDisabledOuterStroke = Color3.fromRGB(65, 65, 65),

			DropdownSelected = Color3.fromRGB(40, 40, 40),
			DropdownUnselected = Color3.fromRGB(30, 30, 30),

			InputBackground = Color3.fromRGB(30, 30, 30),
			InputStroke = Color3.fromRGB(65, 65, 65),
			PlaceholderColor = Color3.fromRGB(178, 178, 178)
		},

		Ocean = {
			TextColor = Color3.fromRGB(230, 240, 240),

			Background = Color3.fromRGB(20, 30, 30),
			Topbar = Color3.fromRGB(25, 40, 40),
			Shadow = Color3.fromRGB(15, 20, 20),

			NotificationBackground = Color3.fromRGB(25, 35, 35),
			NotificationActionsBackground = Color3.fromRGB(230, 240, 240),

			TabBackground = Color3.fromRGB(40, 60, 60),
			TabStroke = Color3.fromRGB(50, 70, 70),
			TabBackgroundSelected = Color3.fromRGB(100, 180, 180),
			TabTextColor = Color3.fromRGB(210, 230, 230),
			SelectedTabTextColor = Color3.fromRGB(20, 50, 50),

			ElementBackground = Color3.fromRGB(30, 50, 50),
			ElementBackgroundHover = Color3.fromRGB(40, 60, 60),
			SecondaryElementBackground = Color3.fromRGB(30, 45, 45),
			ElementStroke = Color3.fromRGB(45, 70, 70),
			SecondaryElementStroke = Color3.fromRGB(40, 65, 65),

			SliderBackground = Color3.fromRGB(0, 110, 110),
			SliderProgress = Color3.fromRGB(0, 140, 140),
			SliderStroke = Color3.fromRGB(0, 160, 160),

			ToggleBackground = Color3.fromRGB(30, 50, 50),
			ToggleEnabled = Color3.fromRGB(0, 130, 130),
			ToggleDisabled = Color3.fromRGB(70, 90, 90),
			ToggleEnabledStroke = Color3.fromRGB(0, 160, 160),
			ToggleDisabledStroke = Color3.fromRGB(85, 105, 105),
			ToggleEnabledOuterStroke = Color3.fromRGB(50, 100, 100),
			ToggleDisabledOuterStroke = Color3.fromRGB(45, 65, 65),

			DropdownSelected = Color3.fromRGB(30, 60, 60),
			DropdownUnselected = Color3.fromRGB(25, 40, 40),

			InputBackground = Color3.fromRGB(30, 50, 50),
			InputStroke = Color3.fromRGB(50, 70, 70),
			PlaceholderColor = Color3.fromRGB(140, 160, 160)
		},

		AmberGlow = {
			TextColor = Color3.fromRGB(255, 245, 230),

			Background = Color3.fromRGB(45, 30, 20),
			Topbar = Color3.fromRGB(55, 40, 25),
			Shadow = Color3.fromRGB(35, 25, 15),

			NotificationBackground = Color3.fromRGB(50, 35, 25),
			NotificationActionsBackground = Color3.fromRGB(245, 230, 215),

			TabBackground = Color3.fromRGB(75, 50, 35),
			TabStroke = Color3.fromRGB(90, 60, 45),
			TabBackgroundSelected = Color3.fromRGB(230, 180, 100),
			TabTextColor = Color3.fromRGB(250, 220, 200),
			SelectedTabTextColor = Color3.fromRGB(50, 30, 10),

			ElementBackground = Color3.fromRGB(60, 45, 35),
			ElementBackgroundHover = Color3.fromRGB(70, 50, 40),
			SecondaryElementBackground = Color3.fromRGB(55, 40, 30),
			ElementStroke = Color3.fromRGB(85, 60, 45),
			SecondaryElementStroke = Color3.fromRGB(75, 50, 35),

			SliderBackground = Color3.fromRGB(220, 130, 60),
			SliderProgress = Color3.fromRGB(250, 150, 75),
			SliderStroke = Color3.fromRGB(255, 170, 85),

			ToggleBackground = Color3.fromRGB(55, 40, 30),
			ToggleEnabled = Color3.fromRGB(240, 130, 30),
			ToggleDisabled = Color3.fromRGB(90, 70, 60),
			ToggleEnabledStroke = Color3.fromRGB(255, 160, 50),
			ToggleDisabledStroke = Color3.fromRGB(110, 85, 75),
			ToggleEnabledOuterStroke = Color3.fromRGB(200, 100, 50),
			ToggleDisabledOuterStroke = Color3.fromRGB(75, 60, 55),

			DropdownSelected = Color3.fromRGB(70, 50, 40),
			DropdownUnselected = Color3.fromRGB(55, 40, 30),

			InputBackground = Color3.fromRGB(60, 45, 35),
			InputStroke = Color3.fromRGB(90, 65, 50),
			PlaceholderColor = Color3.fromRGB(190, 150, 130)
		},

		Light = {
			TextColor = Color3.fromRGB(40, 40, 40),

			Background = Color3.fromRGB(245, 245, 245),
			Topbar = Color3.fromRGB(230, 230, 230),
			Shadow = Color3.fromRGB(200, 200, 200),

			NotificationBackground = Color3.fromRGB(250, 250, 250),
			NotificationActionsBackground = Color3.fromRGB(240, 240, 240),

			TabBackground = Color3.fromRGB(235, 235, 235),
			TabStroke = Color3.fromRGB(215, 215, 215),
			TabBackgroundSelected = Color3.fromRGB(255, 255, 255),
			TabTextColor = Color3.fromRGB(80, 80, 80),
			SelectedTabTextColor = Color3.fromRGB(0, 0, 0),

			ElementBackground = Color3.fromRGB(240, 240, 240),
			ElementBackgroundHover = Color3.fromRGB(225, 225, 225),
			SecondaryElementBackground = Color3.fromRGB(235, 235, 235),
			ElementStroke = Color3.fromRGB(210, 210, 210),
			SecondaryElementStroke = Color3.fromRGB(210, 210, 210),

			SliderBackground = Color3.fromRGB(150, 180, 220),
			SliderProgress = Color3.fromRGB(100, 150, 200), 
			SliderStroke = Color3.fromRGB(120, 170, 220),

			ToggleBackground = Color3.fromRGB(220, 220, 220),
			ToggleEnabled = Color3.fromRGB(0, 146, 214),
			ToggleDisabled = Color3.fromRGB(150, 150, 150),
			ToggleEnabledStroke = Color3.fromRGB(0, 170, 255),
			ToggleDisabledStroke = Color3.fromRGB(170, 170, 170),
			ToggleEnabledOuterStroke = Color3.fromRGB(100, 100, 100),
			ToggleDisabledOuterStroke = Color3.fromRGB(180, 180, 180),

			DropdownSelected = Color3.fromRGB(230, 230, 230),
			DropdownUnselected = Color3.fromRGB(220, 220, 220),

			InputBackground = Color3.fromRGB(240, 240, 240),
			InputStroke = Color3.fromRGB(180, 180, 180),
			PlaceholderColor = Color3.fromRGB(140, 140, 140)
		},

		Amethyst = {
			TextColor = Color3.fromRGB(240, 240, 240),

			Background = Color3.fromRGB(30, 20, 40),
			Topbar = Color3.fromRGB(40, 25, 50),
			Shadow = Color3.fromRGB(20, 15, 30),

			NotificationBackground = Color3.fromRGB(35, 20, 40),
			NotificationActionsBackground = Color3.fromRGB(240, 240, 250),

			TabBackground = Color3.fromRGB(60, 40, 80),
			TabStroke = Color3.fromRGB(70, 45, 90),
			TabBackgroundSelected = Color3.fromRGB(180, 140, 200),
			TabTextColor = Color3.fromRGB(230, 230, 240),
			SelectedTabTextColor = Color3.fromRGB(50, 20, 50),

			ElementBackground = Color3.fromRGB(45, 30, 60),
			ElementBackgroundHover = Color3.fromRGB(50, 35, 70),
			SecondaryElementBackground = Color3.fromRGB(40, 30, 55),
			ElementStroke = Color3.fromRGB(70, 50, 85),
			SecondaryElementStroke = Color3.fromRGB(65, 45, 80),

			SliderBackground = Color3.fromRGB(100, 60, 150),
			SliderProgress = Color3.fromRGB(130, 80, 180),
			SliderStroke = Color3.fromRGB(150, 100, 200),

			ToggleBackground = Color3.fromRGB(45, 30, 55),
			ToggleEnabled = Color3.fromRGB(120, 60, 150),
			ToggleDisabled = Color3.fromRGB(94, 47, 117),
			ToggleEnabledStroke = Color3.fromRGB(140, 80, 170),
			ToggleDisabledStroke = Color3.fromRGB(124, 71, 150),
			ToggleEnabledOuterStroke = Color3.fromRGB(90, 40, 120),
			ToggleDisabledOuterStroke = Color3.fromRGB(80, 50, 110),

			DropdownSelected = Color3.fromRGB(50, 35, 70),
			DropdownUnselected = Color3.fromRGB(35, 25, 50),

			InputBackground = Color3.fromRGB(45, 30, 60),
			InputStroke = Color3.fromRGB(80, 50, 110),
			PlaceholderColor = Color3.fromRGB(178, 150, 200)
		},

		Green = {
			TextColor = Color3.fromRGB(30, 60, 30),

			Background = Color3.fromRGB(235, 245, 235),
			Topbar = Color3.fromRGB(210, 230, 210),
			Shadow = Color3.fromRGB(200, 220, 200),

			NotificationBackground = Color3.fromRGB(240, 250, 240),
			NotificationActionsBackground = Color3.fromRGB(220, 235, 220),

			TabBackground = Color3.fromRGB(215, 235, 215),
			TabStroke = Color3.fromRGB(190, 210, 190),
			TabBackgroundSelected = Color3.fromRGB(245, 255, 245),
			TabTextColor = Color3.fromRGB(50, 80, 50),
			SelectedTabTextColor = Color3.fromRGB(20, 60, 20),

			ElementBackground = Color3.fromRGB(225, 240, 225),
			ElementBackgroundHover = Color3.fromRGB(210, 225, 210),
			SecondaryElementBackground = Color3.fromRGB(235, 245, 235), 
			ElementStroke = Color3.fromRGB(180, 200, 180),
			SecondaryElementStroke = Color3.fromRGB(180, 200, 180),

			SliderBackground = Color3.fromRGB(90, 160, 90),
			SliderProgress = Color3.fromRGB(70, 130, 70),
			SliderStroke = Color3.fromRGB(100, 180, 100),

			ToggleBackground = Color3.fromRGB(215, 235, 215),
			ToggleEnabled = Color3.fromRGB(60, 130, 60),
			ToggleDisabled = Color3.fromRGB(150, 175, 150),
			ToggleEnabledStroke = Color3.fromRGB(80, 150, 80),
			ToggleDisabledStroke = Color3.fromRGB(130, 150, 130),
			ToggleEnabledOuterStroke = Color3.fromRGB(100, 160, 100),
			ToggleDisabledOuterStroke = Color3.fromRGB(160, 180, 160),

			DropdownSelected = Color3.fromRGB(225, 240, 225),
			DropdownUnselected = Color3.fromRGB(210, 225, 210),

			InputBackground = Color3.fromRGB(235, 245, 235),
			InputStroke = Color3.fromRGB(180, 200, 180),
			PlaceholderColor = Color3.fromRGB(120, 140, 120)
		},

		Bloom = {
			TextColor = Color3.fromRGB(60, 40, 50),

			Background = Color3.fromRGB(255, 240, 245),
			Topbar = Color3.fromRGB(250, 220, 225),
			Shadow = Color3.fromRGB(230, 190, 195),

			NotificationBackground = Color3.fromRGB(255, 235, 240),
			NotificationActionsBackground = Color3.fromRGB(245, 215, 225),

			TabBackground = Color3.fromRGB(240, 210, 220),
			TabStroke = Color3.fromRGB(230, 200, 210),
			TabBackgroundSelected = Color3.fromRGB(255, 225, 235),
			TabTextColor = Color3.fromRGB(80, 40, 60),
			SelectedTabTextColor = Color3.fromRGB(50, 30, 50),

			ElementBackground = Color3.fromRGB(255, 235, 240),
			ElementBackgroundHover = Color3.fromRGB(245, 220, 230),
			SecondaryElementBackground = Color3.fromRGB(255, 235, 240), 
			ElementStroke = Color3.fromRGB(230, 200, 210),
			SecondaryElementStroke = Color3.fromRGB(230, 200, 210),

			SliderBackground = Color3.fromRGB(240, 130, 160),
			SliderProgress = Color3.fromRGB(250, 160, 180),
			SliderStroke = Color3.fromRGB(255, 180, 200),

			ToggleBackground = Color3.fromRGB(240, 210, 220),
			ToggleEnabled = Color3.fromRGB(255, 140, 170),
			ToggleDisabled = Color3.fromRGB(200, 180, 185),
			ToggleEnabledStroke = Color3.fromRGB(250, 160, 190),
			ToggleDisabledStroke = Color3.fromRGB(210, 180, 190),
			ToggleEnabledOuterStroke = Color3.fromRGB(220, 160, 180),
			ToggleDisabledOuterStroke = Color3.fromRGB(190, 170, 180),

			DropdownSelected = Color3.fromRGB(250, 220, 225),
			DropdownUnselected = Color3.fromRGB(240, 210, 220),

			InputBackground = Color3.fromRGB(255, 235, 240),
			InputStroke = Color3.fromRGB(220, 190, 200),
			PlaceholderColor = Color3.fromRGB(170, 130, 140)
		},

		DarkBlue = {
			TextColor = Color3.fromRGB(230, 230, 230),

			Background = Color3.fromRGB(20, 25, 30),
			Topbar = Color3.fromRGB(30, 35, 40),
			Shadow = Color3.fromRGB(15, 20, 25),

			NotificationBackground = Color3.fromRGB(25, 30, 35),
			NotificationActionsBackground = Color3.fromRGB(45, 50, 55),

			TabBackground = Color3.fromRGB(35, 40, 45),
			TabStroke = Color3.fromRGB(45, 50, 60),
			TabBackgroundSelected = Color3.fromRGB(40, 70, 100),
			TabTextColor = Color3.fromRGB(200, 200, 200),
			SelectedTabTextColor = Color3.fromRGB(255, 255, 255),

			ElementBackground = Color3.fromRGB(30, 35, 40),
			ElementBackgroundHover = Color3.fromRGB(40, 45, 50),
			SecondaryElementBackground = Color3.fromRGB(35, 40, 45), 
			ElementStroke = Color3.fromRGB(45, 50, 60),
			SecondaryElementStroke = Color3.fromRGB(40, 45, 55),

			SliderBackground = Color3.fromRGB(0, 90, 180),
			SliderProgress = Color3.fromRGB(0, 120, 210),
			SliderStroke = Color3.fromRGB(0, 150, 240),

			ToggleBackground = Color3.fromRGB(35, 40, 45),
			ToggleEnabled = Color3.fromRGB(0, 120, 210),
			ToggleDisabled = Color3.fromRGB(70, 70, 80),
			ToggleEnabledStroke = Color3.fromRGB(0, 150, 240),
			ToggleDisabledStroke = Color3.fromRGB(75, 75, 85),
			ToggleEnabledOuterStroke = Color3.fromRGB(20, 100, 180), 
			ToggleDisabledOuterStroke = Color3.fromRGB(55, 55, 65),

			DropdownSelected = Color3.fromRGB(30, 70, 90),
			DropdownUnselected = Color3.fromRGB(25, 30, 35),

			InputBackground = Color3.fromRGB(25, 30, 35),
			InputStroke = Color3.fromRGB(45, 50, 60), 
			PlaceholderColor = Color3.fromRGB(150, 150, 160)
		},

		Serenity = {
			TextColor = Color3.fromRGB(50, 55, 60),
			Background = Color3.fromRGB(240, 245, 250),
			Topbar = Color3.fromRGB(215, 225, 235),
			Shadow = Color3.fromRGB(200, 210, 220),

			NotificationBackground = Color3.fromRGB(210, 220, 230),
			NotificationActionsBackground = Color3.fromRGB(225, 230, 240),

			TabBackground = Color3.fromRGB(200, 210, 220),
			TabStroke = Color3.fromRGB(180, 190, 200),
			TabBackgroundSelected = Color3.fromRGB(175, 185, 200),
			TabTextColor = Color3.fromRGB(50, 55, 60),
			SelectedTabTextColor = Color3.fromRGB(30, 35, 40),

			ElementBackground = Color3.fromRGB(210, 220, 230),
			ElementBackgroundHover = Color3.fromRGB(220, 230, 240),
			SecondaryElementBackground = Color3.fromRGB(200, 210, 220),
			ElementStroke = Color3.fromRGB(190, 200, 210),
			SecondaryElementStroke = Color3.fromRGB(180, 190, 200),

			SliderBackground = Color3.fromRGB(200, 220, 235),  
			SliderProgress = Color3.fromRGB(70, 130, 180),
			SliderStroke = Color3.fromRGB(150, 180, 220),

			ToggleBackground = Color3.fromRGB(210, 220, 230),
			ToggleEnabled = Color3.fromRGB(70, 160, 210),
			ToggleDisabled = Color3.fromRGB(180, 180, 180),
			ToggleEnabledStroke = Color3.fromRGB(60, 150, 200),
			ToggleDisabledStroke = Color3.fromRGB(140, 140, 140),
			ToggleEnabledOuterStroke = Color3.fromRGB(100, 120, 140),
			ToggleDisabledOuterStroke = Color3.fromRGB(120, 120, 130),

			DropdownSelected = Color3.fromRGB(220, 230, 240),
			DropdownUnselected = Color3.fromRGB(200, 210, 220),

			InputBackground = Color3.fromRGB(220, 230, 240),
			InputStroke = Color3.fromRGB(180, 190, 200),
			PlaceholderColor = Color3.fromRGB(150, 150, 150)
		},
	}
}






local RayfieldAssetId = customAssetId or 10804731440
local Rayfield = useStudio and script.Parent:FindFirstChild('Rayfield') or game:GetObjects("rbxassetid://"..RayfieldAssetId)[1]
local buildAttempts = 0
local correctBuild = false
local warned
local globalLoaded
local rayfieldDestroyed = false 

repeat
	if Rayfield:FindFirstChild('Build') and Rayfield.Build.Value == InterfaceBuild then
		correctBuild = true
		break
	end

	correctBuild = false

	if not warned then
		warn('Rayfield | Build Mismatch')
		print('Rayfield may encounter issues as you are running an incompatible interface version ('.. ((Rayfield:FindFirstChild('Build') and Rayfield.Build.Value) or 'No Build') ..').\n\nThis version of Rayfield is intended for interface build '..InterfaceBuild..'.')
		warned = true
	end

	local toDestroy
	toDestroy, Rayfield = Rayfield, useStudio and script.Parent:FindFirstChild('Rayfield') or game:GetObjects("rbxassetid://"..RayfieldAssetId)[1]
	if toDestroy and not useStudio then toDestroy:Destroy() end

	buildAttempts = buildAttempts + 1
until buildAttempts >= 2

Rayfield.Enabled = false

if gethui then
	Rayfield.Parent = gethui()
elseif syn and syn.protect_gui then 
	syn.protect_gui(Rayfield)
	Rayfield.Parent = CoreGui
elseif not useStudio and CoreGui:FindFirstChild("RobloxGui") then
	Rayfield.Parent = CoreGui:FindFirstChild("RobloxGui")
elseif not useStudio then
	Rayfield.Parent = CoreGui
end





local TEARDOWN_EVENT = "RayfieldTeardown"

local function retireInterface(Interface: any)
	Interface.Enabled = false
	Interface.Name = "Rayfield-Old"
	local teardown = Interface:FindFirstChild(TEARDOWN_EVENT)
	if teardown and teardown:IsA("BindableEvent") then
		pcall(function()
			teardown:Fire()
		end)
	end
end

if gethui then
	for _, Interface in ipairs(gethui():GetChildren()) do
		if Interface.Name == Rayfield.Name and Interface ~= Rayfield then
			retireInterface(Interface)
		end
	end
elseif not useStudio then
	for _, Interface in ipairs(CoreGui:GetChildren()) do
		if Interface.Name == Rayfield.Name and Interface ~= Rayfield then
			retireInterface(Interface)
		end
	end
end

do
	local teardown = Instance.new("BindableEvent")
	teardown.Name = TEARDOWN_EVENT
	teardown.Event:Connect(function()
		if not rayfieldDestroyed and type(RayfieldLibrary.Destroy) == "function" then
			RayfieldLibrary:Destroy()
		end
	end)
	teardown.Parent = Rayfield
end

if secureMode and not customAssetId then
	secureNotify("default_asset", "Secure Mode", "You are using the default Rayfield asset ID. Set RAYFIELD_ASSET_ID to a custom upload to avoid detection.")
end

do
	local AssetPath = RayfieldFolder.."/Assets"
	local AssetBaseURL = "https://github.com/SiriusSoftwareLtd/Rayfield/blob/main/assets/"

	local assetFiles = {
		["111263549366178"] = AssetBaseURL.."111263549366178.png?raw=true",
		["77891951053543"] = AssetBaseURL.."77891951053543.png?raw=true",
		["78137979054938"] = AssetBaseURL.."78137979054938.png?raw=true",
		["80503127983237"] = AssetBaseURL.."80503127983237.png?raw=true",
		["10137832201"] = AssetBaseURL.."10137832201.png?raw=true",
		["10137941941"] = AssetBaseURL.."10137941941.png?raw=true",
		["11036884234"] = AssetBaseURL.."11036884234.png?raw=true",
		["11413591840"] = AssetBaseURL.."11413591840.png?raw=true",
		["11745872910"] = AssetBaseURL.."11745872910.png?raw=true",
		["12577727209"] = AssetBaseURL.."12577727209.png?raw=true",
		["18458939117"] = AssetBaseURL.."18458939117.png?raw=true",
		["3259050989"] = AssetBaseURL.."3259050989.png?raw=true",
		["3523728077"] = AssetBaseURL.."3523728077.png?raw=true",
		["3602733521"] = AssetBaseURL.."3602733521.png?raw=true",
		["IconChevronTopMedium"] = AssetBaseURL.."IconChevronTopMedium.png?raw=true",
		["4483362458"] = AssetBaseURL.."4483362458.png?raw=true",
		["5587865193"] = AssetBaseURL.."5587865193.png?raw=true",
		["IconMagnifyingGlass2"] = AssetBaseURL.."IconMagnifyingGlass2.png?raw=true",
	}

	for id, _ in assetFiles do
		customAssets[tostring(id)] = ""
	end

	local hasCustomAsset = type(getcustomasset) == "function"
	local hasFilesystem = type(writefile) == "function" and type(makefolder) == "function" and type(isfile) == "function" and type(isfolder) == "function"

	if hasCustomAsset and hasFilesystem then
		local ok, err = pcall(function()
			ensureFolder(RayfieldFolder)
			ensureFolder(AssetPath)

			
			local attempted = {}
			local function nextToFetch()
				for id, _ in assetFiles do
					if not attempted[id] and not isfile(AssetPath.."/"..tostring(id)..".png") then
						return id
					end
				end
				return nil
			end

			if nextToFetch() then
				task.spawn(function()
					while true do
						local id = nextToFetch()
						if not id then break end
						
						local ok, res = pcall(requestFunc, {Url = assetFiles[id], Method = "GET"})
						if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
							pcall(writefile, AssetPath.."/"..tostring(id)..".png", res.Body)
						end
						
						attempted[id] = true
						task.wait()
					end
				end)

				while nextToFetch() do
					task.wait(0.1)
				end
			end

			for id, _ in assetFiles do
				local success, asset = pcall(getcustomasset, AssetPath.."/"..tostring(id)..".png")
				if success then
					customAssets[tostring(id)] = asset
				else
					warn("Rayfield | Failed to load custom asset: "..tostring(id).." - "..tostring(asset))
				end
			end
		end)

		if not ok then
			warn("Rayfield | Failed to load custom assets: "..tostring(err))
			secureNotify("asset_load_fail", "Rayfield", "Failed to load custom assets. UI images may not display correctly.")
		end
	else
		secureNotify("no_getcustomasset", "Rayfield", "Your executor does not support getcustomasset. Some UI images may not render correctly.")
	end


	Rayfield.Main.Shadow.Image.Image = customAssets[tostring(5587865193)]
	Rayfield.Main.Topbar.Hide.Image = customAssets[tostring(10137832201)]
	Rayfield.Main.Topbar.ChangeSize.Image = customAssets[tostring(10137941941)]
	Rayfield.Main.Topbar.Settings.Image = customAssets[tostring(80503127983237)]
	Rayfield.Main.Topbar.Icon.Image = customAssets[tostring(78137979054938)]
	Rayfield.Main.Topbar.Search.Image = customAssets["IconMagnifyingGlass2"]
	Rayfield.Main.Topbar.Search.ImageRectOffset = Vector2.new(0, 0)
	Rayfield.Main.Topbar.Search.ImageRectSize = Vector2.new(0, 0)
	Rayfield.Main.Elements.Template.Toggle.Switch.Shadow.Image = customAssets[tostring(3602733521)]
	Rayfield.Main.Elements.Template.Slider.Main.Shadow.Image = customAssets[tostring(3602733521)]
	Rayfield.Main.Elements.Template.Dropdown.Toggle.Image = customAssets["IconChevronTopMedium"]
	Rayfield.Main.Elements.Template.Dropdown.Toggle.ImageRectOffset = Vector2.new(0, 0)
	Rayfield.Main.Elements.Template.Dropdown.Toggle.ImageRectSize = Vector2.new(0, 0)
	Rayfield.Main.Elements.Template.Label.Icon.Image = customAssets[tostring(11745872910)]
	Rayfield.Main.Elements.Template.ColorPicker.CPBackground.MainCP.Image = customAssets[tostring(11413591840)]
	Rayfield.Main.Elements.Template.ColorPicker.CPBackground.MainCP.MainPoint.Image = customAssets[tostring(3259050989)]
	Rayfield.Main.Elements.Template.ColorPicker.ColorSlider.SliderPoint.Image = customAssets[tostring(3259050989)]
	Rayfield.Main.TabList.Template.Image.Image = customAssets[tostring(4483362458)]
	Rayfield.Main.Search.Search.Image = customAssets[tostring(18458939117)]
	Rayfield.Main.Search.Shadow.Image = customAssets[tostring(5587865193)]
	Rayfield.Notifications.Template.Icon.Image = customAssets[tostring(77891951053543)]
	Rayfield.Notifications.Template.Shadow.Image = customAssets[tostring(3523728077)]
	Rayfield.Loading.Banner.Image = customAssets[tostring(111263549366178)]

end 

local minSize = Vector2.new(1024, 768)
local useMobileSizing

if Rayfield.AbsoluteSize.X < minSize.X and Rayfield.AbsoluteSize.Y < minSize.Y then
	useMobileSizing = true
end

local useMobilePrompt = false
if UserInputService.TouchEnabled then
	useMobilePrompt = true
end




local Main = Rayfield.Main
local MPrompt = Rayfield:FindFirstChild('Prompt')
local Topbar = Main.Topbar
local Elements = Main.Elements
local LoadingFrame = Main.LoadingFrame
local TabList = Main.TabList
local dragBar = Rayfield:FindFirstChild('Drag')
local dragInteract = dragBar and dragBar.Interact or nil
local dragBarCosmetic = dragBar and dragBar.Drag or nil

local dragOffset = 255
local dragOffsetMobile = 150

Rayfield.DisplayOrder = 100
LoadingFrame.Version.Text = Release


local Icons = useStudio and require(script.Parent.icons) or loadWithTimeout(RAYFIELD_RAW .. 'icons.lua')


local CFileName = nil
local CLegacyFileName = nil 
local CEnabled = false
local Minimised = false
local Hidden = false
local Debounce = false
local searchOpen = false
local Notifications = Rayfield.Notifications
local keybindConnections = {} 

local SelectedTheme = RayfieldLibrary.Theme.Default

local function ChangeTheme(Theme)
	if typeof(Theme) == 'string' then
		SelectedTheme = RayfieldLibrary.Theme[Theme]
	elseif typeof(Theme) == 'table' then
		SelectedTheme = Theme
	end

	Rayfield.Main.BackgroundColor3 = SelectedTheme.Background
	Rayfield.Main.Topbar.BackgroundColor3 = SelectedTheme.Topbar
	Rayfield.Main.Topbar.CornerRepair.BackgroundColor3 = SelectedTheme.Topbar
	Rayfield.Main.Shadow.Image.ImageColor3 = SelectedTheme.Shadow

	Rayfield.Main.Topbar.ChangeSize.ImageColor3 = SelectedTheme.TextColor
	Rayfield.Main.Topbar.Hide.ImageColor3 = SelectedTheme.TextColor
	Rayfield.Main.Topbar.Search.ImageColor3 = SelectedTheme.TextColor
	if Topbar:FindFirstChild('Settings') then
		Rayfield.Main.Topbar.Settings.ImageColor3 = SelectedTheme.TextColor
		Rayfield.Main.Topbar.Divider.BackgroundColor3 = SelectedTheme.ElementStroke
	end

	Main.Search.BackgroundColor3 = SelectedTheme.TextColor
	Main.Search.Shadow.ImageColor3 = SelectedTheme.TextColor
	Main.Search.Search.ImageColor3 = SelectedTheme.TextColor
	Main.Search.Input.PlaceholderColor3 = SelectedTheme.TextColor
	Main.Search.UIStroke.Color = SelectedTheme.SecondaryElementStroke

	if Main:FindFirstChild('Notice') then
		Main.Notice.BackgroundColor3 = SelectedTheme.Background
	end

	for _, text in ipairs(Rayfield:GetDescendants()) do
		if text.Parent.Parent ~= Notifications then
			if text:IsA('TextLabel') or text:IsA('TextBox') then text.TextColor3 = SelectedTheme.TextColor end
		end
	end

	for _, TabPage in ipairs(Elements:GetChildren()) do
		for _, Element in ipairs(TabPage:GetChildren()) do
			if Element.ClassName == "Frame" and Element.Name ~= "Placeholder" and Element.Name ~= "SectionSpacing" and Element.Name ~= "Divider" and Element.Name ~= "SectionTitle" and Element.Name ~= "SearchTitle-fsefsefesfsefesfesfThanks" then
				Element.BackgroundColor3 = SelectedTheme.ElementBackground
				Element.UIStroke.Color = SelectedTheme.ElementStroke
			end
		end
	end
end

local function getIcon(name : string): {id: number, imageRectSize: Vector2, imageRectOffset: Vector2}
	if not Icons then
		warn("Lucide Icons: Cannot use icons as icons library is not loaded")
		return
	end
	name = string.match(string.lower(name), "^%s*(.*)%s*$") :: string
	local sizedicons = Icons['48px']
	local r = sizedicons[name]
	if not r then
		error("Lucide Icons: Failed to find icon by the name of \"" .. name .. "\"", 2)
	end

	local rirs = r[2]
	local riro = r[3]

	if type(r[1]) ~= "number" or type(rirs) ~= "table" or type(riro) ~= "table" then
		error("Lucide Icons: Internal error: Invalid auto-generated asset entry")
	end

	local irs = Vector2.new(rirs[1], rirs[2])
	local iro = Vector2.new(riro[1], riro[2])

	local asset = {
		id = r[1],
		imageRectSize = irs,
		imageRectOffset = iro,
	}

	return asset
end
local function getAssetUri(id: any): string
	local assetUri = ""
	if type(id) == "number" then
		assetUri = "rbxassetid://" .. id
	elseif type(id) == "string" and not Icons then
		warn("Rayfield | Cannot use Lucide icons as icons library is not loaded")
	else
		warn("Rayfield | The icon argument must either be an icon ID (number) or a Lucide icon name (string)")
	end
	return assetUri
end

local function isCustomAsset(value)
	return type(value) == "string" and (string.find(value, "rbxasset://") == 1 or string.find(value, "rbxthumb://") == 1)
end

local function resolveIcon(icon)
	if not icon or icon == 0 then
		return "", nil, nil
	end

	if isCustomAsset(icon) then
		return icon, nil, nil
	end

	if secureMode then
		secureNotify("icon_blocked", "Secure Mode", "Element icons using asset IDs or Lucide names are blocked. Use getcustomasset() for icons to stay undetected.")
		return "", nil, nil
	end

	if typeof(icon) == "string" and Icons then
		local asset = getIcon(icon)
		return "rbxassetid://" .. asset.id, asset.imageRectOffset, asset.imageRectSize
	else
		return getAssetUri(icon), nil, nil
	end
end

local function makeDraggable(object, dragObject, enableTaptic, tapticOffset)
	local dragging = false
	local relative = nil

	local offset = Vector2.zero
	local screenGui = object:FindFirstAncestorWhichIsA("ScreenGui")
	if screenGui and screenGui.IgnoreGuiInset then
		offset += getService('GuiService'):GetGuiInset()
	end

	local function connectFunctions()
		if dragBar and enableTaptic then
			dragBar.MouseEnter:Connect(function()
				if not dragging and not Hidden then
					TweenService:Create(dragBarCosmetic, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 0.5, Size = UDim2.new(0, 120, 0, 4)}):Play()
				end
			end)

			dragBar.MouseLeave:Connect(function()
				if not dragging and not Hidden then
					TweenService:Create(dragBarCosmetic, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 0.7, Size = UDim2.new(0, 100, 0, 4)}):Play()
				end
			end)
		end
	end

	connectFunctions()

	dragObject.InputBegan:Connect(function(input, processed)
		if processed then return end

		local inputType = input.UserInputType.Name
		if inputType == "MouseButton1" or inputType == "Touch" then
			dragging = true

			relative = object.AbsolutePosition + object.AbsoluteSize * object.AnchorPoint - UserInputService:GetMouseLocation()
			if enableTaptic and not Hidden then
				TweenService:Create(dragBarCosmetic, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 110, 0, 4), BackgroundTransparency = 0}):Play()
			end
		end
	end)

	local inputEnded = UserInputService.InputEnded:Connect(function(input)
		if not dragging then return end

		local inputType = input.UserInputType.Name
		if inputType == "MouseButton1" or inputType == "Touch" then
			dragging = false

			if enableTaptic and not Hidden then
				TweenService:Create(dragBarCosmetic, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 100, 0, 4), BackgroundTransparency = 0.7}):Play()
			end
		end
	end)

	local renderStepped = RunService.RenderStepped:Connect(function()
		if dragging and not Hidden then
			local position = UserInputService:GetMouseLocation() + relative + offset
			if enableTaptic and tapticOffset then
				TweenService:Create(object, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(position.X, position.Y)}):Play()
				TweenService:Create(dragObject.Parent, TweenInfo.new(0.05, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(position.X, position.Y + ((useMobileSizing and tapticOffset[2]) or tapticOffset[1]))}):Play()
			else
				if dragBar and tapticOffset then
					dragBar.Position = UDim2.fromOffset(position.X, position.Y + ((useMobileSizing and tapticOffset[2]) or tapticOffset[1]))
				end
				object.Position = UDim2.fromOffset(position.X, position.Y)
			end
		end
	end)

	object.Destroying:Connect(function()
		if inputEnded then inputEnded:Disconnect() end
		if renderStepped then renderStepped:Disconnect() end
	end)
end


local function PackColor(Color)
	return {R = Color.R * 255, G = Color.G * 255, B = Color.B * 255}
end    

local function UnpackColor(Color)
	return Color3.fromRGB(Color.R, Color.G, Color.B)
end

local function LoadConfiguration(Configuration)
	local success, Data = pcall(function() return HttpService:JSONDecode(Configuration) end)
	local changed

	if not success then warn('Rayfield had an issue decoding the configuration file, please try delete the file and reopen Rayfield.') return end

	
	for FlagName, Flag in pairs(RayfieldLibrary.Flags) do
		local FlagValue = Data[FlagName]

		if (typeof(FlagValue) == 'boolean' and FlagValue == false) or FlagValue then
			task.spawn(function()
				if Flag.Type == "ColorPicker" then
					changed = true
					Flag:Set(UnpackColor(FlagValue))
				else
					if (Flag.CurrentValue or Flag.CurrentKeybind or Flag.CurrentOption or Flag.Color) ~= FlagValue then 
						changed = true
						Flag:Set(FlagValue) 	
					end
				end
			end)
		else
			warn("Rayfield | Unable to find '"..FlagName.. "' in the save file.")
			print("The error above may not be an issue if new elements have been added or not been set values.")
			
		end
	end

	return changed
end

local function SaveConfiguration()
	if not CEnabled or not globalLoaded then return end

	if debugX then
		print('Saving')
	end

	local Data = {}
	for i, v in pairs(RayfieldLibrary.Flags) do
		if v.Type == "ColorPicker" then
			Data[i] = PackColor(v.Color)
		else
			if typeof(v.CurrentValue) == 'boolean' then
				if v.CurrentValue == false then
					Data[i] = false
				else
					Data[i] = v.CurrentValue or v.CurrentKeybind or v.CurrentOption or v.Color
				end
			else
				Data[i] = v.CurrentValue or v.CurrentKeybind or v.CurrentOption or v.Color
			end
		end
	end

	if useStudio then
		if script.Parent:FindFirstChild('configuration') then script.Parent.configuration:Destroy() end

		local ScreenGui = Instance.new("ScreenGui")
		ScreenGui.Parent = script.Parent
		ScreenGui.Name = 'configuration'

		local TextBox = Instance.new("TextBox")
		TextBox.Parent = ScreenGui
		TextBox.Size = UDim2.new(0, 800, 0, 50)
		TextBox.AnchorPoint = Vector2.new(0.5, 0)
		TextBox.Position = UDim2.new(0.5, 0, 0, 30)
		TextBox.Text = HttpService:JSONEncode(Data)
		TextBox.ClearTextOnFocus = false
	end

	if debugX then
		warn(HttpService:JSONEncode(Data))
	end


	callSafely(writefile, ConfigurationFolder .. "/" .. CFileName .. ConfigurationExtension, tostring(HttpService:JSONEncode(Data)))
end

function RayfieldLibrary:Notify(data) 
	
	if rayfieldDestroyed then return end
	task.spawn(function()

		
		local newNotification = Notifications.Template:Clone()
		newNotification.Name = data.Title or 'No Title Provided'
		newNotification.Parent = Notifications
		newNotification.LayoutOrder = #Notifications:GetChildren()
		newNotification.Visible = false

		
		newNotification.Title.Text = data.Title or "Unknown Title"
		newNotification.Description.Text = data.Content or "Unknown Content"

		if data.Image then
			local img, rectOffset, rectSize = resolveIcon(data.Image)
			newNotification.Icon.Image = img
			if rectOffset then newNotification.Icon.ImageRectOffset = rectOffset end
			if rectSize then newNotification.Icon.ImageRectSize = rectSize end
		else
			newNotification.Icon.Image = ""
		end

		

		newNotification.Title.TextColor3 = SelectedTheme.TextColor
		newNotification.Description.TextColor3 = SelectedTheme.TextColor
		newNotification.BackgroundColor3 = SelectedTheme.Background
		newNotification.UIStroke.Color = SelectedTheme.TextColor
		newNotification.Icon.ImageColor3 = SelectedTheme.TextColor

		newNotification.BackgroundTransparency = 1
		newNotification.Title.TextTransparency = 1
		newNotification.Description.TextTransparency = 1
		newNotification.UIStroke.Transparency = 1
		newNotification.Shadow.ImageTransparency = 1
		newNotification.Size = UDim2.new(1, 0, 0, 800)
		newNotification.Icon.ImageTransparency = 1
		newNotification.Icon.BackgroundTransparency = 1

		task.wait()

		newNotification.Visible = true

		if data.Actions then
			warn('Rayfield | Not seeing your actions in notifications?')
			print("Notification Actions are being sunset for now, keep up to date on when they're back in the discord. (sirius.menu/discord)")
		end

		
		local bounds = {newNotification.Title.TextBounds.Y, newNotification.Description.TextBounds.Y}
		newNotification.Size = UDim2.new(1, -60, 0, -Notifications:FindFirstChild("UIListLayout").Padding.Offset)

		newNotification.Icon.Size = UDim2.new(0, 32, 0, 32)
		newNotification.Icon.Position = UDim2.new(0, 20, 0.5, 0)

		TweenService:Create(newNotification, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, 0, 0, math.max(bounds[1] + bounds[2] + 31, 60))}):Play()

		task.wait(0.15)
		TweenService:Create(newNotification, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0.45}):Play()
		TweenService:Create(newNotification.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()

		task.wait(0.05)

		TweenService:Create(newNotification.Icon, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ImageTransparency = 0}):Play()

		task.wait(0.05)
		TweenService:Create(newNotification.Description, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 0.35}):Play()
		TweenService:Create(newNotification.UIStroke, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {Transparency = 0.95}):Play()
		TweenService:Create(newNotification.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ImageTransparency = 0.82}):Play()

		local waitDuration = math.min(math.max((#newNotification.Description.Text * 0.1) + 2.5, 3), 10)
		task.wait(data.Duration or waitDuration)

		newNotification.Icon.Visible = false
		TweenService:Create(newNotification, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
		TweenService:Create(newNotification.UIStroke, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
		TweenService:Create(newNotification.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ImageTransparency = 1}):Play()
		TweenService:Create(newNotification.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
		TweenService:Create(newNotification.Description, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()

		TweenService:Create(newNotification, TweenInfo.new(1, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, -90, 0, 0)}):Play()

		task.wait(1)

		TweenService:Create(newNotification, TweenInfo.new(1, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, -90, 0, -Notifications:FindFirstChild("UIListLayout").Padding.Offset)}):Play()

		newNotification.Visible = false
		newNotification:Destroy()
	end)
end

local function openSearch()
	searchOpen = true

	Main.Search.BackgroundTransparency = 1
	Main.Search.Shadow.ImageTransparency = 1
	Main.Search.Input.TextTransparency = 1
	Main.Search.Search.ImageTransparency = 1
	Main.Search.UIStroke.Transparency = 1
	Main.Search.Size = UDim2.new(1, 0, 0, 80)
	Main.Search.Position = UDim2.new(0.5, 0, 0, 70)

	Main.Search.Input.Interactable = true

	Main.Search.Visible = true

	for _, tabbtn in ipairs(TabList:GetChildren()) do
		if tabbtn.ClassName == "Frame" and tabbtn.Name ~= "Placeholder" then
			tabbtn.Interact.Visible = false
			TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
			TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
			TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ImageTransparency = 1}):Play()
			TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
		end
	end

	Main.Search.Input:CaptureFocus()
	TweenService:Create(Main.Search.Shadow, TweenInfo.new(0.05, Enum.EasingStyle.Quint), {ImageTransparency = 0.95}):Play()
	TweenService:Create(Main.Search, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Position = UDim2.new(0.5, 0, 0, 57), BackgroundTransparency = 0.9}):Play()
	TweenService:Create(Main.Search.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 0.8}):Play()
	TweenService:Create(Main.Search.Input, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 0.2}):Play()
	TweenService:Create(Main.Search.Search, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ImageTransparency = 0.5}):Play()
	TweenService:Create(Main.Search, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, -35, 0, 35)}):Play()
end

local function closeSearch()
	searchOpen = false

	TweenService:Create(Main.Search, TweenInfo.new(0.35, Enum.EasingStyle.Quint), {BackgroundTransparency = 1, Size = UDim2.new(1, -55, 0, 30)}):Play()
	TweenService:Create(Main.Search.Search, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
	TweenService:Create(Main.Search.Shadow, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
	TweenService:Create(Main.Search.UIStroke, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
	TweenService:Create(Main.Search.Input, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()

	for _, tabbtn in ipairs(TabList:GetChildren()) do
		if tabbtn.ClassName == "Frame" and tabbtn.Name ~= "Placeholder" then
			tabbtn.Interact.Visible = true
			if tostring(Elements.UIPageLayout.CurrentPage) == tabbtn.Title.Text then
				TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
				TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ImageTransparency = 0}):Play()
				TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
				TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
			else
				TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0.7}):Play()
				TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ImageTransparency = 0.2}):Play()
				TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 0.2}):Play()
				TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 0.5}):Play()
			end
		end
	end

	Main.Search.Input.Text = ''
	Main.Search.Input.Interactable = false
end


local function setElementsVisible(show)
	for _, tab in ipairs(Elements:GetChildren()) do
		if tab.Name ~= "Template" and tab.ClassName == "ScrollingFrame" and tab.Name ~= "Placeholder" then
			for _, element in ipairs(tab:GetChildren()) do
				if element.ClassName == "Frame" then
					if element.Name ~= "SectionSpacing" and element.Name ~= "Placeholder" then
						if element.Name == "SectionTitle" or element.Name == 'SearchTitle-fsefsefesfsefesfesfThanks' then
							TweenService:Create(element.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = show and 0.4 or 1}):Play()
						elseif element.Name == 'Divider' then
							TweenService:Create(element.Divider, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = show and 0.85 or 1}):Play()
						else
							local bgTarget = element:GetAttribute("BackgroundTransparencyTarget") or 0
							local strokeTarget = element:GetAttribute("UIStrokeTransparencyTarget") or 0
							local titleTarget = element:GetAttribute("TitleTextTransparencyTarget") or 0
							TweenService:Create(element, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = show and bgTarget or 1}):Play()
							TweenService:Create(element.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = show and strokeTarget or 1}):Play()
							TweenService:Create(element.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = show and titleTarget or 1}):Play()
						end
						for _, child in ipairs(element:GetChildren()) do
							if child.ClassName == "Frame" or child.ClassName == "TextLabel" or child.ClassName == "TextBox" or child.ClassName == "ImageButton" or child.ClassName == "ImageLabel" then
								child.Visible = show
							end
						end
					end
				end
			end
		end
	end
end


local function setTabButtonsVisible(show)
	for _, tabbtn in ipairs(TabList:GetChildren()) do
		if tabbtn.ClassName == "Frame" and tabbtn.Name ~= "Placeholder" then
			if show then
				if tostring(Elements.UIPageLayout.CurrentPage) == tabbtn.Title.Text then
					TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
					TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ImageTransparency = 0}):Play()
					TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
					TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
				else
					TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0.7}):Play()
					TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ImageTransparency = 0.2}):Play()
					TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 0.2}):Play()
					TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 0.5}):Play()
				end
			else
				TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
				TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
				TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ImageTransparency = 1}):Play()
				TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
			end
		end
	end
end

local function Hide(notify: boolean?)
	siaCall("window", "minimise")
	if MPrompt then
		MPrompt.Title.TextColor3 = Color3.fromRGB(255, 255, 255)
		MPrompt.Position = UDim2.new(0.5, 0, 0, -50)
		MPrompt.Size = UDim2.new(0, 40, 0, 10)
		MPrompt.BackgroundTransparency = 1
		MPrompt.Title.TextTransparency = 1
		MPrompt.Visible = true
	end

	task.spawn(closeSearch)

	Debounce = true
	if notify then
		if useMobilePrompt then 
			RayfieldLibrary:Notify({Title = "Interface Hidden", Content = "The interface has been hidden, you can unhide the interface by tapping 'Show'.", Duration = 7, Image = 4400697855})
		else
			RayfieldLibrary:Notify({Title = "Interface Hidden", Content = "The interface has been hidden, you can unhide the interface by tapping " .. tostring(getSetting("General", "rayfieldOpen")) .. ".", Duration = 7, Image = 4400697855})
		end
	end

	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 470, 0, 0)}):Play()
	TweenService:Create(Main.Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 470, 0, 45)}):Play()
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Main.Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Main.Topbar.Divider, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Main.Topbar.CornerRepair, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Main.Topbar.Title, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {ImageTransparency = 1}):Play()
	TweenService:Create(Topbar.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
	if dragBarCosmetic then
		TweenService:Create(dragBarCosmetic, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
	end

	if useMobilePrompt and MPrompt then
		TweenService:Create(MPrompt, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 120, 0, 30), Position = UDim2.new(0.5, 0, 0, 20), BackgroundTransparency = 0.3}):Play()
		TweenService:Create(MPrompt.Title, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 0.3}):Play()
	end

	for _, TopbarButton in ipairs(Topbar:GetChildren()) do
		if TopbarButton.ClassName == "ImageButton" then
			TweenService:Create(TopbarButton, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {ImageTransparency = 1}):Play()
		end
	end

	setTabButtonsVisible(false)

	if dragInteract then dragInteract.Visible = false end

	setElementsVisible(false)

	task.wait(0.5)
	Main.Visible = false
	Debounce = false
end

local function Maximise()
	siaCall("window", "restore")
	Debounce = true
	Topbar.ChangeSize.Image = customAssets[tostring(10137941941)]

	TweenService:Create(Topbar.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {ImageTransparency = 0.6}):Play()
	TweenService:Create(Topbar.CornerRepair, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Topbar.Divider, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
	TweenService:Create(dragBarCosmetic, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 0.7}):Play()
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = useMobileSizing and UDim2.new(0, 500, 0, 275) or UDim2.new(0, 500, 0, 475)}):Play()
	TweenService:Create(Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 500, 0, 45)}):Play()
	TabList.Visible = true
	task.wait(0.2)

	Elements.Visible = true

	setElementsVisible(true)

	task.wait(0.1)

	setTabButtonsVisible(true)

	task.wait(0.5)
	Debounce = false
end


local function Unhide()
	siaCall("window", "restore")
	Debounce = true
	Main.Position = UDim2.new(0.5, 0, 0.5, 0)
	Main.Visible = true
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = useMobileSizing and UDim2.new(0, 500, 0, 275) or UDim2.new(0, 500, 0, 475)}):Play()
	TweenService:Create(Main.Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 500, 0, 45)}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0.6}):Play()
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main.Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main.Topbar.Divider, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main.Topbar.CornerRepair, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main.Topbar.Title, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()

	if MPrompt then
		TweenService:Create(MPrompt, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 40, 0, 10), Position = UDim2.new(0.5, 0, 0, -50), BackgroundTransparency = 1}):Play()
		TweenService:Create(MPrompt.Title, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()

		task.spawn(function()
			task.wait(0.5)
			MPrompt.Visible = false
		end)
	end

	if Minimised then
		task.spawn(Maximise)
	end

	dragBar.Position = useMobileSizing and UDim2.new(0.5, 0, 0.5, dragOffsetMobile) or UDim2.new(0.5, 0, 0.5, dragOffset)

	dragInteract.Visible = true

	for _, TopbarButton in ipairs(Topbar:GetChildren()) do
		if TopbarButton.ClassName == "ImageButton" then
			if TopbarButton.Name == 'Icon' then
				TweenService:Create(TopbarButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0}):Play()
			else
				TweenService:Create(TopbarButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0.8}):Play()
			end

		end
	end

	setTabButtonsVisible(true)

	setElementsVisible(true)

	TweenService:Create(dragBarCosmetic, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 0.5}):Play()

	task.wait(0.5)
	Minimised = false
	Debounce = false
end

local function Minimise()
	siaCall("window", "minimise")
	Debounce = true
	Topbar.ChangeSize.Image = customAssets[tostring(11036884234)]

	Topbar.UIStroke.Color = SelectedTheme.ElementStroke

	task.spawn(closeSearch)

	setTabButtonsVisible(false)

	setElementsVisible(false)

	TweenService:Create(dragBarCosmetic, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Topbar.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {ImageTransparency = 1}):Play()
	TweenService:Create(Topbar.CornerRepair, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Topbar.Divider, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 495, 0, 45)}):Play()
	TweenService:Create(Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 495, 0, 45)}):Play()

	task.wait(0.3)

	Elements.Visible = false
	TabList.Visible = false

	task.wait(0.2)
	Debounce = false
end

local function saveSettings() 
	local encoded
	local success, err = pcall(function()
		encoded = HttpService:JSONEncode(settingsTable)
	end)

	if success then
		if useStudio then
			if script.Parent['get.val'] then
				script.Parent['get.val'].Value = encoded
			end
		end
		callSafely(writefile, RayfieldFolder..'/settings'..ConfigurationExtension, encoded)
	end
end

local function updateSetting(category: string, setting: string, value: any)
	if not settingsInitialized then
		return
	end
	settingsTable[category][setting].Value = value
	overriddenSettings[category .. "." .. setting] = nil 
	saveSettings()

	
	if category == "System" and setting == "usageAnalytics" and not value and reporter and reporter.disable then
		pcall(reporter.disable, reporter)
	end
	if category == "System" and setting == "usageAnalytics" then
		if value then
			if siaScript then siaStart(siaScript) end
		else
			siaStop()
		end
	end
end

local function createSettings(window)
	if not (writefile and isfile and readfile and isfolder and makefolder) and not useStudio then
		if Topbar['Settings'] then Topbar.Settings.Visible = false end
		Topbar['Search'].Position = UDim2.new(1, -75, 0.5, 0)
		warn('Can\'t create settings as no file-saving functionality is available.')
		return
	end

	local newTab = window:CreateTab('Rayfield Settings', 0, true)

	if TabList['Rayfield Settings'] then
		TabList['Rayfield Settings'].LayoutOrder = 1000
	end

	if Elements['Rayfield Settings'] then
		Elements['Rayfield Settings'].LayoutOrder = 1000
	end

	
	for categoryName, settingCategory in pairs(settingsTable) do
		newTab:CreateSection(categoryName)

		for settingName, setting in pairs(settingCategory) do
			if setting.Type == 'input' then
				setting.Element = newTab:CreateInput({
					Name = setting.Name,
					CurrentValue = setting.Value,
					PlaceholderText = setting.Placeholder,
					Ext = true,
					RemoveTextAfterFocusLost = setting.ClearOnFocus,
					Callback = function(Value)
						updateSetting(categoryName, settingName, Value)
					end,
				})
			elseif setting.Type == 'toggle' then
				setting.Element = newTab:CreateToggle({
					Name = setting.Name,
					CurrentValue = setting.Value,
					Ext = true,
					Callback = function(Value)
						updateSetting(categoryName, settingName, Value)
					end,
				})
				if setting.Description then
					newTab:CreateLabel(setting.Description)
				end
			elseif setting.Type == 'bind' then
				setting.Element = newTab:CreateKeybind({
					Name = setting.Name,
					CurrentKeybind = setting.Value,
					HoldToInteract = false,
					Ext = true,
					CallOnChange = true,
					Callback = function(Value)
						updateSetting(categoryName, settingName, Value)
					end,
				})
			end
		end
	end

	settingsCreated = true
	loadSettings()
	saveSettings()
end

local function fadeOutKeyUI(KeyMain)
	TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
	TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 467, 0, 175)}):Play()
	TweenService:Create(KeyMain.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {ImageTransparency = 1}):Play()
	TweenService:Create(KeyMain.Title, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
	TweenService:Create(KeyMain.Subtitle, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
	TweenService:Create(KeyMain.KeyNote, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
	TweenService:Create(KeyMain.Input, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
	TweenService:Create(KeyMain.Input.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
	TweenService:Create(KeyMain.Input.InputBox, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
	TweenService:Create(KeyMain.NoteTitle, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
	TweenService:Create(KeyMain.NoteMessage, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
	TweenService:Create(KeyMain.Hide, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {ImageTransparency = 1}):Play()
end

function RayfieldLibrary:CreateWindow(Settings)
	if Rayfield:FindFirstChild('Loading') then
		if getgenv and not getgenv().rayfieldCached then
			Rayfield.Enabled = true
			Rayfield.Loading.Visible = true

			task.wait(1.4)
			Rayfield.Loading.Visible = false
		end
	end

	if getgenv then getgenv().rayfieldCached = true end

	if not correctBuild and not Settings.DisableBuildWarnings then
		task.delay(3, 
			function() 
				RayfieldLibrary:Notify({Title = 'Build Mismatch', Content = 'Rayfield may encounter issues as you are running an incompatible interface version ('.. ((Rayfield:FindFirstChild('Build') and Rayfield.Build.Value) or 'No Build') ..').\n\nThis version of Rayfield is intended for interface build '..InterfaceBuild..'.\n\nTry rejoining and then run the script twice.', Image = 4335487866, Duration = 15})		
			end)
	end

	if Settings.ToggleUIKeybind then 
		local keybind = Settings.ToggleUIKeybind
		if type(keybind) == "string" then
			keybind = string.upper(keybind)
			assert(pcall(function()
				return Enum.KeyCode[keybind]
			end), "ToggleUIKeybind must be a valid KeyCode")
			overrideSetting("General", "rayfieldOpen", keybind)
		elseif typeof(keybind) == "EnumItem" then
			assert(keybind.EnumType == Enum.KeyCode, "ToggleUIKeybind must be a KeyCode enum")
			overrideSetting("General", "rayfieldOpen", keybind.Name)
		else
			error("ToggleUIKeybind must be a string or KeyCode enum")
		end
	end

	ensureFolder(RayfieldFolder)
	pcall(siaStart, {
		name = Settings.Name, id = Settings.ScriptID, token = Settings.VerificationToken,
		theme = if type(Settings.Theme) == "string" then Settings.Theme elseif Settings.Theme then "Custom" else "Default",
	})

	local Passthrough = false
	Topbar.Title.Text = Settings.Name

	Main.Size = UDim2.new(0, 420, 0, 100)
	Main.Visible = true
	Main.BackgroundTransparency = 1
	if Main:FindFirstChild('Notice') then Main.Notice.Visible = false end
	Main.Shadow.Image.ImageTransparency = 1

	LoadingFrame.Title.TextTransparency = 1
	LoadingFrame.Subtitle.TextTransparency = 1

	if Settings.ShowText then
		MPrompt.Title.Text = 'Show '..Settings.ShowText
	end

	LoadingFrame.Version.TextTransparency = 1
	LoadingFrame.Title.Text = Settings.LoadingTitle or "Rayfield"
	LoadingFrame.Subtitle.Text = Settings.LoadingSubtitle or "Interface Suite"

	if Settings.LoadingTitle ~= "Rayfield Interface Suite" then
		LoadingFrame.Version.Text = "Rayfield UI"
	end

	if Settings.Icon and Settings.Icon ~= 0 and Topbar:FindFirstChild('Icon') then
		Topbar.Icon.Visible = true
		Topbar.Title.Position = UDim2.new(0, 47, 0.5, 0)

		if Settings.Icon then
			local img, rectOffset, rectSize = resolveIcon(Settings.Icon)
			Topbar.Icon.Image = img
			if rectOffset then Topbar.Icon.ImageRectOffset = rectOffset end
			if rectSize then Topbar.Icon.ImageRectSize = rectSize end
		else
			Topbar.Icon.Image = ""
		end
	end

	if dragBar then
		dragBar.Visible = false
		dragBarCosmetic.BackgroundTransparency = 1
		dragBar.Visible = true
	end

	if Settings.Theme then
		local success, result = pcall(ChangeTheme, Settings.Theme)
		if not success then
			local success, result2 = pcall(ChangeTheme, 'Default')
			if not success then
				warn('CRITICAL ERROR - NO DEFAULT THEME')
				print(result2)
			end
			warn('issue rendering theme. no theme on file')
			print(result)
		end
	end

	Topbar.Visible = false
	Elements.Visible = false
	LoadingFrame.Visible = true

	if not Settings.DisableRayfieldPrompts then
		task.spawn(function()
			while not rayfieldDestroyed do
				task.wait(math.random(180, 600))
				if rayfieldDestroyed then break end
				RayfieldLibrary:Notify({
					Title = "Rayfield Interface",
					Content = "Enjoying this UI library? Find it at sirius.menu/discord",
					Duration = 7,
					Image = 4370033185,
				})
			end
		end)
	end

	pcall(function()
		
		
		
		CLegacyFileName = nil
		if not Settings.ConfigurationSaving.FileName then
			local placeName = tostring(game.PlaceId)
			
			
			local hubName = string.gsub(sanitizeFileName(Settings.Name or ""), '[:<>"|?*]', "")
			hubName = string.match(hubName, "^%s*(.-)[%s%.]*$") or ""
			if hubName ~= "" then
				Settings.ConfigurationSaving.FileName = hubName .. "-" .. placeName
				CLegacyFileName = placeName
			else
				Settings.ConfigurationSaving.FileName = placeName
			end
		end

		if Settings.ConfigurationSaving.Enabled == nil then
			Settings.ConfigurationSaving.Enabled = false
		end

		CFileName = sanitizeFileName(Settings.ConfigurationSaving.FileName)
		if CFileName == "" then
			CFileName = tostring(game.PlaceId)
		end
		if Settings.ConfigurationSaving.FolderName then
			local folderName = sanitizeFolderName(Settings.ConfigurationSaving.FolderName)
			if folderName ~= "" then
				ConfigurationFolder = folderName
			end
		end
		CEnabled = Settings.ConfigurationSaving.Enabled

		if Settings.ConfigurationSaving.Enabled then
			ensureFolder(ConfigurationFolder)
		end
	end)


	makeDraggable(Main, Topbar, false, {dragOffset, dragOffsetMobile})
	if dragBar then dragBar.Position = useMobileSizing and UDim2.new(0.5, 0, 0.5, dragOffsetMobile) or UDim2.new(0.5, 0, 0.5, dragOffset) makeDraggable(Main, dragInteract, true, {dragOffset, dragOffsetMobile}) end

	for _, TabButton in ipairs(TabList:GetChildren()) do
		if TabButton.ClassName == "Frame" and TabButton.Name ~= "Placeholder" then
			TabButton.BackgroundTransparency = 1
			TabButton.Title.TextTransparency = 1
			TabButton.Image.ImageTransparency = 1
			TabButton.UIStroke.Transparency = 1
		end
	end

	if Settings.Discord and Settings.Discord.Enabled and not useStudio and not secureMode then
		ensureFolder(RayfieldFolder.."/Discord Invites")
		local inviteFile = RayfieldFolder.."/Discord Invites".."/"..sanitizeFileName(Settings.Discord.Invite)..ConfigurationExtension

		if not callSafely(isfile, inviteFile) then
			if requestFunc then
				pcall(function()
					requestFunc({
						Url = 'http://127.0.0.1:6463/rpc?v=1',
						Method = 'POST',
						Headers = {
							['Content-Type'] = 'application/json',
							Origin = 'https://discord.com'
						},
						Body = HttpService:JSONEncode({
							cmd = 'INVITE_BROWSER',
							nonce = HttpService:GenerateGUID(false),
							args = {code = Settings.Discord.Invite}
						})
					})
				end)
			end

			if Settings.Discord.RememberJoins then 
				callSafely(writefile, inviteFile,"Rayfield RememberJoins is true for this invite, this invite will not ask you to join again")
			end
		end
	end

	if (Settings.KeySystem) then
		if not Settings.KeySettings then
			Passthrough = true
			return
		end

		ensureFolder(RayfieldFolder.."/Key System")

		if typeof(Settings.KeySettings.Key) == "string" then Settings.KeySettings.Key = {Settings.KeySettings.Key} end

		if Settings.KeySettings.GrabKeyFromSite then
			for i, Key in ipairs(Settings.KeySettings.Key) do
				local Success, Response = pcall(function()
					Settings.KeySettings.Key[i] = tostring(game:HttpGet(Key):gsub("[\n\r]", " "))
					Settings.KeySettings.Key[i] = string.gsub(Settings.KeySettings.Key[i], " ", "")
				end)
				if not Success then
					print("Rayfield | "..Key.." Error " ..tostring(Response))
					warn('Check docs.sirius.menu for help with Rayfield specific development.')
				end
			end
		end

		if not Settings.KeySettings.FileName then
			Settings.KeySettings.FileName = "No file name specified"
		end
		local keyFileName = sanitizeFileName(Settings.KeySettings.FileName)
		if keyFileName == "" then
			keyFileName = "No file name specified"
		end
		local keyFile = RayfieldFolder.."/Key System".."/"..keyFileName..ConfigurationExtension

		if callSafely(isfile, keyFile) then
			for _, MKey in ipairs(Settings.KeySettings.Key) do
				local savedKeys = callSafely(readfile, keyFile)
				if savedKeys and string.find(savedKeys, tostring(MKey), 1, true) then
					Passthrough = true
				end
			end
		end

		if not Passthrough and secureMode then
			warn("Rayfield | Secure Mode: Key system requires a valid saved key. The key UI cannot be shown as it requires loading detectable assets.")
			Rayfield.Enabled = false
			return RayfieldLibrary
		end

		if not Passthrough then
			siaCall("keyScreen", "shown")
			local AttemptsRemaining = Settings.KeySettings.MaxAttempts or 5
			Rayfield.Enabled = false
			local KeyUI = useStudio and script.Parent:FindFirstChild('Key') or game:GetObjects("rbxassetid://11380036235")[1]

			KeyUI.Enabled = true

			if gethui then
				KeyUI.Parent = gethui()
			elseif syn and syn.protect_gui then 
				syn.protect_gui(KeyUI)
				KeyUI.Parent = CoreGui
			elseif not useStudio and CoreGui:FindFirstChild("RobloxGui") then
				KeyUI.Parent = CoreGui:FindFirstChild("RobloxGui")
			elseif not useStudio then
				KeyUI.Parent = CoreGui
			end

			if gethui then
				for _, Interface in ipairs(gethui():GetChildren()) do
					if Interface.Name == KeyUI.Name and Interface ~= KeyUI then
						Interface.Enabled = false
						Interface.Name = "KeyUI-Old"
					end
				end
			elseif not useStudio then
				for _, Interface in ipairs(CoreGui:GetChildren()) do
					if Interface.Name == KeyUI.Name and Interface ~= KeyUI then
						Interface.Enabled = false
						Interface.Name = "KeyUI-Old"
					end
				end
			end

			local KeyMain = KeyUI.Main
			KeyMain.Title.Text = Settings.KeySettings.Title or Settings.Name
			KeyMain.Subtitle.Text = Settings.KeySettings.Subtitle or "Key System"
			KeyMain.NoteMessage.Text = Settings.KeySettings.Note or "No instructions"

			KeyMain.Size = UDim2.new(0, 467, 0, 175)
			KeyMain.BackgroundTransparency = 1
			KeyMain.Shadow.Image.ImageTransparency = 1
			KeyMain.Title.TextTransparency = 1
			KeyMain.Subtitle.TextTransparency = 1
			KeyMain.KeyNote.TextTransparency = 1
			KeyMain.Input.BackgroundTransparency = 1
			KeyMain.Input.UIStroke.Transparency = 1
			KeyMain.Input.InputBox.TextTransparency = 1
			KeyMain.NoteTitle.TextTransparency = 1
			KeyMain.NoteMessage.TextTransparency = 1
			KeyMain.Hide.ImageTransparency = 1

			TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 500, 0, 187)}):Play()
			TweenService:Create(KeyMain.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {ImageTransparency = 0.5}):Play()
			task.wait(0.05)
			TweenService:Create(KeyMain.Title, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
			TweenService:Create(KeyMain.Subtitle, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
			task.wait(0.05)
			TweenService:Create(KeyMain.KeyNote, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
			TweenService:Create(KeyMain.Input, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(KeyMain.Input.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
			TweenService:Create(KeyMain.Input.InputBox, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
			task.wait(0.05)
			TweenService:Create(KeyMain.NoteTitle, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
			TweenService:Create(KeyMain.NoteMessage, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
			task.wait(0.15)
			TweenService:Create(KeyMain.Hide, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {ImageTransparency = 0.3}):Play()


			KeyUI.Main.Input.InputBox.FocusLost:Connect(function()
				if #KeyUI.Main.Input.InputBox.Text == 0 then return end
				local KeyFound = false
				local FoundKey = ''
				for _, MKey in ipairs(Settings.KeySettings.Key) do
					
					
					
					


					
					if KeyMain.Input.InputBox.Text == MKey then
						KeyFound = true
						FoundKey = MKey
					end
				end
				siaCall("keyScreen", "attempt")
				if KeyFound then
					siaCall("keyScreen", "accepted")
					fadeOutKeyUI(KeyMain)
					task.wait(0.51)
					Passthrough = true
					KeyMain.Visible = false
					if Settings.KeySettings.SaveKey then
						callSafely(writefile, keyFile, FoundKey)
						RayfieldLibrary:Notify({Title = "Key System", Content = "The key for this script has been saved successfully.", Image = 3605522284})
					end
				else
					if AttemptsRemaining == 0 then
						fadeOutKeyUI(KeyMain)
						task.wait(0.45)
						Players.LocalPlayer:Kick("No Attempts Remaining")
						game:Shutdown()
					end
					KeyMain.Input.InputBox.Text = ""
					AttemptsRemaining = AttemptsRemaining - 1
					TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 467, 0, 175)}):Play()
					TweenService:Create(KeyMain, TweenInfo.new(0.4, Enum.EasingStyle.Elastic), {Position = UDim2.new(0.495,0,0.5,0)}):Play()
					task.wait(0.1)
					TweenService:Create(KeyMain, TweenInfo.new(0.4, Enum.EasingStyle.Elastic), {Position = UDim2.new(0.505,0,0.5,0)}):Play()
					task.wait(0.1)
					TweenService:Create(KeyMain, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {Position = UDim2.new(0.5,0,0.5,0)}):Play()
					TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 500, 0, 187)}):Play()
				end
			end)

			KeyMain.Hide.MouseButton1Click:Connect(function()
				fadeOutKeyUI(KeyMain)
				task.wait(0.51)
				Passthrough = true
				RayfieldLibrary:Destroy()
				KeyUI:Destroy()
			end)
		else
			Passthrough = true
		end
	end
	if Settings.KeySystem then
		repeat task.wait() until Passthrough
		if rayfieldDestroyed then return end
	end
	siaCall("window", "open")

	Notifications.Template.Visible = false
	Notifications.Visible = true
	Rayfield.Enabled = true

	task.wait(0.5)
	TweenService:Create(Main, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0.6}):Play()
	task.wait(0.1)
	TweenService:Create(LoadingFrame.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
	task.wait(0.05)
	TweenService:Create(LoadingFrame.Subtitle, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
	task.wait(0.05)
	TweenService:Create(LoadingFrame.Version, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()


	Elements.Template.LayoutOrder = 100000
	Elements.Template.Visible = false

	Elements.UIPageLayout.FillDirection = Enum.FillDirection.Horizontal
	Elements.UIPageLayout.ScrollWheelInputEnabled = false
	Elements.UIPageLayout.GamepadInputEnabled = false
	Elements.UIPageLayout.TouchInputEnabled = false
	TabList.Template.Visible = false

	
	local FirstTab = false
	local Window = {}
	local siaTabCount = 0
	function Window:CreateTab(Name, Image, Ext)
		local siaTab = nil
		if not Ext then
			siaTabCount += 1
			siaTab = siaTabCount
			siaCall("tabName", siaTab, Name)
		end
		local SDone = false
		local TabButton = TabList.Template:Clone()
		TabButton.Name = Name
		TabButton.Title.Text = Name
		TabButton.Parent = TabList
		TabButton.Title.TextWrapped = false
		TabButton.Size = UDim2.new(0, TabButton.Title.TextBounds.X + 30, 0, 30)

		if Image and Image ~= 0 then
			local img, rectOffset, rectSize = resolveIcon(Image)
			TabButton.Image.Image = img
			if rectOffset then TabButton.Image.ImageRectOffset = rectOffset end
			if rectSize then TabButton.Image.ImageRectSize = rectSize end

			TabButton.Title.AnchorPoint = Vector2.new(0, 0.5)
			TabButton.Title.Position = UDim2.new(0, 37, 0.5, 0)
			TabButton.Image.Visible = true
			TabButton.Title.TextXAlignment = Enum.TextXAlignment.Left
			TabButton.Size = UDim2.new(0, TabButton.Title.TextBounds.X + 52, 0, 30)
		end



		TabButton.BackgroundTransparency = 1
		TabButton.Title.TextTransparency = 1
		TabButton.Image.ImageTransparency = 1
		TabButton.UIStroke.Transparency = 1

		TabButton.Visible = not Ext or false

		
		local TabPage = Elements.Template:Clone()
		TabPage.Name = Name
		TabPage.Visible = true

		TabPage.LayoutOrder = Ext and 10000 or #Elements:GetChildren()

		for _, TemplateElement in ipairs(TabPage:GetChildren()) do
			if TemplateElement.ClassName == "Frame" and TemplateElement.Name ~= "Placeholder" then
				TemplateElement:Destroy()
			end
		end

		TabPage.Parent = Elements
		if not FirstTab and not Ext then
			Elements.UIPageLayout.Animated = false
			Elements.UIPageLayout:JumpTo(TabPage)
			Elements.UIPageLayout.Animated = true
		end

		TabButton.UIStroke.Color = SelectedTheme.TabStroke

		if Elements.UIPageLayout.CurrentPage == TabPage then
			TabButton.BackgroundColor3 = SelectedTheme.TabBackgroundSelected
			TabButton.Image.ImageColor3 = SelectedTheme.SelectedTabTextColor
			TabButton.Title.TextColor3 = SelectedTheme.SelectedTabTextColor
		else
			TabButton.BackgroundColor3 = SelectedTheme.TabBackground
			TabButton.Image.ImageColor3 = SelectedTheme.TabTextColor
			TabButton.Title.TextColor3 = SelectedTheme.TabTextColor
		end


		
		task.wait(0.1)
		if FirstTab or Ext then
			TabButton.BackgroundColor3 = SelectedTheme.TabBackground
			TabButton.Image.ImageColor3 = SelectedTheme.TabTextColor
			TabButton.Title.TextColor3 = SelectedTheme.TabTextColor
			TweenService:Create(TabButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0.7}):Play()
			TweenService:Create(TabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0.2}):Play()
			TweenService:Create(TabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0.2}):Play()
			TweenService:Create(TabButton.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 0.5}):Play()
		elseif not Ext then
			FirstTab = Name
			siaCurrentTab = siaTab
			TabButton.BackgroundColor3 = SelectedTheme.TabBackgroundSelected
			TabButton.Image.ImageColor3 = SelectedTheme.SelectedTabTextColor
			TabButton.Title.TextColor3 = SelectedTheme.SelectedTabTextColor
			TweenService:Create(TabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0}):Play()
			TweenService:Create(TabButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(TabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
		end


		TabButton.Interact.MouseButton1Click:Connect(function()
			if Minimised then return end
			if siaTab and siaCurrentTab ~= siaTab then
				siaCurrentTab = siaTab
				siaCall("tab", siaTab)
			end
			TweenService:Create(TabButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(TabButton.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
			TweenService:Create(TabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
			TweenService:Create(TabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0}):Play()
			TweenService:Create(TabButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.TabBackgroundSelected}):Play()
			TweenService:Create(TabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextColor3 = SelectedTheme.SelectedTabTextColor}):Play()
			TweenService:Create(TabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageColor3 = SelectedTheme.SelectedTabTextColor}):Play()

			for _, OtherTabButton in ipairs(TabList:GetChildren()) do
				if OtherTabButton.Name ~= "Template" and OtherTabButton.ClassName == "Frame" and OtherTabButton ~= TabButton and OtherTabButton.Name ~= "Placeholder" then
					TweenService:Create(OtherTabButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.TabBackground}):Play()
					TweenService:Create(OtherTabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextColor3 = SelectedTheme.TabTextColor}):Play()
					TweenService:Create(OtherTabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageColor3 = SelectedTheme.TabTextColor}):Play()
					TweenService:Create(OtherTabButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0.7}):Play()
					TweenService:Create(OtherTabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0.2}):Play()
					TweenService:Create(OtherTabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0.2}):Play()
					TweenService:Create(OtherTabButton.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 0.5}):Play()
				end
			end

			if Elements.UIPageLayout.CurrentPage ~= TabPage then
				Elements.UIPageLayout:JumpTo(TabPage)
			end
		end)

		local Tab = {}

		
		function Tab:CreateButton(ButtonSettings)
			local ButtonValue = {}
			local siaHandle = siaElement("button", ButtonSettings.Name, siaTab)

			local Button = Elements.Template.Button:Clone()
			Button.Name = ButtonSettings.Name
			Button.Title.Text = ButtonSettings.Name
			Button.Visible = true
			Button.Parent = TabPage

			Button.BackgroundTransparency = 1
			Button.UIStroke.Transparency = 1
			Button.Title.TextTransparency = 1

			TweenService:Create(Button, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Button.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
			TweenService:Create(Button.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()	


			Button.Interact.MouseButton1Click:Connect(function()
				siaUsed(siaHandle, "press")
				local Success, Response = pcall(ButtonSettings.Callback)
				if not Success then siaError(siaHandle) end
				
				if rayfieldDestroyed then
					return
				end
				if not Success then
					TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
					TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
					TweenService:Create(Button.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					Button.Title.Text = "Callback Error"
					print("Rayfield | "..ButtonSettings.Name.." Callback Error " ..tostring(Response))
					warn('Check docs.sirius.menu for help with Rayfield specific development.')
					task.wait(0.5)
					Button.Title.Text = ButtonSettings.Name
					TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {TextTransparency = 0.9}):Play()
					TweenService:Create(Button.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
				else
					if not ButtonSettings.Ext then
						SaveConfiguration(ButtonSettings.Name..'\n')
					end
					TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
					TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
					TweenService:Create(Button.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					task.wait(0.2)
					TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {TextTransparency = 0.9}):Play()
					TweenService:Create(Button.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
				end
			end)

			Button.MouseEnter:Connect(function()
				TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
				TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {TextTransparency = 0.7}):Play()
			end)

			Button.MouseLeave:Connect(function()
				TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
				TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {TextTransparency = 0.9}):Play()
			end)

			function ButtonValue:Set(NewButton)
				Button.Title.Text = NewButton
				Button.Name = NewButton
			end

			return ButtonValue
		end

		
		function Tab:CreateColorPicker(ColorPickerSettings) 
			ColorPickerSettings.Type = "ColorPicker"
			local siaHandle = siaElement("colorpicker", ColorPickerSettings.Name, siaTab)
			local ColorPicker = Elements.Template.ColorPicker:Clone()
			local Background = ColorPicker.CPBackground
			local Display = Background.Display
			local Main = Background.MainCP
			local Slider = ColorPicker.ColorSlider
			ColorPicker.ClipsDescendants = true
			ColorPicker.Name = ColorPickerSettings.Name
			ColorPicker.Title.Text = ColorPickerSettings.Name
			ColorPicker.Visible = true
			ColorPicker.Parent = TabPage
			ColorPicker.Size = UDim2.new(1, -10, 0, 45)
			Background.Size = UDim2.new(0, 39, 0, 22)
			Display.BackgroundTransparency = 0
			Main.MainPoint.ImageTransparency = 1
			ColorPicker.Interact.Size = UDim2.new(1, 0, 1, 0)
			ColorPicker.Interact.Position = UDim2.new(0.5, 0, 0.5, 0)
			ColorPicker.RGB.Position = UDim2.new(0, 17, 0, 70)
			ColorPicker.HexInput.Position = UDim2.new(0, 17, 0, 90)
			Main.ImageTransparency = 1
			Background.BackgroundTransparency = 1

			for _, rgbinput in ipairs(ColorPicker.RGB:GetChildren()) do
				if rgbinput:IsA("Frame") then
					rgbinput.BackgroundColor3 = SelectedTheme.InputBackground
					rgbinput.UIStroke.Color = SelectedTheme.InputStroke
				end
			end

			ColorPicker.HexInput.BackgroundColor3 = SelectedTheme.InputBackground
			ColorPicker.HexInput.UIStroke.Color = SelectedTheme.InputStroke

			local opened = false 
			local mouse = Players.LocalPlayer:GetMouse()
			local mainDragging = false 
			local sliderDragging = false 
			ColorPicker.Interact.MouseButton1Down:Connect(function()
				task.spawn(function()
					TweenService:Create(ColorPicker, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
					TweenService:Create(ColorPicker.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					task.wait(0.2)
					TweenService:Create(ColorPicker, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(ColorPicker.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
				end)

				if not opened then
					opened = true 
					TweenService:Create(Background, TweenInfo.new(0.45, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 18, 0, 15)}):Play()
					task.wait(0.1)
					TweenService:Create(ColorPicker, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, -10, 0, 120)}):Play()
					TweenService:Create(Background, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 173, 0, 86)}):Play()
					TweenService:Create(Display, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
					TweenService:Create(ColorPicker.Interact, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Position = UDim2.new(0.289, 0, 0.5, 0)}):Play()
					TweenService:Create(ColorPicker.RGB, TweenInfo.new(0.8, Enum.EasingStyle.Exponential), {Position = UDim2.new(0, 17, 0, 40)}):Play()
					TweenService:Create(ColorPicker.HexInput, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Position = UDim2.new(0, 17, 0, 73)}):Play()
					TweenService:Create(ColorPicker.Interact, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(0.574, 0, 1, 0)}):Play()
					TweenService:Create(Main.MainPoint, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), {ImageTransparency = 0}):Play()
					TweenService:Create(Main, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), {ImageTransparency = SelectedTheme ~= RayfieldLibrary.Theme.Default and 0.25 or 0.1}):Play()
					TweenService:Create(Background, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
				else
					opened = false
					TweenService:Create(ColorPicker, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, -10, 0, 45)}):Play()
					TweenService:Create(Background, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 39, 0, 22)}):Play()
					TweenService:Create(ColorPicker.Interact, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, 0, 1, 0)}):Play()
					TweenService:Create(ColorPicker.Interact, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
					TweenService:Create(ColorPicker.RGB, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Position = UDim2.new(0, 17, 0, 70)}):Play()
					TweenService:Create(ColorPicker.HexInput, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Position = UDim2.new(0, 17, 0, 90)}):Play()
					TweenService:Create(Display, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
					TweenService:Create(Main.MainPoint, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), {ImageTransparency = 1}):Play()
					TweenService:Create(Main, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), {ImageTransparency = 1}):Play()
					TweenService:Create(Background, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
				end

			end)

			local colorPickerInputConnection = UserInputService.InputEnded:Connect(function(input, gameProcessed) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if mainDragging or sliderDragging then siaUsed(siaHandle, "set") end
					mainDragging = false
					sliderDragging = false
				end end)
			Main.MouseButton1Down:Connect(function()
				if opened then
					mainDragging = true 
				end
			end)
			Main.MainPoint.MouseButton1Down:Connect(function()
				if opened then
					mainDragging = true 
				end
			end)
			Slider.MouseButton1Down:Connect(function()
				sliderDragging = true 
			end)
			Slider.SliderPoint.MouseButton1Down:Connect(function()
				sliderDragging = true 
			end)
			local h,s,v = ColorPickerSettings.Color:ToHSV()
			local color = Color3.fromHSV(h,s,v) 
			local hex = string.format("#%02X%02X%02X",color.R*0xFF,color.G*0xFF,color.B*0xFF)
			ColorPicker.HexInput.InputBox.Text = hex
			local function setDisplay()
				
				Main.MainPoint.Position = UDim2.new(s,-Main.MainPoint.AbsoluteSize.X/2,1-v,-Main.MainPoint.AbsoluteSize.Y/2)
				Main.MainPoint.ImageColor3 = Color3.fromHSV(h,s,v)
				Background.BackgroundColor3 = Color3.fromHSV(h,1,1)
				Display.BackgroundColor3 = Color3.fromHSV(h,s,v)
				
				local x = h * Slider.AbsoluteSize.X
				Slider.SliderPoint.Position = UDim2.new(0,x-Slider.SliderPoint.AbsoluteSize.X/2,0.5,0)
				Slider.SliderPoint.ImageColor3 = Color3.fromHSV(h,1,1)
				local color = Color3.fromHSV(h,s,v) 
				local r,g,b = math.floor((color.R*255)+0.5),math.floor((color.G*255)+0.5),math.floor((color.B*255)+0.5)
				ColorPicker.RGB.RInput.InputBox.Text = tostring(r)
				ColorPicker.RGB.GInput.InputBox.Text = tostring(g)
				ColorPicker.RGB.BInput.InputBox.Text = tostring(b)
				hex = string.format("#%02X%02X%02X",color.R*0xFF,color.G*0xFF,color.B*0xFF)
				ColorPicker.HexInput.InputBox.Text = hex
			end
			setDisplay()
			ColorPicker.HexInput.InputBox.FocusLost:Connect(function()
				siaUsed(siaHandle, "set")
				if not pcall(function()
						local r, g, b = string.match(ColorPicker.HexInput.InputBox.Text, "^#?(%w%w)(%w%w)(%w%w)$")
						local rgbColor = Color3.fromRGB(tonumber(r, 16),tonumber(g, 16), tonumber(b, 16))
						h,s,v = rgbColor:ToHSV()
						hex = ColorPicker.HexInput.InputBox.Text
						setDisplay()
						ColorPickerSettings.Color = rgbColor
					end) 
				then 
					ColorPicker.HexInput.InputBox.Text = hex 
				end
				pcall(function()ColorPickerSettings.Callback(Color3.fromHSV(h,s,v))end)
				local r,g,b = math.floor((h*255)+0.5),math.floor((s*255)+0.5),math.floor((v*255)+0.5)
				ColorPickerSettings.Color = Color3.fromRGB(r,g,b)
				if not ColorPickerSettings.Ext then
					SaveConfiguration()
				end
			end)
			
			local function rgbBoxes(box,toChange)
				local value = tonumber(box.Text) 
				local color = Color3.fromHSV(h,s,v) 
				local oldR,oldG,oldB = math.floor((color.R*255)+0.5),math.floor((color.G*255)+0.5),math.floor((color.B*255)+0.5)
				local save 
				if toChange == "R" then save = oldR;oldR = value elseif toChange == "G" then save = oldG;oldG = value else save = oldB;oldB = value end
				if value then 
					value = math.clamp(value,0,255)
					h,s,v = Color3.fromRGB(oldR,oldG,oldB):ToHSV()

					setDisplay()
				else 
					box.Text = tostring(save)
				end
				local r,g,b = math.floor((h*255)+0.5),math.floor((s*255)+0.5),math.floor((v*255)+0.5)
				ColorPickerSettings.Color = Color3.fromRGB(r,g,b)
				if not ColorPickerSettings.Ext then
					SaveConfiguration(ColorPickerSettings.Flag..'\n'..tostring(ColorPickerSettings.Color))
				end
			end
			ColorPicker.RGB.RInput.InputBox.FocusLost:connect(function()
				rgbBoxes(ColorPicker.RGB.RInput.InputBox,"R")
				siaUsed(siaHandle, "set")
				pcall(function()ColorPickerSettings.Callback(Color3.fromHSV(h,s,v))end)
			end)
			ColorPicker.RGB.GInput.InputBox.FocusLost:connect(function()
				rgbBoxes(ColorPicker.RGB.GInput.InputBox,"G")
				siaUsed(siaHandle, "set")
				pcall(function()ColorPickerSettings.Callback(Color3.fromHSV(h,s,v))end)
			end)
			ColorPicker.RGB.BInput.InputBox.FocusLost:connect(function()
				rgbBoxes(ColorPicker.RGB.BInput.InputBox,"B")
				siaUsed(siaHandle, "set")
				pcall(function()ColorPickerSettings.Callback(Color3.fromHSV(h,s,v))end)
			end)

			local colorPickerRenderConnection = RunService.RenderStepped:connect(function()
				if mainDragging then
					local localX = math.clamp(mouse.X-Main.AbsolutePosition.X,0,Main.AbsoluteSize.X)
					local localY = math.clamp(mouse.Y-Main.AbsolutePosition.Y,0,Main.AbsoluteSize.Y)
					Main.MainPoint.Position = UDim2.new(0,localX-Main.MainPoint.AbsoluteSize.X/2,0,localY-Main.MainPoint.AbsoluteSize.Y/2)
					s = localX / Main.AbsoluteSize.X
					v = 1 - (localY / Main.AbsoluteSize.Y)
					Display.BackgroundColor3 = Color3.fromHSV(h,s,v)
					Main.MainPoint.ImageColor3 = Color3.fromHSV(h,s,v)
					Background.BackgroundColor3 = Color3.fromHSV(h,1,1)
					local color = Color3.fromHSV(h,s,v) 
					local r,g,b = math.floor((color.R*255)+0.5),math.floor((color.G*255)+0.5),math.floor((color.B*255)+0.5)
					ColorPicker.RGB.RInput.InputBox.Text = tostring(r)
					ColorPicker.RGB.GInput.InputBox.Text = tostring(g)
					ColorPicker.RGB.BInput.InputBox.Text = tostring(b)
					ColorPicker.HexInput.InputBox.Text = string.format("#%02X%02X%02X",color.R*0xFF,color.G*0xFF,color.B*0xFF)
					pcall(function()ColorPickerSettings.Callback(Color3.fromHSV(h,s,v))end)
					ColorPickerSettings.Color = Color3.fromRGB(r,g,b)
					if not ColorPickerSettings.Ext then
						SaveConfiguration()
					end
				end
				if sliderDragging then 
					local localX = math.clamp(mouse.X-Slider.AbsolutePosition.X,0,Slider.AbsoluteSize.X)
					h = localX / Slider.AbsoluteSize.X
					Display.BackgroundColor3 = Color3.fromHSV(h,s,v)
					Slider.SliderPoint.Position = UDim2.new(0,localX-Slider.SliderPoint.AbsoluteSize.X/2,0.5,0)
					Slider.SliderPoint.ImageColor3 = Color3.fromHSV(h,1,1)
					Background.BackgroundColor3 = Color3.fromHSV(h,1,1)
					Main.MainPoint.ImageColor3 = Color3.fromHSV(h,s,v)
					local color = Color3.fromHSV(h,s,v) 
					local r,g,b = math.floor((color.R*255)+0.5),math.floor((color.G*255)+0.5),math.floor((color.B*255)+0.5)
					ColorPicker.RGB.RInput.InputBox.Text = tostring(r)
					ColorPicker.RGB.GInput.InputBox.Text = tostring(g)
					ColorPicker.RGB.BInput.InputBox.Text = tostring(b)
					ColorPicker.HexInput.InputBox.Text = string.format("#%02X%02X%02X",color.R*0xFF,color.G*0xFF,color.B*0xFF)
					pcall(function()ColorPickerSettings.Callback(Color3.fromHSV(h,s,v))end)
					ColorPickerSettings.Color = Color3.fromRGB(r,g,b)
					if not ColorPickerSettings.Ext then
						SaveConfiguration()
					end
				end
			end)

			ColorPicker.Destroying:Connect(function()
				if colorPickerRenderConnection then
					colorPickerRenderConnection:Disconnect()
				end
				if colorPickerInputConnection then
					colorPickerInputConnection:Disconnect()
				end
			end)

			if Settings.ConfigurationSaving then
				if Settings.ConfigurationSaving.Enabled and ColorPickerSettings.Flag then
					RayfieldLibrary.Flags[ColorPickerSettings.Flag] = ColorPickerSettings
				end
			end

			function ColorPickerSettings:Set(RGBColor)
				ColorPickerSettings.Color = RGBColor
				h,s,v = ColorPickerSettings.Color:ToHSV()
				color = Color3.fromHSV(h,s,v)
				setDisplay()
			end

			ColorPicker.MouseEnter:Connect(function()
				TweenService:Create(ColorPicker, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
			end)

			ColorPicker.MouseLeave:Connect(function()
				TweenService:Create(ColorPicker, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
			end)

			Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
				for _, rgbinput in ipairs(ColorPicker.RGB:GetChildren()) do
					if rgbinput:IsA("Frame") then
						rgbinput.BackgroundColor3 = SelectedTheme.InputBackground
						rgbinput.UIStroke.Color = SelectedTheme.InputStroke
					end
				end

				ColorPicker.HexInput.BackgroundColor3 = SelectedTheme.InputBackground
				ColorPicker.HexInput.UIStroke.Color = SelectedTheme.InputStroke
			end)

			return ColorPickerSettings
		end

		
		function Tab:CreateSection(SectionName)
			siaCall("section", siaTab or 0, SectionName)

			local SectionValue = {}

			if SDone then
				local SectionSpace = Elements.Template.SectionSpacing:Clone()
				SectionSpace.Visible = true
				SectionSpace.Parent = TabPage
			end

			local Section = Elements.Template.SectionTitle:Clone()
			Section.Title.Text = SectionName
			Section.Visible = true
			Section.Parent = TabPage

			Section.Title.TextTransparency = 1
			TweenService:Create(Section.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0.4}):Play()

			function SectionValue:Set(NewSection)
				Section.Title.Text = NewSection
			end

			SDone = true

			return SectionValue
		end

		
		function Tab:CreateDivider()
			local DividerValue = {}

			local Divider = Elements.Template.Divider:Clone()
			Divider.Visible = true
			Divider.Parent = TabPage

			Divider.Divider.BackgroundTransparency = 1
			TweenService:Create(Divider.Divider, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0.85}):Play()

			function DividerValue:Set(Value)
				Divider.Visible = Value
			end

			return DividerValue
		end

		
		function Tab:CreateLabel(LabelText : string, Icon: number, Color : Color3, IgnoreTheme : boolean)
			local LabelValue = {}

			local Label = Elements.Template.Label:Clone()
			Label.Title.Text = LabelText
			Label.Visible = true
			Label.Parent = TabPage

			Label.BackgroundColor3 = Color or SelectedTheme.SecondaryElementBackground
			Label.UIStroke.Color = Color or SelectedTheme.SecondaryElementStroke

			if Icon then
				local img, rectOffset, rectSize = resolveIcon(Icon)
				Label.Icon.Image = img
				if rectOffset then Label.Icon.ImageRectOffset = rectOffset end
				if rectSize then Label.Icon.ImageRectSize = rectSize end
			else
				Label.Icon.Image = ""
			end

			if Icon and Label:FindFirstChild('Icon') then
				Label.Title.Position = UDim2.new(0, 45, 0.5, 0)
				Label.Title.Size = UDim2.new(1, -100, 0, 14)
				Label.Icon.Visible = true
			end

			Label.Icon.ImageTransparency = 1
			Label.BackgroundTransparency = 1
			Label.UIStroke.Transparency = 1
			Label.Title.TextTransparency = 1

			Label:SetAttribute("BackgroundTransparencyTarget", Color and 0.8 or 0)
			Label:SetAttribute("UIStrokeTransparencyTarget", Color and 0.7 or 0)
			Label:SetAttribute("TitleTextTransparencyTarget", Color and 0.2 or 0)

			TweenService:Create(Label, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = Color and 0.8 or 0}):Play()
			TweenService:Create(Label.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = Color and 0.7 or 0}):Play()
			TweenService:Create(Label.Icon, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0.2}):Play()
			TweenService:Create(Label.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = Color and 0.2 or 0}):Play()

			function LabelValue:Set(NewLabel, Icon, Color)
				Label.Title.Text = NewLabel

				if Color then
					Label.BackgroundColor3 = Color or SelectedTheme.SecondaryElementBackground
					Label.UIStroke.Color = Color or SelectedTheme.SecondaryElementStroke
				end

				if Icon and Label:FindFirstChild('Icon') then
					Label.Title.Position = UDim2.new(0, 45, 0.5, 0)
					Label.Title.Size = UDim2.new(1, -100, 0, 14)

					local img, rectOffset, rectSize = resolveIcon(Icon)
					Label.Icon.Image = img
					if rectOffset then Label.Icon.ImageRectOffset = rectOffset end
					if rectSize then Label.Icon.ImageRectSize = rectSize end

					Label.Icon.Visible = true
				end
			end

			Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
				Label.BackgroundColor3 = IgnoreTheme and (Color or Label.BackgroundColor3) or SelectedTheme.SecondaryElementBackground
				Label.UIStroke.Color = IgnoreTheme and (Color or Label.BackgroundColor3) or SelectedTheme.SecondaryElementStroke
			end)

			return LabelValue
		end

		
		function Tab:CreateParagraph(ParagraphSettings)
			local ParagraphValue = {}

			local Paragraph = Elements.Template.Paragraph:Clone()
			Paragraph.Title.Text = ParagraphSettings.Title
			Paragraph.Content.Text = ParagraphSettings.Content
			Paragraph.Visible = true
			Paragraph.Parent = TabPage

			Paragraph.BackgroundTransparency = 1
			Paragraph.UIStroke.Transparency = 1
			Paragraph.Title.TextTransparency = 1
			Paragraph.Content.TextTransparency = 1

			Paragraph.BackgroundColor3 = SelectedTheme.SecondaryElementBackground
			Paragraph.UIStroke.Color = SelectedTheme.SecondaryElementStroke

			TweenService:Create(Paragraph, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Paragraph.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
			TweenService:Create(Paragraph.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()	
			TweenService:Create(Paragraph.Content, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()	

			function ParagraphValue:Set(NewParagraphSettings)
				Paragraph.Title.Text = NewParagraphSettings.Title
				Paragraph.Content.Text = NewParagraphSettings.Content
			end

			Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
				Paragraph.BackgroundColor3 = SelectedTheme.SecondaryElementBackground
				Paragraph.UIStroke.Color = SelectedTheme.SecondaryElementStroke
			end)

			return ParagraphValue
		end

		
		function Tab:CreateInput(InputSettings)
			local siaHandle = siaElement("input", InputSettings.Name, siaTab)
			local Input = Elements.Template.Input:Clone()
			Input.Name = InputSettings.Name
			Input.Title.Text = InputSettings.Name
			Input.Visible = true
			Input.Parent = TabPage

			Input.BackgroundTransparency = 1
			Input.UIStroke.Transparency = 1
			Input.Title.TextTransparency = 1

			Input.InputFrame.InputBox.Text = InputSettings.CurrentValue or ''

			Input.InputFrame.BackgroundColor3 = SelectedTheme.InputBackground
			Input.InputFrame.UIStroke.Color = SelectedTheme.InputStroke

			TweenService:Create(Input, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Input.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
			TweenService:Create(Input.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()	

			Input.InputFrame.InputBox.PlaceholderText = InputSettings.PlaceholderText
			Input.InputFrame.Size = UDim2.new(0, Input.InputFrame.InputBox.TextBounds.X + 24, 0, 30)

			Input.InputFrame.InputBox.FocusLost:Connect(function()
				siaUsed(siaHandle, "set")
				local Success, Response = pcall(function()
					InputSettings.Callback(Input.InputFrame.InputBox.Text)
					InputSettings.CurrentValue = Input.InputFrame.InputBox.Text
				end)

				if not Success then
					siaError(siaHandle)
					TweenService:Create(Input, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
					TweenService:Create(Input.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					Input.Title.Text = "Callback Error"
					print("Rayfield | "..InputSettings.Name.." Callback Error " ..tostring(Response))
					warn('Check docs.sirius.menu for help with Rayfield specific development.')
					task.wait(0.5)
					Input.Title.Text = InputSettings.Name
					TweenService:Create(Input, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Input.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
				end

				if InputSettings.RemoveTextAfterFocusLost then
					Input.InputFrame.InputBox.Text = ""
				end

				if not InputSettings.Ext then
					SaveConfiguration()
				end
			end)

			Input.MouseEnter:Connect(function()
				TweenService:Create(Input, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
			end)

			Input.MouseLeave:Connect(function()
				TweenService:Create(Input, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
			end)

			Input.InputFrame.InputBox:GetPropertyChangedSignal("Text"):Connect(function()
				TweenService:Create(Input.InputFrame, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new(0, Input.InputFrame.InputBox.TextBounds.X + 24, 0, 30)}):Play()
			end)

			function InputSettings:Set(text)
				Input.InputFrame.InputBox.Text = text
				InputSettings.CurrentValue = text

				local Success, Response = pcall(function()
					InputSettings.Callback(text)
				end)

				if not InputSettings.Ext then
					SaveConfiguration()
				end
			end

			if Settings.ConfigurationSaving then
				if Settings.ConfigurationSaving.Enabled and InputSettings.Flag then
					RayfieldLibrary.Flags[InputSettings.Flag] = InputSettings
				end
			end

			Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
				Input.InputFrame.BackgroundColor3 = SelectedTheme.InputBackground
				Input.InputFrame.UIStroke.Color = SelectedTheme.InputStroke
			end)

			return InputSettings
		end

		
		function Tab:CreateDropdown(DropdownSettings)
			local siaHandle = siaElement("dropdown", DropdownSettings.Name, siaTab)
			local Dropdown = Elements.Template.Dropdown:Clone()
			if string.find(DropdownSettings.Name,"closed") then
				Dropdown.Name = "Dropdown"
			else
				Dropdown.Name = DropdownSettings.Name
			end
			Dropdown.Title.Text = DropdownSettings.Name
			Dropdown.Visible = true
			Dropdown.Parent = TabPage

			Dropdown.List.Visible = false
			if DropdownSettings.CurrentOption then
				if type(DropdownSettings.CurrentOption) == "string" then
					DropdownSettings.CurrentOption = {DropdownSettings.CurrentOption}
				end
				if not DropdownSettings.MultipleOptions and type(DropdownSettings.CurrentOption) == "table" then
					DropdownSettings.CurrentOption = {DropdownSettings.CurrentOption[1]}
				end
			else
				DropdownSettings.CurrentOption = {}
			end

			if DropdownSettings.MultipleOptions then
				if DropdownSettings.CurrentOption and type(DropdownSettings.CurrentOption) == "table" then
					if #DropdownSettings.CurrentOption == 1 then
						Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
					elseif #DropdownSettings.CurrentOption == 0 then
						Dropdown.Selected.Text = "None"
					else
						Dropdown.Selected.Text = "Various"
					end
				else
					DropdownSettings.CurrentOption = {}
					Dropdown.Selected.Text = "None"
				end
			else
				Dropdown.Selected.Text = DropdownSettings.CurrentOption[1] or "None"
			end

			Dropdown.Toggle.ImageColor3 = SelectedTheme.TextColor
			TweenService:Create(Dropdown, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()

			Dropdown.BackgroundTransparency = 1
			Dropdown.UIStroke.Transparency = 1
			Dropdown.Title.TextTransparency = 1

			Dropdown.Size = UDim2.new(1, -10, 0, 45)

			TweenService:Create(Dropdown, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Dropdown.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
			TweenService:Create(Dropdown.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()	

			for _, ununusedoption in ipairs(Dropdown.List:GetChildren()) do
				if ununusedoption.ClassName == "Frame" and ununusedoption.Name ~= "Placeholder" then
					ununusedoption:Destroy()
				end
			end

			Dropdown.Toggle.Rotation = 180

			Dropdown.Interact.MouseButton1Click:Connect(function()
				TweenService:Create(Dropdown, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
				TweenService:Create(Dropdown.UIStroke, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
				task.wait(0.1)
				TweenService:Create(Dropdown, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
				TweenService:Create(Dropdown.UIStroke, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
				if Debounce then return end
				if Dropdown.List.Visible then
					Debounce = true
					TweenService:Create(Dropdown, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, -10, 0, 45)}):Play()
					for _, DropdownOpt in ipairs(Dropdown.List:GetChildren()) do
						if DropdownOpt.ClassName == "Frame" and DropdownOpt.Name ~= "Placeholder" then
							TweenService:Create(DropdownOpt, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
							TweenService:Create(DropdownOpt.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
							TweenService:Create(DropdownOpt.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
						end
					end
					TweenService:Create(Dropdown.List, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ScrollBarImageTransparency = 1}):Play()
					TweenService:Create(Dropdown.Toggle, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Rotation = 180}):Play()	
					task.wait(0.35)
					Dropdown.List.Visible = false
					Debounce = false
				else
					TweenService:Create(Dropdown, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, -10, 0, 180)}):Play()
					Dropdown.List.Visible = true
					TweenService:Create(Dropdown.List, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ScrollBarImageTransparency = 0.7}):Play()
					TweenService:Create(Dropdown.Toggle, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Rotation = 0}):Play()	
					for _, DropdownOpt in ipairs(Dropdown.List:GetChildren()) do
						if DropdownOpt.ClassName == "Frame" and DropdownOpt.Name ~= "Placeholder" then
							if DropdownOpt.Name ~= Dropdown.Selected.Text then
								TweenService:Create(DropdownOpt.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
							end
							TweenService:Create(DropdownOpt, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
							TweenService:Create(DropdownOpt.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
						end
					end
				end
			end)

			Dropdown.MouseEnter:Connect(function()
				if not Dropdown.List.Visible then
					TweenService:Create(Dropdown, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
				end
			end)

			Dropdown.MouseLeave:Connect(function()
				TweenService:Create(Dropdown, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
			end)

			local function SetDropdownOptions()
				for _, Option in ipairs(DropdownSettings.Options) do
					local DropdownOption = Elements.Template.Dropdown.List.Template:Clone()
					DropdownOption.Name = Option
					DropdownOption.Title.Text = Option
					DropdownOption.Parent = Dropdown.List
					DropdownOption.Visible = true

					DropdownOption.BackgroundTransparency = 1
					DropdownOption.UIStroke.Transparency = 1
					DropdownOption.Title.TextTransparency = 1

					
					
					
					
					
					
					

					
					


					DropdownOption.Interact.ZIndex = 50
					DropdownOption.Interact.MouseButton1Click:Connect(function()
						if not DropdownSettings.MultipleOptions and table.find(DropdownSettings.CurrentOption, Option) then 
							return
						end

						if table.find(DropdownSettings.CurrentOption, Option) then
							table.remove(DropdownSettings.CurrentOption, table.find(DropdownSettings.CurrentOption, Option))
							if DropdownSettings.MultipleOptions then
								if #DropdownSettings.CurrentOption == 1 then
									Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
								elseif #DropdownSettings.CurrentOption == 0 then
									Dropdown.Selected.Text = "None"
								else
									Dropdown.Selected.Text = "Various"
								end
							else
								Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
							end
						else
							if not DropdownSettings.MultipleOptions then
								table.clear(DropdownSettings.CurrentOption)
							end
							table.insert(DropdownSettings.CurrentOption, Option)
							if DropdownSettings.MultipleOptions then
								if #DropdownSettings.CurrentOption == 1 then
									Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
								elseif #DropdownSettings.CurrentOption == 0 then
									Dropdown.Selected.Text = "None"
								else
									Dropdown.Selected.Text = "Various"
								end
							else
								Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
							end
							TweenService:Create(DropdownOption.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
							TweenService:Create(DropdownOption, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.DropdownSelected}):Play()
							Debounce = true
						end


						
						local position = table.find(DropdownSettings.Options, Option) or 1
						siaUsed(siaHandle, "pick", (position - 1) / math.max(#DropdownSettings.Options - 1, 1))

						local Success, Response = pcall(function()
							DropdownSettings.Callback(DropdownSettings.CurrentOption)
						end)

						if not Success then
							siaError(siaHandle)
							TweenService:Create(Dropdown, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
							TweenService:Create(Dropdown.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
							Dropdown.Title.Text = "Callback Error"
							print("Rayfield | "..DropdownSettings.Name.." Callback Error " ..tostring(Response))
							warn('Check docs.sirius.menu for help with Rayfield specific development.')
							task.wait(0.5)
							Dropdown.Title.Text = DropdownSettings.Name
							TweenService:Create(Dropdown, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
							TweenService:Create(Dropdown.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
						end

						for _, droption in ipairs(Dropdown.List:GetChildren()) do
							if droption.ClassName == "Frame" and droption.Name ~= "Placeholder" and not table.find(DropdownSettings.CurrentOption, droption.Name) then
								TweenService:Create(droption, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.DropdownUnselected}):Play()
							end
						end
						if not DropdownSettings.MultipleOptions then
							task.wait(0.1)
							TweenService:Create(Dropdown, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, -10, 0, 45)}):Play()
							for _, DropdownOpt in ipairs(Dropdown.List:GetChildren()) do
								if DropdownOpt.ClassName == "Frame" and DropdownOpt.Name ~= "Placeholder" then
									TweenService:Create(DropdownOpt, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {BackgroundTransparency = 1}):Play()
									TweenService:Create(DropdownOpt.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
									TweenService:Create(DropdownOpt.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
								end
							end
							TweenService:Create(Dropdown.List, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {ScrollBarImageTransparency = 1}):Play()
							TweenService:Create(Dropdown.Toggle, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Rotation = 180}):Play()	
							task.wait(0.35)
							Dropdown.List.Visible = false
						end
						Debounce = false
						if not DropdownSettings.Ext then
							SaveConfiguration()
						end
					end)

					Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
						DropdownOption.UIStroke.Color = SelectedTheme.ElementStroke
					end)
				end
			end
			SetDropdownOptions()

			for _, droption in ipairs(Dropdown.List:GetChildren()) do
				if droption.ClassName == "Frame" and droption.Name ~= "Placeholder" then
					if not table.find(DropdownSettings.CurrentOption, droption.Name) then
						droption.BackgroundColor3 = SelectedTheme.DropdownUnselected
					else
						droption.BackgroundColor3 = SelectedTheme.DropdownSelected
					end

					Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
						if not table.find(DropdownSettings.CurrentOption, droption.Name) then
							droption.BackgroundColor3 = SelectedTheme.DropdownUnselected
						else
							droption.BackgroundColor3 = SelectedTheme.DropdownSelected
						end
					end)
				end
			end

			function DropdownSettings:Set(NewOption)
				DropdownSettings.CurrentOption = NewOption

				if typeof(DropdownSettings.CurrentOption) == "string" then
					DropdownSettings.CurrentOption = {DropdownSettings.CurrentOption}
				end

				if not DropdownSettings.MultipleOptions then
					DropdownSettings.CurrentOption = {DropdownSettings.CurrentOption[1]}
				end

				if DropdownSettings.MultipleOptions then
					if #DropdownSettings.CurrentOption == 1 then
						Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
					elseif #DropdownSettings.CurrentOption == 0 then
						Dropdown.Selected.Text = "None"
					else
						Dropdown.Selected.Text = "Various"
					end
				else
					Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
				end


				local Success, Response = pcall(function()
					DropdownSettings.Callback(NewOption)
				end)
				if not Success then
					TweenService:Create(Dropdown, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
					TweenService:Create(Dropdown.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					Dropdown.Title.Text = "Callback Error"
					print("Rayfield | "..DropdownSettings.Name.." Callback Error " ..tostring(Response))
					warn('Check docs.sirius.menu for help with Rayfield specific development.')
					task.wait(0.5)
					Dropdown.Title.Text = DropdownSettings.Name
					TweenService:Create(Dropdown, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Dropdown.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
				end

				for _, droption in ipairs(Dropdown.List:GetChildren()) do
					if droption.ClassName == "Frame" and droption.Name ~= "Placeholder" then
						if not table.find(DropdownSettings.CurrentOption, droption.Name) then
							droption.BackgroundColor3 = SelectedTheme.DropdownUnselected
						else
							droption.BackgroundColor3 = SelectedTheme.DropdownSelected
						end
					end
				end
				
			end

			function DropdownSettings:Refresh(optionsTable: table) 
				DropdownSettings.Options = optionsTable
				for _, option in Dropdown.List:GetChildren() do
					if option.ClassName == "Frame" and option.Name ~= "Placeholder" then
						option:Destroy()
					end
				end
				SetDropdownOptions()

				
				for _, droption in ipairs(Dropdown.List:GetChildren()) do
					if droption.ClassName == "Frame" and droption.Name ~= "Placeholder" then
						if not table.find(DropdownSettings.CurrentOption, droption.Name) then
							droption.BackgroundColor3 = SelectedTheme.DropdownUnselected
						else
							droption.BackgroundColor3 = SelectedTheme.DropdownSelected
						end
					end
				end

				
				if Dropdown.List.Visible then
					for _, DropdownOpt in ipairs(Dropdown.List:GetChildren()) do
						if DropdownOpt.ClassName == "Frame" and DropdownOpt.Name ~= "Placeholder" then
							DropdownOpt.BackgroundTransparency = 0
							DropdownOpt.Title.TextTransparency = 0
							if not table.find(DropdownSettings.CurrentOption, DropdownOpt.Name) then
								DropdownOpt.UIStroke.Transparency = 0
							end
						end
					end
				end
			end

			if Settings.ConfigurationSaving then
				if Settings.ConfigurationSaving.Enabled and DropdownSettings.Flag then
					RayfieldLibrary.Flags[DropdownSettings.Flag] = DropdownSettings
				end
			end

			Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
				Dropdown.Toggle.ImageColor3 = SelectedTheme.TextColor
				TweenService:Create(Dropdown, TweenInfo.new(0.4, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
			end)

			return DropdownSettings
		end

		
		function Tab:CreateKeybind(KeybindSettings)
			local siaHandle = siaElement("keybind", KeybindSettings.Name, siaTab)
			local CheckingForKey = false
			local Keybind = Elements.Template.Keybind:Clone()
			Keybind.Name = KeybindSettings.Name
			Keybind.Title.Text = KeybindSettings.Name
			Keybind.Visible = true
			Keybind.Parent = TabPage

			Keybind.BackgroundTransparency = 1
			Keybind.UIStroke.Transparency = 1
			Keybind.Title.TextTransparency = 1

			Keybind.KeybindFrame.BackgroundColor3 = SelectedTheme.InputBackground
			Keybind.KeybindFrame.UIStroke.Color = SelectedTheme.InputStroke

			TweenService:Create(Keybind, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Keybind.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
			TweenService:Create(Keybind.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()	

			Keybind.KeybindFrame.KeybindBox.Text = KeybindSettings.CurrentKeybind
			Keybind.KeybindFrame.Size = UDim2.new(0, Keybind.KeybindFrame.KeybindBox.TextBounds.X + 24, 0, 30)

			Keybind.KeybindFrame.KeybindBox.Focused:Connect(function()
				CheckingForKey = true
				Keybind.KeybindFrame.KeybindBox.Text = ""
			end)
			Keybind.KeybindFrame.KeybindBox.FocusLost:Connect(function()
				CheckingForKey = false
				if Keybind.KeybindFrame.KeybindBox.Text == nil or Keybind.KeybindFrame.KeybindBox.Text == "" then
					Keybind.KeybindFrame.KeybindBox.Text = KeybindSettings.CurrentKeybind
					if not KeybindSettings.Ext then
						SaveConfiguration()
					end
				end
			end)

			Keybind.MouseEnter:Connect(function()
				TweenService:Create(Keybind, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
			end)

			Keybind.MouseLeave:Connect(function()
				TweenService:Create(Keybind, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
			end)

			local connection = UserInputService.InputBegan:Connect(function(input, processed)
				if rayfieldDestroyed then return end
				if CheckingForKey then
					if input.KeyCode ~= Enum.KeyCode.Unknown then
						local SplitMessage = string.split(tostring(input.KeyCode), ".")
						local NewKeyNoEnum = SplitMessage[3]
						Keybind.KeybindFrame.KeybindBox.Text = tostring(NewKeyNoEnum)
						KeybindSettings.CurrentKeybind = tostring(NewKeyNoEnum)
						Keybind.KeybindFrame.KeybindBox:ReleaseFocus()
						siaUsed(siaHandle, "bind")
						if not KeybindSettings.Ext then
							SaveConfiguration()
						end

						if KeybindSettings.CallOnChange then
							KeybindSettings.Callback(tostring(NewKeyNoEnum))
						end
					end
				elseif not KeybindSettings.CallOnChange and KeybindSettings.CurrentKeybind ~= nil and (input.KeyCode == Enum.KeyCode[KeybindSettings.CurrentKeybind] and not processed) then 
					siaUsed(siaHandle, "press")
					local Held = true
					local Connection
					Connection = input.Changed:Connect(function(prop)
						if prop == "UserInputState" then
							Connection:Disconnect()
							Held = false
						end
					end)

					if not KeybindSettings.HoldToInteract then
						local Success, Response = pcall(KeybindSettings.Callback)
						if not Success then
							siaError(siaHandle)
							TweenService:Create(Keybind, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
							TweenService:Create(Keybind.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
							Keybind.Title.Text = "Callback Error"
							print("Rayfield | "..KeybindSettings.Name.." Callback Error " ..tostring(Response))
							warn('Check docs.sirius.menu for help with Rayfield specific development.')
							task.wait(0.5)
							Keybind.Title.Text = KeybindSettings.Name
							TweenService:Create(Keybind, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
							TweenService:Create(Keybind.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
						end
					else
						task.wait(0.25)
						if Held then
							local Loop; Loop = RunService.Stepped:Connect(function()
								if not Held then
									KeybindSettings.Callback(false) 
									Loop:Disconnect()
								else
									KeybindSettings.Callback(true) 
								end
							end)
						end
					end
				end
			end)
			table.insert(keybindConnections, connection)

			Keybind.KeybindFrame.KeybindBox:GetPropertyChangedSignal("Text"):Connect(function()
				TweenService:Create(Keybind.KeybindFrame, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new(0, Keybind.KeybindFrame.KeybindBox.TextBounds.X + 24, 0, 30)}):Play()
			end)

			function KeybindSettings:Set(NewKeybind)
				Keybind.KeybindFrame.KeybindBox.Text = tostring(NewKeybind)
				KeybindSettings.CurrentKeybind = tostring(NewKeybind)
				Keybind.KeybindFrame.KeybindBox:ReleaseFocus()
				if not KeybindSettings.Ext then
					SaveConfiguration()
				end

				if KeybindSettings.CallOnChange then
					KeybindSettings.Callback(tostring(NewKeybind))
				end
			end

			if Settings.ConfigurationSaving then
				if Settings.ConfigurationSaving.Enabled and KeybindSettings.Flag then
					RayfieldLibrary.Flags[KeybindSettings.Flag] = KeybindSettings
				end
			end

			Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
				Keybind.KeybindFrame.BackgroundColor3 = SelectedTheme.InputBackground
				Keybind.KeybindFrame.UIStroke.Color = SelectedTheme.InputStroke
			end)

			return KeybindSettings
		end

		
		function Tab:CreateToggle(ToggleSettings)
			local ToggleValue = {}
			local siaHandle = siaElement("toggle", ToggleSettings.Name, siaTab)
			siaSetState(siaHandle, if ToggleSettings.CurrentValue == true then 1 else 0)

			local Toggle = Elements.Template.Toggle:Clone()
			Toggle.Name = ToggleSettings.Name
			Toggle.Title.Text = ToggleSettings.Name
			Toggle.Visible = true
			Toggle.Parent = TabPage

			Toggle.BackgroundTransparency = 1
			Toggle.UIStroke.Transparency = 1
			Toggle.Title.TextTransparency = 1
			Toggle.Switch.BackgroundColor3 = SelectedTheme.ToggleBackground

			if SelectedTheme ~= RayfieldLibrary.Theme.Default then
				Toggle.Switch.Shadow.Visible = false
			end

			TweenService:Create(Toggle, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
			TweenService:Create(Toggle.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()	

			if ToggleSettings.CurrentValue == true then
				Toggle.Switch.Indicator.Position = UDim2.new(1, -20, 0.5, 0)
				Toggle.Switch.Indicator.UIStroke.Color = SelectedTheme.ToggleEnabledStroke
				Toggle.Switch.Indicator.BackgroundColor3 = SelectedTheme.ToggleEnabled
				Toggle.Switch.UIStroke.Color = SelectedTheme.ToggleEnabledOuterStroke
			else
				Toggle.Switch.Indicator.Position = UDim2.new(1, -40, 0.5, 0)
				Toggle.Switch.Indicator.UIStroke.Color = SelectedTheme.ToggleDisabledStroke
				Toggle.Switch.Indicator.BackgroundColor3 = SelectedTheme.ToggleDisabled
				Toggle.Switch.UIStroke.Color = SelectedTheme.ToggleDisabledOuterStroke
			end

			Toggle.MouseEnter:Connect(function()
				TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
			end)

			Toggle.MouseLeave:Connect(function()
				TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
			end)

			Toggle.Interact.MouseButton1Click:Connect(function()
				if ToggleSettings.CurrentValue == true then
					ToggleSettings.CurrentValue = false
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(1, -40, 0.5, 0)}):Play()
					TweenService:Create(Toggle.Switch.Indicator.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleDisabledStroke}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.8, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = SelectedTheme.ToggleDisabled}):Play()
					TweenService:Create(Toggle.Switch.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleDisabledOuterStroke}):Play()
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()	
				else
					ToggleSettings.CurrentValue = true
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(1, -20, 0.5, 0)}):Play()
					TweenService:Create(Toggle.Switch.Indicator.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleEnabledStroke}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.8, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = SelectedTheme.ToggleEnabled}):Play()
					TweenService:Create(Toggle.Switch.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleEnabledOuterStroke}):Play()
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()		
				end

				siaUsed(siaHandle, if ToggleSettings.CurrentValue then "on" else "off", if ToggleSettings.CurrentValue then 1 else 0)
				local Success, Response = pcall(function()
					if debugX then warn('Running toggle \''..ToggleSettings.Name..'\' (Interact)') end

					ToggleSettings.Callback(ToggleSettings.CurrentValue)
				end)

				if not Success then
					siaError(siaHandle)
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					Toggle.Title.Text = "Callback Error"
					print("Rayfield | "..ToggleSettings.Name.." Callback Error " ..tostring(Response))
					warn('Check docs.sirius.menu for help with Rayfield specific development.')
					task.wait(0.5)
					Toggle.Title.Text = ToggleSettings.Name
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
				end

				if not ToggleSettings.Ext then
					SaveConfiguration()
				end
			end)

			function ToggleSettings:Set(NewToggleValue)
				if NewToggleValue == true then
					ToggleSettings.CurrentValue = true
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(1, -20, 0.5, 0)}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0,12,0,12)}):Play()
					TweenService:Create(Toggle.Switch.Indicator.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleEnabledStroke}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.8, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = SelectedTheme.ToggleEnabled}):Play()
					TweenService:Create(Toggle.Switch.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleEnabledOuterStroke}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0,17,0,17)}):Play()	
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()	
				else
					ToggleSettings.CurrentValue = false
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(1, -40, 0.5, 0)}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0,12,0,12)}):Play()
					TweenService:Create(Toggle.Switch.Indicator.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleDisabledStroke}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.8, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = SelectedTheme.ToggleDisabled}):Play()
					TweenService:Create(Toggle.Switch.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleDisabledOuterStroke}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0,17,0,17)}):Play()
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()	
				end

				siaSetState(siaHandle, if ToggleSettings.CurrentValue then 1 else 0)
				local Success, Response = pcall(function()
					if debugX then warn('Running toggle \''..ToggleSettings.Name..'\' (:Set)') end

					ToggleSettings.Callback(ToggleSettings.CurrentValue)
				end)

				if not Success then
					siaError(siaHandle)
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					Toggle.Title.Text = "Callback Error"
					print("Rayfield | "..ToggleSettings.Name.." Callback Error " ..tostring(Response))
					warn('Check docs.sirius.menu for help with Rayfield specific development.')
					task.wait(0.5)
					Toggle.Title.Text = ToggleSettings.Name
					TweenService:Create(Toggle, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
				end

				if not ToggleSettings.Ext then
					SaveConfiguration()
				end
			end

			if not ToggleSettings.Ext then
				if Settings.ConfigurationSaving then
					if Settings.ConfigurationSaving.Enabled and ToggleSettings.Flag then
						RayfieldLibrary.Flags[ToggleSettings.Flag] = ToggleSettings
					end
				end
			end


			Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
				Toggle.Switch.BackgroundColor3 = SelectedTheme.ToggleBackground

				if SelectedTheme ~= RayfieldLibrary.Theme.Default then
					Toggle.Switch.Shadow.Visible = false
				end

				task.wait()

				if not ToggleSettings.CurrentValue then
					Toggle.Switch.Indicator.UIStroke.Color = SelectedTheme.ToggleDisabledStroke
					Toggle.Switch.Indicator.BackgroundColor3 = SelectedTheme.ToggleDisabled
					Toggle.Switch.UIStroke.Color = SelectedTheme.ToggleDisabledOuterStroke
				else
					Toggle.Switch.Indicator.UIStroke.Color = SelectedTheme.ToggleEnabledStroke
					Toggle.Switch.Indicator.BackgroundColor3 = SelectedTheme.ToggleEnabled
					Toggle.Switch.UIStroke.Color = SelectedTheme.ToggleEnabledOuterStroke
				end
			end)

			return ToggleSettings
		end

		
		function Tab:CreateSlider(SliderSettings)
			local SLDragging = false
			local siaHandle = siaElement("slider", SliderSettings.Name, siaTab)
			
			local function siaPosition(value: number): number
				local span = SliderSettings.Range[2] - SliderSettings.Range[1]
				return if span > 0 then (value - SliderSettings.Range[1]) / span else 0
			end
			siaSetState(siaHandle, siaPosition(SliderSettings.CurrentValue))
			local Slider = Elements.Template.Slider:Clone()
			Slider.Name = SliderSettings.Name
			Slider.Title.Text = SliderSettings.Name
			Slider.Visible = true
			Slider.Parent = TabPage

			Slider.BackgroundTransparency = 1
			Slider.UIStroke.Transparency = 1
			Slider.Title.TextTransparency = 1

			if SelectedTheme ~= RayfieldLibrary.Theme.Default then
				Slider.Main.Shadow.Visible = false
			end

			Slider.Main.BackgroundColor3 = SelectedTheme.SliderBackground
			Slider.Main.UIStroke.Color = SelectedTheme.SliderStroke
			Slider.Main.Progress.UIStroke.Color = SelectedTheme.SliderStroke
			Slider.Main.Progress.BackgroundColor3 = SelectedTheme.SliderProgress

			TweenService:Create(Slider, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Slider.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
			TweenService:Create(Slider.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()	

			Slider.Main.Progress.Size =	UDim2.new(0, Slider.Main.AbsoluteSize.X * ((SliderSettings.CurrentValue - SliderSettings.Range[1]) / (SliderSettings.Range[2] - SliderSettings.Range[1])) > 5 and Slider.Main.AbsoluteSize.X * ((SliderSettings.CurrentValue - SliderSettings.Range[1]) / (SliderSettings.Range[2] - SliderSettings.Range[1])) or 5, 1, 0)

			if not SliderSettings.Suffix then
				Slider.Main.Information.Text = tostring(SliderSettings.CurrentValue)
			else
				Slider.Main.Information.Text = tostring(SliderSettings.CurrentValue) .. " " .. SliderSettings.Suffix
			end

			Slider.MouseEnter:Connect(function()
				TweenService:Create(Slider, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
			end)

			Slider.MouseLeave:Connect(function()
				TweenService:Create(Slider, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
			end)

			Slider.Main.Interact.InputBegan:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then 
					TweenService:Create(Slider.Main.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					TweenService:Create(Slider.Main.Progress.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					SLDragging = true 
				end 
			end)

			Slider.Main.Interact.InputEnded:Connect(function(Input) 
				if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then 
					if SLDragging then siaUsed(siaHandle, "set", siaPosition(SliderSettings.CurrentValue)) end
					TweenService:Create(Slider.Main.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0.4}):Play()
					TweenService:Create(Slider.Main.Progress.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0.3}):Play()
					SLDragging = false 
				end 
			end)

			Slider.Main.Interact.MouseButton1Down:Connect(function(X)
				local Current = Slider.Main.Progress.AbsolutePosition.X + Slider.Main.Progress.AbsoluteSize.X
				local Start = Current
				local Location = X
				local Loop; Loop = RunService.Stepped:Connect(function()
					if SLDragging then
						Location = UserInputService:GetMouseLocation().X
						Current = Current + 0.025 * (Location - Start)

						if Location < Slider.Main.AbsolutePosition.X then
							Location = Slider.Main.AbsolutePosition.X
						elseif Location > Slider.Main.AbsolutePosition.X + Slider.Main.AbsoluteSize.X then
							Location = Slider.Main.AbsolutePosition.X + Slider.Main.AbsoluteSize.X
						end

						if Current < Slider.Main.AbsolutePosition.X + 5 then
							Current = Slider.Main.AbsolutePosition.X + 5
						elseif Current > Slider.Main.AbsolutePosition.X + Slider.Main.AbsoluteSize.X then
							Current = Slider.Main.AbsolutePosition.X + Slider.Main.AbsoluteSize.X
						end

						if Current <= Location and (Location - Start) < 0 then
							Start = Location
						elseif Current >= Location and (Location - Start) > 0 then
							Start = Location
						end
						TweenService:Create(Slider.Main.Progress, TweenInfo.new(0.45, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new(0, Current - Slider.Main.AbsolutePosition.X, 1, 0)}):Play()
						local NewValue = SliderSettings.Range[1] + (Location - Slider.Main.AbsolutePosition.X) / Slider.Main.AbsoluteSize.X * (SliderSettings.Range[2] - SliderSettings.Range[1])

						NewValue = math.floor(NewValue / SliderSettings.Increment + 0.5) * (SliderSettings.Increment * 10000000) / 10000000
						NewValue = math.clamp(NewValue, SliderSettings.Range[1], SliderSettings.Range[2])

						if not SliderSettings.Suffix then
							Slider.Main.Information.Text = tostring(NewValue)
						else
							Slider.Main.Information.Text = tostring(NewValue) .. " " .. SliderSettings.Suffix
						end

						if SliderSettings.CurrentValue ~= NewValue then
							siaSetState(siaHandle, siaPosition(NewValue))
							local Success, Response = pcall(function()
								SliderSettings.Callback(NewValue)
							end)
							if not Success then
								TweenService:Create(Slider, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
								TweenService:Create(Slider.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
								Slider.Title.Text = "Callback Error"
								siaError(siaHandle)
								print("Rayfield | "..SliderSettings.Name.." Callback Error " ..tostring(Response))
								warn('Check docs.sirius.menu for help with Rayfield specific development.')
								task.wait(0.5)
								Slider.Title.Text = SliderSettings.Name
								TweenService:Create(Slider, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
								TweenService:Create(Slider.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
							end

							SliderSettings.CurrentValue = NewValue
							if not SliderSettings.Ext then
								SaveConfiguration()
							end
						end
					else
						TweenService:Create(Slider.Main.Progress, TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new(0, Location - Slider.Main.AbsolutePosition.X > 5 and Location - Slider.Main.AbsolutePosition.X or 5, 1, 0)}):Play()
						Loop:Disconnect()
					end
				end)
			end)

			function SliderSettings:Set(NewVal)
				local NewVal = math.clamp(NewVal, SliderSettings.Range[1], SliderSettings.Range[2])

				TweenService:Create(Slider.Main.Progress, TweenInfo.new(0.45, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new(0, Slider.Main.AbsoluteSize.X * ((NewVal - SliderSettings.Range[1]) / (SliderSettings.Range[2] - SliderSettings.Range[1])) > 5 and Slider.Main.AbsoluteSize.X * ((NewVal - SliderSettings.Range[1]) / (SliderSettings.Range[2] - SliderSettings.Range[1])) or 5, 1, 0)}):Play()
				Slider.Main.Information.Text = tostring(NewVal) .. " " .. (SliderSettings.Suffix or "")
				siaSetState(siaHandle, siaPosition(NewVal))

				local Success, Response = pcall(function()
					SliderSettings.Callback(NewVal)
				end)

				if not Success then
					TweenService:Create(Slider, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
					TweenService:Create(Slider.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 1}):Play()
					Slider.Title.Text = "Callback Error"
					siaError(siaHandle)
					print("Rayfield | "..SliderSettings.Name.." Callback Error " ..tostring(Response))
					warn('Check docs.sirius.menu for help with Rayfield specific development.')
					task.wait(0.5)
					Slider.Title.Text = SliderSettings.Name
					TweenService:Create(Slider, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Slider.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {Transparency = 0}):Play()
				end

				SliderSettings.CurrentValue = NewVal
				if not SliderSettings.Ext then
					SaveConfiguration()
				end
			end

			if Settings.ConfigurationSaving then
				if Settings.ConfigurationSaving.Enabled and SliderSettings.Flag then
					RayfieldLibrary.Flags[SliderSettings.Flag] = SliderSettings
				end
			end

			Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
				if SelectedTheme ~= RayfieldLibrary.Theme.Default then
					Slider.Main.Shadow.Visible = false
				end

				Slider.Main.BackgroundColor3 = SelectedTheme.SliderBackground
				Slider.Main.UIStroke.Color = SelectedTheme.SliderStroke
				Slider.Main.Progress.UIStroke.Color = SelectedTheme.SliderStroke
				Slider.Main.Progress.BackgroundColor3 = SelectedTheme.SliderProgress
			end)

			return SliderSettings
		end

		Rayfield.Main:GetPropertyChangedSignal('BackgroundColor3'):Connect(function()
			TabButton.UIStroke.Color = SelectedTheme.TabStroke

			if Elements.UIPageLayout.CurrentPage == TabPage then
				TabButton.BackgroundColor3 = SelectedTheme.TabBackgroundSelected
				TabButton.Image.ImageColor3 = SelectedTheme.SelectedTabTextColor
				TabButton.Title.TextColor3 = SelectedTheme.SelectedTabTextColor
			else
				TabButton.BackgroundColor3 = SelectedTheme.TabBackground
				TabButton.Image.ImageColor3 = SelectedTheme.TabTextColor
				TabButton.Title.TextColor3 = SelectedTheme.TabTextColor
			end
		end)

		return Tab
	end

	Elements.Visible = true


	task.wait(1.1)
	TweenService:Create(Main, TweenInfo.new(0.7, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {Size = UDim2.new(0, 390, 0, 90)}):Play()
	task.wait(0.3)
	TweenService:Create(LoadingFrame.Title, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
	TweenService:Create(LoadingFrame.Subtitle, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
	TweenService:Create(LoadingFrame.Version, TweenInfo.new(0.2, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()
	task.wait(0.1)
	TweenService:Create(Main, TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = useMobileSizing and UDim2.new(0, 500, 0, 275) or UDim2.new(0, 500, 0, 475)}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {ImageTransparency = 0.6}):Play()

	Topbar.BackgroundTransparency = 1
	Topbar.Divider.Size = UDim2.new(0, 0, 0, 1)
	Topbar.Divider.BackgroundColor3 = SelectedTheme.ElementStroke
	Topbar.CornerRepair.BackgroundTransparency = 1
	Topbar.Title.TextTransparency = 1
	Topbar.Search.ImageTransparency = 1
	if Topbar:FindFirstChild('Settings') then
		Topbar.Settings.ImageTransparency = 1
	end
	Topbar.ChangeSize.ImageTransparency = 1
	Topbar.Hide.ImageTransparency = 1


	task.wait(0.5)
	Topbar.Visible = true
	TweenService:Create(Topbar, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Topbar.CornerRepair, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0}):Play()
	task.wait(0.1)
	TweenService:Create(Topbar.Divider, TweenInfo.new(1, Enum.EasingStyle.Exponential), {Size = UDim2.new(1, 0, 0, 1)}):Play()
	TweenService:Create(Topbar.Title, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {TextTransparency = 0}):Play()
	task.wait(0.05)
	TweenService:Create(Topbar.Search, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {ImageTransparency = 0.8}):Play()
	task.wait(0.05)
	if Topbar:FindFirstChild('Settings') then
		TweenService:Create(Topbar.Settings, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {ImageTransparency = 0.8}):Play()
		task.wait(0.05)
	end
	TweenService:Create(Topbar.ChangeSize, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {ImageTransparency = 0.8}):Play()
	task.wait(0.05)
	TweenService:Create(Topbar.Hide, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {ImageTransparency = 0.8}):Play()
	task.wait(0.3)

	if dragBar then
		TweenService:Create(dragBarCosmetic, TweenInfo.new(0.6, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0.7}):Play()
	end

	function Window.ModifyTheme(NewTheme)
		local success = pcall(ChangeTheme, NewTheme)
		if not success then
			RayfieldLibrary:Notify({Title = 'Unable to Change Theme', Content = 'We are unable find a theme on file.', Image = 4400704299})
		else
			RayfieldLibrary:Notify({Title = 'Theme Changed', Content = 'Successfully changed theme to '..(typeof(NewTheme) == 'string' and NewTheme or 'Custom Theme')..'.', Image = 4483362748})
		end
	end

	local success, result = pcall(function()
		createSettings(Window)
	end)

	if not success then warn('Rayfield had an issue creating settings.') end

	
	if analyticsAllowed() and loadReporter() then
		local themeName = "Default"
		if Settings.Theme then
			if type(Settings.Theme) == "string" then
				themeName = Settings.Theme
			elseif type(Settings.Theme) == "table" then
				themeName = "Custom"
			end
		end

		local discordInvite = nil
		if Settings.Discord and Settings.Discord.Enabled and Settings.Discord.Invite and Settings.Discord.Invite ~= "" then
			local raw = tostring(Settings.Discord.Invite)
			
			discordInvite = (raw:match("discord%.gg/([%w%-]+)") or raw:match("discord%.com/invite/([%w%-]+)") or raw):sub(1, 32)
		end

		local sampleSend = false

		
		if not Settings.ScriptID and math.random() > 0.4 then
			sampleSend = true
		end

		
			reporter:windowCreated({
				script_name        = Settings.Name or "Unknown",
				script_version     = Release,
				interface_version  = InterfaceBuild,
				theme              = themeName,
				is_mobile          = useMobileSizing and true or false,
				has_key_system     = Settings.KeySystem and true or false,
				discord_invite     = discordInvite,
				config_saving      = (Settings.ConfigurationSaving and Settings.ConfigurationSaving.Enabled) and true or false,
				script_id          = Settings.ScriptID or sampleSend and 'sid_tzfyxawonjx9' or nil,
				verification_token = Settings.VerificationToken,
			})
		
	end

	return Window
end

local function setVisibility(visibility: boolean, notify: boolean?)
	if Debounce then return end
	if visibility then
		Hidden = false
		Unhide()
	else
		Hidden = true
		Hide(notify)
	end
end

function RayfieldLibrary:SetVisibility(visibility: boolean)
	setVisibility(visibility, false)
end

function RayfieldLibrary:IsVisible(): boolean
	return not Hidden
end

local hideHotkeyConnection 
function RayfieldLibrary:Destroy()
	rayfieldDestroyed = true
	siaCall("window", "close")
	
	if reporter and reporter.disable then
		pcall(reporter.disable, reporter)
	end
	if hideHotkeyConnection then
		hideHotkeyConnection:Disconnect()
	end
	for _, connection in keybindConnections do
		connection:Disconnect()
	end
	Rayfield:Destroy()
end

Topbar.ChangeSize.MouseButton1Click:Connect(function()
	if Debounce then return end
	if Minimised then
		Minimised = false
		Maximise()
	else
		Minimised = true
		Minimise()
	end
end)

Main.Search.Input:GetPropertyChangedSignal('Text'):Connect(function()
	if #Main.Search.Input.Text > 0 then
		if not Elements.UIPageLayout.CurrentPage:FindFirstChild('SearchTitle-fsefsefesfsefesfesfThanks') then 
			local searchTitle = Elements.Template.SectionTitle:Clone()
			searchTitle.Parent = Elements.UIPageLayout.CurrentPage
			searchTitle.Name = 'SearchTitle-fsefsefesfsefesfesfThanks'
			searchTitle.LayoutOrder = -100
			searchTitle.Title.Text = "Results from '"..Elements.UIPageLayout.CurrentPage.Name.."'"
			searchTitle.Visible = true
		end
	else
		local searchTitle = Elements.UIPageLayout.CurrentPage:FindFirstChild('SearchTitle-fsefsefesfsefesfesfThanks')

		if searchTitle then
			searchTitle:Destroy()
		end
	end

	for _, element in ipairs(Elements.UIPageLayout.CurrentPage:GetChildren()) do
		if element.ClassName ~= 'UIListLayout' and element.Name ~= 'Placeholder' and element.Name ~= 'SearchTitle-fsefsefesfsefesfesfThanks' then
			if element.Name == 'SectionTitle' then
				if #Main.Search.Input.Text == 0 then
					element.Visible = true
				else
					element.Visible = false
				end
			else
				if string.lower(element.Name):find(string.lower(Main.Search.Input.Text), 1, true) then
					element.Visible = true
				else
					element.Visible = false
				end
			end
		end
	end
end)

Main.Search.Input.FocusLost:Connect(function(enterPressed)
	if #Main.Search.Input.Text == 0 and searchOpen then
		task.wait(0.12)
		closeSearch()
	end
end)

Topbar.Search.MouseButton1Click:Connect(function()
	task.spawn(function()
		if searchOpen then
			closeSearch()
		else
			openSearch()
		end
	end)
end)

if Topbar:FindFirstChild('Settings') then
	Topbar.Settings.MouseButton1Click:Connect(function()
		task.spawn(function()
			for _, OtherTabButton in ipairs(TabList:GetChildren()) do
				if OtherTabButton.Name ~= "Template" and OtherTabButton.ClassName == "Frame" and OtherTabButton.Name ~= "Placeholder" then
					TweenService:Create(OtherTabButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundColor3 = SelectedTheme.TabBackground}):Play()
					TweenService:Create(OtherTabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextColor3 = SelectedTheme.TabTextColor}):Play()
					TweenService:Create(OtherTabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageColor3 = SelectedTheme.TabTextColor}):Play()
					TweenService:Create(OtherTabButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {BackgroundTransparency = 0.7}):Play()
					TweenService:Create(OtherTabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {TextTransparency = 0.2}):Play()
					TweenService:Create(OtherTabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0.2}):Play()
					TweenService:Create(OtherTabButton.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {Transparency = 0.5}):Play()
				end
			end

			siaCurrentTab = nil
			Elements.UIPageLayout:JumpTo(Elements['Rayfield Settings'])
		end)
	end)

end


Topbar.Hide.MouseButton1Click:Connect(function()
	setVisibility(Hidden, not useMobileSizing)
end)

hideHotkeyConnection = UserInputService.InputBegan:Connect(function(input, processed)
	if rayfieldDestroyed then return end
	if (input.KeyCode == Enum.KeyCode[getSetting("General", "rayfieldOpen")]) and not processed then
		if Debounce then return end
		if Hidden then
			Hidden = false
			Unhide()
		else
			Hidden = true
			Hide()
		end
	end
end)

if MPrompt then
	MPrompt.Interact.MouseButton1Click:Connect(function()
		if Debounce then return end
		if Hidden then
			Hidden = false
			Unhide()
		end
	end)
end

for _, TopbarButton in ipairs(Topbar:GetChildren()) do
	if TopbarButton.ClassName == "ImageButton" and TopbarButton.Name ~= 'Icon' then
		TopbarButton.MouseEnter:Connect(function()
			TweenService:Create(TopbarButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0}):Play()
		end)

		TopbarButton.MouseLeave:Connect(function()
			TweenService:Create(TopbarButton, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0.8}):Play()
		end)
	end
end


function RayfieldLibrary:LoadConfiguration()
	local config

	if debugX then
		warn('Loading Configuration')
	end

	if useStudio then
		config = [[{"Toggle1adwawd":true,"ColorPicker1awd":{"B":255,"G":255,"R":255},"Slider1dawd":100,"ColorPicfsefker1":{"B":255,"G":255,"R":255},"Slidefefsr1":80,"dawdawd":"","Input1":"hh","Keybind1":"B","Dropdown1":["Ocean"]}]]
	end

	if CEnabled then
		local notified
		local loaded

		local success, result = pcall(function()
			if useStudio and config then
				loaded = LoadConfiguration(config)
				return
			end

			if isfile then 
				local configPath = ConfigurationFolder .. "/" .. CFileName .. ConfigurationExtension
				if CLegacyFileName and not callSafely(isfile, configPath) then
					local legacyPath = ConfigurationFolder .. "/" .. CLegacyFileName .. ConfigurationExtension
					if callSafely(isfile, legacyPath) then
						configPath = legacyPath
					end
				end
				if callSafely(isfile, configPath) then
					loaded = LoadConfiguration(callSafely(readfile, configPath))
				end
			else
				notified = true
				RayfieldLibrary:Notify({Title = "Rayfield Configurations", Content = "We couldn't enable Configuration Saving as you are not using software with filesystem support.", Image = 4384402990})
			end
		end)

		if success and loaded and not notified then
			RayfieldLibrary:Notify({Title = "Rayfield Configurations", Content = "The configuration file for this script has been loaded from a previous session.", Image = 4384403532})
		elseif not success and not notified then
			warn('Rayfield Configurations Error | '..tostring(result))
			RayfieldLibrary:Notify({Title = "Rayfield Configurations", Content = "We've encountered an issue loading your configuration correctly.\n\nCheck the Developer Console for more information.", Image = 4384402990})
		end
	end

	globalLoaded = true
end



if useStudio then
	
	


	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	

	
	

	


	
	
	
	
	
	
	
	
	

	
	
	
	
	
	
	
	
	
	
	
	

	
	
	
	
	
	
	
	
	
	
	


	

	

	
	
	
	
	
	
	

	
	
	
	
	
	
	
	
	

	
	
	
	
	
	
	
	
	

	
	
	
	
	
	
	
	
	
	
	
	

	
	
	
	
	
	
	
	
	
	
	

	
	
	
	

	
	
	
	
	
	
	
	
	
	
	
	


	
	
	
	
	

	
	

	
	
	
	
	

	
	
	
	
	

	
	
	

	
	
	
	
	
	
	

	
	

	
	
	
	

	
	
	
	
	
	
	
	
	
	

	

	

	
end

if CEnabled and Main:FindFirstChild('Notice') then
	Main.Notice.BackgroundTransparency = 1
	Main.Notice.Title.TextTransparency = 1
	Main.Notice.Size = UDim2.new(0, 0, 0, 0)
	Main.Notice.Position = UDim2.new(0.5, 0, 0, -100)
	Main.Notice.Visible = true


	TweenService:Create(Main.Notice, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {Size = UDim2.new(0, 280, 0, 35), Position = UDim2.new(0.5, 0, 0, -50), BackgroundTransparency = 0.5}):Play()
	TweenService:Create(Main.Notice.Title, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), {TextTransparency = 0.1}):Play()
end





task.delay(4, function()
	RayfieldLibrary.LoadConfiguration()
	if Main:FindFirstChild('Notice') and Main.Notice.Visible then
		TweenService:Create(Main.Notice, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {Size = UDim2.new(0, 100, 0, 25), Position = UDim2.new(0.5, 0, 0, -100), BackgroundTransparency = 1}):Play()
		TweenService:Create(Main.Notice.Title, TweenInfo.new(0.3, Enum.EasingStyle.Exponential), {TextTransparency = 1}):Play()

		task.wait(0.5)
		Main.Notice.Visible = false
	end
end)

return RayfieldLibrary

    end)
    if ok then Rayfield = lib else print("[sc] rayfield load failed: " .. tostring(lib)) end
end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local lp = Players.LocalPlayer
local genv = getgenv and getgenv() or _G

genv.__sc_gen = (genv.__sc_gen or 0) + 1
if genv.__sc_cleanup then pcall(genv.__sc_cleanup) end
local gen = genv.__sc_gen

local cleanups = {}
genv.__sc_cleanup = function()
    for _, f in ipairs(cleanups) do pcall(f) end
    cleanups = {}
end
local function onCleanup(f) cleanups[#cleanups + 1] = f end
local function alive() return genv.__sc_gen == gen end
local function onRender(fn)
    local c = RunService.RenderStepped:Connect(fn)
    onCleanup(function() c:Disconnect() end)
    return c
end

local S = genv.__sc or {}
genv.__sc = S
local defaults = {
    aim = true, part = "Head", wall = true, team = true,
    auto = false, equip = true,
    esp = true, espBox = true, espName = true, espHealth = true, espDist = true,
    espTeam = true, espMax = 1000,
    predict = true, bulletSpeed = 400, leadGain = 1, delayScale = 1,
    autoSpeed = true, vertLead = true, accLead = false,
    dig = false, digRate = 0.06, digRadius = 22, digSword = true,
    taunt = true,
    bulletVis = true, bulletPath = true, bulletEta = true, bulletBlock = true,
    bulletTrail = 14, bulletMax = 24,
    bulletRange = 260, bulletEtaRange = 200,
    antiBullet = true, antiBulletEnemy = true,
    dodgeLead = 1.0, dodgeDist = 9.5, dodgeRadius = 5.5,
    rocketVis = true, rocketImpact = true, rocketDodge = true, rocketEnemy = true,
    rocketBlast = 16, rocketLead = 1.6, rocketLearn = true,
    antiNuke = true, nukeImpact = 9, nukeLead = 2, nukeShake = true,
    autoReclaim = true,
    flagFarm = false, flagNoclip = true, flagStepWait = 8, flagStay = 2.5, flagSpeed = 25,
    aimLearn = true, aimLeadBias = 0, aimBiasR = 0, aimBiasU = 0, aimJitter = 0.1,
    aimGain = 1,
}
for k, v in pairs(defaults) do
    if S[k] == nil then S[k] = v end
end

if (S.predVer or 0) < 5 then
    S.predVer = 5
    S.delayScale = 1
    S.aimLeadBias, S.aimBiasR, S.aimBiasU, S.aimGain = 0, 0, 0, 1
    S.aimRangeSlope = 0
    S.aimFitN, S.aimFitSx, S.aimFitSy, S.aimFitSxx, S.aimFitSxy = 0, 0, 0, 0, 0
    S.targetAcc = nil
end

if (S.dodgeVer or 0) < 4 then
    S.dodgeLead = 0.75
    S.dodgeDist = 7
    S.dodgeRadius = 5.0
    S.dodgeVer = 4
end

if (S.dodgeVer or 0) < 6 then
    S.dodgeLead = 0.75
    S.dodgeDist = 7
    S.dodgeRadius = 5.0
    S.rocketLead = 1.2
    S.dodgeDash = nil
    S.dodgeSpin = nil
    S.dodgeSpinDeg = nil
    S.lastDodgeDur = nil
    S.dodgeVer = 6
end

if (S.dodgeVer or 0) < 7 then
    S.dodgeLead = 1.0
    S.dodgeDist = 9.5
    S.dodgeRadius = 5.5
    S.rocketLead = 1.6
    S.dodgeVer = 7
end

if (S.nukeVer or 0) < 2 then
    S.nukeLead = 2
    S.nukeVer = 2
end

if (S.perfVer or 0) < 1 then
    if (S.bulletMax or 24) > 12 then S.bulletMax = 12 end
    S.bulletRange = S.bulletRange or 260
    S.perfVer = 1
end

S.flagFarm = false
S.flagBusy = false
S.flagFarmRunning = false
S.flagFarmStep = nil
if (S.flagVer or 0) < 2 then
    S.flagStepWait = 8
    S.flagStay = 2.5
    S.flagSpeed = 25
    S.flagVer = 2
end
S.silent = false
S.taunting = false
S.uiOk = nil
S.uiErr = nil
S.uiLoading = false

local notifier = function() end
local function notify(title, content, duration)
    pcall(notifier, title, content, duration)
    print("[sc] " .. tostring(title) .. ": " .. tostring(content))
end

local ShotTarget = RS:WaitForChild("Events"):WaitForChild("Remote"):WaitForChild("ShotTarget")

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude

pcall(function() rp.RespectCanCollide = true end)
local losFilter = { lp.Character, workspace.CurrentCamera }
local losChar = lp.Character
rp.FilterDescendantsInstances = losFilter

local function hitPart(char, name)
    if name == "Head" then return char:FindFirstChild("Head") end
    if name == "Torso" then return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") end
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
end

local function visible(char, pos, origin)
    local from = origin or workspace.CurrentCamera.CFrame.Position
    local hit = workspace:Raycast(from, pos - from, rp)
    return not hit or hit.Instance:IsDescendantOf(char)
end

local function fireOrigin()
    local char = lp.Character
    local root = char and char.PrimaryPart
    local base = root and root.Position or workspace.CurrentCamera.CFrame.Position
    local last = S.lastBulletOrigin
    if last and (last - base).Magnitude < 18 and os.clock() - (S.lastBulletAt or 0) < 1.2 then
        return last
    end
    local tool = char and char:FindFirstChild("Sniper")
    local handle = tool and tool:FindFirstChild("Handle")
    if handle then return handle.Position end
    if root then return base + Vector3.new(0, 1.5, 0) end
    return workspace.CurrentCamera.CFrame.Position
end

local function getTarget()
    local cam = workspace.CurrentCamera
    local vp = cam.ViewportSize
    local cx, cy = vp.X * 0.5, vp.Y * 0.5
    if losChar ~= lp.Character then
        losChar = lp.Character
        if losChar then
            losFilter = { losChar, workspace.CurrentCamera }
        else
            losFilter = { workspace.CurrentCamera }
        end
        rp.FilterDescendantsInstances = losFilter
    end
    local from = fireOrigin()
    local cands = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local okTeam = (not S.team) or (not lp.Team) or (not p.Team) or (p.Team ~= lp.Team)
            if hum and hum.Health > 0 and okTeam and not p.Character:FindFirstChildOfClass("ForceField") then
                local part = hitPart(p.Character, S.part)
                if part then
                    local sp = cam:WorldToViewportPoint(part.Position)
                    local dx, dy = 1, 1
                    if sp.Z > 0 then
                        dx = math.min(math.abs(sp.X - cx) / math.max(cx, 1), 1)
                        dy = math.min(math.abs(sp.Y - cy) / math.max(cy, 1), 1)
                    end
                    local base = 20 * (1 - dy) + 2 * (1 - dx)
                    cands[#cands + 1] = {
                        part = part, char = p.Character, pos = part.Position,
                        base = base, score = base,
                    }
                end
            end
        end
    end
    if #cands == 0 then
        S.targetScore, S.targetBase, S.targetName = nil, nil, nil
        S.targetLos, S.targetVis = nil, nil
        return nil
    end
    table.sort(cands, function(a, b) return a.base > b.base end)
    local best
    for _, c in ipairs(cands) do
        if S.wall then
            c.los = visible(c.char, c.pos, from)
            c.score = c.base + (c.los and 20 or 0)
        else
            c.score = c.base + 20
        end
        if not best or c.score > best.score then best = c end
        if c.base + 20 <= (best and best.score or 0) then break end
    end
    S.targetScore = best and best.score
    S.targetBase = best and best.base
    S.targetName = best and best.char.Name
    S.targetLos = best and best.los
    S.targetVis = best and visible(best.char, best.pos)
    return best and best.part
end
S.getTarget = getTarget

if not genv.__sc_hook_installed and type(hookmetamethod) == "function" then
    genv.__sc_hook_installed = true
    local ok, err = pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)

            if self ~= ShotTarget then return old(self, ...) end
            local method = getnamecallmethod()
            if method ~= "FireServer" then return old(self, ...) end
            local h = genv.__sc_handler
            if h then
                local ok2, repl = pcall(h, self, method, ...)
                if ok2 and type(repl) == "table" then
                    return old(self, table.unpack(repl, 1, repl.n or #repl))
                end
            end
            return old(self, ...)
        end)
    end)
    if not ok then print("[sc] hook failed: " .. tostring(err)) end
end

local function getPing()
    local ok, p = pcall(function() return lp:GetNetworkPing() end)
    if ok and type(p) == "number" then return p end
    return 0.05
end

local aimPending = {}
local aimSeq = 0

local function fmtVec(v)
    if not v then return "nil" end
    return string.format("%.2f,%.2f,%.2f", v.X, v.Y, v.Z)
end

local aimLogBuf = {}
local aimFlushNext = 0

local function flushAimLog(force)
    local n = #aimLogBuf
    if n == 0 then return end
    local now = os.clock()
    if not force and now < aimFlushNext then return end
    aimFlushNext = now + 2
    local chunk = table.concat(aimLogBuf, "\n") .. "\n"
    table.clear(aimLogBuf)
    if type(appendfile) == "function" then
        pcall(appendfile, "sc_shotlog.txt", chunk)
    end
end

local function aimLog(line)
    S.aimLogCount = (S.aimLogCount or 0) + 1
    aimLogBuf[#aimLogBuf + 1] = line
    if #aimLogBuf >= 40 then flushAimLog(true) end
    if S.aimLogCount % 800 == 0 then
        flushAimLog(true)
        pcall(function()
            local old = type(readfile) == "function" and readfile("sc_shotlog.txt") or ""
            local keep, n = {}, 0
            for l in old:gmatch("[^\n]+") do
                n = n + 1
                if n > 400 then keep[#keep + 1] = l end
            end
            if type(writefile) == "function" then
                writefile("sc_shotlog.txt", table.concat(keep, "\n") .. (#keep > 0 and "\n" or ""))
            end
        end)
    end
end
onCleanup(function() flushAimLog(true) end)

S.aimStats = function()
    local n, h, m = S.aimShots or 0, S.aimHits or 0, S.aimMisses or 0
    local den = h + m
    return string.format(
        "shots=%d hits=%d miss=%d skip=%d rate=%.2f leadBias=%.3f slope=%.4f side=%.2f up=%.2f gain=%.2f speed=%.0f delay=%.3f miss=%.2f",
        n, h, m, S.aimSkip or 0, den > 0 and h / den or 0, S.aimLeadBias or 0,
        S.aimRangeSlope or 0, S.aimBiasR or 0,
        S.aimBiasU or 0, S.aimGain or 1, S.obsBulletSpeed or 0, S.avgSpawnDelay or 0,
        S.aimLastMiss and S.aimLastMiss.mag or -1)
end

S.aimReset = function()
    S.aimLeadBias, S.aimBiasR, S.aimBiasU = 0, 0, 0
    S.aimRangeSlope = 0
    S.aimFitN, S.aimFitSx, S.aimFitSy, S.aimFitSxx, S.aimFitSxy = 0, 0, 0, 0, 0
    S.aimGain = 1
    S.aimShots, S.aimHits, S.aimMisses, S.aimOther, S.aimSkip = 0, 0, 0, 0, 0
    S.aimLastMiss = nil
    S.aimLogCount = 0
    S.aimSinceSummary = 0
    S.aimSummaryAt = os.clock()
    S.targetAcc = nil
end

local function learnAimShot(shot)
    if S.aimLearn == false then return end
    if shot.outcome == "other" then return end
    if shot.outcome == "hit" then
        S.aimLeadBias = (S.aimLeadBias or 0) * 0.92
        S.aimBiasR = (S.aimBiasR or 0) * 0.92
        S.aimBiasU = (S.aimBiasU or 0) * 0.92
        S.aimGain = (S.aimGain or 1) * 0.98 + 0.02
        return
    end
    local miss = shot.pass and shot.pass.miss
    if not miss then return end
    local mag = miss.Magnitude
    if mag < 0.02 or mag > 14 then return end
    local vel = shot.targetVel or Vector3.zero
    local flat = Vector3.new(vel.X, 0, vel.Z)
    local speed = flat.Magnitude
    local leadT = shot.leadTime or 0
    local dt = 0
    if speed > 2 and leadT > 0.02 then
        local along = miss:Dot(flat.Unit)
        dt = math.clamp(along / speed, -0.3, 0.3)
        if math.abs(dt) > 0.004 then
            local alpha = 0.22
            S.aimLeadBias = math.clamp((S.aimLeadBias or 0) * (1 - alpha) + dt * alpha, -0.3, 0.3)
            local d = shot.dist or 0
            if d >= 20 then
                local n = (S.aimFitN or 0) * 0.985 + 1
                local sx = (S.aimFitSx or 0) * 0.985 + d
                local sy = (S.aimFitSy or 0) * 0.985 + dt
                local sxx = (S.aimFitSxx or 0) * 0.985 + d * d
                local sxy = (S.aimFitSxy or 0) * 0.985 + d * dt
                if n > 120 then
                    local k = 120 / n
                    n, sx, sy, sxx, sxy = n * k, sx * k, sy * k, sxx * k, sxy * k
                end
                S.aimFitN, S.aimFitSx, S.aimFitSy, S.aimFitSxx, S.aimFitSxy = n, sx, sy, sxx, sxy
                if n >= 10 then
                    local den = n * sxx - sx * sx
                    if den > 1e-6 then
                        local fit = math.clamp((n * sxy - sx * sy) / den, -0.0004, 0.0004)
                        S.aimRangeSlope = (S.aimRangeSlope or 0) * 0.94 + fit * 0.06
                    end
                end
            end
        end
        local total = (shot.travel or 0) + (shot.delay or 0)
        if total > 0.05 then
            local dg = math.clamp(dt / total, -0.4, 0.4)
            S.aimGain = math.clamp((S.aimGain or 1) * 0.88 + (1 + dg) * 0.12, 0.7, 1.3)
        end
    end
    local right = shot.camRight or Vector3.new(1, 0, 0)
    local up = shot.camUp or Vector3.new(0, 1, 0)
    local r = miss:Dot(right)
    local u = miss:Dot(up)
    local alpha = 0.12
    if math.abs(r) > 0.1 and math.abs(r) <= 5 then
        S.aimBiasR = math.clamp((S.aimBiasR or 0) * (1 - alpha) + r * alpha, -3, 3)
    end
    if shot.grounded and math.abs(u) > 0.1 and math.abs(u) <= 4 then
        S.aimBiasU = math.clamp((S.aimBiasU or 0) * (1 - alpha) + u * alpha, -2.5, 2.5)
    end
    S.aimLastMiss = { dt = dt, r = r, u = u, mag = mag, at = os.clock() }
end

local function finalizeAimShot(shot, outcome)
    if not shot or shot.done then return end
    shot.done = true
    shot.outcome = outcome or shot.outcome or "expired"
    if shot.outcome == "hit" then
        S.aimHits = (S.aimHits or 0) + 1
    elseif shot.outcome == "other" then
        S.aimOther = (S.aimOther or 0) + 1
    elseif shot.outcome == "no_bullet" then
        S.aimSkip = (S.aimSkip or 0) + 1
    else
        S.aimMisses = (S.aimMisses or 0) + 1
    end
    learnAimShot(shot)
    local miss = shot.pass and shot.pass.miss
    local line = table.concat({
        "t=" .. string.format("%.2f", shot.t0),
        "seq=" .. tostring(shot.seq),
        "target=" .. tostring(shot.targetName),
        "weapon=" .. tostring(shot.weapon),
        "ping=" .. string.format("%.3f", shot.ping or 0),
        "dist=" .. string.format("%.1f", shot.dist or 0),
        "speed=" .. string.format("%.0f", shot.bulletSpeed or 0),
        "speedAct=" .. string.format("%.0f", shot.actualSpeed or 0),
        "spawnD=" .. string.format("%.3f", shot.spawnD or 0),
        "borigin=" .. fmtVec(shot.bulletOrigin),
        "bd=" .. string.format("%.1f", shot.bulletDist or -1),
        "travel=" .. string.format("%.3f", shot.travel or 0),
        "delay=" .. string.format("%.3f", shot.delay or 0),
        "lat=" .. string.format("%.3f", shot.delay or 0),
        "slope=" .. string.format("%.4f", shot.rangeSlope or 0),
        "acc=" .. string.format("%.1f", shot.accLead or 0),
        "los=" .. tostring(shot.los),
        "vis=" .. tostring(shot.camVis),
        "leadT=" .. string.format("%.3f", shot.leadTime or 0),
        "lead=" .. string.format("%.1f", shot.lead or 0),
        "vert=" .. string.format("%.1f", shot.vertLead or 0),
        "air=" .. tostring(shot.air or false),
        "biasT=" .. string.format("%.3f", shot.leadBias or 0),
        "biasR=" .. string.format("%.2f", shot.biasR or 0),
        "biasU=" .. string.format("%.2f", shot.biasU or 0),
        "jit=" .. string.format("%.2f", shot.jitter or 0),
        "tpos=" .. fmtVec(shot.targetPos),
        "tvel=" .. fmtVec(shot.targetVel),
        "opos=" .. fmtVec(shot.ownPos),
        "ovel=" .. fmtVec(shot.ownVel),
        "aim=" .. fmtVec(shot.aim),
        "outcome=" .. shot.outcome,
        "hit=" .. tostring(shot.hitPart or ""),
        "hitpos=" .. fmtVec(shot.hitPos),
        "hitoff=" .. string.format("%.2f", shot.hitPos and (shot.hitPos - shot.aim).Magnitude or -1),
        "hitD=" .. string.format("%.3f", shot.hitD or -1),
        "miss=" .. fmtVec(miss),
        "missd=" .. string.format("%.2f", miss and miss.Magnitude or -1),
        "gain=" .. string.format("%.3f", S.aimGain or 1),
        "obsSpeed=" .. string.format("%.0f", S.obsBulletSpeed or 0),
    }, "|")
    aimLog(line)
    S.aimLast = line
    S.aimSinceSummary = (S.aimSinceSummary or 0) + 1
    local now = os.clock()
    if S.aimSinceSummary >= 20 or now - (S.aimSummaryAt or 0) >= 30 then
        S.aimSinceSummary = 0
        S.aimSummaryAt = now
        local shots, hits, miss = S.aimShots or 0, S.aimHits or 0, S.aimMisses or 0
        local den = hits + miss
        aimLog(string.format(
            "summary|shots=%d|hits=%d|miss=%d|skip=%d|other=%d|rate=%.2f|leadBias=%.3f|slope=%.4f|biasR=%.2f|biasU=%.2f|gain=%.3f|obsSpeed=%.0f|spawnD=%.3f|delayScale=%.2f|vert=%s|acc=%s",
            shots, hits, miss, S.aimSkip or 0, S.aimOther or 0,
            den > 0 and hits / den or 0,
            S.aimLeadBias or 0, S.aimRangeSlope or 0, S.aimBiasR or 0, S.aimBiasU or 0,
            S.aimGain or 1, S.obsBulletSpeed or 0, S.avgSpawnDelay or 0,
            S.delayScale or 1, tostring(S.vertLead ~= false), tostring(S.accLead == true)))
    end
end

local function recordAimShot(part, weapon, aimPoint)
    local char = part and part.Parent
    if not (part and char) then return end
    local cam = workspace.CurrentCamera
    local ownChar = lp.Character
    local ownRoot = ownChar and ownChar.PrimaryPart
    local hum = S.target == part and S.targetHum or nil
    local now = os.clock()
    aimSeq = aimSeq + 1
    local shot = {
        seq = aimSeq,
        t0 = now,
        weapon = weapon,
        targetPart = part,
        targetChar = char,
        targetName = char.Name,
        targetPos = part.Position,
        targetVel = part.AssemblyLinearVelocity,
        ownPos = ownRoot and ownRoot.Position or cam.CFrame.Position,
        ownVel = ownRoot and ownRoot.AssemblyLinearVelocity or Vector3.zero,
        camRight = cam.CFrame.RightVector,
        camUp = cam.CFrame.UpVector,
        aim = aimPoint,
        dist = (part.Position - (S.lastPredOrigin or (ownRoot and ownRoot.Position) or cam.CFrame.Position)).Magnitude,
        ping = S.ping or 0,
        bulletSpeed = S.lastPredSpeed or S.obsBulletSpeed or S.bulletSpeed or 400,
        travel = S.lastPredTravel or 0,
        delay = S.lastPredDelay or 0,
        rangeSlope = S.lastPredSlope or 0,
        accLead = S.lastPredAcc or 0,
        los = S.targetLos,
        camVis = S.targetVis,
        vertLead = S.lastVertLead or 0,
        air = hum ~= nil and hum.FloorMaterial == Enum.Material.Air,
        leadTime = S.lastLeadTime or 0,
        lead = S.lastLead or 0,
        leadBias = S.aimLeadBias or 0,
        biasR = S.aimBiasR or 0,
        biasU = S.aimBiasU or 0,
        jitter = S.lastJitter or 0,
        gain = S.aimGain or 1,
        grounded = hum ~= nil and hum.FloorMaterial ~= Enum.Material.Air,
        lastTargetPos = part.Position,
    }
    aimPending[#aimPending + 1] = shot
    if #aimPending > 12 then table.remove(aimPending, 1) end
    S.aimShots = (S.aimShots or 0) + 1
end

local function predictPoint(part)
    local p0 = part.Position
    if not S.predict then return p0 end
    local cam = workspace.CurrentCamera
    local ownChar = lp.Character
    local root = ownChar and ownChar.PrimaryPart
    local origin = fireOrigin()
    local vel = part.AssemblyLinearVelocity
    local flat = Vector3.new(vel.X, 0, vel.Z)
    local bspeed = math.max((S.autoSpeed ~= false and S.obsBulletSpeed) or S.bulletSpeed or 400, 50)
    local delay = S.avgSpawnDelay
    if not delay then delay = (S.ping or 0.05) + 0.15 end
    local latency = math.clamp(delay - (S.ping or 0) * 0.5, 0, 0.6) * (S.delayScale or 1)
    local gain = S.aimGain or 1
    local learn = S.aimLearn ~= false
    local biasT = learn and (S.aimLeadBias or 0) or 0
    local slope = learn and (S.aimRangeSlope or 0) or 0
    local acc = nil
    if S.accLead == true and S.target == part then
        local a = S.targetAcc
        if a and a.Magnitude > 1 then
            acc = Vector3.new(a.X, 0, a.Z)
            if acc.Magnitude > 80 then acc = acc.Unit * 80 end
        end
    end
    local aim = p0 + flat * math.max(latency + biasT, 0)
    local travel, t = 0, 0
    for _ = 1, 3 do
        local d = (aim - origin).Magnitude
        travel = d / bspeed
        t = math.max((travel + latency) * gain + biasT + slope * d, 0) * (S.leadGain or 1)
        aim = p0 + flat * t
        if acc then
            local al = acc * (0.5 * t * t)
            if al.Magnitude > 6 then al = al.Unit * 6 end
            aim = aim + al
        end
    end
    local vert = 0
    local hum = S.target == part and S.targetHum or nil
    if S.vertLead ~= false and hum and hum.FloorMaterial == Enum.Material.Air then
        vert = vel.Y * t - 0.5 * workspace.Gravity * t * t
        vert = math.clamp(vert, -18, 10)
        aim = aim + Vector3.new(0, vert, 0)
    end
    local lead = aim - p0
    if lead.Magnitude > 60 then
        lead = lead.Unit * 60
        aim = p0 + lead
    end
    local jitter = 0
    if learn then
        local j = S.aimJitter or 0
        if j > 0 then
            local r = (math.random() - 0.5) * 2 * j
            local u = (math.random() - 0.5) * j
            aim = aim + cam.CFrame.RightVector * r + cam.CFrame.UpVector * u
            jitter = math.sqrt(r * r + u * u)
        end
        aim = aim + cam.CFrame.RightVector * (S.aimBiasR or 0) + cam.CFrame.UpVector * (S.aimBiasU or 0)
    end
    S.lastLead = lead.Magnitude
    S.lastLeadTime = t
    S.lastJitter = jitter
    S.lastVertLead = vert
    S.lastPredDist = (aim - origin).Magnitude
    S.lastPredSpeed = bspeed
    S.lastPredDelay = latency
    S.lastPredTravel = travel
    S.lastPredSlope = slope
    S.lastPredAcc = acc and acc.Magnitude or 0
    S.lastPredOrigin = origin
    return aim
end
S.predictPoint = predictPoint
S.recordAimShot = recordAimShot
S.finalizeAimShot = finalizeAimShot

genv.__sc_handler = function(self, method, ...)
    if method ~= "FireServer" or self ~= ShotTarget or not S.aim then return nil end
    local t = S.target
    if not (t and t.Parent) then return nil end
    local args = table.pack(...)
    local weapon = args[2]
    if weapon == "Sniper" then
        local aimPoint = predictPoint(t)
        args[1] = aimPoint
        recordAimShot(t, weapon, aimPoint)
    else
        args[1] = t.Position
    end
    S.aimCount = (S.aimCount or 0) + 1
    S.lastAim = t.Parent and t.Parent.Name or t.Name
    S.lastAimPos = args[1]
    S.lastWeapon = weapon
    S.shotAt = os.clock()
    return args
end

local Remote = RS.Events.Remote
local Sniper4Shot = Remote:FindFirstChild("Sniper4Shot")
local OnBulletHit = Remote:FindFirstChild("OnBulletHit")
local BulletsFolder = workspace:FindFirstChild("Bullets") or workspace:WaitForChild("Bullets", 10)

local fxFolder = Instance.new("Folder")
fxFolder.Name = "__sc_bullet_fx"
fxFolder.Parent = workspace
onCleanup(function() pcall(function() fxFolder:Destroy() end) end)

local bullets = {}
local bulletSeq = 0
local function destroyVisual(e)
    if e.trail then pcall(function() e.trail:Destroy() end) e.trail = nil end
    if e.path then pcall(function() e.path:Destroy() end) e.path = nil end
    if e.blocker then pcall(function() e.blocker:Destroy() end) e.blocker = nil end
    if e.gui then pcall(function() e.gui:Destroy() end) e.gui = nil end
    if e.label then e.label = nil end
end

local function dropBullet(id)
    local e = bullets[id]
    if e then
        if e.shot and not e.shot.done then
            finalizeAimShot(e.shot, e.shot.outcome or "expired")
        end
        destroyVisual(e)
        bullets[id] = nil
    end
end

local function newFxPart(transparency, length, thick)
    local p = Instance.new("Part")
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.Neon
    p.Color = Color3.fromRGB(255, 40, 40)
    p.Transparency = transparency
    p.Size = Vector3.new(thick or 0.34, thick or 0.34, math.max(length, 0.2))
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = fxFolder
    return p
end

local function ensureVisual(e, dist)
    if not e.trail then
        e.trail = newFxPart(0.32, S.bulletTrail, 0.36)
    end
    local nearPath = S.bulletPath and dist <= (S.bulletRange or 260)
    if nearPath and not e.path then
        e.path = newFxPart(0.84, 10, 0.22)
    elseif not nearPath and e.path then
        pcall(function() e.path:Destroy() end)
        e.path = nil
    end
    local nearEta = S.bulletEta and dist <= (S.bulletEtaRange or 200)
    if nearEta and not e.gui and e.trail then
        local gui = Instance.new("BillboardGui")
        gui.Name = "eta"
        gui.Size = UDim2.fromOffset(150, 32)
        gui.StudsOffset = Vector3.new(0, 0.9, 0)
        gui.AlwaysOnTop = true
        gui.LightInfluence = 0
        gui.MaxDistance = 2000
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Size = UDim2.fromScale(1, 1)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 16
        label.TextColor3 = Color3.fromRGB(255, 90, 90)
        label.TextStrokeTransparency = 0.5
        label.Text = "0.00s"
        label.Parent = gui
        gui.Adornee = e.trail
        gui.Parent = e.trail
        e.gui = gui
        e.label = label
    elseif not nearEta and e.gui then
        pcall(function() e.gui:Destroy() end)
        e.gui = nil
        e.label = nil
    end
end

local bulletRP = RaycastParams.new()
bulletRP.FilterType = Enum.RaycastFilterType.Exclude

local function bulletTarget(hit)
    if not hit then return nil, false end
    local inst = hit.Instance
    local model = inst:FindFirstAncestorOfClass("Model")
    local hum = model and model:FindFirstChildOfClass("Humanoid")
    local plr = model and Players:GetPlayerFromCharacter(model)
    if plr and hum then
        local extra = inst.Name == "Head" and " (head)" or ""
        return plr.Name .. extra, true
    end
    local dirts = workspace:FindFirstChild("Dirts")
    if dirts and inst:IsDescendantOf(dirts) then return "dirt", false end
    return inst.Name, false
end

if Sniper4Shot then
    local conn = Sniper4Shot.OnClientEvent:Connect(function(shooter, id, origin, dir)
        if shooter == lp and S.shotAt then
            local d = os.clock() - S.shotAt
            if d >= 0 and d < 0.6 then
                S.spawnDelay = d
                S.spawnSamples = (S.spawnSamples or 0) + 1
                S.avgSpawnDelay = S.avgSpawnDelay and (S.avgSpawnDelay * 0.8 + d * 0.2) or d
            end
        end
        if typeof(origin) ~= "Vector3" or typeof(dir) ~= "Vector3" then return end
        local speed = dir.Magnitude
        if speed < 1 then return end
        local unit = dir.Unit
        local life = speed <= 320 and 3.3 or 2.2
        if bullets[id] then dropBullet(id) end
        bulletSeq = bulletSeq + 1
        local e = {
            id = id,
            origin = origin,
            dir = unit,
            speed = speed,
            t0 = os.clock(),
            life = life,
            seq = bulletSeq,
            shooter = shooter,
            shooterChar = (typeof(shooter) == "Instance" and shooter.Character) or nil,
        }
        bullets[id] = e
        if shooter == lp then
            if speed >= 100 and speed <= 1200 then
                S.obsBulletSpeed = S.obsBulletSpeed and (S.obsBulletSpeed * 0.85 + speed * 0.15) or speed
            end
            local now = os.clock()
            S.lastBulletOrigin = origin
            S.lastBulletAt = now
            while #aimPending > 0 and not aimPending[1].id and now - aimPending[1].t0 > 1.5 do
                finalizeAimShot(table.remove(aimPending, 1), "no_bullet")
            end
            local shot = table.remove(aimPending, 1)
            if shot then
                shot.id = id
                shot.origin = origin
                shot.dir = unit
                shot.speed = speed
                shot.actualSpeed = speed
                shot.spawnD = S.spawnDelay or 0
                shot.bulletOrigin = origin
                shot.bulletDist = shot.ownPos and (origin - shot.ownPos).Magnitude or -1
                shot.life = life
                e.shot = shot
            end
        end
        S.bulletEvents = (S.bulletEvents or 0) + 1
        if shooter == lp then S.ownBulletEvents = (S.ownBulletEvents or 0) + 1 end
    end)
    onCleanup(function() conn:Disconnect() end)
end

if OnBulletHit then
    local conn = OnBulletHit.OnClientEvent:Connect(function(shooter, part, cf, hitType, id)
        if shooter == lp and S.shotAt then
            local d = os.clock() - S.shotAt
            if d >= 0 and d < 3 then S.hitDelay = d end
        end
        S.lastHitType = hitType
        S.lastHitName = part and part.Name or nil
        local e = id ~= nil and bullets[id] or nil
        if e and e.shot then
            local targetHit, otherHit = false, false
            if part then
                if e.shot.targetChar then
                    targetHit = part:IsDescendantOf(e.shot.targetChar)
                end
                if not targetHit then
                    local model = part:FindFirstAncestorOfClass("Model")
                    otherHit = model ~= nil and Players:GetPlayerFromCharacter(model) ~= nil
                end
            end
            e.shot.outcome = targetHit and "hit" or (otherHit and "other" or "miss")
            e.shot.hitPart = part and part.Name or nil
            e.shot.hitPos = (cf and typeof(cf) == "CFrame" and cf.Position) or (part and part.Position) or nil
            e.shot.hitType = hitType
            e.shot.hitD = os.clock() - e.shot.t0
        end
        if id ~= nil then dropBullet(id) end
    end)
    onCleanup(function() conn:Disconnect() end)
end

onRender(function()
    local now = os.clock()
    local camPos = workspace.CurrentCamera.CFrame.Position
    local shown, active, lastEta = 0, 0, nil
    local ok, err = pcall(function()
        for id, e in pairs(bullets) do
            local age = now - e.t0
            if age > e.life + 0.15 then
                dropBullet(id)
            else
                active = active + 1
                if e.shot and not e.shot.pass then
                    local shot = e.shot
                    local tp = shot.targetPart and shot.targetPart.Parent and shot.targetPart.Position
                        or shot.lastTargetPos
                    if tp then
                        shot.lastTargetPos = tp
                        local bp = e.origin + e.dir * (e.speed * age)
                        local along = (tp - bp):Dot(e.dir)
                        if along <= 0 then
                            local miss
                            if e.prevAlong and e.prevAlong > 0 and e.prevBp and e.prevTp then
                                local denom = e.prevAlong - along
                                local f = denom > 0.0001 and math.clamp(e.prevAlong / denom, 0, 1) or 1
                                local cb = e.prevBp + (bp - e.prevBp) * f
                                local ct = e.prevTp + (tp - e.prevTp) * f
                                miss = ct - cb
                            else
                                local closest = bp + e.dir * along
                                miss = tp - closest
                            end
                            shot.pass = {
                                miss = miss,
                                targetPos = tp,
                                bulletPos = bp,
                                time = now,
                                along = along,
                            }
                        else
                            e.prevBp = bp
                            e.prevTp = tp
                            e.prevAlong = along
                        end
                    end
                end
                local pos = e.origin + e.dir * (e.speed * age)
                local camDist = (pos - camPos).Magnitude
                if S.bulletVis and shown < S.bulletMax and camDist <= (S.bulletRange or 260) then
                    shown = shown + 1
                    ensureVisual(e, camDist)

                    if not e.hitPoint then
                        local filter = { fxFolder }
                        if BulletsFolder then filter[#filter + 1] = BulletsFolder end
                        if e.shooterChar then filter[#filter + 1] = e.shooterChar end
                        bulletRP.FilterDescendantsInstances = filter
                        local reach = math.min(e.speed * e.life, 800)
                        local hit = workspace:Raycast(e.origin, e.dir * reach, bulletRP)
                        if hit then
                            e.hitPoint = hit.Position
                            local name, isPlr = bulletTarget(hit)
                            e.hitName, e.hitIsPlr = name, isPlr
                        else
                            e.hitPoint = e.origin + e.dir * reach
                        end
                    end
                    local hitDist = math.max((e.hitPoint - pos):Dot(e.dir), 0)
                    local eta = hitDist / math.max(e.speed, 1)
                    lastEta = eta

                    local trailLen = S.bulletTrail
                    if e.trail then
                        local back = pos - e.dir * (trailLen * 0.5)
                        e.trail.Size = Vector3.new(0.36, 0.36, trailLen)
                        e.trail.CFrame = CFrame.lookAt(back, back + e.dir)
                    end
                    if e.path then
                        local beam = math.min(hitDist, 420)
                        local mid = pos + e.dir * (beam * 0.5)
                        e.path.Size = Vector3.new(0.22, 0.22, math.max(beam, 0.5))
                        e.path.CFrame = CFrame.lookAt(mid, mid + e.dir)
                    end
                    if e.label and (not e.nextLabel or now >= e.nextLabel) then
                        e.nextLabel = now + 0.1
                        e.label.Text = string.format("%.2fs", eta)
                        if e.hitName then e.label.Text = e.label.Text .. "  " .. e.hitName end
                        e.label.TextColor3 = e.hitIsPlr and Color3.fromRGB(255, 150, 60) or Color3.fromRGB(255, 85, 85)
                    end
                else
                    destroyVisual(e)
                end
            end
        end
    end)
    S.bulletActive = active
    S.bulletShown = shown
    S.lastEta = lastEta
    S.bulletErr = ok and nil or tostring(err)
end)

local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude
pcall(function() overlapParams.RespectCanCollide = true end)

local floorParams = RaycastParams.new()
floorParams.FilterType = Enum.RaycastFilterType.Exclude
pcall(function() floorParams.RespectCanCollide = true end)

local pathParams = RaycastParams.new()
pathParams.FilterType = Enum.RaycastFilterType.Exclude
pcall(function() pathParams.RespectCanCollide = true end)

local function refreshDodgeFilter()
    local filter = { lp.Character, fxFolder }
    if BulletsFolder then filter[#filter + 1] = BulletsFolder end
    overlapParams.FilterDescendantsInstances = filter
    floorParams.FilterDescendantsInstances = filter
    pathParams.FilterDescendantsInstances = filter
end

local function boxClear(pos)
    local parts = workspace:GetPartBoundsInBox(
        CFrame.new(pos + Vector3.new(0, 0.9, 0)),
        Vector3.new(2.6, 4.4, 2.6), overlapParams)
    for _, p in ipairs(parts) do
        if p.CanCollide and not p:IsDescendantOf(lp.Character) then return false end
    end
    return true
end

local function groundUnder(pos)
    local g = workspace:Raycast(pos + Vector3.new(0, 1.5, 0), Vector3.new(0, -5.5, 0), floorParams)
    return g ~= nil and (pos.Y - g.Position.Y) <= 4.5
end

local function spotClear(from, pos)
    if not boxClear(pos) then return false end
    if not groundUnder(pos) then return false end
    local a = from + Vector3.new(0, 0.9, 0)
    local b = pos + Vector3.new(0, 0.9, 0)
    local hit = workspace:Raycast(a, b - a, pathParams)
    if hit and (hit.Position - a).Magnitude < (b - a).Magnitude - 0.6 then
        return false
    end
    return true
end

local lastDodge = 0
local dodgeAngles = { 0, 20, -20, 40, -40, 60, -60 }

local function rotateY(v, deg)
    local a = math.rad(deg)
    local c, s = math.cos(a), math.sin(a)
    return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
end

local function makeBulletBlocker(e, linePos, flatDir, myY)
    if not S.bulletBlock then return end
    if e.blocker then pcall(function() e.blocker:Destroy() end) e.blocker = nil end
    local dir = Vector3.new(flatDir.X, 0, flatDir.Z)
    if dir.Magnitude < 0.05 then dir = Vector3.new(0, 0, 1) else dir = dir.Unit end
    local center = Vector3.new(linePos.X, myY, linePos.Z)
    local p = Instance.new("Part")
    p.Name = "__sc_bullet_block"
    p.Anchored = true
    p.CanCollide = true
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Transparency = 1
    p.Size = Vector3.new(2.0, 10, 48)
    p.CFrame = CFrame.lookAt(center, center + dir)
    p.Parent = fxFolder
    e.blocker = p
end

local function tryDodge(e)
    local now = os.clock()
    if now - lastDodge < 0.05 then return false end
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not (hum and hrp) or hum.Health <= 0 then return false end
    local flat = Vector3.new(e.dir.X, 0, e.dir.Z)
    if flat.Magnitude < 0.05 then flat = Vector3.new(1, 0, 0) else flat = flat.Unit end
    local right = Vector3.new(-flat.Z, 0, flat.X)
    local myPos = hrp.Position

    local bpos = e.origin + e.dir * (e.speed * math.max(now - e.t0, 0))
    local tc = math.max((myPos - bpos):Dot(e.dir) / e.speed, 0)
    local linePt = bpos + e.dir * (e.speed * tc)
    local lat = myPos - linePt
    lat = Vector3.new(lat.X, 0, lat.Z)
    local base = right
    if lat.Magnitude > 0.6 then base = lat.Unit end
    local myClear = lat.Magnitude

    refreshDodgeFilter()
    for _, frac in ipairs({ 1, 0.85, 0.7, 0.55 }) do
        local dist = math.max(S.dodgeDist * frac, 4.0)
        for _, ang in ipairs(dodgeAngles) do
            local dir = rotateY(base, ang)
            local dest = myPos + dir * dist
            local newClear = Vector3.new(dest.X - linePt.X, 0, dest.Z - linePt.Z).Magnitude
            if newClear >= math.max(5.0, myClear + 0.5) and spotClear(myPos, dest) then
                local rot = hrp.CFrame - hrp.CFrame.Position
                hrp.CFrame = CFrame.new(dest) * rot
                local v = hrp.AssemblyLinearVelocity
                hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
                makeBulletBlocker(e, linePt, flat, myPos.Y)
                lastDodge = now
                S.dodgeCount = (S.dodgeCount or 0) + 1
                S.lastDodgeAt = now
                S.lastDodgeDist = dist
                S.lastDodgeDir = dir
                S.lastDodgeClear = newClear
                return true
            end
        end
    end
    S.dodgeBlocked = (S.dodgeBlocked or 0) + 1
    lastDodge = now
    return false
end

onRender(function()
    if not S.antiBullet or S.flagBusy then return end
    local now = os.clock()
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not (hum and hrp) or hum.Health <= 0 then return end
    local myPos = hrp.Position
    local myVel = hrp.AssemblyLinearVelocity
    local flatVel = Vector3.new(myVel.X, 0, myVel.Z)
    local oneWay = math.clamp((S.ping or 0.05) * 0.5, 0, 0.3)
    local leadTime = S.dodgeLead + oneWay

    local ok, err = pcall(function()
        for id, e in pairs(bullets) do
            if e.shooter ~= lp and (e.dodges or 0) < 3 then
                local enemyOk = true
                if S.antiBulletEnemy and e.shooter and e.shooter.Team and lp.Team then
                    enemyOk = e.shooter.Team ~= lp.Team
                end
                if enemyOk then

                    local age = now - e.t0 + oneWay
                    if age >= -0.05 and age < e.life + 0.2 then
                        local bpos = e.origin + e.dir * (e.speed * math.max(age, 0))

                        local rel = myPos - bpos
                        local relV = myVel - e.dir * e.speed
                        local vv = relV:Dot(relV)
                        local t = vv > 0.0001 and (-rel:Dot(relV) / vv) or 0
                        local remaining = math.max(e.life - age, 0)
                        t = math.clamp(t, 0, math.min(remaining, 2.0))
                        local selfAt = myPos + myVel * t
                        local bulletAt = bpos + e.dir * (e.speed * t)
                        local delta = selfAt - bulletAt
                        local horiz = Vector3.new(delta.X, 0, delta.Z).Magnitude
                        local vert = math.abs(delta.Y)
                        if horiz <= S.dodgeRadius and vert <= 6.0 and t <= leadTime then
                            S.lastDodgeLead = leadTime
                            S.lastDodgeT = t
                            if not e.threat then
                                e.threat = true
                                S.bulletThreats = (S.bulletThreats or 0) + 1
                            end
                            if tryDodge(e) then
                                e.dodges = (e.dodges or 0) + 1
                                S.lastDodgeBullet = e.id
                                S.lastDodgeThreat = horiz
                            end
                        end
                    end
                end
            end
        end
    end)
    S.dodgeErr = ok and nil or tostring(err)
end)

S.testBullet = function(origin, dir, speed)
    if typeof(origin) ~= "Vector3" or typeof(dir) ~= "Vector3" then return false end
    local id = -math.random(1, 2000000000)
    bullets[id] = {
        id = id, origin = origin, dir = dir.Unit,
        speed = speed or 400, t0 = os.clock(), life = 2.2,
        seq = -1, shooter = nil, shooterChar = nil,
    }
    return true
end

local TweenService = game:GetService("TweenService")
local RocketsFolder = workspace:FindFirstChild("RocketsFolder")
local ExplosionEvent = Remote:FindFirstChild("Explosion")
local rockets = {}
local recentRockets = {}

local ringFilter = { fxFolder }
if RocketsFolder then ringFilter[#ringFilter + 1] = RocketsFolder end
if BulletsFolder then ringFilter[#ringFilter + 1] = BulletsFolder end

local solidRP = RaycastParams.new()
solidRP.FilterType = Enum.RaycastFilterType.Exclude
local solidNative = pcall(function() solidRP.RespectCanCollide = true end)

local function solidRaycast(from, to, baseFilter)
    local delta = to - from
    local budget = delta.Magnitude
    if budget < 0.01 then return nil end
    if solidNative then
        solidRP.FilterDescendantsInstances = baseFilter
        return workspace:Raycast(from, delta, solidRP)
    end
    local filter = {}
    for _, v in ipairs(baseFilter) do filter[#filter + 1] = v end
    solidRP.FilterDescendantsInstances = filter
    local dir = delta / budget
    local pos = from
    for _ = 1, 8 do
        local hit = workspace:Raycast(pos, dir * budget, solidRP)
        if not hit then return nil end
        local inst = hit.Instance
        local solid = inst:IsA("Terrain") or (inst:IsA("BasePart") and inst.CanCollide)
        if solid then return hit end
        local adv = (hit.Position - pos).Magnitude + 0.05
        budget = budget - adv
        if budget <= 0.01 then return nil end
        pos = pos + dir * adv
        filter[#filter + 1] = inst
        solidRP.FilterDescendantsInstances = filter
    end
    return nil
end

local function mkBillboard(adornee, color)
    local g = Instance.new("BillboardGui")
    g.Name = "__sc_rocket_lbl"
    g.Size = UDim2.fromOffset(180, 30)
    g.StudsOffset = Vector3.new(0, 2.4, 0)
    g.AlwaysOnTop = true
    g.LightInfluence = 0
    g.MaxDistance = 1500
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Size = UDim2.fromScale(1, 1)
    t.Font = Enum.Font.GothamBold
    t.TextSize = 15
    t.TextColor3 = color
    t.TextStrokeTransparency = 0.4
    t.Text = ""
    t.Parent = g
    g.Adornee = adornee
    g.Parent = adornee
    return g, t
end

local function newRocketPart(shape, color, transparency)
    local p = Instance.new("Part")
    p.Shape = shape or Enum.PartType.Block
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.Neon
    p.Color = color
    p.Transparency = transparency
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = fxFolder
    return p
end

local function ensureRocketFx(r)
    if not r.clone then
        r.clone = newRocketPart(Enum.PartType.Block, Color3.fromRGB(255, 90, 30), 0.35)
        r.cloneLbl, r.cloneTxt = mkBillboard(r.clone, Color3.fromRGB(255, 145, 60))
    end
    if not r.trail then
        r.trail = newRocketPart(Enum.PartType.Block, Color3.fromRGB(255, 110, 40), 0.45)
    end
    if not r.line then
        r.line = newRocketPart(Enum.PartType.Block, Color3.fromRGB(255, 80, 50), 0.82)
    end
    if not r.blast then
        r.blast = newRocketPart(Enum.PartType.Ball, Color3.fromRGB(255, 45, 35), 0.92)
        r.blastLbl, r.blastTxt = mkBillboard(r.blast, Color3.fromRGB(255, 90, 70))
    end
    if not r.ring then
        r.ring = newRocketPart(Enum.PartType.Cylinder, Color3.fromRGB(255, 60, 40), 0.72)
    end
end

local function clearRocketFx(r)
    for _, k in ipairs({ "clone", "trail", "line", "blast", "ring" }) do
        if r[k] then pcall(function() r[k]:Destroy() end) r[k] = nil end
    end
    r.cloneLbl, r.cloneTxt = nil, nil
    r.blastLbl, r.blastTxt = nil, nil
end

local function dropRocket(part)
    local r = rockets[part]
    if not r then return end
    recentRockets[#recentRockets + 1] = {
        pos = part.Position,
        vel = r.lastVel or part.AssemblyLinearVelocity,
        t = os.clock(),
        pred = r.rawImpact,
        dir = r.aimDir,
        speed = r.aimSpeed,
    }
    if #recentRockets > 12 then table.remove(recentRockets, 1) end
    clearRocketFx(r)
    rockets[part] = nil
end

local function predictRocket(r, myPos, flatVel)
    local part = r.part
    local now = os.clock()
    local pos = part.Position
    local vel = part.AssemblyLinearVelocity
    if vel.Magnitude < 4 and r.lastPos and r.lastT and now > r.lastT + 0.002 then
        vel = (pos - r.lastPos) / (now - r.lastT)
    end
    r.lastPos, r.lastT = pos, now
    if vel.Magnitude < 1 then return end
    r.lastVel = vel

    local filter = { fxFolder, part }
    if RocketsFolder then filter[#filter + 1] = RocketsFolder end
    if BulletsFolder then filter[#filter + 1] = BulletsFolder end

    local lv = part:FindFirstChildOfClass("LinearVelocity")
    local aimVel = (lv and lv.Enabled) and lv.VectorVelocity or nil
    if aimVel and aimVel.Magnitude > 8 then
        local dir = aimVel.Unit
        local speed = aimVel.Magnitude
        if not r.aimDir or (r.aimDir - dir).Magnitude > 0.12 then
            r.aimDir, r.aimSpeed = dir, speed
            r.aimOrigin = pos
            r.lineCastAt, r.lineImpact, r.linePart = nil, nil, nil
        end

        if not r.lineCastAt or now - r.lineCastAt > 1.5 then
            local filter = { fxFolder, part }
            if RocketsFolder then filter[#filter + 1] = RocketsFolder end
            if BulletsFolder then filter[#filter + 1] = BulletsFolder end
            local ownerName = part:GetAttribute("Owner")
            for _, plr in ipairs(Players:GetPlayers()) do
                local ch = plr.Character

                if ch and (not ownerName or plr.Name ~= ownerName) then
                    filter[#filter + 1] = ch
                end
            end
            r.lineCastAt = now
            local range = math.max(speed * 20, 1100)
            local ray = solidRaycast(pos, pos + dir * range, filter)
            r.lineImpact = ray and ray.Position or nil
            r.linePart = ray and ray.Instance or nil
        end

        local impact, impactT, impactPart, impactSeg
        local raw = r.lineImpact
        if raw then
            local rawDist = (raw - pos).Magnitude
            r.rawImpact, r.rawDist = raw, rawDist
            impact, impactT = raw, rawDist / speed
            impactPart, impactSeg = r.linePart, rawDist

            local corr = Vector3.zero
            if S.rocketLearn ~= false and (S.rlShots or 0) > 0 then
                corr = dir * (S.rlAlong or 0)
            end
            if corr.Magnitude > 0.001 then
                impact = raw + corr
                impactT = (impact - pos).Magnitude / speed
                impactSeg = (impact - pos).Magnitude
            end
        else
            r.rawImpact, r.rawDist = nil, nil
        end

        local travel = math.clamp((myPos - pos):Dot(dir) / speed, 0, impactT or 20)
        local passPt = pos + dir * (speed * travel)
        local futureMe = myPos + flatVel * travel
        r.impact, r.impactT, r.vel = impact, impactT, vel
        r.impactPart, r.impactSeg = impactPart, impactSeg
        r.pathD, r.pathT, r.pathPt = (passPt - futureMe).Magnitude, travel, passPt
        r.predAt = now
        return
    end

    local g = part.Anchored and Vector3.zero or Vector3.new(0, -workspace.Gravity, 0)
    local dt = 0.1
    local p, v = pos, vel
    local points = { pos }
    local impact, impactT
    local impactPart, impactSeg
    for i = 1, 30 do
        local np = p + v * dt + g * (0.5 * dt * dt)
        local ray = solidRaycast(p, np, filter)
        if ray then
            local seg = (np - p).Magnitude
            local frac = seg > 0.0001 and (ray.Position - p).Magnitude / seg or 0
            impact = ray.Position
            impactT = (i - 1) * dt + frac * dt
            impactPart, impactSeg = ray.Instance, (ray.Position - p).Magnitude
            points[#points + 1] = impact
            break
        end
        points[#points + 1] = np
        p = np
        v = v + g * dt
    end
    if not impact then
        local down = solidRaycast(p, p + Vector3.new(0, -400, 0), filter)
        if down then
            impact = down.Position
            impactT = 30 * dt + (p.Y - down.Position.Y) / math.max(math.abs(v.Y), 5)
            impactPart, impactSeg = down.Instance, (down.Position - p).Magnitude
        end
    end

    local bestD, bestT, bestPt = math.huge, 0, nil
    for i = 1, #points do
        local t = (i - 1) * dt
        local sp = myPos + flatVel * math.clamp(t, 0, 2)
        local d = (points[i] - sp).Magnitude
        if d < bestD then bestD, bestT, bestPt = d, t, points[i] end
    end
    r.rawImpact = impact
    r.impact, r.impactT, r.vel = impact, impactT, vel
    r.impactPart, r.impactSeg = impactPart, impactSeg
    r.pathD, r.pathT, r.pathPt = bestD, bestT, bestPt
    r.predAt = now
end

local lastRocketDodge = 0
local function rocketDodge(fromPos, blastR, rocketDir)
    if not S.rocketDodge then return false end
    local now = os.clock()
    if now - lastRocketDodge < 0.10 then return false end
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not (hum and hrp) or hum.Health <= 0 then return false end
    local myPos = hrp.Position
    if not fromPos then return false end

    local away = Vector3.new(myPos.X - fromPos.X, 0, myPos.Z - fromPos.Z)
    if away.Magnitude < 0.5 then
        local f = Vector3.new(rocketDir.X, 0, rocketDir.Z)
        if f.Magnitude < 0.1 then f = Vector3.new(1, 0, 0) end
        away = -f.Unit
    end
    away = away.Unit
    local d3 = (myPos - fromPos).Magnitude
    local need = math.max(blastR + 3.2 - d3, 3.5)
    local want = blastR + 2.8
    local tries = { 3.0, 2.0, 1.0, 0.5 }
    local angles = { 0, 20, -20, 40, -40, 65, -65, 80, -80, 100, -100, 140, -140, 180 }
    refreshDodgeFilter()
    for _, extra in ipairs(tries) do
        local dist = math.min(need + extra, 30)
        for _, ang in ipairs(angles) do
            local dir = rotateY(away, ang)
            local dest = myPos + dir * dist
            if (dest - fromPos).Magnitude >= want and spotClear(myPos, dest) then
                local rot = hrp.CFrame - hrp.CFrame.Position
                hrp.CFrame = CFrame.new(dest) * rot
                local v = hrp.AssemblyLinearVelocity
                hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
                lastRocketDodge = now
                S.rocketDodges = (S.rocketDodges or 0) + 1
                S.lastRocketDodgeDist = dist
                S.lastRocketDodgeAt = now
                return true
            end
        end
    end
    S.rocketBlocked = (S.rocketBlocked or 0) + 1
    lastRocketDodge = now
    return false
end

local function impactBurst(pos, radius)
    if not pos then return end
    local sphere = newRocketPart(Enum.PartType.Ball, Color3.fromRGB(255, 70, 30), 0.2)
    sphere.Size = Vector3.new(1, 1, 1)
    sphere.CFrame = CFrame.new(pos)
    local info = TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local tw = TweenService:Create(sphere, info, {
        Size = Vector3.new(radius * 2, radius * 2, radius * 2),
        Transparency = 1,
    })
    tw:Play()
    task.delay(1.0, function() if sphere.Parent then sphere:Destroy() end end)

    local down = solidRaycast(pos, pos - Vector3.new(0, 200, 0), ringFilter)
    local ring = newRocketPart(Enum.PartType.Cylinder, Color3.fromRGB(255, 55, 35), 0.45)
    local gy = down and down.Position.Y or (pos.Y - 3)
    ring.Size = Vector3.new(0.25, 2, 2)
    ring.CFrame = CFrame.new(Vector3.new(pos.X, gy + 0.15, pos.Z)) * CFrame.Angles(0, 0, math.pi / 2)
    local tw2 = TweenService:Create(ring, info, {
        Size = Vector3.new(0.25, radius * 2, radius * 2),
        Transparency = 1,
    })
    tw2:Play()
    task.delay(1.0, function() if ring.Parent then ring:Destroy() end end)
end
S.testExplosion = function(pos) impactBurst(pos or Vector3.zero, S.rocketBlast) end

local function addRocket(p)
    if not p:IsA("BasePart") then return end
    if rockets[p] then return end
    rockets[p] = { part = p, t0 = os.clock(), nextPredict = 0, dodges = 0 }
    S.rocketsSeen = (S.rocketsSeen or 0) + 1
end

if RocketsFolder then
    for _, p in ipairs(RocketsFolder:GetChildren()) do addRocket(p) end
    local conn = RocketsFolder.ChildAdded:Connect(addRocket)
    onCleanup(function() conn:Disconnect() end)
end

local function nearestRocketState(pos)
    local now = os.clock()
    local best, bd
    for part, r in pairs(rockets) do
        if part.Parent then
            local d = (part.Position - pos).Magnitude
            if not bd or d < bd then best, bd = r, d end
        end
    end
    for i = #recentRockets, 1, -1 do
        local rec = recentRockets[i]
        if now - rec.t > 4 then
            table.remove(recentRockets, i)
        else
            local d = (rec.pos - pos).Magnitude
            if not bd or d < bd then best, bd = rec, d end
        end
    end
    if best and bd and bd <= 40 then return best end
end

local function resolveExplosionPos(pos)
    local state = nearestRocketState(pos)
    local baseFilter = { fxFolder }
    if RocketsFolder then baseFilter[#baseFilter + 1] = RocketsFolder end
    if BulletsFolder then baseFilter[#baseFilter + 1] = BulletsFolder end
    local bestHit, bestD
    if state and state.vel and state.vel.Magnitude > 5 then
        local hit = solidRaycast(pos, pos + state.vel.Unit * 25, baseFilter)
        if hit then
            local d = (hit.Position - pos).Magnitude
            if d <= 12 then bestHit, bestD = hit.Position, d end
        end
    end
    local down = solidRaycast(pos, pos - Vector3.new(0, 25, 0), baseFilter)
    if down then
        local d = (down.Position - pos).Magnitude
        if d <= 12 and (not bestD or d < bestD) then bestHit, bestD = down.Position, d end
    end
    return bestHit or pos
end
S.testExplosionResolve = function(pos) return resolveExplosionPos(pos) end

local function learnRocketShot(actual)
    if S.rocketLearn == false then return end
    local now = os.clock()

    local best, bestPart, bestScore
    for part, r in pairs(rockets) do
        if r.rawImpact and r.aimDir then
            local d = (r.rawImpact - actual).Magnitude
            local score = d + (part.Parent and 40 or 0) + (now - (r.predAt or now)) * 10
            if d <= 35 and (not bestScore or score < bestScore) then
                best, bestPart, bestScore = r, part, score
            end
        end
    end
    if best then
        clearRocketFx(best)
        rockets[bestPart] = nil

        best.dir = best.dir or best.aimDir
        best.pred = best.pred or best.rawImpact
    else
        local bi
        for i = #recentRockets, 1, -1 do
            local rec = recentRockets[i]
            if now - rec.t > 3 then
                table.remove(recentRockets, i)
            elseif rec.pred and rec.dir then
                local d = (rec.pred - actual).Magnitude
                local score = d + (now - rec.t) * 20
                if not bestScore or score < bestScore then
                    best, bi, bestScore = rec, i, score
                end
            end
        end
        if bi then table.remove(recentRockets, bi) end
    end
    if not best or not best.dir or (best.pred - actual).Magnitude > 35 then return end

    local delta = actual - best.pred
    local along = math.clamp(delta:Dot(best.dir), -25, 25)
    local vert = math.clamp(delta.Y - best.dir.Y * along, -12, 12)
    local a = 0.45
    S.rlAlong = (S.rlAlong or 0) * (1 - a) + along * a
    S.rlVert = (S.rlVert or 0) * (1 - a) + vert * a
    S.rlShots = (S.rlShots or 0) + 1
    S.rlLastAlong = along
    S.rlLastVert = vert
    S.rlLastMiss = delta.Magnitude
    S.rlLastAt = now
end
S.learnRocketShot = learnRocketShot
S.rocketResetLearning = function()
    S.rlAlong, S.rlVert, S.rlShots = 0, 0, 0
    S.rlLastAlong, S.rlLastVert, S.rlLastMiss = nil, nil, nil
end
S.rocketLearnInfo = function()
    return string.format(
        "shots=%d along=%.2f vert=%.2f lastAlong=%s lastVert=%s lastMiss=%s",
        S.rlShots or 0, S.rlAlong or 0, S.rlVert or 0,
        S.rlLastAlong and string.format("%.2f", S.rlLastAlong) or "-",
        S.rlLastVert and string.format("%.2f", S.rlLastVert) or "-",
        S.rlLastMiss and string.format("%.2f", S.rlLastMiss) or "-")
end

if ExplosionEvent then
    local conn = ExplosionEvent.OnClientEvent:Connect(function(pos)
        if typeof(pos) ~= "Vector3" then return end
        S.rocketExplosions = (S.rocketExplosions or 0) + 1
        S.lastExplosionRaw = pos
        local burst = resolveExplosionPos(pos)
        S.lastExplosionPos = burst
        if S.rocketVis and S.rocketImpact then
            local cam = workspace.CurrentCamera
            if not cam or (cam.CFrame.Position - burst).Magnitude < 500 then
                impactBurst(burst, S.rocketBlast)
            end
        end
        local ok, err = pcall(learnRocketShot, burst)
        if not ok then S.rocketLearnErr = tostring(err) end
    end)
    onCleanup(function() conn:Disconnect() end)
end

onRender(function()
    local now = os.clock()
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local myPos = hrp and hrp.Position or Vector3.zero
    local myVel = hrp and hrp.AssemblyLinearVelocity or Vector3.zero
    local flatVel = Vector3.new(myVel.X, 0, myVel.Z)
    local myTeam = lp.Team and lp.Team.Name
    local shown = 0
    local ok, err = pcall(function()
        for part, r in pairs(rockets) do
            if not part.Parent or now - r.t0 > 12 then
                dropRocket(part)
            else
                shown = shown + 1
                local enemy = true
                if S.rocketEnemy then
                    local team = part:GetAttribute("Team")
                    local owner = part:GetAttribute("Owner")
                    if team and myTeam then
                        enemy = team ~= myTeam
                    elseif owner then
                        enemy = owner ~= lp.Name
                    end
                end
                local pos = part.Position
                local vel = part.AssemblyLinearVelocity
                if vel.Magnitude < 2 then vel = part.CFrame.LookVector * 20 end
                local fdir = vel.Magnitude > 0.1 and vel.Unit or Vector3.new(0, 0, -1)

                if S.rocketVis then
                    ensureRocketFx(r)
                    local s = part.Size
                    r.clone.Size = Vector3.new(math.max(s.X * 1.9, 0.9), math.max(s.Y * 1.9, 0.9), math.max(s.Z * 1.9, 0.9))
                    r.clone.CFrame = part.CFrame
                    r.clone.Color = enemy and Color3.fromRGB(255, 90, 30) or Color3.fromRGB(90, 210, 255)
                    r.clone.Transparency = 0.35

                    local back = pos - fdir * 5
                    r.trail.Size = Vector3.new(0.45, 0.45, 10)
                    r.trail.CFrame = CFrame.lookAt(back, back + fdir)
                    r.trail.Color = enemy and Color3.fromRGB(255, 110, 40) or Color3.fromRGB(90, 210, 255)

                    if r.impact then
                        local dist = (r.impact - pos).Magnitude
                        local mid = pos + (r.impact - pos) * 0.5
                        r.line.Transparency = 0.82
                        r.line.Size = Vector3.new(0.12, 0.12, math.max(dist, 0.5))
                        r.line.CFrame = CFrame.lookAt(mid, mid + (r.impact - pos).Unit)
                    else
                        r.line.Transparency = 1
                    end
                else
                    clearRocketFx(r)
                end

                if now >= r.nextPredict then
                    local okp, errp = pcall(predictRocket, r, myPos, flatVel)
                    if not okp then S.rocketErr = tostring(errp) end

                    r.nextPredict = now + (r.aimDir and 0.03 or 0.1)
                end

                if S.rocketVis and r.blast then
                    local R = S.rocketBlast
                    local showImpact = S.rocketImpact and r.impact ~= nil
                    r.blast.Size = Vector3.new(R * 2, R * 2, R * 2)
                    r.blast.Transparency = showImpact and 0.92 or 1
                    r.ring.Transparency = showImpact and 0.72 or 1
                    if r.impact then
                        r.blast.CFrame = CFrame.new(r.impact)

                        if not r.ringImpact or (r.ringImpact - r.impact).Magnitude > 0.5 then
                            local down = solidRaycast(r.impact + Vector3.new(0, 1, 0), r.impact - Vector3.new(0, 199, 0), ringFilter)
                            r.ringY = down and down.Position.Y or (r.impact.Y - 3)
                            r.ringImpact = r.impact
                        end
                        local gy = r.ringY or (r.impact.Y - 3)
                        r.ring.Size = Vector3.new(0.18, R * 2, R * 2)
                        r.ring.CFrame = CFrame.new(Vector3.new(r.impact.X, gy + 0.15, r.impact.Z)) * CFrame.Angles(0, 0, math.pi / 2)
                    end
                    r.cloneTxt.Text = r.impactT and string.format("ROCKET %.1fs", math.max(r.impactT, 0)) or "ROCKET"
                    r.cloneTxt.TextColor3 = enemy and Color3.fromRGB(255, 145, 60) or Color3.fromRGB(90, 210, 255)
                    r.blastTxt.Text = showImpact and string.format("BLAST R%d  %.1fs", math.floor(R), math.max(r.impactT or 0, 0)) or ""
                end

                if S.rocketDodge and not S.flagBusy and enemy and hrp and hum and hum.Health > 0 then
                    local threat, fromPos, radius = false, nil, S.rocketBlast
                    if r.impact and r.impactT and r.impactT > 0.03 and r.impactT <= S.rocketLead then
                        local future = myPos + flatVel * math.clamp(r.impactT, 0, 2)
                        if (future - r.impact).Magnitude <= S.rocketBlast + 3.5 then
                            threat, fromPos, radius = true, r.impact, S.rocketBlast
                        end
                    end
                    if not threat and r.pathD and r.pathD <= 5.0 and r.pathT <= S.rocketLead then
                        threat, fromPos, radius = true, r.pathPt, 4.2
                    end
                    if threat and (r.dodges or 0) < 3 and now - (r.lastDodgeAt or 0) > 0.12 then
                        S.rocketThreats = (S.rocketThreats or 0) + 1
                        r.lastThreatT = r.impactT
                        if rocketDodge(fromPos, radius, fdir) then
                            r.dodges = (r.dodges or 0) + 1
                            r.lastDodgeAt = now
                        end
                    end
                end
            end
        end
    end)
    S.rocketActive = shown
    S.rocketErr = ok and nil or tostring(err)
end)

S.rocketInfo = function()
    local out = {}
    for part, r in pairs(rockets) do
        if part.Parent then
            local bp = r.blast
            out[#out + 1] = string.format(
                "pos=%.1f,%.1f,%.1f vel=%.1f aim=%s raw=%s rawD=%s impact=%s eta=%.2f hit=%s seg=%.1f corr=(%.2f,%.2f) shots=%d blast=%s",
                part.Position.X, part.Position.Y, part.Position.Z,
                part.AssemblyLinearVelocity.Magnitude,
                r.aimDir and string.format("%.2f,%.2f,%.2f", r.aimDir.X, r.aimDir.Y, r.aimDir.Z) or "nil",
                r.rawImpact and string.format("%.1f,%.1f,%.1f", r.rawImpact.X, r.rawImpact.Y, r.rawImpact.Z) or "nil",
                r.rawDist and string.format("%.1f", r.rawDist) or "-",
                r.impact and string.format("%.1f,%.1f,%.1f", r.impact.X, r.impact.Y, r.impact.Z) or "nil",
                r.impactT or -1,
                tostring(r.impactPart and r.impactPart.Name or "nil"),
                r.impactSeg or -1,
                S.rlAlong or 0, S.rlVert or 0, S.rlShots or 0,
                bp and string.format("%.1f,%.1f,%.1f", bp.Position.X, bp.Position.Y, bp.Position.Z) or "nil")
        end
    end
    out[#out + 1] = "learn: " .. S.rocketLearnInfo() .. " err=" .. tostring(S.rocketErr or S.rocketLearnErr)
    return table.concat(out, "\n")
end

S.testRocket = function(origin, vel)
    if not RocketsFolder or typeof(origin) ~= "Vector3" or typeof(vel) ~= "Vector3" then return false end
    local p = Instance.new("Part")
    p.Name = "__sc_test_rocket"
    p.Size = Vector3.new(1, 1, 3)
    p.Anchored = false
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.Transparency = 1
    p.CFrame = CFrame.new(origin)
    p.AssemblyLinearVelocity = vel
    p.Parent = RocketsFolder
    task.delay(6, function() if p.Parent then p:Destroy() end end)
    return true
end

local function loop(name, interval, fn)
    local t = task.spawn(function()
        while alive() do
            local ok, err = pcall(fn)
            if not ok then S.err = name .. ": " .. tostring(err) end
            task.wait(interval)
        end
    end)
    genv[name] = t
    onCleanup(function() pcall(task.cancel, t) end)
    return t
end

loop("__sc_cache", 0.05, function()
    S.ping = getPing()
    local now = os.clock()
    if S.aim then
        local ok, t = pcall(getTarget)
        S.target = ok and t or nil
        local hum
        if S.target then
            local parent = S.target.Parent
            hum = parent and parent:FindFirstChildOfClass("Humanoid")
        end
        S.targetHum = hum
        S.targetPlayer = S.target and Players:GetPlayerFromCharacter(S.target.Parent) or nil
        if S.target then
            local v = S.target.AssemblyLinearVelocity
            if S.accPart == S.target and S.accPrevVel and S.accPrevAt then
                local dt = now - S.accPrevAt
                if dt > 0.02 and dt < 0.4 then
                    local a = (v - S.accPrevVel) / dt
                    a = Vector3.new(a.X, 0, a.Z)
                    if a.Magnitude > 160 then a = a.Unit * 160 end
                    S.targetAcc = S.targetAcc and S.targetAcc * 0.65 + a * 0.35 or a
                end
            else
                S.targetAcc = Vector3.zero
            end
            S.accPart = S.target
            S.accPrevVel = v
            S.accPrevAt = now
        else
            S.accPart, S.accPrevVel, S.accPrevAt, S.targetAcc = nil, nil, nil, nil
        end
    else
        S.target = nil
        S.targetHum = nil
        S.targetPlayer = nil
        S.accPart, S.accPrevVel, S.accPrevAt, S.targetAcc = nil, nil, nil, nil
    end
    while #aimPending > 0 and not aimPending[1].id and now - aimPending[1].t0 > 1.5 do
        finalizeAimShot(table.remove(aimPending, 1), "no_bullet")
    end
    flushAimLog()
end)

loop("__sc_auto", 0.05, function()
    if not S.auto or S.taunting then return end
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local tool = char and char:FindFirstChild("Sniper")
    if not tool and S.equip and hum then
        tool = lp.Backpack:FindFirstChild("Sniper")
        if tool then pcall(function() hum:EquipTool(tool) end) end
    end
    if tool and tool.Parent == char then
        local start = tool:GetAttribute("ReloadingStart")
        local dur = tool:GetAttribute("ReloadingDuration")
        local now = DateTime.now().UnixTimestampMillis / 1000
        if not start or not dur or now >= start + dur then
            pcall(function() tool:Activate() end)
            task.wait(0.2)
        end
    end
end)

local lastDig = 0
local nextScan = 0
local nearIds = {}
local recent = {}
local nextSword = 0
local swordOn = false
loop("__sc_dig", 0.03, function()
    if not S.dig or S.taunting or S.flagBusy then return end
    local now = os.clock()
    if now - lastDig < S.digRate then return end
    lastDig = now
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end

    if S.digSword and now >= nextSword then
        nextSword = now + 0.5
        swordOn = not swordOn
        local name = swordOn and "Sword" or "Shovel"
        local tool = char:FindFirstChild(name) or lp.Backpack:FindFirstChild(name)
        if tool then
            if tool.Parent ~= char then pcall(function() hum:EquipTool(tool) end) end
            local eq = char:FindFirstChild(name)
            if eq then pcall(function() eq:Activate() end) end
        end
    elseif not S.digSword then
        local shovel = char:FindFirstChild("Shovel") or lp.Backpack:FindFirstChild("Shovel")
        if shovel and shovel.Parent ~= char then pcall(function() hum:EquipTool(shovel) end) end
    end

    local dirts = workspace:FindFirstChild("Dirts")
    if not dirts then return end
    if now >= nextScan then
        nextScan = now + 0.4
        nearIds = {}
        for _, m in ipairs(dirts:GetChildren()) do
            local d = m:FindFirstChild("Dirt")
            if d then
                local dist = (d.Position - hrp.Position).Magnitude
                if dist <= S.digRadius then
                    local id = tonumber(m.Name)
                    if id then nearIds[#nearIds + 1] = { id = id, d = dist } end
                end
            end
        end
        table.sort(nearIds, function(a, b) return a.d < b.d end)
    end
    if #nearIds == 0 then return end

    local Dig = Remote:FindFirstChild("Dig")
    if not Dig then return end
    local pick
    for i = 1, math.min(#nearIds, 10) do
        local cand = nearIds[i]
        if not recent[cand.id] or now - recent[cand.id] > 1 then
            pick = cand
            break
        end
    end
    if not pick then return end
    recent[pick.id] = now
    pcall(function() Dig:FireServer(pick.id) end)
    S.digFires = (S.digFires or 0) + 1
    S.digLastId = pick.id
end)

local function swordTaunt()
    if not S.taunt or S.taunting then return end
    S.taunting = true
    task.spawn(function()
        task.wait(1)
        if not alive() then S.taunting = false return end
        local until_ = os.clock() + 2
        local equipped = true
        while alive() and os.clock() < until_ do
            local char = lp.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local sword = (char and char:FindFirstChild("Sword")) or lp.Backpack:FindFirstChild("Sword")
            if hum and sword then
                if equipped then
                    pcall(function() hum:UnequipTools() end)
                else
                    pcall(function() hum:EquipTool(sword) end)
                end
                equipped = not equipped
            end
            task.wait(0.08)
        end
        S.taunting = false
    end)
end
S.doTestTaunt = swordTaunt

local KillFeed = RS:WaitForChild("Events"):WaitForChild("Remote"):FindFirstChild("KillFeed")
if KillFeed then
    local conn = KillFeed.OnClientEvent:Connect(function(killer, victim, weapon, assistant)
        if killer == lp then
            S.kills = (S.kills or 0) + 1
            S.lastVictim = victim and victim.Name or nil
            swordTaunt()
        end
    end)
    onCleanup(function() conn:Disconnect() end)
end

local function readKills()
    local stats = lp:FindFirstChild("leaderstats")
    if not stats then return nil end
    local total, found = 0, false
    for _, v in ipairs(stats:GetChildren()) do
        if v:IsA("IntValue") or v:IsA("NumberValue") then
            local n = v.Name:lower()
            if n:find("kill") or n:find("ko") or n:find("frag") then
                total = total + v.Value
                found = true
            end
        end
    end
    return found and total or nil
end

loop("__sc_kill", 0.25, function()
    local k = readKills()
    if not k then return end
    if S.killSig and k > S.killSig then swordTaunt() end
    S.killSig = k
end)

if type(Drawing) == "table" and type(Drawing.new) == "function" then
    local cam = workspace.CurrentCamera
    local entries = {}

    local function mk(kind)
        local ok, d = pcall(Drawing.new, kind)
        if not ok then return nil end
        pcall(function() d.Visible = false end)
        return d
    end

    local function entryFor(plr)
        local e = entries[plr]
        if not e then
            e = {
                box = mk("Square"),
                name = mk("Text"),
                hpBg = mk("Square"),
                hp = mk("Square"),
                dist = mk("Text"),
            }
            entries[plr] = e
        end
        return e
    end

    local function hide(e)
        for _, d in pairs(e) do
            if d then pcall(function() d.Visible = false end) end
        end
    end

    local function w2v(pos)
        local sp, on = cam:WorldToViewportPoint(pos)
        return sp, on and sp.Z > 0
    end

    local conn
    local lastEsp = 0
    conn = RunService.RenderStepped:Connect(function()
        local now = os.clock()

        if now - lastEsp < 0.033 then return end
        lastEsp = now
        local shown = 0
        local ok, err = pcall(function()
            if not S.esp then
                for _, e in pairs(entries) do hide(e) end
                return
            end
            local myPos = cam.CFrame.Position
            for plr, e in pairs(entries) do
                if not plr.Parent or plr == lp then hide(e) end
            end
            for _, plr in ipairs(Players:GetPlayers()) do
                local e = entryFor(plr)
                local char = plr.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local head = char and char:FindFirstChild("Head")
                local okTeam = (not S.espTeam) or (not lp.Team) or (not plr.Team) or (plr.Team ~= lp.Team)
                local dist = hrp and (myPos - hrp.Position).Magnitude or 0
                if plr ~= lp and char and hum and hrp and head
                    and hum.Health > 0 and okTeam and dist <= S.espMax then
                    local top, topOn = w2v(head.Position + Vector3.new(0, 0.6, 0))
                    local bottom, botOn = w2v(hrp.Position - Vector3.new(0, 2.6, 0))
                    if topOn and botOn then
                        local minX = math.min(top.X, bottom.X)
                        local maxX = math.max(top.X, bottom.X)
                        local minY = math.min(top.Y, bottom.Y)
                        local maxY = math.max(top.Y, bottom.Y)
                        local h = math.max(maxY - minY, 1)
                        local w = math.max(maxX - minX, 1)
                        local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        shown = shown + 1

                        local isAim = plr == S.targetPlayer
                        if S.espBox and e.box then
                            e.box.Position = Vector2.new(minX, minY)
                            e.box.Size = Vector2.new(w, h)
                            e.box.Color = isAim and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(255, 255, 255)
                            e.box.Thickness = isAim and 2 or 1
                            e.box.Filled = false
                            e.box.Transparency = 0.15
                            e.box.Visible = true
                        elseif e.box then
                            e.box.Visible = false
                        end

                        if S.espName and e.name then
                            e.name.Text = plr.Name
                            e.name.Position = Vector2.new(minX + w * 0.5, minY - 16)
                            e.name.Size = 14
                            e.name.Center = true
                            e.name.Outline = true
                            e.name.Color = isAim and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(255, 255, 255)
                            e.name.Visible = true
                        elseif e.name then
                            e.name.Visible = false
                        end

                        if S.espHealth and e.hpBg and e.hp then
                            e.hpBg.Position = Vector2.new(minX - 7, minY)
                            e.hpBg.Size = Vector2.new(3, h)
                            e.hpBg.Color = Color3.fromRGB(0, 0, 0)
                            e.hpBg.Filled = true
                            e.hpBg.Transparency = 0.4
                            e.hpBg.Visible = true

                            e.hp.Position = Vector2.new(minX - 7, minY + h * (1 - frac))
                            e.hp.Size = Vector2.new(3, math.max(h * frac, 1))
                            e.hp.Color = Color3.fromHSV(frac * 0.33, 1, 1)
                            e.hp.Filled = true
                            e.hp.Transparency = 0.1
                            e.hp.Visible = true
                        else
                            if e.hpBg then e.hpBg.Visible = false end
                            if e.hp then e.hp.Visible = false end
                        end

                        if S.espDist and e.dist then
                            e.dist.Text = string.format("%d studs", math.floor(dist + 0.5))
                            e.dist.Position = Vector2.new(minX + w * 0.5, maxY + 2)
                            e.dist.Size = 12
                            e.dist.Center = true
                            e.dist.Outline = true
                            e.dist.Color = Color3.fromRGB(200, 200, 200)
                            e.dist.Visible = true
                        elseif e.dist then
                            e.dist.Visible = false
                        end
                    else
                        hide(e)
                    end
                else
                    hide(e)
                end
            end
        end)
        S.espCount = shown
        S.espErr = ok and nil or tostring(err)
    end)

    onCleanup(function()
        if conn then conn:Disconnect() end
        for _, e in pairs(entries) do
            for _, d in pairs(e) do
                if d then pcall(function() d:Remove() end) end
            end
        end
        table.clear(entries)
    end)
else
    print("[sc] Drawing unavailable, ESP disabled")
end

local shakeUntil, shakePower = 0, 0
onRender(function()
    if os.clock() < shakeUntil then
        local cam = workspace.CurrentCamera
        if cam then
            local amp = shakePower * math.min((shakeUntil - os.clock()) / 1.2, 1)
            cam.CFrame = cam.CFrame
                * CFrame.new((math.random() - 0.5) * amp, (math.random() - 0.5) * amp, 0)
                * CFrame.Angles(math.rad((math.random() - 0.5) * amp * 8), 0,
                                math.rad((math.random() - 0.5) * amp * 8))
        end
    end
end)

local function shakeCam(duration, power)
    shakeUntil = os.clock() + (duration or 1.4)
    shakePower = power or 0.5
end
S.shakeCam = shakeCam

local function resetChar()
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then
        S.antiNukeFired = (S.antiNukeFired or 0) + 1
        S.lastNukeReset = os.clock()
        hum.Health = 0
        task.delay(0.12, function()
            if char.Parent and hum.Health > 0 then
                pcall(function() char:BreakJoints() end)
            end
        end)
    end
end
S.resetChar = resetChar

local nukeToken = 0

local function scheduleNuke(launcher, team, impact, lead)
    if not S.antiNuke then return end
    local myTeam = lp.Team and lp.Team.Name
    local enemy = false
    if launcher and launcher == lp then
        enemy = false
    elseif team and myTeam then
        enemy = team ~= myTeam
    elseif launcher and launcher.Team and myTeam then
        enemy = launcher.Team.Name ~= myTeam
    elseif not myTeam then
        enemy = true
    else
        enemy = launcher ~= nil and launcher ~= lp
    end
    if not enemy then return end

    nukeToken = nukeToken + 1
    local token = nukeToken
    local imp = impact or S.nukeImpact or 9
    local ld = lead or S.nukeLead or 1
    local delay = math.max(imp - ld, 0)
    S.nukeLauncher = launcher and launcher.Name or tostring(team or "?")
    S.nukeDelay = delay
    S.nukeAt = os.clock()
    notify("NUKE INCOMING",
        string.format("%s launched a nuke - resetting in %.1fs", S.nukeLauncher, delay), 6)

    task.delay(delay, function()
        if token ~= nukeToken or not alive() or not S.antiNuke then return end
        notify("ANTI-NUKE", "Resetting now", 2)
        if S.nukeShake then shakeCam(1.6, 0.55) end
        resetChar()
    end)
end

local Nuke = Remote:FindFirstChild("Nuke")
if Nuke then
    local conn = Nuke.OnClientEvent:Connect(function(launcher, team)
        scheduleNuke(launcher, team)
    end)
    onCleanup(function()
        conn:Disconnect()
        nukeToken = nukeToken + 1
    end)
end

S.testNuke = function(impact, lead, team)
    scheduleNuke(nil, team or "EnemyTeam", impact or 3, lead or S.nukeLead or 1)
end

local FLAG_POINTS = {
    Blue = { ladder = Vector3.new(-84, 3, -146), flag = Vector3.new(8, 17, -75) },
    Red  = { ladder = Vector3.new(-23, 3, 175),  flag = Vector3.new(-7, 17, 74) },
}

local function myTeamName()
    local t = lp.Team and lp.Team.Name
    if t == "Red" or t == "Blue" then return t end
    local ch = lp.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if hrp then return hrp.Position.Z >= 0 and "Red" or "Blue" end
    return nil
end
local function enemyTeamName(t)
    return t == "Red" and "Blue" or "Red"
end
local function flagModel(team)
    local map = workspace:FindFirstChild("Map")
    local side = map and map:FindFirstChild(team)
    return side and side:FindFirstChild("Flag")
end
local function flagBase(team)
    local f = flagModel(team)
    return f and f:FindFirstChild("BaseTrigger")
end
local function flagHandle(team)
    local f = flagModel(team)
    return f and f:FindFirstChild("Handle")
end
local function checkpointFor(team, pos)
    local ac = workspace:FindFirstChild("AntiCheat")
    if not ac then return nil end
    local best, bestD
    for _, p in ipairs(ac:GetChildren()) do
        if p:IsA("BasePart") and p:GetAttribute("Team") == team then
            local d = (p.Position - pos).Magnitude
            if not bestD or d < bestD then best, bestD = p, d end
        end
    end
    return best
end

local noclipSaved = setmetatable({}, { __mode = "k" })
local function setNoclip(on)
    local ch = lp.Character
    if not ch then return end
    for _, p in ipairs(ch:GetDescendants()) do
        if p:IsA("BasePart") then
            if on then
                if noclipSaved[p] == nil then noclipSaved[p] = p.CanCollide end
                p.CanCollide = false
            else
                local v = noclipSaved[p]
                if v ~= nil then pcall(function() p.CanCollide = v end) end
                noclipSaved[p] = nil
            end
        end
    end
end

local moveSaved = setmetatable({}, { __mode = "k" })
local function lockMovement(on)
    local ch = lp.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if on then
        if not hum then return end
        if moveSaved[hum] == nil then
            moveSaved[hum] = { walk = hum.WalkSpeed, jump = hum.JumpPower, height = hum.JumpHeight }
        end
        hum.WalkSpeed = 0
        hum.JumpPower = 0
        hum.JumpHeight = 0
    else
        for h, v in pairs(moveSaved) do
            if h.Parent then
                pcall(function()
                    h.WalkSpeed = v.walk
                    h.JumpPower = v.jump
                    h.JumpHeight = v.height
                end)
            end
        end
        moveSaved = setmetatable({}, { __mode = "k" })
    end
end

local function fireTouch(part)
    if type(firetouchinterest) ~= "function" then return end
    local ch = lp.Character
    if not (part and part.Parent and ch) then return end
    local hrp = ch:FindFirstChild("HumanoidRootPart")
    local foot = ch:FindFirstChild("RightFoot") or ch:FindFirstChild("Right Leg")
        or ch:FindFirstChild("LowerTorso") or hrp
    for _, p in ipairs({ hrp, foot }) do
        if p then
            pcall(firetouchinterest, p, part, 0)
            pcall(firetouchinterest, part, p, 0)
        end
    end
    task.delay(0.15, function()
        for _, p in ipairs({ hrp, foot }) do
            if p and p.Parent then
                pcall(firetouchinterest, p, part, 1)
                pcall(firetouchinterest, part, p, 1)
            end
        end
    end)
end

local function tweenTo(pos, speed)
    local ch = lp.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not (ch and hum and hrp and hum.Health > 0 and alive()) then return false end
    if S.flagNoclip ~= false then setNoclip(true) end
    lockMovement(true)

    local startCF = hrp.CFrame
    local dist = (Vector3.new(pos.X, pos.Y, pos.Z) - startCF.Position).Magnitude
    if dist < 0.8 then return hum.Health > 0 end
    speed = math.clamp(tonumber(speed) or S.flagSpeed or 25, 5, 80)
    local dur = math.clamp(dist / speed, 0.25, 30)
    local goal = CFrame.new(pos) * (startCF - startCF.Position)

    local proxy = Instance.new("CFrameValue")
    proxy.Value = startCF
    local apply = RunService.RenderStepped:Connect(function()
        if not (hrp.Parent and hum.Health > 0) then return end
        if S.flagNoclip ~= false then setNoclip(true) end
        hrp.CFrame = proxy.Value
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    end)
    local tw = TweenService:Create(proxy,
        TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
        { Value = goal })
    tw:Play()

    local t0 = os.clock()
    while tw.PlaybackState == Enum.PlaybackState.Playing do
        if not alive() or hum.Health <= 0 then break end
        if os.clock() - t0 > dur + 6 then break end
        task.wait(0.05)
    end
    pcall(function() tw:Cancel() end)
    apply:Disconnect()
    proxy:Destroy()
    if hrp.Parent and hum.Health > 0 then
        pcall(function()
            hrp.CFrame = goal
            hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        end)
    end
    return hum.Health > 0 and alive()
end

local lastReclaimPart
loop("__sc_flag_reclaim", 0.2, function()
    if not S.autoReclaim then S.reclaimActive = false return end
    local team = myTeamName()
    local tech = workspace:FindFirstChild("FlagsTechnical")
    if not (team and tech) then return end
    local dropped = tech:FindFirstChild("DroppedFlag" .. team)
    if dropped and dropped:IsA("BasePart") then
        if lastReclaimPart ~= dropped then
            lastReclaimPart = dropped
            S.reclaims = (S.reclaims or 0) + 1
            S.lastReclaimAt = os.clock()
            notify("Flag Reclaim", "Returning dropped " .. team .. " flag", 3)
        end
        S.reclaimActive = true
        fireTouch(dropped)
    else
        if lastReclaimPart and not lastReclaimPart.Parent then lastReclaimPart = nil end
        S.reclaimActive = false
    end
end)

loop("__sc_flag_watch", 0.25, function()
    local team = myTeamName()
    if not team then return end
    local enemyBase = flagBase(enemyTeamName(team))
    local carrying = enemyBase
        and enemyBase:GetAttribute("State") == "PickedUp"
        and enemyBase:GetAttribute("HolderUserId") == lp.UserId
    if carrying and not S.carryingEnemy then
        S.flagPickups = (S.flagPickups or 0) + 1
        notify("Flag Farm", "Picked up the " .. enemyTeamName(team) .. " flag", 3)
    end
    S.carryingEnemy = carrying and true or false
end)

local flagMsg = Remote:FindFirstChild("FlagMessage")
if flagMsg then
    local conn = flagMsg.OnClientEvent:Connect(function(teamName, msg)
        S.flagLastMsg = tostring(teamName) .. ":" .. tostring(msg)
        local team = myTeamName()
        if msg == "Captured" and team and teamName == enemyTeamName(team) then
            S.flagCaptures = (S.flagCaptures or 0) + 1
        elseif msg == "Returned" then
            S.flagReturns = (S.flagReturns or 0) + 1
        elseif msg == "Stolen" then
            S.flagSteals = (S.flagSteals or 0) + 1
        end
    end)
    onCleanup(function() conn:Disconnect() end)
end

local farmThread
local function stopFlagFarm(silent)
    if farmThread then
        pcall(task.cancel, farmThread)
        farmThread = nil
    end
    S.flagBusy = false
    S.flagFarmRunning = false
    setNoclip(false)
    lockMovement(false)
    if not silent then notify("Flag Farm", "Stopped", 2) end
end

local function startFlagFarm()
    if not alive() then return end
    if farmThread then return end
    S.flagFarm = true
    S.flagFarmRunning = true
    S.flagBusy = true
    S.flagFarmErr = nil
    notify("Flag Farm", "Started: ladder -> ladder -> flag -> ladder -> ladder -> base", 4)
    farmThread = task.spawn(function()
        while alive() and S.flagFarm do
            local team = myTeamName()
            if not team then
                task.wait(0.5)
            else
                local et = enemyTeamName(team)
                local own = FLAG_POINTS[team]
                local en = FLAG_POINTS[et]
                local ownBase, enemyBase = flagBase(team), flagBase(et)
                local ownCheck = checkpointFor(team, own.ladder)
                local enemyCheck = checkpointFor(et, en.ladder)

                local steps = {
                    { name = "own ladder", pos = own.ladder, wait = S.flagStepWait, check = ownCheck },
                    { name = "enemy ladder", pos = en.ladder, wait = S.flagStepWait, check = enemyCheck },
                    { name = "enemy flag", pos = enemyBase and enemyBase.Position or en.flag,
                      wait = S.flagStay, flagTeam = et },
                    { name = "enemy ladder (back)", pos = en.ladder, wait = S.flagStepWait, check = enemyCheck },
                    { name = "own ladder (back)", pos = own.ladder, wait = S.flagStepWait, check = ownCheck },
                    { name = "own flag base", pos = ownBase and ownBase.Position or own.flag,
                      wait = S.flagStay, flagTeam = team },
                }

                local restart = false
                for _, st in ipairs(steps) do
                    if not (alive() and S.flagFarm) then break end
                    if myTeamName() ~= team then restart = true break end

                    local dest = st.pos

                    if st.flagTeam then
                        local b = flagBase(st.flagTeam)
                        if b and b:GetAttribute("State") == "Dropped" then
                            local tech = workspace:FindFirstChild("FlagsTechnical")
                            local dp = tech and tech:FindFirstChild("DroppedFlag" .. st.flagTeam)
                            if dp and dp:IsA("BasePart") then dest = dp.Position + Vector3.new(0, 2, 0) end
                        end
                    end

                    local t0 = os.clock()
                    while alive() and S.flagFarm do
                        if tweenTo(dest, S.flagSpeed) then break end
                        local ch2 = lp.Character
                        local hum2 = ch2 and ch2:FindFirstChildOfClass("Humanoid")
                        if hum2 and hum2.Health <= 0 then

                            task.wait(1)
                        elseif os.clock() - t0 > 45 then
                            restart = true
                            break
                        else
                            task.wait(0.25)
                        end
                    end
                    if restart or not (alive() and S.flagFarm) then break end

                    S.flagFarmStep = st.name
                    S.flagFarmTeam = team
                    local untilAt = os.clock() + (st.wait or S.flagStepWait)
                    while alive() and S.flagFarm and os.clock() < untilAt do
                        local ch = lp.Character
                        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                        if not (hum and hum.Health > 0) then restart = true break end
                        if myTeamName() ~= team then restart = true break end
                        if S.flagNoclip ~= false then setNoclip(true) end
                        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                        if hrp and (hrp.Position - dest).Magnitude > 2.5 then
                            tweenTo(dest, 60)
                        end
                        if st.check then fireTouch(st.check) end
                        task.wait(0.2)
                    end
                    if restart or not (alive() and S.flagFarm) then break end
                end
                if restart then task.wait(1) end
            end
        end
        if alive() then
            S.flagFarm = false
            S.flagFarmRunning = false
            S.flagBusy = false
            setNoclip(false)
            lockMovement(false)
        end
    end)
end
S.startFlagFarm = startFlagFarm
S.stopFlagFarm = stopFlagFarm
S.flagInfo = function()
    local team = myTeamName()
    local et = team and enemyTeamName(team)
    local b = et and flagBase(et)
    return string.format(
        "team=%s step=%s running=%s pickups=%d captures=%d reclaims=%d carrying=%s holder=%s state=%s",
        tostring(team), tostring(S.flagFarmStep), tostring(S.flagFarmRunning),
        S.flagPickups or 0, S.flagCaptures or 0, S.reclaims or 0,
        tostring(S.carryingEnemy), tostring(b and b:GetAttribute("HolderUserId")),
        tostring(b and b:GetAttribute("State")))
end
onCleanup(function() stopFlagFarm(true) end)


local Win
if Rayfield then
    local ok, err = pcall(function()
        S.uiLoading = true
        Win = Rayfield:CreateWindow({
            Name = "Glazeware Hub",
            LoadingTitle = "Glazeware Hub",
            LoadingSubtitle = "building interface...",
            Theme = "Ocean",
            Icon = 4483362458,
            DisableRayfieldPrompts = true,
            DisableBuildWarnings = true,
            ConfigurationSaving = {
                Enabled = false,
                FileName = "GlazewareHub",
                FolderName = "Glazeware",
            },
        })
        genv.__sc_rayfield = Rayfield
        genv.__sc_win = Win
        onCleanup(function()
            pcall(function() Rayfield:Destroy() end)
        end)

        local function T(tab, title, flag, value, cb)
            tab:CreateToggle({
                Name = title,
                Flag = flag,
                CurrentValue = value and true or false,
                Callback = function(v) cb(v) end,
            })
        end

        local function SL(tab, title, flag, min, max, step, value, suffix, cb)
            tab:CreateSlider({
                Name = title,
                Flag = flag,
                Range = { min, max },
                Increment = step,
                Suffix = suffix,
                CurrentValue = math.clamp(value or min, min, max),
                Callback = function(v) cb(v) end,
            })
        end

        local tab = Win:CreateTab("Combat", 4483362458)
        tab:CreateSection("Silent Aim")
        T(tab, "Silent Aim", "SilentAim", S.aim, function(v) S.aim = v end)
        tab:CreateDropdown({
            Name = "Hitbox",
            Flag = "Hitbox",
            Options = { "Head", "Torso", "HumanoidRootPart" },
            CurrentOption = S.part or "Head",
            Callback = function(v)
                S.part = (type(v) == "table" and v[1]) or v
            end,
        })
        T(tab, "Wall Check", "WallCheck", S.wall, function(v) S.wall = v end)
        T(tab, "Team Check", "TeamCheck", S.team, function(v) S.team = v end)

        tab:CreateSection("Prediction")
        T(tab, "Lead Shot (Latency + Travel)", "Predict", S.predict, function(v) S.predict = v end)
        T(tab, "Auto Bullet Speed", "AutoSpeed", S.autoSpeed ~= false, function(v) S.autoSpeed = v end)
        T(tab, "Vertical Lead", "VertLead", S.vertLead ~= false, function(v) S.vertLead = v end)
        T(tab, "Acceleration Lead", "AccLead", S.accLead == true, function(v) S.accLead = v end)
        SL(tab, "Bullet Speed", "BulletSpeed", 100, 1000, 25, S.bulletSpeed, "studs/s", function(v) S.bulletSpeed = v end)
        SL(tab, "Lead Gain", "LeadGain", 0, 2, 0.05, S.leadGain, "x", function(v) S.leadGain = v end)
        SL(tab, "Delay Scale", "DelayScale", 0, 2, 0.05, S.delayScale, "x", function(v) S.delayScale = v end)

        tab:CreateSection("Aim Learning")
        T(tab, "Learn From Shots", "AimLearn", S.aimLearn ~= false, function(v) S.aimLearn = v end)
        SL(tab, "Random Offset", "AimJitter", 0, 1, 0.05, S.aimJitter, "studs", function(v) S.aimJitter = v end)
        tab:CreateButton({
            Name = "Reset Aim Learning",
            Callback = function()
                S.aimReset()
                notify("Aim Learning", "Learned lead/side/up reset", 2)
            end,
        })
        tab:CreateButton({
            Name = "Log Aim Stats",
            Callback = function() print("[sc] Aim: " .. S.aimStats()) end,
        })

        tab:CreateSection("Auto Shoot")
        T(tab, "Auto Shoot (Sniper)", "AutoShoot", S.auto, function(v) S.auto = v end)
        T(tab, "Auto Equip Sniper", "AutoEquip", S.equip, function(v) S.equip = v end)

        local vtab = Win:CreateTab("Visuals", 4483362458)
        vtab:CreateSection("Player ESP")
        T(vtab, "Enable ESP", "ESP", S.esp, function(v) S.esp = v end)
        T(vtab, "Box", "ESPBox", S.espBox, function(v) S.espBox = v end)
        T(vtab, "Name", "ESPName", S.espName, function(v) S.espName = v end)
        T(vtab, "Health Bar", "ESPHealth", S.espHealth, function(v) S.espHealth = v end)
        T(vtab, "Distance", "ESPDist", S.espDist, function(v) S.espDist = v end)
        T(vtab, "Team Check", "ESPTeam", S.espTeam, function(v) S.espTeam = v end)
        SL(vtab, "Max Distance", "ESPMax", 50, 5000, 50, S.espMax, "studs", function(v) S.espMax = v end)

        vtab:CreateSection("Bullet Tracers")
        T(vtab, "Show Bullets", "BulletVis", S.bulletVis, function(v) S.bulletVis = v end)
        T(vtab, "Impact Path", "BulletPath", S.bulletPath, function(v) S.bulletPath = v end)
        T(vtab, "Hit ETA", "BulletEta", S.bulletEta, function(v) S.bulletEta = v end)
        T(vtab, "Line Blocker", "BulletBlock", S.bulletBlock, function(v) S.bulletBlock = v end)
        SL(vtab, "Trail Length", "BulletTrail", 4, 40, 1, S.bulletTrail, "studs", function(v) S.bulletTrail = v end)
        SL(vtab, "Max Bullets", "BulletMax", 4, 60, 1, S.bulletMax, "", function(v) S.bulletMax = v end)
        SL(vtab, "Tracer Range", "BulletRange", 80, 800, 20, S.bulletRange or 260, "studs", function(v) S.bulletRange = v end)

        local dtab = Win:CreateTab("Defense", 4483362458)
        dtab:CreateSection("Anti Bullet")
        T(dtab, "Auto Sidestep", "AntiBullet", S.antiBullet, function(v) S.antiBullet = v end)
        T(dtab, "Enemy Bullets Only", "AntiBulletEnemy", S.antiBulletEnemy, function(v) S.antiBulletEnemy = v end)
        SL(dtab, "Dodge Lead (Server Delay)", "DodgeLead", 0.1, 1.6, 0.05, S.dodgeLead, "s", function(v) S.dodgeLead = v end)
        SL(dtab, "Dodge Distance", "DodgeDist", 2, 18, 0.5, S.dodgeDist, "studs", function(v) S.dodgeDist = v end)
        SL(dtab, "Hit Radius", "DodgeRadius", 2, 10, 0.1, S.dodgeRadius, "studs", function(v) S.dodgeRadius = v end)

        dtab:CreateSection("Rocket Defense")
        T(dtab, "Rocket Visualizer", "RocketVis", S.rocketVis, function(v) S.rocketVis = v end)
        T(dtab, "Impact Preview", "RocketImpact", S.rocketImpact, function(v) S.rocketImpact = v end)
        T(dtab, "Dodge Rockets", "RocketDodge", S.rocketDodge, function(v) S.rocketDodge = v end)
        T(dtab, "Enemy Rockets Only", "RocketEnemy", S.rocketEnemy, function(v) S.rocketEnemy = v end)
        SL(dtab, "Blast Radius", "RocketBlast", 6, 24, 1, S.rocketBlast, "studs", function(v) S.rocketBlast = v end)
        SL(dtab, "Rocket Lead", "RocketLead", 0.3, 2.5, 0.1, S.rocketLead, "s", function(v) S.rocketLead = v end)

        dtab:CreateSection("Prediction Learning")
        T(dtab, "Learn From Last Shot", "RocketLearn", S.rocketLearn ~= false, function(v) S.rocketLearn = v end)
        dtab:CreateButton({
            Name = "Reset Learned Aim",
            Callback = function()
                S.rocketResetLearning()
                notify("Rocket Learning", "Learned long/short + high/low reset", 2)
            end,
        })
        dtab:CreateButton({
            Name = "Log Learning Stats",
            Callback = function()
                print("[sc] Rocket learning: " .. S.rocketLearnInfo())
            end,
        })

        dtab:CreateSection("Anti Nuke")
        T(dtab, "Reset Before Impact", "AntiNuke", S.antiNuke, function(v) S.antiNuke = v end)
        SL(dtab, "Impact Time", "NukeImpact", 6, 12, 0.1, S.nukeImpact, "s", function(v) S.nukeImpact = v end)
        SL(dtab, "Reset Lead", "NukeLead", 0.5, 2.5, 0.1, S.nukeLead, "s", function(v) S.nukeLead = v end)
        T(dtab, "Shake Camera", "NukeShake", S.nukeShake, function(v) S.nukeShake = v end)

        local utab = Win:CreateTab("Utility", 4483362458)
        utab:CreateSection("Fast Dig")
        T(utab, "Fast Dig (Remote Spam)", "AutoDig", S.dig, function(v) S.dig = v end)
        SL(utab, "Dig Interval", "DigRate", 0.03, 0.5, 0.01, S.digRate, "s", function(v) S.digRate = v end)
        SL(utab, "Dig Radius", "DigRadius", 5, 60, 1, S.digRadius, "studs", function(v) S.digRadius = v end)
        T(utab, "Sword/Shovel Swap", "DigSword", S.digSword, function(v) S.digSword = v end)

        utab:CreateSection("Taunt")
        T(utab, "Taunt On Kill", "Taunt", S.taunt, function(v) S.taunt = v end)

        utab:CreateSection("Diagnostics")
        utab:CreateButton({
            Name = "Test Camera Shake",
            Callback = function() shakeCam(1.2, 0.5) end,
        })
        utab:CreateButton({
            Name = "Log Status",
            Callback = function()
                print(string.format(
                    "[sc] aim=%s auto=%s esp=%s bullets=%d dodge=%d rockets=%d rdodge=%d rush=%d nuke=%d ping=%.3f err=%s",
                    tostring(S.aim), tostring(S.auto), tostring(S.esp),
                    S.bulletActive or 0, S.dodgeCount or 0, S.rocketActive or 0,
                    S.rocketThreats or 0, S.rocketExplosions or 0,
                    S.antiNukeFired or 0, S.ping or 0, tostring(S.err)))
                print("[sc] Aim: " .. S.aimStats())
            end,
        })

        local ftab = Win:CreateTab("Flags", 4483362458)
        ftab:CreateSection("Dropped Flag")
        T(ftab, "Auto Reclaim Own Flag", "AutoReclaim", S.autoReclaim, function(v) S.autoReclaim = v end)
        ftab:CreateButton({
            Name = "Reclaim Now",
            Callback = function()
                local team = myTeamName()
                local tech = workspace:FindFirstChild("FlagsTechnical")
                local d = team and tech and tech:FindFirstChild("DroppedFlag" .. team)
                if d then
                    fireTouch(d)
                    notify("Flag Reclaim", "Touching dropped " .. team .. " flag", 2)
                else
                    notify("Flag Reclaim", "No dropped own flag right now", 2)
                end
            end,
        })

        ftab:CreateSection("Auto Flag Farm")
        ftab:CreateLabel("Auto Flag Farm - coming soon", 4483362458, Color3.fromRGB(255, 190, 80), false)
        ftab:CreateParagraph({
            Title = "Status",
            Content = "Auto farm is being reworked for the new anti-cheat. Auto reclaim stays active.",
        })

        notifier = function(title, content, duration)
            Rayfield:Notify({
                Title = title,
                Content = content,
                Duration = duration or 4,
                Image = 4483362458,
            })
        end
        S.uiLoading = false
        S.uiOk = true
    end)
    if not ok then
        S.uiLoading = false
        S.uiErr = tostring(err)
        print("[sc] UI error: " .. S.uiErr)
    end
else
    S.uiLoading = false
    S.uiErr = "Rayfield failed to load"
    print("[sc] " .. S.uiErr)
end

S.uiErr = S.uiErr or nil
if S.uiOk and Rayfield then
    pcall(function() Rayfield:SetVisibility(true) end)

    local okBtn, uiGui = pcall(function()
        local parent = (gethui and gethui()) or lp:WaitForChild("PlayerGui")
        local gui = Instance.new("ScreenGui")
        gui.Name = "__sc_ui_toggle"
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 101
        gui.IgnoreGuiInset = true
        gui.Parent = parent
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(46, 46)
        b.Position = UDim2.new(1, -56, 0, 92)
        b.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
        b.BackgroundTransparency = 0.25
        b.Text = "UI"
        b.TextColor3 = Color3.fromRGB(240, 240, 240)
        b.TextSize = 18
        b.Font = Enum.Font.GothamBold
        b.Parent = gui
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = b
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(255, 60, 60)
        stroke.Transparency = 0.35
        stroke.Parent = b
        b.MouseButton1Click:Connect(function()

            pcall(function() Rayfield:SetVisibility(true) end)
            task.delay(0.65, function()
                if alive() and not Rayfield:IsVisible() then
                    pcall(function() Rayfield:SetVisibility(true) end)
                end
            end)
        end)
        return gui
    end)
    if okBtn and uiGui then
        onCleanup(function() pcall(function() uiGui:Destroy() end) end)
    end
end
notify("Glazeware Hub", "Loaded: pred5 aim, fast dodge, tracers+ETA, anti-nuke", 4)
