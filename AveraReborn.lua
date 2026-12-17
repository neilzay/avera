--[[
Avera CDID - Truck Job rebuild
Rayfield Gen2 stable loader
Rebuilt from the supplied deobfuscated source.

Notes:
- Region is detected from the game's PlaceId (Central Java / East Java).
- Original job names, pickup/spawner positions, and destination positions are retained.
- Target Money is treated as a target for session earnings; reaching it cleanly stops the loop.
- Webhook sends only gameplay statistics; no HWID, fingerprint, or account secrets.
- This is an executor-side script and depends on the runtime exposing fireproximityprompt
  and an HTTP request function for Discord webhooks.
]]

if _G.AveraRebornRunning then
    warn("[Avera Reborn] already running")
    return
end
_G.AveraRebornRunning = true

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local startedAt = 0
local sessionStartEarnings = 0
local farmEnabled = false
local farmBusy = false
local lastWebhookAt = 0
local webhookInterval = 300
local cooldownDuration = 40
local targetMoney = 0
local webhookUrl = ""
local selectedRegion = nil
local statusText = "Idle"
local lastError = nil
local cooldownGui, cooldownFrame, cooldownLabel

local PLACE_CENTRAL_JAVA = 110369730911940
local PLACE_EAST_JAVA = 110369730911937

local FLIGHT_SPEED = 500
local FLIGHT_ALTITUDE = 340
local FLIGHT_CRUISE_RADIUS = 80

local REGIONS = {
    ["Jawa Tengah"] = {
        waypoint = "Rojod Semarang",
        pickup = CFrame.new(-21799.8, 1042.65, -26797.7),
        spawner = CFrame.new(-21782.941, 1042.03, -26786.959),
        destination = CFrame.new(-50891.5, 1013, -86514.9),
        truckDestination = CFrame.new(-50891.5, 1013.7, -86514.9),
    },
    ["Jawa Timur"] = {
        waypoint = "PT CDID Cargo Malang",
        pickup = CFrame.new(34938.0234375, 135, -54577.9375),
        spawner = CFrame.new(35161.37890625, 134.8, -54681.671875),
        destination = CFrame.new(-7846.5, 386, 46865.5),
        truckDestination = CFrame.new(-7846.5, 386.7, 46865.5),
    },
}

if game.PlaceId == PLACE_CENTRAL_JAVA then
    selectedRegion = "Jawa Tengah"
elseif game.PlaceId == PLACE_EAST_JAVA then
    selectedRegion = "Jawa Timur"
else
    warn("[Avera] PlaceId tidak dikenali: " .. tostring(game.PlaceId))
end


-- Original-style map/platform preparation. Keep workspace.Etc intact because
-- it contains the job prompts, vehicle spawner, and waypoint objects.
local function makePlatform(size, position, name)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = CFrame.new(position)
    part.Anchored = true
    part.CanCollide = true
    part.Material = Enum.Material.Plastic
    part.Color = Color3.fromRGB(163, 162, 165)
    part.Parent = workspace
    return part
end

local function prepareMap()
    local region = REGIONS[selectedRegion]
    if not region then return false end
    local old = workspace:FindFirstChild("AveraRebornPlatforms")
    if old then old:Destroy() end
    local folder = Instance.new("Folder")
    folder.Name = "AveraRebornPlatforms"
    folder.Parent = workspace

    local function add(size, pos, name)
        local part = makePlatform(size, pos, name)
        part.Parent = folder
    end

    if selectedRegion == "Jawa Timur" then
        add(Vector3.new(128, 1, 128), Vector3.new(34938.5078125, 132.50500488281, -54576.58203125), "BaseCarPart")
        add(Vector3.new(2048, 1, 2048), Vector3.new(35164.015625, 132, -54652.125), "BaseTruckPart")
        add(Vector3.new(2048, 1, 2048), Vector3.new(-7845.3500976563, 385, 46865.53515625), "BaseRGPart")
        add(Vector3.new(2048, 1, 2048), Vector3.new(-7845.3500976563, 365, 46865.53515625), "BaseRGPartDown")
    else
        add(Vector3.new(128, 1, 128), Vector3.new(-21797.74, 1037.11, -26793.34), "BaseCarPart")
        add(Vector3.new(2048, 1, 2048), Vector3.new(-21801, 1015, -26836), "BaseTruckPart")
        add(Vector3.new(2048, 1, 2048), Vector3.new(-50919, 1005, -86457), "BaseRGPart")
        add(Vector3.new(2048, 1, 2048), Vector3.new(-50919, 985, -86457), "BaseRGPartDown")
    end

    -- The source removes workspace.Map but leaves workspace.Etc untouched.
    local map = workspace:FindFirstChild("Map")
    if map then
        map:Destroy()
    end
    return true
end

local function parseAmount(value)
    if typeof(value) == "number" then return value end
    if not value then return 0 end

    -- Support Indonesian grouping (1.234.567), US grouping (1,234,567),
    -- and abbreviated values (1,5k / 1.5m).
    local s = tostring(value):lower():gsub("%s+", ""):gsub("rp", "")
    s = s:gsub("[^%d%.,kmb%-]", "")

    local multiplier = 1
    local suffix = s:sub(-1)
    if suffix == "k" then multiplier = 1e3; s = s:sub(1, -2)
    elseif suffix == "m" then multiplier = 1e6; s = s:sub(1, -2)
    elseif suffix == "b" then multiplier = 1e9; s = s:sub(1, -2) end

    local lastDot = s:match(".*()%.")
    local lastComma = s:match(".*(),")
    if lastDot and lastComma then
        -- The last punctuation is the decimal separator; the other is grouping.
        if lastComma > lastDot then
            s = s:gsub("%.", ""):gsub(",", ".")
        else
            s = s:gsub(",", "")
        end
    elseif lastComma then
        local decimals = #s - lastComma
        if multiplier ~= 1 and decimals <= 2 then
            s = s:gsub(",", ".")
        elseif decimals == 1 or decimals == 2 then
            s = s:gsub(",", ".")
        else
            s = s:gsub(",", "")
        end
    elseif lastDot then
        local decimals = #s - lastDot
        if decimals == 3 or s:find("%..*%.") then
            s = s:gsub("%.", "")
        end
    end

    return (tonumber(s) or 0) * multiplier
end

local function formatMoney(value)
    value = math.floor(tonumber(value) or 0)
    local s = tostring(value)
    local out = s
    while true do
        local changed
        out, changed = out:gsub("^(%-?%d+)(%d%d%d)", "%1.%2")
        if changed == 0 then break end
    end
    return "Rp " .. out
end

local function formatDuration(seconds)
    seconds = math.max(0, math.floor(seconds or 0))
    local d = math.floor(seconds / 86400)
    local h = math.floor(seconds % 86400 / 3600)
    local m = math.floor(seconds % 3600 / 60)
    local s = seconds % 60
    return string.format("%02d:%02d:%02d:%02d", d, h, m, s)
end

local function getPath(root, ...)
    local node = root
    for _, name in ipairs({...}) do
        if not node then return nil end
        node = node:FindFirstChild(name)
    end
    return node
end

local function readMoney()
    local cashLabel = getPath(LocalPlayer, "PlayerGui", "Main", "Container", "Hub", "CashFrame", "Frame", "TextLabel")
    return cashLabel and parseAmount(cashLabel.Text) or 0
end

local function readTotalEarnings()
    local earnings = getPath(LocalPlayer, "PlayerGui", "PhoneUI", "HolderHP", "Homescreen",
        "ProfileScreen", "MainFrame", "EarningFrame", "Value")
    return earnings and parseAmount(earnings.Text) or 0
end

local function readLiveWaypoint()
    local folder = getPath(workspace, "Etc", "Waypoint")
    if not folder then return nil end
    local waypoint = folder:FindFirstChild("Waypoint")
    local label = waypoint and getPath(waypoint, "BillboardGui", "TextLabel")
    if not label then
        -- Fallback: use the first child that carries a BillboardGui label.
        for _, child in ipairs(folder:GetChildren()) do
            local bb = child:FindFirstChild("BillboardGui")
            local textLabel = bb and bb:FindFirstChild("TextLabel")
            if textLabel then
                waypoint, label = child, textLabel
                break
            end
        end
    end
    if not waypoint or not label then return nil end

    local pos
    if waypoint:IsA("BasePart") then
        pos = waypoint.Position
    elseif waypoint:IsA("Model") then
        local ok, pivot = pcall(function() return waypoint:GetPivot().Position end)
        pos = ok and pivot or nil
    end
    return {
        instance = waypoint,
        text = label.Text,
        -- CDID waypoint parts sit 20 studs above the real ground point.
        groundPos = pos and (pos - Vector3.new(0, 20, 0)) or nil,
    }
end

local function readWaypoint()
    local wp = readLiveWaypoint()
    if wp and wp.text and wp.text ~= "" then return wp.text end
    return "Unknown"
end

local function getVehicle()
    local vehicles = workspace:FindFirstChild("Vehicles")
    if not vehicles then return nil end
    -- Match the source's vehicle lookup by local player's current vehicle name where available.
    local vehicleName = LocalPlayer.Name
    return vehicles:FindFirstChild(vehicleName .. "sCar")
end

local function getVehicleByPlayer()
    local vehicles = workspace:FindFirstChild("Vehicles")
    if not vehicles then return nil end
    -- CDID vehicle models are usually named after the owning player's username.
    return vehicles:FindFirstChild(LocalPlayer.Name .. "sCar")
end

local function requestFunction()
    if typeof(request) == "function" then return request end
    if typeof(http_request) == "function" then return http_request end
    if syn and typeof(syn.request) == "function" then return syn.request end
    return nil
end

local function sendWebhook()
    if webhookUrl == "" then return false, "Webhook URL belum diisi" end
    local req = requestFunction()
    if not req then return false, "Executor tidak menyediakan HTTP request" end

    local elapsed = startedAt > 0 and (os.time() - startedAt) or 0
    local money = readMoney()
    local earnings = readTotalEarnings()
    local perHour = elapsed > 0 and math.floor((earnings - sessionStartEarnings) / (elapsed / 3600)) or 0

    local payload = {
        embeds = {{
            title = "📊 Avera Reborn • Truck Job Statistics",
            color = 16753920,
            fields = {
                {name = "Region", value = selectedRegion or "Unknown", inline = true},
                {name = "Current Money", value = formatMoney(money), inline = true},
                {name = "Total Earnings", value = formatMoney(earnings), inline = true},
                {name = "Session Earnings", value = formatMoney(earnings - sessionStartEarnings), inline = true},
                {name = "Average / Hour", value = formatMoney(perHour) .. " / hour", inline = true},
                {name = "Elapsed", value = formatDuration(elapsed), inline = true},
                {name = "Next Waypoint", value = readWaypoint(), inline = false},
                {name = "Target Money", value = targetMoney > 0 and formatMoney(targetMoney) or "Disabled", inline = true},
            },
            footer = {text = "Avera • CDID Truck Job"},
            timestamp = DateTime.now():ToIsoDate(),
        }},
    }

    local ok, response = pcall(function()
        return req({
            Url = webhookUrl,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = HttpService:JSONEncode(payload),
        })
    end)
    if not ok then return false, tostring(response) end
    local code = response and (response.StatusCode or response.Status)
    if code and tonumber(code) and tonumber(code) >= 200 and tonumber(code) < 300 then
        return true, "Webhook terkirim"
    end
    if response and response.Success == true then return true, "Webhook terkirim" end
    return false, "HTTP " .. tostring(code or "unknown")
end


local function sendDebugWebhook()
    if webhookUrl == "" then return false, "Webhook URL belum diisi" end
    local req = requestFunction()
    if not req then return false, "Executor tidak menyediakan HTTP request" end

    local vehicle = getVehicleByPlayer()
    local character, root, humanoid = getCharacterParts()
    local seat = vehicle and vehicle:FindFirstChild("DriveSeat", true)
    -- Keep the snapshot lightweight: avoid scanning every descendant in Workspace.
    local platforms = workspace:FindFirstChild("AveraRebornPlatforms")
    local platformCount = platforms and #platforms:GetChildren() or 0

    local function positionOf(part)
        if not part then return "N/A" end
        local p = part.Position
        return string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z)
    end

    local fields = {
        {name = "Region", value = selectedRegion or "Unknown", inline = true},
        {name = "Autofarm Status", value = tostring(statusText or "Unknown"), inline = true},
        {name = "Truck Found", value = vehicle and "Yes" or "No", inline = true},
        {name = "Truck Position", value = positionOf(vehicle and vehicle.PrimaryPart or (vehicle and vehicle:FindFirstChildWhichIsA("BasePart", true))), inline = false},
        {name = "DriveSeat", value = seat and "Found" or "Missing", inline = true},
        {name = "Seat Occupant", value = seat and seat.Occupant and seat.Occupant.Parent and seat.Occupant.Parent.Name or "None", inline = true},
        {name = "Player Seated", value = humanoid and humanoid.SeatPart and "Yes" or "No", inline = true},
        {name = "Player Position", value = positionOf(root), inline = false},
        {name = "Platform Folder", value = platforms and ("Found (" .. platformCount .. " direct children)") or "Missing", inline = true},
        {name = "Waypoint", value = tostring(readWaypoint()), inline = true},
        {name = "Current Money", value = formatMoney(readMoney()), inline = true},
        {name = "Total Earnings", value = formatMoney(readTotalEarnings()), inline = true},
        {name = "Last Error", value = tostring(lastError or "None"):sub(1, 900), inline = false},
    }

    local payload = {
        embeds = {{
            title = "🛠️ Avera Reborn • Debug Snapshot",
            color = 15158332,
            fields = fields,
            footer = {text = "Avera • Manual debug report"},
            timestamp = DateTime.now():ToIsoDate(),
        }},
    }

    local ok, response = pcall(function()
        return req({
            Url = webhookUrl,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = HttpService:JSONEncode(payload),
        })
    end)
    if not ok then return false, tostring(response) end
    local code = response and (response.StatusCode or response.Status)
    if code and tonumber(code) and tonumber(code) >= 200 and tonumber(code) < 300 then
        return true, "Debug log terkirim"
    end
    if response and response.Success == true then return true, "Debug log terkirim" end
    return false, "HTTP " .. tostring(code or "unknown")
end

local function isRunning()
    return farmEnabled
end

local function waitCancelable(seconds)
    local finish = os.clock() + seconds
    while os.clock() < finish do
        if not isRunning() then return false end
        task.wait(math.min(0.1, finish - os.clock()))
    end
    return isRunning()
end

local function getCharacterParts()
    local character = LocalPlayer.Character
    if not character then return nil end
    return character, character:FindFirstChild("HumanoidRootPart"), character:FindFirstChildOfClass("Humanoid")
end

local function firePrompt(prompt)
    if not prompt then return false end
    prompt.MaxActivationDistance = 100000
    if typeof(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        return ok
    end
    return false
end

local function tweenRoot(targetCFrame, duration)
    local _, root = getCharacterParts()
    if not root then return false end

    local wasAnchored = root.Anchored
    local ok, state = pcall(function()
        root.Anchored = true
        local tween = TweenService:Create(
            root,
            TweenInfo.new(math.max(0.1, tonumber(duration) or 1), Enum.EasingStyle.Linear),
            {CFrame = targetCFrame}
        )
        tween:Play()
        return tween.Completed:Wait()
    end)

    if root.Parent then
        root.Anchored = wasAnchored
    end
    if not ok then
        lastError = tostring(state)
        return false
    end
    return state == Enum.PlaybackState.Completed and isRunning()
end

local function takeTruckJob(region)
    local _, root = getCharacterParts()
    if not root then return false end
    root.Anchored = false

    local waypointFolder = getPath(workspace, "Etc", "Waypoint")
    local waypoint = waypointFolder and waypointFolder:FindFirstChild("Waypoint")
    local label = waypoint and getPath(waypoint, "BillboardGui", "TextLabel")

    local attempts = 0
    while isRunning() and (not label or label.Text ~= region.waypoint) do
        attempts += 1
        if attempts > 30 then
            statusText = "Menunggu waypoint " .. region.waypoint
        else
            root.CFrame = region.pickup
            local remote = getPath(ReplicatedStorage, "NetworkContainer", "RemoteEvents", "Job")
            if remote then remote:FireServer("Truck") end
            local starter = getPath(workspace, "Etc", "Job", "Truck", "Starter")
            local prompt = starter and starter:FindFirstChildWhichIsA("ProximityPrompt", true)
            firePrompt(prompt)
        end
        if not waitCancelable(0.5) then return false end
        waypoint = waypointFolder and waypointFolder:FindFirstChild("Waypoint")
        label = waypoint and getPath(waypoint, "BillboardGui", "TextLabel")
    end
    return isRunning()
end

local function spawnTruck(region)
    local _, root, humanoid = getCharacterParts()
    if not root or not humanoid then return nil end

    local spawner = getPath(workspace, "Etc", "Job", "Truck")
    if not spawner then return nil end
    local promptPart
    if selectedRegion == "Jawa Timur" then
        local spawnFolder = spawner:FindFirstChild("Spawner")
        promptPart = spawnFolder and spawnFolder:FindFirstChild("Part")
    else
        local children = spawner:GetChildren()
        local spawnFolder = children[5]
        promptPart = spawnFolder and spawnFolder:FindFirstChild("Part")
    end
    local prompt = promptPart and promptPart:FindFirstChild("Prompt")

    local vehicles = workspace:FindFirstChild("Vehicles")
    if not vehicles then return nil end

    local vehicle = getVehicleByPlayer()
    local tries = 0
    while isRunning() and not vehicle do
        tries += 1
        root.CFrame = region.spawner
        if prompt then firePrompt(prompt) end
        if not waitCancelable(1) then return nil end
        vehicle = getVehicleByPlayer()
        if tries >= 20 then
            statusText = "Menunggu truck spawn..."
            tries = 0
        end
    end
    if not vehicle then return nil end

    -- Preserve the supplied source's truck-preparation behavior.
    local trailer = vehicle:FindFirstChild("Trailer1")
    if trailer then trailer:Destroy() end
    local wheels = vehicle:FindFirstChild("Wheels")
    if wheels then wheels:ClearAllChildren() end
    return vehicle
end

local function countdownTeleport(seconds)
    -- Cooldown is spent seated; do not reposition the truck at the start.
    local vehicle = getVehicleByPlayer()
    local character, root, humanoid = getCharacterParts()
    local seat = vehicle and vehicle:FindFirstChild("DriveSeat", true)
    if not vehicle or not character or not root or not humanoid or not seat then return false end
    if humanoid.SeatPart ~= seat and seat.Occupant ~= humanoid then
        statusText = "Cooldown dibatalkan: player belum duduk"
        if cooldownFrame then cooldownFrame.Visible = false end
        return false
    end
    for i = math.max(1, math.floor(seconds)), 1, -1 do
        if not isRunning() then return false end
        if humanoid.SeatPart ~= seat and seat.Occupant ~= humanoid then
            statusText = "Cooldown dibatalkan: player keluar dari kursi"
            if cooldownFrame then cooldownFrame.Visible = false end
            return false
        end
        statusText = "Cooldown: " .. i
        if cooldownFrame and cooldownLabel then
            cooldownFrame.Visible = true
            cooldownLabel.Text = "Cooldown  •  " .. tostring(i) .. "s"
        end
        task.wait(1)
    end
    if cooldownFrame then cooldownFrame.Visible = false end
    return isRunning()
end

local function exitDriveSeat()
    local _, root, humanoid = getCharacterParts()
    if not root or not humanoid then return false end
    humanoid.Sit = false
    humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    local deadline = os.clock() + 4
    repeat
        if not isRunning() then return false end
        if not humanoid.SeatPart then
            statusText = "Keluar dari DriveSeat"
            return true
        end
        task.wait(0.1)
    until os.clock() >= deadline
    statusText = "Gagal keluar dari DriveSeat"
    return false
end

local function sitInVehicle()
    local vehicle = getVehicleByPlayer()
    local character, root, humanoid = getCharacterParts()
    local seat = vehicle and vehicle:FindFirstChild("DriveSeat", true)
    if not vehicle or not character or not root or not humanoid or not seat then
        statusText = "DriveSeat tidak ditemukan"
        return false
    end
    if humanoid.SeatPart == seat or seat.Occupant == humanoid then
        statusText = "Driver seat terkonfirmasi"
        return true
    end

    -- Move close enough for the seat interaction, then require server-visible
    -- occupant state instead of assuming :Sit() succeeded.
    pcall(function()
        root.Anchored = false
        root.CFrame = seat.CFrame * CFrame.new(0, 2.5, 0)
        humanoid.PlatformStand = false
        humanoid.Sit = false
        seat:Sit(humanoid)
    end)

    local deadline = os.clock() + 6
    repeat
        if not isRunning() then return false end
        if humanoid.SeatPart == seat or seat.Occupant == humanoid then
            statusText = "Driver seat terkonfirmasi"
            return true
        end
        task.wait(0.15)
    until os.clock() >= deadline

    statusText = "Gagal masuk DriverSeat — delivery dibatalkan"
    return false
end

local function flyVehicleToTarget(truck, targetPos)
    local character, root, humanoid = getCharacterParts()
    if not character or not root or not humanoid or not truck or not truck.Parent then return false end
    if not targetPos then return false end

    local seat = truck:FindFirstChildWhichIsA("VehicleSeat", true)
    local main = truck.PrimaryPart or truck:FindFirstChild("MainPart", true)
        or truck:FindFirstChildWhichIsA("BasePart", true)
    if not seat or not main then
        lastError = "Truck tidak memiliki DriveSeat atau part utama"
        statusText = "Truck tidak lengkap - delivery dibatalkan"
        return false
    end
    if humanoid.SeatPart ~= seat and seat.Occupant ~= humanoid then
        statusText = "Player belum duduk - delivery dibatalkan"
        return false
    end

    -- Save truck state so a stopped or failed flight restores everything.
    local savedAnchored, savedCollision, savedThrust, savedGyro = {}, {}, {}, {}
    for _, d in ipairs(truck:GetDescendants()) do
        if d:IsA("BasePart") then
            savedAnchored[d] = d.Anchored
            savedCollision[d] = d.CanCollide
        elseif d:IsA("BodyThrust") then
            savedThrust[d] = d.Force
        elseif d:IsA("BodyGyro") then
            savedGyro[d] = d.MaxTorque
        end
    end

    local function inSeat()
        return humanoid.SeatPart == seat or seat.Occupant == humanoid
    end

    local function restoreState()
        for part, value in pairs(savedAnchored) do
            if part.Parent then part.Anchored = value end
        end
        for part, value in pairs(savedCollision) do
            if part.Parent then part.CanCollide = value end
        end
        for obj, value in pairs(savedThrust) do
            if obj.Parent then obj.Force = value end
        end
        for obj, value in pairs(savedGyro) do
            if obj.Parent then obj.MaxTorque = value end
        end
    end

    local function abort(reason)
        lastError = reason
        statusText = reason
        restoreState()
        return false
    end

    -- Neutralize A-Chassis forces, then anchor the main part.
    for obj in pairs(savedThrust) do obj.Force = Vector3.zero end
    for obj in pairs(savedGyro) do obj.MaxTorque = Vector3.zero end
    main.Anchored = true

    local startCF = truck:GetPivot()
    local curPos = startCF.Position
    local look = startCF.LookVector
    local currentYaw = math.atan2(-look.X, -look.Z)

    local cruiseY = math.max(curPos.Y, targetPos.Y) + FLIGHT_ALTITUDE
    local targetGroundPos = Vector3.new(targetPos.X, targetPos.Y + 2.5, targetPos.Z)

    -- Phase 1: vertical takeoff.
    statusText = "Terbang naik..."
    while isRunning() do
        if not truck.Parent or not main.Parent then return abort("Truck hilang saat terbang naik") end
        if not inSeat() then return abort("Player keluar dari DriveSeat") end
        if curPos.Y >= cruiseY then break end
        curPos = Vector3.new(curPos.X, math.min(cruiseY, curPos.Y + 10), curPos.Z)
        truck:PivotTo(CFrame.new(curPos) * CFrame.Angles(0, currentYaw, 0))
        task.wait(0.03)
    end
    if not isRunning() then return abort("Autofarm dihentikan") end

    -- Phase 2: horizontal cruise at cruiseY.
    statusText = "Terbang ke tujuan..."
    while isRunning() do
        if not truck.Parent or not main.Parent then return abort("Truck hilang saat terbang") end
        if not inSeat() then return abort("Player keluar dari DriveSeat") end
        local curHoriz = Vector3.new(curPos.X, 0, curPos.Z)
        local targetHoriz = Vector3.new(targetGroundPos.X, 0, targetGroundPos.Z)
        local horizDist = (targetHoriz - curHoriz).Magnitude
        if horizDist < FLIGHT_CRUISE_RADIUS then break end
        local horizDir = (targetHoriz - curHoriz).Unit
        local step = math.min(FLIGHT_SPEED * 0.033, horizDist)
        curPos = Vector3.new(curPos.X + horizDir.X * step, cruiseY, curPos.Z + horizDir.Z * step)
        local targetYaw = math.atan2(-horizDir.X, -horizDir.Z)
        local yawDiff = math.atan2(math.sin(targetYaw - currentYaw), math.cos(targetYaw - currentYaw))
        currentYaw = currentYaw + math.clamp(yawDiff, -0.08, 0.08)
        truck:PivotTo(CFrame.new(curPos) * CFrame.Angles(0, currentYaw, 0))
        task.wait(0.03)
    end
    if not isRunning() then return abort("Autofarm dihentikan") end

    -- Phase 3: descent. Parts are non-collidable only during the descent.
    statusText = "Menurun ke tujuan..."
    for part in pairs(savedCollision) do
        if part.Parent then part.CanCollide = false end
    end
    while isRunning() do
        if not truck.Parent or not main.Parent then return abort("Truck hilang saat mendarat") end
        if not inSeat() then return abort("Player keluar dari DriveSeat") end
        local diff = targetGroundPos - curPos
        local dist = diff.Magnitude
        if dist < 6 then break end
        local step = math.min(75 * 0.033, dist)
        curPos = curPos + diff.Unit * step
        truck:PivotTo(CFrame.new(curPos) * CFrame.Angles(0, currentYaw, 0))
        task.wait(0.03)
    end
    if not isRunning() then return abort("Autofarm dihentikan") end
    if not truck.Parent or not main.Parent then return abort("Truck hilang saat mendarat") end
    if not inSeat() then return abort("Player keluar dari DriveSeat") end

    curPos = targetGroundPos
    truck:PivotTo(CFrame.new(curPos) * CFrame.Angles(0, currentYaw, 0))
    task.wait(0.2)

    -- Restore collision BEFORE releasing the anchor so the truck cannot sink.
    for part, value in pairs(savedCollision) do
        if part.Parent then part.CanCollide = value end
    end
    main.Anchored = false
    local remote = getPath(ReplicatedStorage, "NetworkContainer", "RemoteEvents", "Job")
    if remote then remote:FireServer("Truck") end
    if not waitCancelable(2.5) then return abort("Autofarm dihentikan setelah mendarat") end
    restoreState()
    return isRunning()
end


-- Compact countdown widget placed near the Roblox minimap.
local function createCooldownWidget()
    local gui = Instance.new("ScreenGui")
    gui.Name = "AveraRebornCooldown"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Name = "Timer"
    frame.AnchorPoint = Vector2.new(1, 0)
    frame.Position = UDim2.new(1, -18, 0, 185)
    frame.Size = UDim2.fromOffset(142, 38)
    frame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
    frame.BackgroundTransparency = 0.15
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 13
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Text = "Cooldown"
    label.Parent = frame
    return gui, frame, label
end

cooldownGui, cooldownFrame, cooldownLabel = createCooldownWidget()

-- UI
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()
local Window = Rayfield:CreateWindow({
    name = "Avera Reborn • CDID",
    subtitle = "Truck Job • Rebuilt Flow",
    sidebarLayout = true,
    configuration = {autoSave = true, autoLoad = false, fileName = "AveraReborn"}, -- Do not restore Autofarm ON from old config
})

local FarmTab = Window:CreateTab({name = "Autofarm", icon = "truck"})
local StatsTab = Window:CreateTab({name = "Statistics", icon = "chart-no-axes-combined"})
local WebhookTab = Window:CreateTab({name = "Webhook", icon = "webhook"})

FarmTab:CreateText({name = "Region", text = selectedRegion or "PlaceId belum dikenali"})
FarmTab:CreateText({name = "Job", text = "Truck Job • Rojod Semarang / PT CDID Cargo Malang"})
FarmTab:CreateButton({
    name = "Unload Avera",
    callback = function()
        farmEnabled = false
        _G.AveraRebornRunning = false
        statusText = "Unloaded"

        -- Release character state in case unloading interrupts a movement phase.
        pcall(function()
            local character, root, humanoid = getCharacterParts()
            if root then root.Anchored = false end
            if humanoid then humanoid.PlatformStand = false end
            if character then
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end
            end
        end)

        if cooldownGui then cooldownGui:Destroy() end
        local platforms = workspace:FindFirstChild("AveraRebornPlatforms")
        if platforms then platforms:Destroy() end
        Window:Unload()
    end,
})

FarmTab:CreateSlider({
    name = "Truck Cooldown (seconds)",
    range = {30, 90},
    increment = 1,
    value = 40,
    callback = function(value)
        cooldownDuration = math.clamp(math.floor(tonumber(value) or 40), 30, 90)
    end,
})

FarmTab:CreateToggle({
    name = "Enable Truck Autofarm",
    -- Intentionally no persisted flag: every execution starts with Autofarm OFF.

    callback = function(value)
        if value and not selectedRegion then
            Window:Notify({title = "Region tidak didukung", content = "Script ini hanya mengenali PlaceId Jawa Tengah dan Jawa Timur."})
            return
        end
        farmEnabled = value
        if value and not farmBusy then
            task.spawn(function()
                farmBusy = true
                local region = REGIONS[selectedRegion]
                startedAt = os.time()
                sessionStartEarnings = readTotalEarnings()
                statusText = "Starting..."
                if not prepareMap() then
                    statusText = "Gagal menyiapkan map/platform"
                    farmEnabled = false
                    farmBusy = false
                    return
                end
                while isRunning() do
                    local ok, err = pcall(function()
                        statusText = "Taking Truck Job..."
                        if not tweenRoot(region.pickup, 1) then return end
                        if not takeTruckJob(region) then return end
                        if not waitCancelable(0.1) then return end

                        statusText = "Spawning Truck..."
                        local vehicle = spawnTruck(region)
                        if not vehicle or not isRunning() then return end

                        if not sitInVehicle() then return end
                        if not countdownTeleport(cooldownDuration) then return end

                        -- Use the live waypoint for both regions; fall back to the
                        -- region's fixed destination when no waypoint is readable.
                        local liveWaypoint = readLiveWaypoint()
                        local targetPos = (liveWaypoint and liveWaypoint.groundPos) or region.truckDestination.Position
                        local targetName = (liveWaypoint and liveWaypoint.text) or region.waypoint
                        local waypointBefore = readWaypoint()
                        local earningsBefore = readTotalEarnings()

                        statusText = "Terbang ke " .. tostring(targetName) .. "..."
                        if not flyVehicleToTarget(vehicle, targetPos) then return end

                        statusText = "Verifying delivery..."
                        local waypointChanged = false
                        local earningsIncreased = false
                        for _ = 1, 20 do
                            if not isRunning() then return end
                            task.wait(0.5)
                            local currentWaypoint = readWaypoint()
                            local currentEarnings = readTotalEarnings()
                            if currentWaypoint ~= "Unknown" and currentWaypoint ~= waypointBefore then
                                waypointChanged = true
                            end
                            if currentEarnings > earningsBefore then
                                earningsIncreased = true
                            end
                            if waypointChanged and earningsIncreased then break end
                        end
                        if waypointChanged and earningsIncreased then
                            statusText = "Delivery confirmed • earnings received"
                        elseif waypointChanged then
                            statusText = "Waypoint berubah, earnings belum bertambah"
                            warn("[Avera Reborn] Waypoint berubah tetapi earnings belum terkonfirmasi.")
                            if not waitCancelable(2) then return end
                        elseif earningsIncreased then
                            statusText = "Earnings bertambah, waypoint belum berubah"
                            warn("[Avera Reborn] Earnings bertambah tetapi waypoint belum berubah.")
                            if not waitCancelable(2) then return end
                        else
                            statusText = "Delivery belum terkonfirmasi"
                            warn("[Avera Reborn] Waypoint dan earnings belum menunjukkan delivery berhasil.")
                            if not waitCancelable(2) then return end
                        end
                        task.wait(0.5)
                    end)
                    if not ok then
                        lastError = tostring(err)
                        statusText = "Error: " .. tostring(err)
                        warn("[Avera] " .. tostring(err))
                        farmEnabled = false
                        break
                    end
                    if targetMoney > 0 then
                        local earned = readTotalEarnings() - sessionStartEarnings
                        if earned >= targetMoney then
                            farmEnabled = false
                            statusText = "Target Money reached — stopped"
                            Window:Notify({title = "Target reached", content = "Target earnings tercapai. Autofarm dihentikan."})
                            break
                        end
                    end
                    if not isRunning() then break end
                    -- A failed step can return from the pcall body without yielding.
                    -- Always yield before retrying to prevent a tight loop/freezing Roblox.
                    task.wait(1)
                end
                farmBusy = false
                statusText = statusText == "Target Money reached — stopped" and statusText or "Idle"
            end)
        end
    end,
})

StatsTab:CreateInput({
    name = "Target Money (session earnings)",
    placeholder = "Contoh: 10m",
    value = "0",
    callback = function(value)
        targetMoney = parseAmount(value)
    end,
})
StatsTab:CreateText({name = "Live Statistics", text = "Statistics diperbarui otomatis."})
local statsLabel = StatsTab:CreateText({name = "Current Money", text = "Loading..."})
local earningsLabel = StatsTab:CreateText({name = "Session Earnings", text = "Loading..."})
local averageLabel = StatsTab:CreateText({name = "Average Earnings / Hour", text = "Loading..."})
local elapsedLabel = StatsTab:CreateText({name = "Elapsed Time", text = "00:00:00:00"})
local waypointLabel = StatsTab:CreateText({name = "Next Waypoint", text = "Unknown"})
local targetLabel = StatsTab:CreateText({name = "Target Progress", text = "Disabled"})
local statusLabel = StatsTab:CreateText({name = "Autofarm Status", text = "Idle"})

WebhookTab:CreateInput({
    name = "Discord Webhook URL",
    placeholder = "https://discord.com/api/webhooks/...",
    value = "",
    callback = function(value) webhookUrl = tostring(value or "") end,
})
WebhookTab:CreateSlider({
    name = "Webhook Interval (seconds)",
    range = {60, 1800},
    increment = 30,
    value = 300,
    callback = function(value) webhookInterval = value end,
})
WebhookTab:CreateButton({
    name = "Send Test Webhook",
    callback = function()
        local ok, message = sendWebhook()
        Window:Notify({title = ok and "Webhook OK" or "Webhook failed", content = message})
    end,
})
WebhookTab:CreateButton({
    name = "Send Debug Log",
    callback = function()
        local ok, message = sendDebugWebhook()
        Window:Notify({title = ok and "Debug log sent" or "Debug log failed", content = message})
    end,
})
WebhookTab:CreateButton({
    name = "Send Statistics Now",
    callback = function()
        local ok, message = sendWebhook()
        Window:Notify({title = ok and "Sent" or "Failed", content = message})
    end,
})

task.spawn(function()
    while _G.AveraRebornRunning do
        local money = readMoney()
        local earnings = readTotalEarnings()
        local sessionEarnings = startedAt > 0 and (earnings - sessionStartEarnings) or 0
        local elapsed = startedAt > 0 and (os.time() - startedAt) or 0
        local average = elapsed > 0 and math.floor(sessionEarnings / (elapsed / 3600)) or 0
        local remaining = targetMoney - sessionEarnings

        pcall(function()
            statsLabel:Set(formatMoney(money))
            earningsLabel:Set(formatMoney(sessionEarnings))
            averageLabel:Set(formatMoney(average) .. " / hour")
            elapsedLabel:Set(formatDuration(elapsed))
            waypointLabel:Set(readWaypoint())
            statusLabel:Set(statusText)
            if targetMoney > 0 then
                local percent = math.clamp(sessionEarnings / targetMoney * 100, 0, 100)
                local eta = average > 0 and (remaining / (average / 3600)) or nil
                targetLabel:Set(string.format("%s / %s (%.1f%%) • ETA %s",
                    formatMoney(sessionEarnings), formatMoney(targetMoney), percent,
                    eta and formatDuration(eta) or "calculating"))
            else
                targetLabel:Set("Disabled")
            end
        end)

        if farmEnabled and webhookUrl ~= "" and os.clock() - lastWebhookAt >= webhookInterval then
            lastWebhookAt = os.clock()
            local ok, message = sendWebhook()
            if not ok then warn("[Avera Reborn Webhook] " .. tostring(message)) end
        end
        task.wait(1)
    end
end)

Window:Notify({
    title = "Avera loaded",
    content = selectedRegion and ("Region terdeteksi: " .. selectedRegion) or "PlaceId tidak dikenali; autofarm tidak dapat dijalankan.",
})
