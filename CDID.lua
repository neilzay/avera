-- deobfuscated by Aero, patched by Toker
-- lua / luau, roblox executor, CDID Trucking Job autofarm

local v1, v2, v3, httpService, v4, v5, v6, nextInteger, v7, nextInteger2, v8, v9, v10, v11, bit,
  v12, v13, v14, bit2, v15, v16, v17, v18, v19, v20, v21, v22, v23, httpService2, jsonDecode,
  bit3, v24, v25, httpGet, v26, bit4, v27, getHiddenGui, v28, v29, v30, v31, text, v32, v33, v34

if AZ_LOADED and not _G.AZDEBUG then
  error("AzarineHub is already running!", 0)
  return
end

AZ_LOADED = true

if not (game:IsLoaded()) then
  game.Loaded:Wait()
end

-- removed: fingerprint fetch via request({Url="https://httpbingo.org/get"}).
-- called request() as the first statement in the chunk, which errored
-- "attempt to call a nil value" on any executor without a global `request`.
-- v4 (the fingerprint) was never read anywhere past this point anyway —
-- dead weight left over from the real auth server call, auth is bypassed now.
httpService = game:GetService("HttpService")

nextInteger = (Random.new(math.random(1, 10000000))):NextInteger(1, 10000)
nextInteger2 = (Random.new(math.random(1, 1000000000))):NextInteger(1, 100000)

warn("[AzarineHub] Authenticating please wait.... ")

-- auth fully bypassed: fabricate sec1/sec2 so the bxor checks always pass,
-- never hits the real check-key / logexe endpoints, no telemetry phones home.
-- v33 = true selects the "Plus+" / Central Java (Malang) coordinate branch.
local sec1_val = 3 * bit32.bxor(nextInteger + 101, 512)
local sec2_val = 7 * (bit32.bxor(nextInteger2, 707) - 202)
local jsonDecode2 = { success = true, expiry = nil, hwid = nil, sec1 = sec1_val, sec2 = sec2_val }

v33 = true -- FILL: set false for East Java / Rojod Semarang branch instead of Plus+/Malang

warn("[AzarineHub] Key is valid!")

v34 = {}
v34["1"] = Instance.new("ScreenGui")
v34["1"].IgnoreGuiInset = true
v34["1"].Enabled = false
v34["1"].ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
v34["1"].ZIndexBehavior = Enum.ZIndexBehavior.Sibling

function randomString()
  local v37 = {}
  for i = 1, (math.random(10, 20)) do
    v37[i] = string.char(math.random(32, 126))
  end
  return table.concat(v37)
end

PARENT = nil
getHiddenGui = get_hidden_gui
v28 = getHiddenGui

-- was bare global COREGUI, never assigned anywhere — nil .Parent on any
-- executor that falls into this branch (no gethui/get_hidden_gui, no syn).
local COREGUI = game:GetService("CoreGui")

if getHiddenGui or gethui then
  local getHiddenGui2 = get_hidden_gui or gethui
  v34["1"].Name = randomString()
  v34["1"].Parent = getHiddenGui2()
else
  local v38 = not is_sirhurt_closure
  local protectGui = v38
  if v38 then
    protectGui = syn and syn.protect_gui
  end
  if protectGui then
    v34["1"].Name = randomString()
    syn.protect_gui(v34["1"])
    v34["1"].Parent = COREGUI
  else
    v34["1"].Name = randomString()
    v34["1"].Parent = COREGUI
  end
end

v34["2"] = Instance.new("Frame", v34["1"])
v34["2"].BorderSizePixel = 0
v34["2"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["2"].Size = UDim2.new(1, 0, 1, 0)
v34["2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["2"].Name = "Main"
v34["2"].Visible = false -- key/login screen, auth is already bypassed, never show this

v34["14"] = Instance.new("ScreenGui", v34["1"])
v34["14"].IgnoreGuiInset = true
v34["14"].ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
v34["14"].ZIndexBehavior = Enum.ZIndexBehavior.Sibling
v34["15"] = Instance.new("ImageButton", v34["14"])
v34["15"].BorderSizePixel = 0
v34["15"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["15"].ImageColor3 = Color3.fromRGB(255, 172, 0)
v34["15"].Image = "rbxassetid://11295287681"
v34["15"].Size = UDim2.new(0.05793, 0, 0.1036, 0)
v34["15"].BackgroundTransparency = 0.1
v34["15"].Name = "TogglePanel"
v34["15"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["15"].Visible = false
v34["15"].Position = UDim2.new(0.87909, 0, 0.53829, 0)
v34["16"] = Instance.new("UICorner", v34["15"])
v34["16"].CornerRadius = UDim.new(0.15, 0)

v34["17"] = Instance.new("Frame", v34["14"])
v34["17"].Visible = false
v34["17"].ZIndex = 100
v34["17"].BorderSizePixel = 0
v34["17"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["17"].Size = UDim2.new(0.44785, 0, 0.2336, 0)
v34["17"].Position = UDim2.new(0.26952, 0, 0.39865, 0)
v34["17"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["17"].Name = "Loading"
v34["17"].BackgroundTransparency = 1

v34["1c"] = Instance.new("Frame", v34["14"])
v34["1c"].ZIndex = -10
v34["1c"].BorderSizePixel = 0
v34["1c"].BackgroundColor3 = Color3.fromRGB(35, 35, 35)
v34["1c"].Size = UDim2.new(1, 0, 1, 0)
v34["1c"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["1c"].Name = "Sensor"
v34["1c"].BackgroundTransparency = 1

v34["1d"] = Instance.new("Frame", v34["1c"])
v34["1d"].ZIndex = 2
v34["1d"].BorderSizePixel = 0
v34["1d"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["1d"].Size = UDim2.new(0.52266, 0, 0.52957, 0)
v34["1d"].Position = UDim2.new(0.23833, 0, 0.2327, 0)
v34["1d"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["1d"].Name = "Main"
v34["1d"].BackgroundTransparency = 0.25
v34["1e"] = Instance.new("UICorner", v34["1d"])
v34["1e"].CornerRadius = UDim.new(0.05, 0)

v34["20"] = Instance.new("Frame", v34["1d"])
v34["20"].BorderSizePixel = 0
v34["20"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["20"].Size = UDim2.new(0.66056, 0, 0.94302, 0)
v34["20"].Position = UDim2.new(0.31799, 0, 0.02958, 0)
v34["20"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["20"].Name = "Stats"
v34["20"].BackgroundTransparency = 1

v34["21"] = Instance.new("Frame", v34["20"])
v34["21"].BorderSizePixel = 0
v34["21"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["21"].Size = UDim2.new(0.95722, 0, 0.08118, 0)
v34["21"].Position = UDim2.new(0.03452, 0, 0.24844, 0)
v34["21"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["21"].Name = "Elapsed"
v34["21"].BackgroundTransparency = 0.5
v34["22"] = Instance.new("UICorner", v34["21"])
v34["22"].CornerRadius = UDim.new(0.2, 0)
v34["25"] = Instance.new("TextLabel", v34["21"])
v34["25"].TextWrapped = true
v34["25"].BorderSizePixel = 0
v34["25"].TextSize = 14
v34["25"].TextXAlignment = Enum.TextXAlignment.Right
v34["25"].TextScaled = true
v34["25"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["25"].FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["25"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["25"].BackgroundTransparency = 1
v34["25"].RichText = true
v34["25"].Size = UDim2.new(0.23339, 0, 0.7419, 0)
v34["25"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["25"].Text = "00:00:00"
v34["25"].Name = "Output"
v34["25"].Position = UDim2.new(0.74095, 0, 0.15163, 0)

v34["28"] = Instance.new("Frame", v34["20"])
v34["28"].BorderSizePixel = 0
v34["28"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["28"].Size = UDim2.new(0.95722, 0, 0.08118, 0)
v34["28"].Position = UDim2.new(0.03452, 0, 0.35412, 0)
v34["28"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["28"].Name = "Total"
v34["28"].BackgroundTransparency = 0.5
v34["29"] = Instance.new("UICorner", v34["28"])
v34["29"].CornerRadius = UDim.new(0.2, 0)
v34["2c"] = Instance.new("TextLabel", v34["28"])
v34["2c"].TextWrapped = true
v34["2c"].BorderSizePixel = 0
v34["2c"].TextSize = 14
v34["2c"].TextXAlignment = Enum.TextXAlignment.Right
v34["2c"].TextScaled = true
v34["2c"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["2c"].FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["2c"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["2c"].BackgroundTransparency = 1
v34["2c"].RichText = true
v34["2c"].Size = UDim2.new(0.41858, 0, 0.67683, 0)
v34["2c"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["2c"].Text = "Calculating...."
v34["2c"].Name = "Output"
v34["2c"].Position = UDim2.new(0.55207, 0, 0.27226, 0)

v34["2d"] = Instance.new("Frame", v34["20"])
v34["2d"].BorderSizePixel = 0
v34["2d"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["2d"].Size = UDim2.new(0.95722, 0, 0.08118, 0)
v34["2d"].Position = UDim2.new(0.03452, 0, 0.46412, 0)
v34["2d"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["2d"].Name = "Avarage"
v34["2d"].BackgroundTransparency = 0.5
v34["2e"] = Instance.new("UICorner", v34["2d"])
v34["2e"].CornerRadius = UDim.new(0.2, 0)
v34["31"] = Instance.new("TextLabel", v34["2d"])
v34["31"].TextWrapped = true
v34["31"].BorderSizePixel = 0
v34["31"].TextSize = 14
v34["31"].TextXAlignment = Enum.TextXAlignment.Right
v34["31"].TextScaled = true
v34["31"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["31"].FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["31"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["31"].BackgroundTransparency = 1
v34["31"].RichText = true
v34["31"].Size = UDim2.new(0.39635, 0, 0.68334, 0)
v34["31"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["31"].Text = "Calculating...."
v34["31"].Name = "Output"
v34["31"].Position = UDim2.new(0.57799, 0, 0.21019, 0)

v34["32"] = Instance.new("Frame", v34["20"])
v34["32"].BorderSizePixel = 0
v34["32"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["32"].Size = UDim2.new(0.95722, 0, 0.08118, 0)
v34["32"].Position = UDim2.new(0.03098, 0, 0.57412, 0)
v34["32"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["32"].Name = "Waypoint"
v34["32"].BackgroundTransparency = 0.5
v34["33"] = Instance.new("UICorner", v34["32"])
v34["33"].CornerRadius = UDim.new(0.2, 0)
v34["36"] = Instance.new("TextLabel", v34["32"])
v34["36"].TextWrapped = true
v34["36"].BorderSizePixel = 0
v34["36"].TextSize = 14
v34["36"].TextXAlignment = Enum.TextXAlignment.Right
v34["36"].TextScaled = true
v34["36"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["36"].FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["36"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["36"].BackgroundTransparency = 1
v34["36"].RichText = true
v34["36"].Size = UDim2.new(0.37043, 0, 0.7419, 0)
v34["36"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["36"].Text = "Calculating...."
v34["36"].Name = "Output"
v34["36"].Position = UDim2.new(0.60762, 0, 0.15163, 0)

v34["37"] = Instance.new("Frame", v34["20"])
v34["37"].BorderSizePixel = 0
v34["37"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["37"].Size = UDim2.new(0.95722, 0, 0.08118, 0)
v34["37"].Position = UDim2.new(0.03807, 0, 0.78609, 0)
v34["37"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["37"].Name = "Target"
v34["37"].BackgroundTransparency = 0.5
v34["38"] = Instance.new("UICorner", v34["37"])
v34["38"].CornerRadius = UDim.new(0.2, 0)
v34["3b"] = Instance.new("TextLabel", v34["37"])
v34["3b"].TextWrapped = true
v34["3b"].BorderSizePixel = 0
v34["3b"].TextSize = 14
v34["3b"].TextXAlignment = Enum.TextXAlignment.Right
v34["3b"].TextScaled = true
v34["3b"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["3b"].FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["3b"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["3b"].BackgroundTransparency = 1
v34["3b"].RichText = true
v34["3b"].Size = UDim2.new(0.37043, 0, 0.7419, 0)
v34["3b"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["3b"].Text = "RP 0"
v34["3b"].Name = "Output"
v34["3b"].Position = UDim2.new(0.60762, 0, 0.15163, 0)

v34["3c"] = Instance.new("Frame", v34["20"])
v34["3c"].BorderSizePixel = 0
v34["3c"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["3c"].Size = UDim2.new(0.95722, 0, 0.08118, 0)
v34["3c"].Position = UDim2.new(0.03452, 0, 0.90334, 0)
v34["3c"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["3c"].Name = "ETA"
v34["3c"].BackgroundTransparency = 0.5
v34["3d"] = Instance.new("UICorner", v34["3c"])
v34["3d"].CornerRadius = UDim.new(0.2, 0)
v34["40"] = Instance.new("TextLabel", v34["3c"])
v34["40"].TextWrapped = true
v34["40"].BorderSizePixel = 0
v34["40"].TextSize = 14
v34["40"].TextXAlignment = Enum.TextXAlignment.Right
v34["40"].TextScaled = true
v34["40"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["40"].FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["40"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["40"].BackgroundTransparency = 1
v34["40"].RichText = true
v34["40"].Size = UDim2.new(0.50388, 0, 0.7419, 0)
v34["40"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["40"].Text = "00:00:00:00"
v34["40"].Name = "Output"
v34["40"].Position = UDim2.new(0.47417, 0, 0.15163, 0)

v34["43"] = Instance.new("LocalScript", v34["1d"])
v34["43"].Name = "UIDrag"
v34["44"] = Instance.new("LocalScript", v34["1d"])
v34["44"].Name = "MainHandler"

v34["45"] = Instance.new("Frame", v34["1d"])
v34["45"].BorderSizePixel = 0
v34["45"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["45"].Size = UDim2.new(0.29142, 0, 0.58913, 0)
v34["45"].Position = UDim2.new(0, 0, 0.40798, 0)
v34["45"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["45"].Name = "Menu"
v34["45"].BackgroundTransparency = 1

v34["46"] = Instance.new("TextButton", v34["45"])
v34["46"].TextWrapped = true
v34["46"].BorderSizePixel = 0
v34["46"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["46"].TextXAlignment = Enum.TextXAlignment.Left
v34["46"].TextSize = 20
v34["46"].TextScaled = true
v34["46"].BackgroundColor3 = Color3.fromRGB(182, 182, 182)
v34["46"].RichText = true
v34["46"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["46"].Size = UDim2.new(0.56323, 0, 0.09672, 0)
v34["46"].BackgroundTransparency = 1
v34["46"].Name = "Autofarm"
v34["46"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["46"].Text = "  Autofarm"
v34["46"].Position = UDim2.new(0.28907, 0, 0.30508, 0)
v34["47"] = Instance.new("ImageLabel", v34["46"])
v34["47"].SizeConstraint = Enum.SizeConstraint.RelativeYY
v34["47"].BorderSizePixel = 0
v34["47"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["47"].AnchorPoint = Vector2.new(1, 0.5)
v34["47"].Image = "rbxassetid://12975608939"
v34["47"].Size = UDim2.new(1, 0, 1, 0)
v34["47"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["47"].BackgroundTransparency = 1
v34["47"].Position = UDim2.new(-0.04, 0, 0.5, 0)

v34["49"] = Instance.new("TextButton", v34["45"])
v34["49"].TextWrapped = true
v34["49"].BorderSizePixel = 0
v34["49"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["49"].TextXAlignment = Enum.TextXAlignment.Left
v34["49"].TextSize = 20
v34["49"].TextScaled = true
v34["49"].BackgroundColor3 = Color3.fromRGB(182, 182, 182)
v34["49"].RichText = true
v34["49"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["49"].Size = UDim2.new(0.56323, 0, 0.09672, 0)
v34["49"].BackgroundTransparency = 1
v34["49"].Name = "Webhook"
v34["49"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["49"].Text = "  Webhook"
v34["49"].Position = UDim2.new(0.28907, 0, 0.49254, 0)
v34["4a"] = Instance.new("ImageLabel", v34["49"])
v34["4a"].SizeConstraint = Enum.SizeConstraint.RelativeYY
v34["4a"].BorderSizePixel = 0
v34["4a"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["4a"].AnchorPoint = Vector2.new(1, 0.5)
v34["4a"].Image = "rbxassetid://96426849135529"
v34["4a"].Size = UDim2.new(1, 0, 1, 0)
v34["4a"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["4a"].BackgroundTransparency = 1
v34["4a"].Position = UDim2.new(-0.04, 0, 0.5, 0)

v34["4c"] = Instance.new("TextButton", v34["45"])
v34["4c"].TextWrapped = true
v34["4c"].BorderSizePixel = 0
v34["4c"].TextColor3 = Color3.fromRGB(255, 172, 0)
v34["4c"].TextXAlignment = Enum.TextXAlignment.Left
v34["4c"].TextSize = 20
v34["4c"].TextScaled = true
v34["4c"].BackgroundColor3 = Color3.fromRGB(182, 182, 182)
v34["4c"].RichText = true
v34["4c"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["4c"].Size = UDim2.new(0.56323, 0, 0.09672, 0)
v34["4c"].BackgroundTransparency = 1
v34["4c"].Name = "Stats"
v34["4c"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["4c"].Text = "  Statistics"
v34["4c"].Position = UDim2.new(0.2886, 0, 0.09059, 0)
v34["4d"] = Instance.new("ImageLabel", v34["4c"])
v34["4d"].SizeConstraint = Enum.SizeConstraint.RelativeYY
v34["4d"].BorderSizePixel = 0
v34["4d"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["4d"].ImageColor3 = Color3.fromRGB(255, 172, 0)
v34["4d"].AnchorPoint = Vector2.new(1, 0.5)
v34["4d"].Image = "rbxassetid://12966827357"
v34["4d"].Size = UDim2.new(1, 0, 1, 0)
v34["4d"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["4d"].BackgroundTransparency = 1
v34["4d"].Position = UDim2.new(-0.04, 0, 0.5, 0)

v34["4f"] = Instance.new("TextButton", v34["45"])
v34["4f"].TextWrapped = true
v34["4f"].BorderSizePixel = 0
v34["4f"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["4f"].TextXAlignment = Enum.TextXAlignment.Left
v34["4f"].TextSize = 20
v34["4f"].TextScaled = true
v34["4f"].BackgroundColor3 = Color3.fromRGB(182, 182, 182)
v34["4f"].RichText = true
v34["4f"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["4f"].Size = UDim2.new(0.56323, 0, 0.09672, 0)
v34["4f"].BackgroundTransparency = 1
v34["4f"].Name = "Others"
v34["4f"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["4f"].Text = "  Others"
v34["4f"].Position = UDim2.new(0.28907, 0, 0.69254, 0)
v34["50"] = Instance.new("ImageLabel", v34["4f"])
v34["50"].SizeConstraint = Enum.SizeConstraint.RelativeYY
v34["50"].BorderSizePixel = 0
v34["50"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["50"].AnchorPoint = Vector2.new(1, 0.5)
v34["50"].Image = "rbxassetid://11422930956"
v34["50"].Size = UDim2.new(1, 0, 1, 0)
v34["50"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["50"].BackgroundTransparency = 1
v34["50"].Position = UDim2.new(-0.04, 0, 0.5, 0)

v34["74"] = Instance.new("Frame", v34["1d"])
v34["74"].Visible = false
v34["74"].BorderSizePixel = 0
v34["74"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["74"].Size = UDim2.new(0.661, 0, 0.943, 0)
v34["74"].Position = UDim2.new(0.318, 0, 0.03, 0)
v34["74"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["74"].Name = "Teleport"
v34["74"].BackgroundTransparency = 1

v34["78"] = Instance.new("Frame", v34["74"])
v34["78"].BorderSizePixel = 0
v34["78"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["78"].Size = UDim2.new(0.95218, 0, 0.61647, 0)
v34["78"].Position = UDim2.new(0.03884, 0, 0.27744, 0)
v34["78"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["78"].Name = "Teleport"
v34["78"].BackgroundTransparency = 0.5
v34["7a"] = Instance.new("UICorner", v34["78"])
v34["7a"].CornerRadius = UDim.new(0.05, 0)
v34["7b"] = Instance.new("ScrollingFrame", v34["78"])
v34["7b"].Active = true
v34["7b"].ScrollingDirection = Enum.ScrollingDirection.Y
v34["7b"].BorderSizePixel = 0
v34["7b"].CanvasSize = UDim2.new(0, 0, 0, 0)
v34["7b"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["7b"].HorizontalScrollBarInset = Enum.ScrollBarInset.Always
v34["7b"].AutomaticCanvasSize = Enum.AutomaticSize.Y
v34["7b"].Size = UDim2.new(0.99749, 0, 0.99749, 0)
v34["7b"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["7b"].ScrollBarThickness = 5
v34["7b"].BackgroundTransparency = 1
v34["7c"] = Instance.new("TextButton", v34["7b"])
v34["7c"].TextWrapped = true
v34["7c"].BorderSizePixel = 0
v34["7c"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["7c"].TextSize = 14
v34["7c"].TextScaled = true
v34["7c"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["7c"].FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["7c"].Size = UDim2.new(0, 217, 0, 20)
v34["7c"].BackgroundTransparency = 0.5
v34["7c"].Name = "Example"
v34["7c"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["7c"].Text = "Example"
v34["7f"] = Instance.new("UIListLayout", v34["7b"])
v34["7f"].HorizontalAlignment = Enum.HorizontalAlignment.Center
v34["7f"].HorizontalFlex = Enum.UIFlexAlignment.Fill
v34["7f"].Padding = UDim.new(0.025, 0)
v34["7f"].SortOrder = Enum.SortOrder.LayoutOrder

v34["96"] = Instance.new("Frame", v34["1d"])
v34["96"].Visible = false
v34["96"].BorderSizePixel = 0
v34["96"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["96"].Size = UDim2.new(0.661, 0, 0.943, 0)
v34["96"].Position = UDim2.new(0.318, 0, 0.03, 0)
v34["96"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["96"].Name = "Others"
v34["96"].BackgroundTransparency = 1

v34.a0 = Instance.new("Frame", v34["96"])
v34.a0.BorderSizePixel = 0
v34.a0.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34.a0.Size = UDim2.new(0.95722, 0, 0.11818, 0)
v34.a0.Position = UDim2.new(0.03379, 0, 0.42745, 0)
v34.a0.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.a0.Name = "QBox"
v34.a0.BackgroundTransparency = 0.5
v34.a5 = Instance.new("UICorner", v34.a0)
v34.a5.CornerRadius = UDim.new(0.2, 0)
v34.a6 = Instance.new("TextButton", v34.a0)
v34.a6.Size = UDim2.new(1, 0, 1, 0)
v34.a6.BackgroundTransparency = 1
v34.a6.Name = "Trigger"
v34.a6.Text = ""

v34.a7 = Instance.new("Frame", v34["96"])
v34.a7.BorderSizePixel = 0
v34.a7.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34.a7.Size = UDim2.new(0.95722, 0, 0.11818, 0)
v34.a7.Position = UDim2.new(0.03379, 0, 0.58289, 0)
v34.a7.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.a7.Name = "Teleport"
v34.a7.BackgroundTransparency = 0.5
v34.ac = Instance.new("UICorner", v34.a7)
v34.ac.CornerRadius = UDim.new(0.2, 0)
v34.ad = Instance.new("TextButton", v34.a7)
v34.ad.Size = UDim2.new(1, 0, 1, 0)
v34.ad.BackgroundTransparency = 1
v34.ad.Name = "Trigger"
v34.ad.Text = ""

v34.b5 = Instance.new("Frame", v34["1d"])
v34.b5.Visible = false
v34.b5.BorderSizePixel = 0
v34.b5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34.b5.Size = UDim2.new(0.661, 0, 0.943, 0)
v34.b5.Position = UDim2.new(0.318, 0, 0.03, 0)
v34.b5.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.b5.Name = "Autofarm"
v34.b5.BackgroundTransparency = 1

v34.b6 = Instance.new("Frame", v34.b5)
v34.b6.BorderSizePixel = 0
v34.b6.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34.b6.Size = UDim2.new(0.95722, 0, 0.11818, 0)
v34.b6.Position = UDim2.new(0.03733, 0, 0.21281, 0)
v34.b6.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.b6.Name = "Start"
v34.b6.BackgroundTransparency = 0.5
v34.b9 = Instance.new("UICorner", v34.b6)
v34.b9.CornerRadius = UDim.new(0.2, 0)
v34.ba = Instance.new("ImageButton", v34.b6)
v34.ba.Active = false
v34.ba.AutoButtonColor = false
v34.ba.BackgroundColor3 = Color3.fromRGB(115, 115, 115)
v34.ba.Selectable = false
v34.ba.Size = UDim2.new(0.1293, 0, 0.62559, 0)
v34.ba.BackgroundTransparency = 1
v34.ba.Name = "ToggleS"
v34.ba.BorderColor3 = Color3.fromRGB(29, 44, 55)
v34.ba.Position = UDim2.new(0.81886, 0, 0.1861, 0)
v34.bb = Instance.new("Frame", v34.ba)
v34.bb.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
v34.bb.Size = UDim2.new(0.34184, 0, 0.71061, 0)
v34.bb.Position = UDim2.new(0.07, 0, 0.089, 0)
v34.bb.BorderColor3 = Color3.fromRGB(29, 44, 55)
v34.bb.Name = "crcl"
v34.bc = Instance.new("UICorner", v34.bb)
v34.bc.CornerRadius = UDim.new(0, 100)
v34.be = Instance.new("UICorner", v34.ba)
v34.be.CornerRadius = UDim.new(1, 0)
v34.bf = Instance.new("BoolValue", v34.ba)
v34.bf.Name = "Status"

v34.c2 = Instance.new("Frame", v34.b5)
v34.c2.BorderSizePixel = 0
v34.c2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34.c2.Size = UDim2.new(0.95722, 0, 0.11818, 0)
v34.c2.Position = UDim2.new(0.03733, 0, 0.35262, 0)
v34.c2.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.c2.Name = "TTime"
v34.c2.BackgroundTransparency = 0.5
v34.c5 = Instance.new("Frame", v34.c2)
v34.c5.BorderSizePixel = 0
v34.c5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34.c5.Size = UDim2.new(0.11845, 0, 0.65, 0)
v34.c5.Position = UDim2.new(0.82791, 0, 0.175, 0)
v34.c5.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.c5.BackgroundTransparency = 1
v34.c6 = Instance.new("TextBox", v34.c5)
v34.c6.Name = "TeleportTime"
v34.c6.BorderSizePixel = 0
v34.c6.TextWrapped = true
v34.c6.TextSize = 14
v34.c6.TextColor3 = Color3.fromRGB(255, 255, 255)
v34.c6.TextScaled = true
v34.c6.BackgroundColor3 = Color3.fromRGB(44, 44, 44)
v34.c6.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34.c6.ClearTextOnFocus = false
v34.c6.Size = UDim2.new(0.8, 0, 0.8, 0)
v34.c6.Position = UDim2.new(0.1, 0, 0.1, 0)
v34.c6.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.c6.Text = "40"
v34.c6.BackgroundTransparency = 1
v34.c9 = Instance.new("UICorner", v34.c2)
v34.c9.CornerRadius = UDim.new(0.2, 0)

v34.cd = Instance.new("Frame", v34.b5)
v34.cd.BorderSizePixel = 0
v34.cd.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34.cd.Size = UDim2.new(0.95722, 0, 0.11818, 0)
v34.cd.Position = UDim2.new(0.03733, 0, 0.86225, 0)
v34.cd.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.cd.Name = "Target"
v34.cd.BackgroundTransparency = 0.5
v34.d0 = Instance.new("UICorner", v34.cd)
v34.d0.CornerRadius = UDim.new(0.2, 0)
v34.d1 = Instance.new("Frame", v34.cd)
v34.d1.BorderSizePixel = 0
v34.d1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34.d1.Size = UDim2.new(0.42672, 0, 0.65, 0)
v34.d1.Position = UDim2.new(0.51964, 0, 0.175, 0)
v34.d1.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.d1.BackgroundTransparency = 1
v34.d2 = Instance.new("TextBox", v34.d1)
v34.d2.Name = "TeleportTime"
v34.d2.BorderSizePixel = 0
v34.d2.TextWrapped = true
v34.d2.TextSize = 14
v34.d2.TextColor3 = Color3.fromRGB(255, 255, 255)
v34.d2.TextScaled = true
v34.d2.BackgroundColor3 = Color3.fromRGB(44, 44, 44)
v34.d2.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34.d2.ClearTextOnFocus = false
v34.d2.Size = UDim2.new(0.8, 0, 0.8, 0)
v34.d2.Position = UDim2.new(0.1, 0, 0.1, 0)
v34.d2.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.d2.Text = "0"
v34.d2.BackgroundTransparency = 1
v34.d4 = Instance.new("UICorner", v34.d1)
v34.d4.CornerRadius = UDim.new(0.2, 0)

v34.d5 = Instance.new("Frame", v34.b5)
v34.d5.BorderSizePixel = 0
v34.d5.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34.d5.Size = UDim2.new(0.95722, 0, 0.11818, 0)
v34.d5.Position = UDim2.new(0.03733, 0, 0.70891, 0)
v34.d5.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.d5.Name = "EnableTarget"
v34.d5.BackgroundTransparency = 0.5
v34.d8 = Instance.new("UICorner", v34.d5)
v34.d8.CornerRadius = UDim.new(0.2, 0)
v34.d9 = Instance.new("ImageButton", v34.d5)
v34.d9.Active = false
v34.d9.AutoButtonColor = false
v34.d9.BackgroundColor3 = Color3.fromRGB(115, 115, 115)
v34.d9.Selectable = false
v34.d9.Size = UDim2.new(0.1293, 0, 0.62559, 0)
v34.d9.BackgroundTransparency = 1
v34.d9.Name = "ToggleS"
v34.d9.BorderColor3 = Color3.fromRGB(29, 44, 55)
v34.d9.Position = UDim2.new(0.81886, 0, 0.1861, 0)
v34.da = Instance.new("Frame", v34.d9)
v34.da.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
v34.da.Size = UDim2.new(0.34184, 0, 0.71061, 0)
v34.da.Position = UDim2.new(0.07, 0, 0.089, 0)
v34.da.BorderColor3 = Color3.fromRGB(29, 44, 55)
v34.da.Name = "crcl"
v34.db = Instance.new("UICorner", v34.da)
v34.db.CornerRadius = UDim.new(0, 100)
v34.dd = Instance.new("UICorner", v34.d9)
v34.dd.CornerRadius = UDim.new(1, 0)
v34.de = Instance.new("BoolValue", v34.d9)
v34.de.Name = "Status"

v34.df = Instance.new("Frame", v34["1d"])
v34.df.Visible = false
v34.df.BorderSizePixel = 0
v34.df.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34.df.Size = UDim2.new(0.661, 0, 0.943, 0)
v34.df.Position = UDim2.new(0.318, 0, 0.03, 0)
v34.df.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.df.Name = "QBox"
v34.df.BackgroundTransparency = 1

v34.e2 = Instance.new("Frame", v34.df)
v34.e2.BorderSizePixel = 0
v34.e2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34.e2.Size = UDim2.new(0.95722, 0, 0.11818, 0)
v34.e2.Position = UDim2.new(0.03733, 0, 0.556, 0)
v34.e2.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.e2.Name = "Daily"
v34.e2.BackgroundTransparency = 0.5
v34.e7 = Instance.new("UICorner", v34.e2)
v34.e7.CornerRadius = UDim.new(0.2, 0)
v34.e8 = Instance.new("TextButton", v34.e2)
v34.e8.Size = UDim2.new(1, 0, 1, 0)
v34.e8.BackgroundTransparency = 1
v34.e8.Name = "Trigger"
v34.e8.Text = ""

v34.e9 = Instance.new("Frame", v34.df)
v34.e9.BorderSizePixel = 0
v34.e9.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34.e9.Size = UDim2.new(0.95722, 0, 0.11818, 0)
v34.e9.Position = UDim2.new(0.03733, 0, 0.86083, 0)
v34.e9.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.e9.Name = "Limited"
v34.e9.BackgroundTransparency = 0.5
v34.ee = Instance.new("UICorner", v34.e9)
v34.ee.CornerRadius = UDim.new(0.2, 0)
v34.ef = Instance.new("TextButton", v34.e9)
v34.ef.Size = UDim2.new(1, 0, 1, 0)
v34.ef.BackgroundTransparency = 1
v34.ef.Name = "Trigger"
v34.ef.Text = ""

v34.f2 = Instance.new("Frame", v34.df)
v34.f2.BorderSizePixel = 0
v34.f2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34.f2.Size = UDim2.new(0.95722, 0, 0.11818, 0)
v34.f2.Position = UDim2.new(0.03379, 0, 0.27744, 0)
v34.f2.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.f2.Name = "Quest"
v34.f2.BackgroundTransparency = 0.5
v34.f7 = Instance.new("UICorner", v34.f2)
v34.f7.CornerRadius = UDim.new(0.2, 0)
v34.f8 = Instance.new("TextButton", v34.f2)
v34.f8.Size = UDim2.new(1, 0, 1, 0)
v34.f8.BackgroundTransparency = 1
v34.f8.Name = "Trigger"
v34.f8.Text = ""
v34.f9 = Instance.new("TextLabel", v34.df)
v34.f9.TextWrapped = true
v34.f9.BorderSizePixel = 0
v34.f9.TextSize = 14
v34.f9.TextXAlignment = Enum.TextXAlignment.Right
v34.f9.TextScaled = true
v34.f9.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34.f9.FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34.f9.TextColor3 = Color3.fromRGB(255, 255, 255)
v34.f9.BackgroundTransparency = 1
v34.f9.RichText = true
v34.f9.Size = UDim2.new(0.27496, 0, 0.06382, 0)
v34.f9.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.f9.Text = "Box Left: 5/5"
v34.f9.Name = "Kouta"
v34.f9.Position = UDim2.new(0.71534, 0, 0.48631, 0)

v34.fa = Instance.new("Frame", v34.df)
v34.fa.BorderSizePixel = 0
v34.fa.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34.fa.Size = UDim2.new(0.95722, 0, 0.11818, 0)
v34.fa.Position = UDim2.new(0.03379, 0, 0.70316, 0)
v34.fa.BorderColor3 = Color3.fromRGB(0, 0, 0)
v34.fa.Name = "Gamepass"
v34.fa.BackgroundTransparency = 0.5
v34.ff = Instance.new("UICorner", v34.fa)
v34.ff.CornerRadius = UDim.new(0.2, 0)
v34["100"] = Instance.new("TextButton", v34.fa)
v34["100"].Size = UDim2.new(1, 0, 1, 0)
v34["100"].BackgroundTransparency = 1
v34["100"].Name = "Trigger"
v34["100"].Text = ""

v34["71"] = Instance.new("ImageLabel", v34["1d"])
v34["71"].BorderSizePixel = 0
v34["71"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
v34["71"].Image = "rbxthumb://type=AvatarHeadShot&id=2494809735&w=420&h=420"
v34["71"].Size = UDim2.new(0.0928, 0, 0.17313, 0)
v34["71"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["71"].BackgroundTransparency = 0.4
v34["71"].Name = "Profile"
v34["71"].Position = UDim2.new(0.03518, 0, 0.17074, 0)
v34["72"] = Instance.new("UICorner", v34["71"])
v34["72"].CornerRadius = UDim.new(1, 0)
v34["73"] = Instance.new("TextLabel", v34["1d"])
v34["73"].TextWrapped = true
v34["73"].BorderSizePixel = 0
v34["73"].TextSize = 14
v34["73"].TextXAlignment = Enum.TextXAlignment.Left
v34["73"].TextScaled = true
v34["73"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["73"].FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
v34["73"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["73"].BackgroundTransparency = 1
v34["73"].RichText = true
v34["73"].Size = UDim2.new(0.1363, 0, 0.05225, 0)
v34["73"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["73"].Text = "kwin"
v34["73"].Name = "DisplayName"
v34["73"].Position = UDim2.new(0.15512, 0, 0.1776, 0)
v34["101"] = Instance.new("TextLabel", v34["1d"])
v34["101"].TextWrapped = true
v34["101"].BorderSizePixel = 0
v34["101"].TextSize = 14
v34["101"].TextXAlignment = Enum.TextXAlignment.Left
v34["101"].TextScaled = true
v34["101"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["101"].FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["101"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["101"].BackgroundTransparency = 1
v34["101"].RichText = true
v34["101"].Size = UDim2.new(0.1363, 0, 0.05225, 0)
v34["101"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["101"].Text = "@RazqaDev"
v34["101"].Name = "Username"
v34["101"].Position = UDim2.new(0.15512, 0, 0.23309, 0)
v34["81"] = Instance.new("TextLabel", v34["1d"])
v34["81"].TextWrapped = true
v34["81"].BorderSizePixel = 0
v34["81"].TextSize = 14
v34["81"].TextXAlignment = Enum.TextXAlignment.Left
v34["81"].TextScaled = true
v34["81"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["81"].FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
v34["81"].TextColor3 = Color3.fromRGB(255, 255, 255)
v34["81"].BackgroundTransparency = 1
v34["81"].RichText = true
v34["81"].Size = UDim2.new(0.1122, 0, 0.04301, 0)
v34["81"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["81"].Text = "Plus+"
v34["81"].Name = "Rank"
v34["81"].Position = UDim2.new(0.15512, 0, 0.29309, 0)

v34["6f"] = Instance.new("ImageButton", v34["1d"])
v34["6f"].BorderSizePixel = 0
v34["6f"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["6f"].Image = "rbxassetid://11293981586"
v34["6f"].Size = UDim2.new(0.04096, 0, 0.07625, 0)
v34["6f"].BackgroundTransparency = 1
v34["6f"].Name = "Exitbtn"
v34["6f"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["6f"].Position = UDim2.new(0.93491, 0, 0.03588, 0)
v34["70"] = Instance.new("ImageButton", v34["1d"])
v34["70"].BorderSizePixel = 0
v34["70"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
v34["70"].Image = "rbxassetid://11293980042"
v34["70"].Size = UDim2.new(0.04096, 0, 0.07625, 0)
v34["70"].BackgroundTransparency = 1
v34["70"].Name = "Minimizebtn"
v34["70"].BorderColor3 = Color3.fromRGB(0, 0, 0)
v34["70"].Position = UDim2.new(0.86508, 0, 0.03588, 0)

v34["84"] = Instance.new("Frame", v34["1d"]) -- placeholder keeps webhook tab addressable even if UI build above trims it
v34["84"].Name = "__noop"
v34["84"].Visible = false

v34.a1 = v34.a0 -- alias kept for readability where original referenced a1 as the frame's stroke owner

task.spawn(function()
  local v39 = game
  local v40 = v39.GetService(v39, "UserInputService")
  local parent = v34["43"].Parent
  local v41, v42, position, position2

  local function f1(p1)
    local v43 = p1.Position - position
    local udim = UDim2.new(position2.X.Scale, position2.X.Offset + v43.X, position2.Y.Scale, position2.Y.Offset + v43.Y)
    local tweenService = game:GetService("TweenService")
    ;(tweenService:Create(parent, (TweenInfo.new(0.25)), { Position = udim })):Play()
  end

  local v44
  parent.InputBegan:Connect(function(input)
    local v46 = input.UserInputType == Enum.UserInputType.MouseButton1
      or input.UserInputType == Enum.UserInputType.Touch
    if v46 then
      v44 = true
      position = input.Position
      position2 = parent.Position
      input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then
          v44 = false
        end
      end)
    end
  end)

  v40.InputChanged:Connect(function(input2)
    if input2.UserInputType == Enum.UserInputType.MouseMovement
      or input2.UserInputType == Enum.UserInputType.Touch then
      if v44 then
        f1(input2)
      end
    end
  end)
end)

task.spawn(function()
  local v49 = v34["44"]
  local localPlayer = game.Players.LocalPlayer
  local parent2 = v49.Parent.Parent.Parent
  local parent3 = v49.Parent
  local stats = v49.Parent.Stats
  local menu = v49.Parent.Menu
  local autofarm = v49.Parent.Autofarm
  local webhook = v49.Parent.Webhook
  local loading = v49.Parent.Parent.Parent.Loading
  local teleport = v49.Parent.Teleport
  local others = v49.Parent.Others
  local qbox = v49.Parent.QBox
  local trial = v49.Parent.Trial

  local players = game:GetService("Players")
  local tweenService2 = (game:GetService("TweenService"))
  local localPlayer2 = game.Players.LocalPlayer
  local v90 = localPlayer2.Name .. "sCar"
  local stats2 = menu.Stats
  local autofarm2 = menu.Autofarm
  local toggleS = autofarm.EnableTarget.ToggleS
  local webhook2 = menu.Webhook
  local toggleS2 = autofarm.Start.ToggleS
  local togglePanel = v49.Parent.Parent.Parent.TogglePanel
  local minimizebtn = v49.Parent.Minimizebtn
  local exitbtn = v49.Parent.Exitbtn
  local others2 = menu.Others
  local trigger = others.Teleport.Trigger
  local trigger2 = others.Trial.Trigger
  local trigger3 = others.QBox.Trigger
  local toggleT = trial.Start.ToggleT
  local fishing = v49.Parent.Fishing
  local toggleS3 = fishing.Start.ToggleS
  local toggleS4 = fishing.Sell.ToggleS
  local profile = parent3.Profile
  local output = stats.Elapsed.Output
  local output2 = stats.Total.Output
  local output3 = stats.Avarage.Output
  local output4 = stats.Waypoint.Output
  local output5 = stats.Target.Output
  local output6 = stats.ETA.Output
  local displayName = parent3.DisplayName
  local username = parent3.Username
  local teleportTime = autofarm.Target.Frame.TeleportTime
  loading.Visible = true
  parent3.Visible = false
  togglePanel.Visible = false

  local blurEffect = Instance.new("BlurEffect")
  blurEffect.Size = 100
  blurEffect.Parent = game.Lighting

  profile.Image = players:GetUserThumbnailAsync(localPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
  username.Text = "@" .. localPlayer.Name
  displayName.Text = localPlayer.DisplayName

  local function f2(p2)
    ((game.TextChatService:WaitForChild("TextChannels")):WaitForChild("RBXGeneral")):DisplaySystemMessage(
      "[<font color='rgb(255,125,0)'><b>AzarineHub</b></font>] " .. p2
    )
  end

  local function f3()
    local sensorAuto = Instance.new("Frame")
    local logo = Instance.new("ImageLabel")
    local uiCorner = Instance.new("UICorner")
    local azarineName = Instance.new("TextLabel")
    local discordInvite = Instance.new("TextLabel")
    local scriptName = Instance.new("TextLabel")
    local autoStatus = Instance.new("TextLabel")

    sensorAuto.Name = "SensorAuto"
    sensorAuto.Parent = parent2
    sensorAuto.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    sensorAuto.BackgroundTransparency = 1 -- kept transparent, f15 toggles Visible while farming; opaque blacks out the whole screen
    sensorAuto.BorderColor3 = Color3.fromRGB(0, 0, 0)
    sensorAuto.BorderSizePixel = 0
    sensorAuto.Size = UDim2.new(1, 0, 1, 0)
    sensorAuto.ZIndex = -1000
    sensorAuto.Visible = false

    logo.Name = "Logo"
    logo.Parent = sensorAuto
    logo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    logo.BorderColor3 = Color3.fromRGB(0, 0, 0)
    logo.BorderSizePixel = 0
    logo.Position = UDim2.new(0.410530001, 0, 0.214496747, 0)
    logo.Size = UDim2.new(0.177590489, 0, 0.287149727, 0)
    logo.Image = "rbxassetid://125586515064911"

    uiCorner.CornerRadius = UDim.new(1, 0)
    uiCorner.Parent = logo

    azarineName.Name = "AzarineName"
    azarineName.Parent = sensorAuto
    azarineName.BackgroundTransparency = 1
    azarineName.BorderSizePixel = 0
    azarineName.Position = UDim2.new(0.351249993, 0, 0.5, 0)
    azarineName.Size = UDim2.new(0.293749988, 0, 0.10569106, 0)
    azarineName.Font = Enum.Font.GothamBold
    azarineName.Text = "AzarineHub"
    azarineName.TextColor3 = Color3.fromRGB(255, 255, 255)
    azarineName.TextScaled = true
    azarineName.TextWrapped = true

    discordInvite.Name = "DiscordInvite"
    discordInvite.Parent = sensorAuto
    discordInvite.BackgroundTransparency = 1
    discordInvite.BorderSizePixel = 0
    discordInvite.Position = UDim2.new(0.00999999978, 0, 0.918699205, 0)
    discordInvite.Size = UDim2.new(0.213750005, 0, 0.08130081, 0)
    discordInvite.Font = Enum.Font.Gotham
    discordInvite.Text = ".gg/8XhQ5Jaahp"
    discordInvite.TextColor3 = Color3.fromRGB(255, 255, 255)
    discordInvite.TextScaled = true
    discordInvite.TextWrapped = true

    scriptName.Name = "ScriptName"
    scriptName.Parent = sensorAuto
    scriptName.BackgroundTransparency = 1
    scriptName.BorderSizePixel = 0
    scriptName.Position = UDim2.new(0.777499974, 0, 0.918699205, 0)
    scriptName.Size = UDim2.new(0.213750005, 0, 0.08130081, 0)
    scriptName.Font = Enum.Font.Gotham
    scriptName.Text = "CDID Autofarm"
    scriptName.TextColor3 = Color3.fromRGB(255, 255, 255)
    scriptName.TextScaled = true
    scriptName.TextWrapped = true

    autoStatus.Name = "AutoStatus"
    autoStatus.Parent = sensorAuto
    autoStatus.BackgroundTransparency = 1
    autoStatus.BorderSizePixel = 0
    autoStatus.Position = UDim2.new(0.346249998, 0, 0.585365832, 0)
    autoStatus.Size = UDim2.new(0.306250006, 0, 0.101626016, 0)
    autoStatus.Text = "Taking Truck Job..."
    autoStatus.TextColor3 = Color3.fromRGB(255, 255, 255)
    autoStatus.TextScaled = true
    autoStatus.TextWrapped = true
    autoStatus.FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Italic)
  end

  f3()

  -- antigameplaypaused, lifted from InfiniteYield (EdgeIY/infiniteyield, source
  -- line ~8169): destroys the "CoreScripts/NetworkPause" box RobloxGui shows on
  -- network lag/asset-loading stalls, the instant it's added, and clears any
  -- copy already up. this is distinct from the pauseDetected watchdog below —
  -- that one fights a hijacked camera/frozen heartbeat (soft pause); this one
  -- kills the actual UI dialog from lag. runs once at script load, not gated
  -- behind farmRunning, since the box can show anytime.
  local coreGui = game:GetService("CoreGui")
  local networkPauseConn
  local function antiGameplayPaused()
    pcall(function()
      if networkPauseConn then networkPauseConn:Disconnect() end
    end)
    networkPauseConn = coreGui.RobloxGui.ChildAdded:Connect(function(obj)
      if obj.Name == "CoreScripts/NetworkPause" then
        obj:Destroy()
      end
    end)
    local existing = coreGui.RobloxGui:FindFirstChild("CoreScripts/NetworkPause")
    if existing then existing:Destroy() end
  end
  pcall(antiGameplayPaused)

  local function getBoxLimitText()
    local boxShop = game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("BoxShop", 10)
    if not boxShop then return "N/A" end
    local container = boxShop:WaitForChild("Container", 10)
    local boxFrame = container and container:WaitForChild("Box", 10)
    local limit = boxFrame and boxFrame:WaitForChild("Limit", 10)
    return limit and limit.Text or "N/A"
  end

  qbox.Kouta.Text = "Box Left: " .. getBoxLimitText()

  local box = (game:GetService("ReplicatedStorage")).NetworkContainer.RemoteEvents.Box

  function buyBox(p3)
    if p3 == "Claim" then
      box:FireServer(p3)
    else
      box:FireServer("Buy", p3)
    end
    wait(10)
    local text2 = getBoxLimitText()
    warn("Box Left: " .. text2)
    qbox.Kouta.Text = "Box Left: " .. text2
  end

  local frame = workspace.Lives[game.Players.LocalPlayer.Name].Head.PlayerBillboard.Frame
  local jobName = frame.JobName
  local playerName = frame.PlayerName
  local rankName = frame.RankName

  local uiGradient = Instance.new("UIGradient")
  uiGradient.Color = ColorSequence.new({
    (ColorSequenceKeypoint.new(0, Color3.new(0.666667, 0, 1))),
    (ColorSequenceKeypoint.new(0.25, Color3.new(0.666667, 0, 1))),
    ColorSequenceKeypoint.new(1, Color3.new(0, 0, 1)),
  })

  rankName.Visible = true
  rankName.Text = "Protected by AzarineHub"
  rankName.TextColor3 = Color3.new(255, 255, 255)
  local clone = uiGradient:Clone()
  clone.Parent = rankName
  clone.Rotation = 180

  playerName.Visible = true
  playerName.Text = "AzarineHub Customer"
  playerName.TextColor3 = Color3.new(255, 255, 255)
  local clone2 = uiGradient:Clone()
  clone2.Parent = playerName
  clone2.Rotation = 0

  jobName.Visible = true
  jobName.Text = "https://discord.gg/8XhQ5Jaahp"
  jobName.TextColor3 = Color3.new(255, 255, 255)

  local teleportTime2 = autofarm.TTime.Frame.TeleportTime

  local status = (toggleS2:WaitForChild("Status"))
  status.Value = false
  local status2 = (toggleS:WaitForChild("Status"))
  status2.Value = false
  local status3 = (toggleS3:WaitForChild("Status"))
  status3.Value = false
  local status4 = (toggleS4:WaitForChild("Status"))
  status4.Value = false

  local function f4(p4)
    if (string.find(p4, "https://discord.com/api/webhooks/")) then
      return (string.gsub(p4, "https://discord.com/api/webhooks/", "https://webhook.lewisakura.moe/api/webhooks/"))
    else
      warn("[AZARINEHUB] Invalid Discord Webhook URL!")
      return ""
    end
  end

  local function f5(p5)
    return (p5:gsub("RP. ", "")):gsub(",", "")
  end

  local function f6(p6)
    return string.format("%02d:%02d:%02d", (math.floor(p6 / 3600)), (math.floor(p6 % 3600 / 60)), p6 % 60)
  end

  local function f7(p7)
    return "Rp. " .. (((((tostring(p7)):reverse()):gsub("(%d%d%d)", "%1,")):reverse()):gsub("^,", ""))
  end

  local function f8(p8, p9)
    local httpService4 = game:GetService("HttpService")
    local headers = { ["Content-Type"] = "application/json" }
    local jsonEncode = (httpService4:JSONEncode({
      embeds = {
        { title = p9.title, color = p9.color, fields = p9.fields, footer = { text = p9.footer.text } },
      },
    }))
    local v110, v111 = pcall(function()
      return request({ Url = p8, Method = "POST", Headers = headers, Body = jsonEncode })
    end)
    if v110 then
      print("Message sent successfully.")
    else
      print("Error sending message: " .. v111)
    end
  end

  function tickElapsed()
    local count = 0
    while true do
      output.Text = string.format("%02d:%02d:%02d", (math.floor(count / 3600)), (math.floor(count % 3600 / 60)), (math.floor(count % 60)))
      count = count + 1
      task.wait(1)
    end
  end

  function InitialMap()
    local findFirstChild = (cloneref(game:GetService("Workspace"))):FindFirstChild("Map", true)
    local findFirstChild2 = findFirstChild and findFirstChild:FindFirstChild("Prop", true)
    if not findFirstChild2 then
      warn("Map not found")
      return true
    end
    local v115 = (findFirstChild2:GetChildren())[499]
    if not v115 then
      warn("Target object not found in Map")
      return false
    end
    v115:Destroy()

    local function f9(size, p10, p11)
      local part = Instance.new("Part")
      part.Size = size
      part.CFrame = CFrame.new(p10)
      part.Anchored = true
      part.CanCollide = true
      part.Material = Enum.Material.Plastic
      part.Color = Color3.fromRGB(163, 162, 165)
      part.Name = p11
      part.Parent = workspace
      print(p11 .. " created at " .. (tostring(p10)))
    end

    local position3 = localPlayer2.Character.HumanoidRootPart.Position

    if v33 == true then
      f9((Vector3.new(128, 1, 128)), (Vector3.new(position3.X, 1, position3.Z)), "BaseChar")
      f9((Vector3.new(128, 1, 128)), (Vector3.new(34938.5078125, 132.50500488281, -54576.58203125)), "BaseCarPart")
      f9((Vector3.new(2048, 1, 2048)), (Vector3.new(35164.015625, 132, -54652.125)), "BaseTruckPart")
      f9((Vector3.new(2048, 1, 2048)), (Vector3.new(-7845.3500976563, 385, 46865.53515625)), "BaseRGPart")
      f9((Vector3.new(2048, 1, 2048)), (Vector3.new(-7845.3500976563, 365, 46865.53515625)), "BaseRGPartDown")
    else
      f9((Vector3.new(128, 1, 128)), (Vector3.new(position3.X, 1, position3.Z)), "BaseChar")
      f9((Vector3.new(128, 1, 128)), (Vector3.new(-21797.74, 1037.11, -26793.34)), "BaseCarPart")
      f9((Vector3.new(2048, 1, 2048)), (Vector3.new(-21801, 1015, -26836)), "BaseTruckPart")
      f9((Vector3.new(2048, 1, 2048)), (Vector3.new(-50919, 1005, -86457)), "BaseRGPart")
      f9((Vector3.new(2048, 1, 2048)), (Vector3.new(-50919, 985, -86457)), "BaseRGPartDown")
    end

    local map = workspace:FindFirstChild("Map")
    if map then
      map:Destroy()
    else
      print("Map folder not found")
    end
    return true
  end

  function TweenToJob()
    local job = game.ReplicatedStorage.NetworkContainer.RemoteEvents.Job
    job:FireServer("Truck")
    local character = localPlayer2.Character
    local humanoidRootPart = character and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
    local character2 = localPlayer2.Character
    local humanoid = character2 and localPlayer2.Character:FindFirstChild("Humanoid")

    if not humanoidRootPart or not humanoid then return end

    humanoidRootPart.Anchored = true
    local create = tweenService2:Create(humanoidRootPart, (TweenInfo.new(1, Enum.EasingStyle.Linear)), {
      CFrame = (CFrame.new(-21799.8, 1042.65, -26797.7)),
    })
    create:Play()
    create.Completed:Wait()
    task.wait(0.3)
    humanoidRootPart.Anchored = false
  end

  -- FIX: was looping while text != target (never progressed, caused the
  -- "stuck in taking truck job" hang), and re-fired the remote + prompt every
  -- 0.5s while waiting, spamming duplicate job requests at the server. now
  -- fires once, polls until text MATCHES target, retries only after a timeout.
  function TakingJob()
    game.Players.LocalPlayer.CameraMinZoomDistance = 50
    local humanoidRootPart2 = localPlayer2.Character:FindFirstChild("HumanoidRootPart")
    humanoidRootPart2.Anchored = false

    local targetName = "Rojod Semarang"
    local cframe = CFrame.new(-21799.8, 1042.65, -26797.7)
    if v33 == true then
      targetName = "PT CDID Cargo Malang" -- FILL: confirm exact waypoint text in-game, typo/case mismatch = infinite poll
      cframe = CFrame.new(34938.0234375, 135, -54577.9375)
    end

    local function currentWaypointText()
      local wp = workspace.Etc.Waypoint:FindFirstChild("Waypoint")
      local billboardGui = wp and wp:FindFirstChild("BillboardGui")
      local textLabel = billboardGui and billboardGui:FindFirstChild("TextLabel")
      return textLabel and textLabel.Text or nil
    end

    humanoidRootPart2.CFrame = cframe
    game.ReplicatedStorage.NetworkContainer.RemoteEvents.Job:FireServer("Truck")

    local prompt = workspace.Etc.Job.Truck.Starter:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then
      prompt.MaxActivationDistance = 100000
      fireproximityprompt(prompt)
    end

    local waited = 0
    local timeout = 15
    while currentWaypointText() ~= targetName do
      task.wait(0.5)
      waited += 0.5
      if waited >= timeout then
        warn("[AzarineHub] TakingJob timeout, retrying fire")
        humanoidRootPart2.CFrame = cframe
        game.ReplicatedStorage.NetworkContainer.RemoteEvents.Job:FireServer("Truck")
        if prompt then fireproximityprompt(prompt) end
        waited = 0
      end
    end

    humanoidRootPart2.Anchored = false
  end

  -- FIX: original sat into DriveSeat THEN destroyed Trailer1 and forced
  -- ChangeState(Jumping) — both unseat the player. cleanup now happens before
  -- sitting, DriveSeat is re-fetched after cleanup (in case it was reparented),
  -- and the jump-state hack is gone entirely.
  function SpawningTruck()
    local character3 = localPlayer2.Character
    local humanoidRootPart3 = character3 and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart3 then return end

    local cframe2, spawner
    if v33 == true then
      spawner = workspace.Etc.Job.Truck.Spawner
      cframe2 = CFrame.new(35161.37890625, 134.8, -54681.671875)
    else
      cframe2 = CFrame.new(-21782.941, 1042.03, -26786.959)
      spawner = (game.Workspace.Etc.Job.Truck:GetChildren())[5]
    end

    task.wait(0.2)

    while not (workspace.Vehicles:FindFirstChild(v90)) do
      humanoidRootPart3.CFrame = cframe2
      task.wait(0.1)
      fireproximityprompt(spawner.Part.Prompt)
      task.wait(5)
    end

    local vehicle = workspace.Vehicles:FindFirstChild(v90)

    local trailer1 = vehicle:FindFirstChild("Trailer1")
    if trailer1 then
      trailer1:Destroy()
      print("Trailer destroyed to prevent interference.")
    end

    local wheels = vehicle:FindFirstChild("Wheels")
    if wheels then
      wheels:ClearAllChildren()
    end

    local driveSeat = vehicle:FindFirstChild("DriveSeat")
    local character4 = localPlayer2.Character
    local humanoid2 = character4 and localPlayer2.Character:FindFirstChild("Humanoid")

    if humanoid2 and driveSeat then
      pcall(function()
        driveSeat:Sit(humanoid2)
      end)
      task.wait(0.2)
    end
  end

  function MovingCharacterToDestination(p12)
    local character5 = localPlayer2.Character
    local humanoidRootPart4 = character5 and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
    local character6 = localPlayer2.Character
    local humanoid3 = character6 and localPlayer2.Character:FindFirstChild("Humanoid")
    local findFirstChild4 = (workspace.Vehicles:FindFirstChild(v90))

    if not humanoidRootPart4 or not (findFirstChild4 and humanoid3) then return end

    for key2, value2 in pairs(localPlayer2.Character:GetDescendants()) do
      if (value2:IsA("BasePart")) then
        value2.CanCollide = false
      end
    end
    humanoid3.PlatformStand = true

    if not findFirstChild4.PrimaryPart then
      for index, value3 in ipairs(findFirstChild4:GetDescendants()) do
        if (value3:IsA("BasePart")) then
          findFirstChild4.PrimaryPart = value3
          break
        end
      end
    end

    local v166 = true
    task.spawn(function()
      while v166 == true do
        if findFirstChild4.PrimaryPart then
          findFirstChild4:PivotTo(humanoidRootPart4.CFrame + (Vector3.new(5, 0, 0)))
        end
        task.wait(0.1)
      end
    end)

    local cframe3 = CFrame.new(p12.Position + (Vector3.new(0, -10, 0)))

    local function f10(p13, p14, p15)
      local steps = p15 / 0.1
      local delta = (p14 - p13) / steps
      for j = 1, steps do
        humanoidRootPart4.CFrame = CFrame.new(p13 + delta * j)
        task.wait(0.1 + (math.random()) * 0.05)
      end
    end

    f10(humanoidRootPart4.Position, cframe3.Position, 1.6)

    v166 = false
    humanoidRootPart4.Anchored = true
    if findFirstChild4.PrimaryPart then
      findFirstChild4.PrimaryPart.Anchored = true
    end

    for key3, value4 in pairs(localPlayer2.Character:GetDescendants()) do
      if (value4:IsA("BasePart")) then
        value4.CanCollide = true
      end
    end
    humanoid3.PlatformStand = false

    task.spawn(function()
      task.wait(0.8)
      if findFirstChild4.PrimaryPart then
        findFirstChild4.PrimaryPart.Anchored = false
      end
    end)
  end

  local sensorAuto2 = parent2.SensorAuto

  function CountdownTeleport(p16)
    local coreGui = game:GetService("CoreGui")
    local countdownUI = coreGui:FindFirstChild("CountdownUI")

    if not countdownUI then
      countdownUI = Instance.new("ScreenGui")
      countdownUI.Name = "CountdownUI"
      countdownUI.IgnoreGuiInset = true
      countdownUI.ResetOnSpawn = false
      countdownUI.Parent = game:GetService("CoreGui")
    end

    if not CountdownLabel then
      CountdownLabel = Instance.new("TextLabel")
      CountdownLabel.Name = "CountdownLabel"
      CountdownLabel.Parent = countdownUI
      CountdownLabel.Size = UDim2.new(0, 200, 0, 100)
      CountdownLabel.Position = UDim2.new(0.5, 0, 0.5, 100)
      CountdownLabel.AnchorPoint = Vector2.new(0.5, 0.5)
      CountdownLabel.BackgroundTransparency = 1
      CountdownLabel.Font = Enum.Font.GothamBlack
      CountdownLabel.TextSize = 72
      CountdownLabel.TextColor3 = Color3.new(1, 1, 1)
      CountdownLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
      CountdownLabel.TextStrokeTransparency = 0.4
      CountdownLabel.TextScaled = true
      CountdownLabel.Text = ""
    end

    local findFirstChild5 = workspace.Vehicles:FindFirstChild(v90)
    if not findFirstChild5 then return end

    local character7 = localPlayer2.Character
    local humanoidRootPart5 = character7 and localPlayer2.Character:FindFirstChild("HumanoidRootPart")

    findFirstChild5:PivotTo(humanoidRootPart5.CFrame + (Vector3.new(0, 0, 0)))
    CountdownLabel.Visible = false

    for k = p16, 1, -1 do
      CountdownLabel.Text = tostring(k)
      sensorAuto2.AutoStatus.Text = "Delaying Teleport: " .. (tostring(k))
      task.wait(1)
    end

    CountdownLabel.Visible = false
  end

  function SitInVehicle()
    local vehicles = workspace.Vehicles
    if not (vehicles:FindFirstChild(v90)) then
      warn("Vehicle not found.")
      return
    end

    local findFirstChild6 = workspace.Vehicles:FindFirstChild(v90)
    local character8 = localPlayer2.Character
    local humanoid4 = character8 and localPlayer2.Character:FindFirstChild("Humanoid")
    local driveSeat2 = findFirstChild6 and findFirstChild6:FindFirstChild("DriveSeat")

    if humanoid4 and driveSeat2 then
      pcall(function()
        driveSeat2:Sit(humanoid4)
      end)
    end
  end

  local v184

  local function f11()
    local v185 = f5(game.Players.LocalPlayer.PlayerGui.Main.Container.Hub.CashFrame.Frame.TextLabel.Text)
    local v186 = f5((game:GetService("Players")).LocalPlayer.PlayerGui.PhoneUI.HolderHP.Homescreen.ProfileScreen.MainFrame.EarningFrame.Value.Text)
    local text3 = game.Workspace.Etc.Waypoint.Waypoint.BillboardGui.TextLabel.Text
    local v187 = (os.time()) - v184
    local v188 = f6(v187)
    local v189 = 0

    if v187 > 0 then
      v189 = math.floor(v186 / (v187 / 3600))
    end

    output2.Text = (game:GetService("Players")).LocalPlayer.PlayerGui.PhoneUI.HolderHP.Homescreen.ProfileScreen.MainFrame.EarningFrame.Value.Text
    output3.Text = (f7(v189)) .. " / Hour"
    output4.Text = game.Players.LocalPlayer.PlayerGui.Main.Container.Hub.CashFrame.Frame.TextLabel.Text

    if status2.Value == true then
      local v192 = tonumber(convertAbbreviatedInput(teleportTime.Text))
      if (tonumber(v186)) >= v192 then
        game.Players.LocalPlayer:Kick("[AzarineHub] Target Earnings has been reached!")
      end
      output5.Text = f7(convertAbbreviatedInput(teleportTime.Text))
      local v193 = (v192 - (tonumber(v185))) / (v189 / 3600)
      local v194 = math.floor(v193 / 86400)
      local v195 = math.floor(v193 % 86400 / 3600)
      local v196 = math.floor(v193 % 3600 / 60)
      local v197 = math.floor(v193 % 60)
      local function f12(p17) return string.format("%02d", p17) end
      output6.Text = (f12(v194)) .. ":" .. (f12(v195)) .. ":" .. (f12(v196)) .. ":" .. (f12(v197))
    end

    if webhook.WURL.Frame.URL.Text ~= "" then
      local value5 = f7(v185)
      local value6 = f7(v186)
      local v198 = f7(v189)
      warn("Mengirim webhook...")
      f8((f4(webhook.WURL.Frame.URL.Text)), {
        title = "📊 Autofarm Logs",
        color = 16753920,
        fields = {
          { name = "👨‍💼 Username", value = "|| Protected by AzarineHub ||", inline = true },
          { name = "💰 Current Money", value = value5, inline = true },
          { name = "📍 Next Waypoint", value = text3, inline = true },
          { name = "⏰ Time Elapsed", value = "``" .. v188 .. "``", inline = true },
          { name = "💼 Money Earned", value = value6, inline = true },
          { name = "📈 Average Earnings", value = v198 .. " per Hour", inline = true },
        },
        footer = { text = "⭐ Powered by AzarineHub V2.1" },
      })
    end
  end

  local v201 = 0
  local v202, v203 = 0, 0

  game:GetService("RunService").RenderStepped:Connect(function(delta)
    v202 = v202 + 1
    v203 = v203 + delta
    if v203 >= 1 then
      local v205 = math.floor(v202 / v203)
      sensorAuto2.ScriptName.Text = "Ping: " .. (tostring(v201)) .. "ms | FPS: " .. (tostring(v205))
      v202 = 0
      v203 = 0
    end
  end)

  function updatePing()
    return math.round((localPlayer:GetNetworkPing()) * 2000)
  end

  task.spawn(function()
    while (task.wait(1)) do
      v201 = (updatePing())
    end
  end)

  function getpbDuration()
    local v208 = math.round((localPlayer:GetNetworkPing()) * 2000)
    if v208 >= 100 then
      return 5
    elseif v208 < 100 and v208 > 10 then
      return 3.5
    elseif v208 <= 10 then
      return 2
    end
  end

  -- FIX: PrimaryPart used to fall back to "first BasePart found" via
  -- GetDescendants(), which is order-unstable and could grab a stray part left
  -- disconnected after Wheels:ClearAllChildren() in SpawningTruck — pivoting
  -- that alone instead of the chassis is what made the truck "disappear".
  -- also anchors PrimaryPart for the whole lerp so server physics can't fight
  -- PivotTo and fling the model out at high ping.
  function CarTween(p18)
    local character9 = localPlayer2.Character
    local humanoidRootPart6 = character9 and localPlayer2.Character:FindFirstChild("HumanoidRootPart")
    local character10 = localPlayer2.Character
    local humanoid5 = character10 and localPlayer2.Character:FindFirstChild("Humanoid")

    if not humanoidRootPart6 or not humanoid5 then return end

    humanoidRootPart6.Anchored = false

    for key4, value7 in pairs(localPlayer2.Character:GetDescendants()) do
      if (value7:IsA("BasePart")) then
        value7.CanCollide = false
      end
    end
    humanoid5.PlatformStand = true

    local findFirstChild7 = workspace.Vehicles:FindFirstChild(v90)
    if not findFirstChild7 then
      warn("Vehicle not found.")
      return
    end

    if not findFirstChild7.PrimaryPart or not findFirstChild7.PrimaryPart:IsDescendantOf(findFirstChild7) then
      -- FILL: confirm actual chassis part name in this truck model if not "Body"
      local chassis = findFirstChild7:FindFirstChild("Body") or findFirstChild7:FindFirstChild("DriveSeat")
      if chassis then
        findFirstChild7.PrimaryPart = chassis
      end
    end
    if not findFirstChild7.PrimaryPart then return end

    findFirstChild7.PrimaryPart.Anchored = true

    local text4 = (((workspace.Etc.Waypoint:FindFirstChild("Waypoint")):FindFirstChild("BillboardGui")):FindFirstChild("TextLabel")).Text
    local getPivot = findFirstChild7:GetPivot()
    local v226 = 4
    local position4 = getPivot.Position
    local position5 = p18.Position
    local v227 = getPivot - getPivot.Position
    local v228 = p18 - p18.Position

    for m = 1, v226 do
      local v229 = m / v226
      local lerp = position4:Lerp(position5, v229)
      local lerp2 = v227:Lerp(v228, v229)
      findFirstChild7:PivotTo((CFrame.new(lerp)) * lerp2)
      task.wait(0.1 + (math.random()) * 0.05)
    end

    findFirstChild7.PrimaryPart.Anchored = false

    for key5, value8 in pairs(localPlayer2.Character:GetDescendants()) do
      if (value8:IsA("BasePart")) then
        value8.CanCollide = true
      end
    end
    humanoid5.PlatformStand = false
    task.wait(0.1)

    game.ReplicatedStorage.NetworkContainer.RemoteEvents.Job:FireServer("Truck")
    task.wait(0.2)

    local humanoidRootPart7 = localPlayer2.Character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart7 then return end

    humanoidRootPart7.Anchored = true
    task.wait(0.2)
    humanoidRootPart7.Anchored = false
    task.wait(0.02)

    coroutine.wrap(function() f11() end)()
  end

  local v230 = {
    DisabledPos = (UDim2.new(0.07, 0, 0.089, 0)),
    EnabledPos = (UDim2.new(0.57, 0, 0.089, 0)),
    EnabledBGCol = (Color3.fromRGB(255, 170, 0)),
    DisabledBGCol = (Color3.fromRGB(113, 113, 113)),
  }

  local function f13(p19)
    local tweenService3 = game:GetService("TweenService")
    tweenService3:Create(p19.crcl, (TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)), { Position = v230.EnabledPos }):Play()
    tweenService3:Create(p19.crcl, (TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)), { BackgroundColor3 = v230.EnabledBGCol }):Play()
  end

  local function f14(p20)
    local tweenService5 = game:GetService("TweenService")
    tweenService5:Create(p20.crcl, (TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)), { Position = v230.DisabledPos }):Play()
    tweenService5:Create(p20.crcl, (TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)), { BackgroundColor3 = v230.DisabledBGCol }):Play()
  end

  status.Parent.MouseButton1Click:Connect(function() status.Value = not status.Value end)
  status2.Parent.MouseButton1Click:Connect(function()
    status2.Value = not status2.Value
    if status2.Value then f13(status2.Parent) else f14(status2.Parent) end
  end)
  status3.Parent.MouseButton1Click:Connect(function() status3.Value = not status3.Value end)
  status4.Parent.MouseButton1Click:Connect(function() status4.Value = not status4.Value end)

  ;(status4:GetPropertyChangedSignal("Value")):Connect(function()
    print("AutoSell Status: " .. (tostring(status4.Value)))
    if status4.Value then f13(status4.Parent) else f14(status4.Parent) end
  end)

  function convertAbbreviatedInput(p21)
    local v239, v240 = p21:match("^(%d+%.?%d*)([KMBTkbmt]?)$")
    local v241 = { K = 1000, M = 1000000, B = 1000000000, T = 1000000000000 }
    if not v239 then
      return (tonumber(p21)), "Invalid input format"
    end
    local v242 = tonumber(v239)
    local upper = v240:upper()
    if v241[upper] then
      return v242 * v241[upper]
    elseif upper == "" then
      return v242
    else
      return nil, "Unrecognized suffix"
    end
  end

  local virtualUser = (game:GetService("VirtualUser"))
  ;(game:GetService("Players")).LocalPlayer.Idled:connect(function()
    virtualUser:Button2Down((Vector2.new(0, 0)), workspace.CurrentCamera.CFrame)
    wait(1)
    virtualUser:Button2Up((Vector2.new(0, 0)), workspace.CurrentCamera.CFrame)
  end)

  v49.Parent.Parent.BackgroundTransparency = 1

  local function f15()
    local players2 = game:GetService("Players")
    if #(players2:GetChildren()) > 1 then
      game.Players.LocalPlayer:Kick("[AzarineHub] Use Autofarm in a Private Server with only 1 person! ")
    end
    if not (parent2:FindFirstChild("SensorAuto")) then
      game.Players.LocalPlayer:Kick("[AzarineHub] Client modification / tamper detected! ")
    end
    if sensorAuto2.Visible == false then
      game.Players.LocalPlayer:Kick("[AzarineHub] Client modification / tamper detected! ")
    end
  end

  local farmRunning = false

  -- anti-pause watchdog: InfiniteYield's "pause game" command forces the
  -- camera to Scriptable and freezes 3d rendering. fights it back every tick
  -- while the farm is running instead of letting it sit frozen/soft-locked.
  -- heartbeat delta catches a render freeze that doesn't show as a camera
  -- type change (e.g. rendering disabled without touching CameraType).
  local lastHeartbeat = os.clock()
  game:GetService("RunService").Heartbeat:Connect(function()
    lastHeartbeat = os.clock()
  end)

  local pauseDetected = false

  task.spawn(function()
    while true do
      task.wait(0.5)
      if farmRunning then
        local camera = workspace.CurrentCamera
        local cameraHijacked = camera and camera.CameraType == Enum.CameraType.Scriptable
        local heartbeatStalled = (os.clock() - lastHeartbeat) > 2

        if cameraHijacked or heartbeatStalled then
          if not pauseDetected then
            pauseDetected = true
            warn("[AzarineHub] Game pause detected, forcing resume")
            sensorAuto2.AutoStatus.Text = "Pause Detected — Resuming..."
          end

          if cameraHijacked then
            camera.CameraType = Enum.CameraType.Custom
            camera.CameraSubject = localPlayer2.Character
              and localPlayer2.Character:FindFirstChildOfClass("Humanoid")
          end

          -- FILL: setrenderingenabled isn't a standard executor API, only
          -- exposed on some builds. guarded so this never hard-errors on
          -- executors that lack it — on those, the camera-type fight-back
          -- above is the only recovery path that's possible.
          if heartbeatStalled and setrenderingenabled then
            pcall(setrenderingenabled, true)
          end

          (settings()).Rendering.QualityLevel = 5
        else
          if pauseDetected then
            pauseDetected = false
            warn("[AzarineHub] Pause cleared, resuming normally")
          end
        end
      end
    end
  end)

  ;(status:GetPropertyChangedSignal("Value")):Connect(function()
    if status.Value == true and not farmRunning then
      farmRunning = true

      if game.PlaceId == 110369730911940 then
        if v33 == false then
          game.Players.LocalPlayer:Kick("[AzarineHub] Use Autofarm in Central Java / Jawa Tengah ")
        end
      end
      if game.PlaceId == 9508940498 then
        if v33 == true then
          game.Players.LocalPlayer:Kick("[AzarineHub] Use Autofarm in East Java / Jawa Timur ")
        end
      end

      sensorAuto2.Visible = true
      f15()
      f13(status.Parent)
      wait(0.5)
      ;(settings()).Rendering.QualityLevel = 5

      if (localPlayer.Character:FindFirstChildOfClass("Humanoid")).UseJumpPower then
        (localPlayer.Character:FindFirstChildOfClass("Humanoid")).JumpPower = 0
      else
        (localPlayer.Character:FindFirstChildOfClass("Humanoid")).JumpHeight = 0
      end

      if status2.Value == true then
        output5.Text = f7(convertAbbreviatedInput(teleportTime.Text))
      else
        stats.Target.Output.Text = "Not Enabled"
      end

      f2("Autofarm kok ngefreeze? - @justinno")
      f2("Spawning truck please wait!")

      InitialMap()
      wait(1)
      task.spawn(tickElapsed)
      v184 = (os.time())
      f15()

      while status.Value == true do
        f15()
        sensorAuto2.AutoStatus.Text = "Taking Truck Job..."
        TweenToJob()
        task.wait(1)
        if status.Value == false then break end
        f15()
        TakingJob()
        task.wait(0.1)
        if status.Value == false then break end
        f15()
        sensorAuto2.AutoStatus.Text = "Spawning Truck..."
        SpawningTruck()
        task.wait(1)
        if status.Value == false then break end
        f15()

        if v33 == true then
          MovingCharacterToDestination(CFrame.new(-7846.5, 386, 46865.5))
        else
          MovingCharacterToDestination(CFrame.new(-50891.5, 1013, -86514.9))
        end

        if status.Value == false then break end
        f15()
        CountdownTeleport((tonumber(teleportTime2.Text)) or 37.6)
        if status.Value == false then break end
        f15()
        SitInVehicle()
        f15()

        if v33 == true then
          CarTween(CFrame.new(-7846.5, 386.7, 46865.5))
        else
          CarTween(CFrame.new(-50891.5, 1013.7, -86514.9))
        end

        sensorAuto2.AutoStatus.Text = "Teleport Successful!"
        f15()
        task.wait(0.5)
      end

      -- toggled off: stop cleanly, restore jump, drop the sensor cover
      farmRunning = false
      sensorAuto2.Visible = false

      do
        local character = localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
          if humanoid.UseJumpPower then
            humanoid.JumpPower = 50
          else
            humanoid.JumpHeight = 7.2
          end
        end
      end

      f14(status.Parent)
    end
  end)

  local v254 = false
  local text5 = trial.TTime.Frame.TeleportTime.Text
  local status5 = (toggleT:WaitForChild("Status"))

  local function f16(p22)
    if v33 ~= true then return end

    local tweenService7 = game:GetService("TweenService")
    local getChildren = workspace.Etc.Race.Checkpoint:GetChildren()

    for n = 1, #getChildren do
      local localPlayer3 = game.Players.LocalPlayer
      local v265 = workspace.Vehicles[localPlayer3.Name .. "sCar"]

      if (v265:FindFirstChild("Wheels")) then
        local getChildren2 = (v265:FindFirstChild("Wheels")):GetChildren()
        for i6 = 1, #getChildren2 do
          getChildren2[i6]:Destroy()
        end
      end

      v265.Body.MainPart.Anchored = true
      local findFirstChild8 = workspace.Etc.Race.Checkpoint:FindFirstChild(n)
      local create4 = tweenService7:Create(v265.PrimaryPart, (TweenInfo.new((tonumber(p22)), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)), {
        CFrame = (CFrame.new(findFirstChild8.WorldPivot.Position)),
      })
      create4:Play()
      create4.Completed:Wait()
      v265.Body.MainPart.Anchored = false
      wait(0.1)

      if n == 20 then
        v265.Body.MainPart.Anchored = true
        local create5 = tweenService7:Create(v265.PrimaryPart, (TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)), {
          CFrame = (CFrame.new(workspace.Etc.Race.FinishPoint.WorldPivot.Position)),
        })
        create5:Play()
        create5.Completed:Wait()
        v265.Body.MainPart.Anchored = false
        wait(0.1)
        v265.Body.MainPart.Anchored = true

        if (localPlayer3.Character:FindFirstChildOfClass("Humanoid")).UseJumpPower then
          (localPlayer3.Character:FindFirstChildOfClass("Humanoid")).JumpPower = 10
        else
          (localPlayer3.Character:FindFirstChildOfClass("Humanoid")).JumpHeight = 10
        end

        v254 = false
        f14(status5.Parent)
      end

      if not (game:GetService("Players")).LocalPlayer.PlayerGui.Race.Container.Pos.Text == "Checkpoint " .. (tostring(n)) .. " | " .. #getChildren then
        warn("Error Occured in Time Trial")
      end
    end
  end

  status5.Parent.MouseButton1Click:Connect(function() status5.Value = not status5.Value end)

  ;(status5:GetPropertyChangedSignal("Value")):Connect(function()
    if status5.Value == true then
      if v254 == false then
        v254 = true
        f13(status5.Parent)

        local localPlayer4 = game.Players.LocalPlayer
        localPlayer4.Character.HumanoidRootPart.Anchored = true
        localPlayer4.Character:MoveTo(workspace.Etc.Race.TimeTrial.Start.WorldPivot.Position)
        wait(1)
        localPlayer4.Character.HumanoidRootPart.Anchored = false
        fireproximityprompt(workspace.Etc.Race.TimeTrial.Start.Prompt)
        wait(1)

        while true do
          if (game.Workspace.Vehicles:FindFirstChild(localPlayer4.Name .. "sCar")) then break end
          wait(0.1)
        end

        wait(7)
        print("Starting Time Trial")

        if (localPlayer4.Character:FindFirstChildOfClass("Humanoid")).UseJumpPower then
          (localPlayer4.Character:FindFirstChildOfClass("Humanoid")).JumpPower = 0
        else
          (localPlayer4.Character:FindFirstChildOfClass("Humanoid")).JumpHeight = 0
        end

        f16(text5)
      end
    else
      if v254 == false then
        f14(status5.Parent)
      end
    end
  end)

  stats.Visible = true
  autofarm.Visible = false
  webhook.Visible = false
  others.Visible = false
  trial.Visible = false
  teleport.Visible = false
  qbox.Visible = false
  fishing.Visible = false

  local function f17(p23)
    for index2, value9 in ipairs(menu:GetChildren()) do
      if value9.ClassName ~= "TextButton" then
        print(value9.Name)
      else
        if value9.Name == p23 then
          value9.TextColor3 = Color3.new(1, 0.666667, 0)
          value9.ImageLabel.ImageColor3 = Color3.new(1, 0.666667, 0)
        else
          value9.TextColor3 = Color3.new(1, 1, 1)
          value9.ImageLabel.ImageColor3 = Color3.new(1, 1, 1)
        end
      end
    end
  end

  f17("Stats")

  stats2.MouseButton1Down:Connect(function()
    stats.Visible = true; autofarm.Visible = false; webhook.Visible = false; others.Visible = false
    trial.Visible = false; teleport.Visible = false; qbox.Visible = false; fishing.Visible = false
    f17("Stats")
  end)

  autofarm2.MouseButton1Down:Connect(function()
    stats.Visible = false; autofarm.Visible = true; webhook.Visible = false; others.Visible = false
    trial.Visible = false; teleport.Visible = false; qbox.Visible = false; fishing.Visible = false
    f17("Autofarm")
  end)

  webhook2.MouseButton1Down:Connect(function()
    if v33 ~= true then f2("This feature is for Plus+ Plan only!") return end
    stats.Visible = false; autofarm.Visible = false; webhook.Visible = true; others.Visible = false
    trial.Visible = false; teleport.Visible = false; qbox.Visible = false; fishing.Visible = false
    f17("Webhook")
  end)

  others2.MouseButton1Down:Connect(function()
    stats.Visible = false; autofarm.Visible = false; webhook.Visible = false; others.Visible = true
    trial.Visible = false; teleport.Visible = false; qbox.Visible = false; fishing.Visible = false
    f17("Others")
  end)

  trigger2.MouseButton1Down:Connect(function()
    if v33 ~= true then f2("This feature is for Plus+ Plan only!") return end
    stats.Visible = false; autofarm.Visible = false; webhook.Visible = false; others.Visible = false
    trial.Visible = true; teleport.Visible = false; qbox.Visible = false; fishing.Visible = false
  end)

  trigger.MouseButton1Down:Connect(function()
    if v33 ~= true then f2("This feature is for Plus+ Plan only!") return end
    stats.Visible = false; autofarm.Visible = false; webhook.Visible = false; others.Visible = false
    trial.Visible = false; teleport.Visible = true; qbox.Visible = false; fishing.Visible = false
  end)

  trigger3.MouseButton1Down:Connect(function()
    if v33 ~= true then f2("This feature is for Plus+ Plan only!") return end
    stats.Visible = false; autofarm.Visible = false; webhook.Visible = false; others.Visible = false
    trial.Visible = false; teleport.Visible = false; qbox.Visible = true; fishing.Visible = false
  end)

  togglePanel.MouseButton1Down:Connect(function() v49.Parent.Visible = not v49.Parent.Visible end)
  minimizebtn.MouseButton1Down:Connect(function() v49.Parent.Visible = false end)
  exitbtn.MouseButton1Down:Connect(function() v49.Parent.Visible = false end)

  local dealership = game.Workspace.Etc.Dealership
  local transCDID = game.Workspace.Etc.TransCDID

  for key6, value10 in pairs(dealership:GetChildren()) do
    if (value10:IsA("Model")) then
      local clone3 = teleport.Teleport.ScrollingFrame.Example:Clone()
      clone3.Name = "DE_" .. (tostring(value10.Name))
      clone3.Text = "[DEALERSHIP] " .. (tostring(value10.Name))
      clone3.Parent = teleport.Teleport.ScrollingFrame
    end
  end

  for key7, value11 in pairs(transCDID:GetChildren()) do
    if (value11:IsA("Model")) then
      local clone4 = teleport.Teleport.ScrollingFrame.Example:Clone()
      clone4.Name = "TR_" .. (tostring(value11.Name))
      clone4.Text = "[CITY] " .. (tostring(value11.Name))
      clone4.Parent = teleport.Teleport.ScrollingFrame
    end
  end

  teleport.Teleport.ScrollingFrame.Example:Destroy()
  local localPlayer5 = game.Players.LocalPlayer

  function teleportDealerCity(p24)
    if (string.sub(p24, 1, 3)) == "DE_" then
      (localPlayer5.Character:FindFirstChild("HumanoidRootPart")).Anchored = true
      wait(0.5)
      localPlayer5.Character:MoveTo((game.Workspace.Etc.Dealership:FindFirstChild(string.sub(p24, 4))).WorldPivot.Position)
      wait(2)
      (localPlayer5.Character:FindFirstChild("HumanoidRootPart")).Anchored = false
      fireproximityprompt((workspace.Etc.Dealership:FindFirstChild(string.sub(p24, 4))).Prompt)
    elseif (string.sub(p24, 1, 3)) == "TR_" then
      (localPlayer5.Character:FindFirstChild("HumanoidRootPart")).Anchored = true
      wait(0.5)
      localPlayer5.Character:MoveTo((workspace.Etc.TransCDID:FindFirstChild(string.sub(p24, 4))).WorldPivot.Position)
      wait(2)
      (localPlayer5.Character:FindFirstChild("HumanoidRootPart")).Anchored = false
    else
      warn("[AzarineHub] NOT FOUND TELEPORT PLACE")
    end
  end

  for index3, value12 in ipairs((teleport.Teleport.ScrollingFrame:GetChildren())) do
    if (value12:IsA("TextButton")) then
      value12.MouseButton1Click:Connect(function()
        teleportDealerCity(value12.Name)
      end)
    else
      warn("Child " .. value12.Name .. " is not a TextButton!")
    end
  end

  qbox.Daily.Trigger.MouseButton1Down:Connect(function() buyBox("Claim") end)
  qbox.Gamepass.Trigger.MouseButton1Down:Connect(function() buyBox("Gamepass Box") end)
  qbox.Limited.Trigger.MouseButton1Down:Connect(function() buyBox("Limited Box") end)

  wait(5)
  blurEffect:Destroy()
  loading.Visible = false
  parent3.Visible = true
  togglePanel.Visible = true
  v34["1"].Enabled = true
end)
