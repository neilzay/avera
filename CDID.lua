local AZHUBDEBUG = true
local AZHUBDEBUG_PLAN = "PRIME"

local _debugActive = true
local _debugPlan = tostring(getgenv().AZHUBDEBUG_PLAN or AZHUBDEBUG_PLAN):upper()
AZHUBDEBUG = true

local Session = { Active = true, JobId = game.JobId, Threads = {}, Connections = {}, Cleanups = {}, FarmThreads = {}, FarmGeneration = 0, FarmAnchors = {} }
do
    local env = getgenv()
    local previous = env.ZentaraCDIDSession
    if previous and previous.Active and previous.JobId == game.JobId then
        warn("[ZentaraHub] CDID is already active. Use ZentaraCDIDSession:Destroy() before reloading.")
        return
    end
    if previous and type(previous.Destroy) == "function" then previous:Destroy() end
    env.ZentaraCDIDSession = Session
    env.AZ_LOADED = true
end

Session.RawTask = task
function Session:Connect(signal, callback)
    local connection = signal:Connect(function(...)
        if not self.Active then return end
        local thread = coroutine.running()
        self.Threads[thread] = true
        local result = table.pack(pcall(callback, ...))
        self.Threads[thread] = nil
        if not result[1] then warn("[Zentara CDID] Event error: " .. tostring(result[2])) end
    end)
    self.ConnectionSweep = (self.ConnectionSweep or 0) + 1
    if self.ConnectionSweep >= 64 then
        self.ConnectionSweep = 0
        for i = #self.Connections, 1, -1 do
            if not self.Connections[i].Connected then table.remove(self.Connections, i) end
        end
    end
    table.insert(self.Connections, connection)
    return connection
end

function Session:Schedule(kind, delaySeconds, callback, ...)
    local args = table.pack(...)
    local co = coroutine.create(function()
        if self.Active then
            local ok, err = pcall(callback, table.unpack(args, 1, args.n))
            if not ok then warn("[Zentara CDID] Task error: " .. tostring(err)) end
        end
        self.Threads[coroutine.running()] = nil
        self.FarmThreads[coroutine.running()] = nil
    end)
    self.Threads[co] = true
    if kind == "delay" then
        self.RawTask.delay(delaySeconds, co)
    elseif kind == "defer" then
        self.RawTask.defer(co)
    else
        self.RawTask.spawn(co)
    end
    return co
end

function Session:RestoreFarm()
    for part, anchored in pairs(self.FarmAnchors) do
        pcall(function() if part.Parent then part.Anchored = anchored end end)
    end
    table.clear(self.FarmAnchors)
    if self.JumpOriginal then
        local saved = self.JumpOriginal
        pcall(function()
            if saved.Humanoid.Parent then
                saved.Humanoid.JumpPower = saved.JumpPower
                saved.Humanoid.JumpHeight = saved.JumpHeight
            end
        end)
        self.JumpOriginal = nil
    end
end

function Session:StopFarm()
    self.LastFarmElapsed = self:Elapsed()
    self.FarmStartedClock = nil
    self.FarmGeneration = self.FarmGeneration + 1
    AutofarmEnabled = false
    Aturned = false
    watchdogRunning = false
    local current = coroutine.running()
    for thread in pairs(self.FarmThreads) do
        if thread ~= current then pcall(self.RawTask.cancel, thread) end
        self.Threads[thread] = nil
    end
    table.clear(self.FarmThreads)
    self:RestoreFarm()
end

function Session:SpawnFarm(callback)
    local co = self:Schedule("defer", nil, callback)
    self.FarmThreads[co] = true
    return co
end

function Session:IsFarmCurrent(id)
    return self.Active and self.FarmGeneration == id and AutofarmEnabled and Aturned
end

function Session:TrackProperty(instance, property, value)
    local original = instance[property]
    table.insert(self.Cleanups, function() instance[property] = original end)
    instance[property] = value
end

function Session:Destroy()
    if not self.Active then return end
    self.Active = false
    self:StopFarm()
    for _, connection in ipairs(self.Connections) do pcall(function() connection:Disconnect() end) end
    for _, cleanup in ipairs(self.Cleanups) do pcall(cleanup) end
    local current = coroutine.running()
    for thread in pairs(self.Threads) do
        if thread ~= current then pcall(self.RawTask.cancel, thread) end
    end
    table.clear(self.Threads)
    table.clear(self.Connections)
    if getgenv().ZentaraCDIDSession == self then getgenv().AZ_LOADED = false end
end

Session.Task = setmetatable({
    spawn = function(fn, ...) return Session:Schedule("spawn", nil, fn, ...) end,
    defer = function(fn, ...) return Session:Schedule("defer", nil, fn, ...) end,
    delay = function(seconds, fn, ...) return Session:Schedule("delay", seconds, fn, ...) end,
    cancel = function(thread)
        Session.Threads[thread] = nil
        Session.FarmThreads[thread] = nil
        return Session.RawTask.cancel(thread)
    end,
}, { __index = Session.RawTask })
local task = Session.Task
local function spawn(fn, ...) return task.spawn(fn, ...) end
function Session.ParseMoney(text)
    if type(text) == "number" then
        if text == text and math.abs(text) < math.huge then return text end
        return nil
    end
    if type(text) ~= "string" then return nil end
    local value = text:gsub("[Rr][Pp]%.?", ""):gsub("%s", "")
    if not value:match("^%-?[%d.,]+$") then return nil end
    if value:match("[.,]%d%d%d$") then
        value = value:gsub("[.,]", "")
    elseif value:find(",", 1, true) and value:find(".", 1, true) then
        if value:match(",%d%d?$") then
            value = value:gsub("%.", ""):gsub(",",
                ".")
        else
            value = value:gsub(",", "")
        end
    else
        value = value:gsub(",", ".")
    end
    local number = tonumber(value)
    if not number or number ~= number or math.abs(number) == math.huge then return nil end
    return number
end

function Session.ParseTarget(text)
    if type(text) ~= "string" then return nil, "Enter a positive target amount" end
    text = text:match("^%s*(.-)%s*$")
    local number, suffix = text:match("^(%d+%.?%d*)%s*([KkMmBbTt]?)$")
    local value = tonumber(number)
    if not value then return nil, "Use a number such as 500M or 1.5B" end
    local factors = { K = 1e3, M = 1e6, B = 1e9, T = 1e12 }
    value = value * (factors[(suffix or ""):upper()] or 1)
    if value <= 0 or value ~= value or value == math.huge then return nil, "Target must be positive and finite" end
    return value
end

function Session:Elapsed()
    if self.FarmStartedClock then return math.max(0, os.clock() - self.FarmStartedClock) end
    return self.LastFarmElapsed or 0
end

function Session.GetRequest()
    local candidates = {}
    local function add(fn) if type(fn) == "function" then table.insert(candidates, fn) end end
    add(request); add(http_request); add(syn and syn.request); add(http and http.request); add(fluxus and fluxus.request)
    local selected = candidates[1]
    if not selected then return nil end
    return function(options)
        if type(options) ~= "table" then error("HTTP options must be a table", 0) end
        local copied = table.clone(options)
        copied.Timeout = copied.Timeout or 20
        local response = selected(copied)
        if type(response) ~= "table" then error("HTTP transport returned no response", 0) end
        response.StatusCode = tonumber(response.StatusCode or response.status_code or response.Status)
        response.Body = response.Body or response.body or response.data
        return response
    end
end

function Session:WithBusy(name, callback)
    self.Busy = self.Busy or {}
    if self.Busy[name] then return false end
    self.Busy[name] = true
    local results = table.pack(pcall(callback))
    self.Busy[name] = nil
    if not results[1] then error(results[2], 0) end
    return table.unpack(results, 2, results.n)
end

function Session:WaitForFarm(farmId, predicate, timeout, interval)
    local deadline = os.clock() + math.max(0, timeout)
    repeat
        if not self:IsFarmCurrent(farmId) then return false end
        if predicate() then return true end
        local remaining = deadline - os.clock()
        if remaining <= 0 then return false end
        lastActivityTimestamp = os.time()
        self.Task.wait(math.min(interval or 0.05, remaining))
    until false
end

function Session:WaitFarmDeadline(farmId, deadline, onSecond)
    local lastSecond
    while self:IsFarmCurrent(farmId) do
        local left = deadline - os.clock()
        if left <= 0 then return true end
        local second = math.ceil(left)
        if second ~= lastSecond then
            lastSecond = second
            if onSecond then onSecond(second) end
        end
        lastActivityTimestamp = os.time()
        self.Task.wait(math.min(0.1, left))
    end
    return false
end

Session.Performance = { Completed = 0, Failed = 0, TotalSeconds = 0, Payout = 0 }
getgenv().ZentaraCDIDPerformance = Session.Performance
function Session:BeginCycle()
    local now = os.clock()
    self.CycleTiming = { Started = now, Marked = now, Stages = {} }
end

function Session:MarkCycle(name)
    local cycle = self.CycleTiming
    if not cycle then return end
    local now = os.clock()
    cycle.Stages[name] = (cycle.Stages[name] or 0) + now - cycle.Marked
    cycle.Marked = now
end

function Session:FinishCycle(payout)
    local cycle = self.CycleTiming
    if not cycle then return end
    self:MarkCycle("cleanup")
    local stats = self.Performance
    local duration = os.clock() - cycle.Started
    local paid = type(payout) == "number" and payout > 0
    if not paid and cycle.Countdown and cycle.Countdown.Overlap > 0 then
        self.CountdownOverlapDisabled = true
        warn("[CDID Countdown] Payout failed; restoring the full wait after arrival for subsequent cycles")
    end
    stats.TotalSeconds = stats.TotalSeconds + duration
    if paid then
        stats.Completed = stats.Completed + 1; stats.Payout = stats.Payout + payout
    else
        stats.Failed = stats.Failed + 1
    end
    local reason
    if not paid then reason = cycle.Reason or "payout_unconfirmed" end
    stats.FailureReasons = stats.FailureReasons or {}
    if reason then stats.FailureReasons[reason] = (stats.FailureReasons[reason] or 0) + 1 end
    stats.Last = { Duration = duration, Stages = cycle.Stages, Payout = paid and payout or 0, Success = paid, Reason =
    reason, Error = cycle.Error, Acquisition = cycle.Acquisition, Countdown = cycle.Countdown, InitialResetPacing = cycle
    .InitialResetPacing }
    if not paid then stats.LastFailure = stats.Last end
    stats.History = stats.History or {}
    table.insert(stats.History, stats.Last)
    while #stats.History > 20 do table.remove(stats.History, 1) end
    stats.AverageSeconds = stats.TotalSeconds / math.max(1, stats.Completed)
    self.CycleTiming = nil
    return stats.Last
end

function Session.DeliveryPivot(modelPivot, referenceCFrame, destinationCFrame)
    local localReference = modelPivot:ToObjectSpace(referenceCFrame)
    return destinationCFrame * localReference:Inverse()
end

function Session.DeliveryPlacementDrift(position, desiredPosition)
    local dx, dz = position.X - desiredPosition.X, position.Z - desiredPosition.Z
    return math.sqrt(dx * dx + dz * dz), math.abs(position.Y - desiredPosition.Y)
end

function Session.ShouldRetryDelivery(attempts, elapsed, horizontal, vertical)
    if attempts >= 3 then return false end
    return elapsed >= 2 or (attempts == 1 and elapsed >= 0.5 and (horizontal > 1.5 or vertical > 3))
end

function Session.TruckCountdownDeadline(now, delay, confirmedAt, disabled)
    local original = now + delay
    if disabled or delay ~= 50 or type(confirmedAt) ~= "number" or confirmedAt ~= confirmedAt
        or math.abs(confirmedAt) == math.huge or confirmedAt > now then
        return original, 0
    end
    local deadline = math.min(original, math.max(original - 4, confirmedAt + 50.2))
    return deadline, original - deadline
end

function Session:FailCycle(reason)
    if self.CycleTiming then self.CycleTiming.Reason = reason end
    return nil
end

function Session.TruckReady(car)
    if not car or not car.Parent or not car:IsA("Model") then return false end
    local seat = car:FindFirstChild("DriveSeat", true)
    return seat ~= nil and seat:IsA("BasePart") and seat.Parent ~= nil
end

function Session.ClassifyTruckWaypoint(text)
    if type(text) ~= "string" then return "pending" end
    local normalized = text:lower():gsub("%s+", " "):match(
    "^%s*(.-)%s*$")
    if normalized == "" then return "pending" end
    if normalized == "truck" then return "starter" end
    if normalized:find("malang", 1, true) then return "target" end
    return "other"
end

function Session:ResetPerformance()
    self.Performance = { Completed = 0, Failed = 0, TotalSeconds = 0, Payout = 0 }
    self.CycleTiming = nil
    getgenv().ZentaraCDIDPerformance = self.Performance
end

function Session.IsTruckPayoutDelta(gain, minimum)
    minimum = tonumber(minimum) or 80000000
    if minimum ~= minimum or minimum <= 0 or minimum == math.huge then minimum = 80000000 end
    return type(gain) == "number" and gain == gain and gain < math.huge and gain >= minimum
end

function Session:WaitForTruckResetSlot(farmId)
    local started = os.clock()
    if not self:IsFarmCurrent(farmId) then return false, 0 end
    local resetAt = (self.LastTruckResetAt or -math.huge) + (self.TruckResetSpacing or 1.05)
    if resetAt > started and not self:WaitFarmDeadline(farmId, resetAt) then
        return false, os.clock() - started
    end
    if not self:IsFarmCurrent(farmId) then return false, os.clock() - started end
    self.LastTruckResetAt = os.clock()
    return true, os.clock() - started
end

function Session:AcquireTruckDestination(options)
    local farmId = options.FarmId
    local deadline = os.clock() + (options.Timeout or 20)
    local started = os.clock()
    local meta = { Attempts = 0, Rerolls = 0, ResetTimeouts = 0, PromptFailures = 0, PacingSeconds = 0 }
    local nextAttemptAt = started
    local function finish(ready, reason)
        meta.Elapsed = os.clock() - started
        meta.Reason = reason
        meta.ResetSpacing = self.TruckResetSpacing or 1.05
        return ready, meta
    end
    while self:IsFarmCurrent(farmId) and os.clock() < deadline and meta.Attempts < 25 do
        local target, other = options.ReadStatus()
        if target then return finish(true) end
        if os.clock() < nextAttemptAt then
            if not self:WaitFarmDeadline(farmId, math.min(nextAttemptAt, deadline)) then return finish(false,
                    "cancelled") end
            target, other = options.ReadStatus()
            if target then return finish(true) end
        end
        if os.clock() >= deadline then break end
        meta.Attempts = meta.Attempts + 1
        nextAttemptAt = os.clock() + 0.5
        if options.BeforeAttempt then options.BeforeAttempt() end
        if other then
            local spacing = self.TruckResetSpacing or 1.05
            local resetAt = (self.LastTruckResetAt or -math.huge) + spacing
            local pacingStarted = os.clock()
            self:WaitForFarm(farmId, function()
                local ready, rejected = options.ReadStatus()
                return ready or not rejected or os.clock() >= resetAt
            end, math.max(0, math.min(resetAt, deadline) - os.clock()), 0.05)
            meta.PacingSeconds = meta.PacingSeconds + os.clock() - pacingStarted
            if not self:IsFarmCurrent(farmId) then return finish(false, "cancelled") end
            if os.clock() >= deadline then break end
            target, other = options.ReadStatus()
            if target then return finish(true) end
            if other then
                meta.Rerolls = meta.Rerolls + 1
                self.LastTruckResetAt = os.clock()
                options.ResetJob()
                local reset = self:WaitForFarm(farmId, function()
                    local ready, rejected = options.ReadStatus()
                    return ready or not rejected
                end, math.min(2, math.max(0, deadline - os.clock())), 0.05)
                if not reset then
                    meta.ResetTimeouts = meta.ResetTimeouts + 1
                    self.TruckResetSpacing = math.min(2.05, spacing + 0.5)
                    continue
                end
                target, other = options.ReadStatus()
                if target then return finish(true) end
            end
        end
        if not self:IsFarmCurrent(farmId) then return finish(false, "cancelled") end
        if os.clock() >= deadline then break end
        if not options.TriggerStarter() then meta.PromptFailures = meta.PromptFailures + 1 end
        self:WaitForFarm(farmId, function()
            local ready, rejected = options.ReadStatus()
            return ready or rejected
        end, math.min(1.5, math.max(0, deadline - os.clock())), 0.05)
    end
    if not self:IsFarmCurrent(farmId) then return finish(false, "cancelled") end
    local target = options.ReadStatus()
    if target then return finish(true) end
    return finish(false, "destination_not_ready")
end

function Session.ClassifyTruckArrow(position)
    if typeof(position) ~= "Vector3" then return nil end
    local x, y, z = position.X, position.Y, position.Z
    for _, value in ipairs({ x, y, z }) do
        if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then return nil end
    end
    local function near(px, pz, radius) return (x - px) ^ 2 + (z - pz) ^ 2 <= radius ^ 2 end
    if near(34938.0234, -54577.9375, 100) then return "starter" end
    if near(-7843.4575, 46867.39, 256) then return "target" end
    return "other"
end

function Session:BeginTruckJobReset()
    local state = self.TruckJobState or {}
    self.TruckJobState = state
    state.Kind = "resetting"
    state.Destination = nil
    state.AwaitingJob = true
end

function Session:RecordTruckJobEvent(command, value)
    local state = self.TruckJobState
    if not state then return end
    if command == "Cleanup" then
        self.LastTruckResetAt = os.clock()
        self:BeginTruckJobReset()
        state.Sequence = (state.Sequence or 0) + 1
    elseif command == "SetJob" then
        local changed = state.Job ~= value
        state.Job = value
        if value == "Truck" and (state.AwaitingJob or changed) then
            state.Kind = "starter"; state.Destination = nil
            state.AwaitingJob = nil
        elseif value ~= "Truck" then
            state.Kind = nil; state.Destination = nil
            state.AwaitingJob = nil
        end
    elseif command == "SetArrow" and state.Job == "Truck" then
        local kind = self.ClassifyTruckArrow(value)
        if kind then
            state.Kind = kind
            state.Destination = kind == "target" and { Position = value, ServerWaypoint = true } or
            nil
            state.Sequence = (state.Sequence or 0) + 1
            state.UpdatedAt = os.clock()
        end
    end
end

function Session:TruckArrowStatus()
    local state = self.TruckJobState
    if not state or not state.Kind then return nil, nil end
    return state.Kind == "target",
        state.Kind == "other" or state.Kind == "resetting"
end

local function main()
    getgenv().ZentaraExecutionCount = (tonumber(getgenv().ZentaraExecutionCount) or 0) + 1
    local _executionId = getgenv().ZentaraExecutionCount
    warn(string.format(
        "[Zentara Diagnostic] Script execution #%s started | place=%s | autoPrivate=%s | preVerified=%s",
        tostring(_executionId),
        tostring(game.PlaceId),
        tostring(getgenv().AutoPrivateServerEnabled == true),
        tostring(type(getgenv().ZentaraPreVerified) == "table")
    ))

    task.spawn(function()
        pcall(function()
            local reqFunc = Session.GetRequest()
            if reqFunc and not _debugActive then
                reqFunc({
                    Url = "https://www.zentara.web.id/api/logs",
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "application/json",
                        ["User-Agent"] = "Zentara-Client/1.0"
                    },
                    Body = game:GetService("HttpService"):JSONEncode({
                        key = getgenv().ZentaraKey or "KEYLESS",
                        hwid = (function()
                            local ok, h = pcall(function() return game:GetService("RbxAnalyticsService")
                                :GetClientId() end)
                            return ok and h or "Unknown"
                        end)(),
                        script = "cdid web",
                        executor = identifyexecutor and identifyexecutor() or "Unknown",
                        robloxUser = game:GetService("Players").LocalPlayer and
                        game:GetService("Players").LocalPlayer.Name or "Unknown"
                    })
                })
            end
        end)
    end)

    local coreGui = game:GetService("CoreGui")
    local tweenService = game:GetService("TweenService")
    local notificationGui = Instance.new("ScreenGui")
    table.insert(Session.Cleanups, function() notificationGui:Destroy() end)
    notificationGui.Name = "ZentaraNotifications"
    notificationGui.ResetOnSpawn = false
    pcall(function() notificationGui.Parent = coreGui end)
    if notificationGui.Parent == nil then
        pcall(function() notificationGui.Parent = game:GetService("Players").LocalPlayer
            :WaitForChild("PlayerGui") end)
    end
    local notifyContainer = Instance.new("Frame")
    notifyContainer.Name = "Container"
    notifyContainer.Size = UDim2.new(0, 320, 1, -20)
    notifyContainer.Position = UDim2.new(1, -340, 0, 0)
    notifyContainer.BackgroundTransparency = 1
    notifyContainer.Parent = notificationGui
    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 10)
    listLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = notifyContainer

    local function ZentaraNotify(options)
        local title = options.Title or "Notification"
        local text = options.Content or options.Text or options.Desc or ""
        local duration = options.Duration or 5

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 0)
        card.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
        card.BackgroundTransparency = 0.1
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(80, 100, 255)
        stroke.Transparency = 0.5
        stroke.Parent = card
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = card
        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -24, 0, 20)
        titleLbl.Position = UDim2.new(0, 12, 0, 10)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = title
        titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextSize = 14
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.Parent = card
        local textLbl = Instance.new("TextLabel")
        textLbl.Size = UDim2.new(1, -24, 0, 0)
        textLbl.Position = UDim2.new(0, 12, 0, 32)
        textLbl.BackgroundTransparency = 1
        textLbl.Text = text
        textLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
        textLbl.Font = Enum.Font.Gotham
        textLbl.TextSize = 13
        textLbl.TextXAlignment = Enum.TextXAlignment.Left
        textLbl.TextYAlignment = Enum.TextYAlignment.Top
        textLbl.TextWrapped = true
        textLbl.AutomaticSize = Enum.AutomaticSize.Y
        textLbl.Parent = card
        Session:Connect(textLbl:GetPropertyChangedSignal("TextBounds"), function()
            card.Size = UDim2.new(1, 0, 0, textLbl.TextBounds.Y + 45)
        end)
        card.Size = UDim2.new(1, 0, 0, 45 + (textLbl.TextBounds.Y > 0 and textLbl.TextBounds.Y or 20))
        card.Parent = notifyContainer
        card.Position = UDim2.new(1, 400, 0, 0)
        tweenService:Create(card, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
            { Position = UDim2.new(0, 0, 0, 0) }):Play()
        local progress = Instance.new("Frame")
        progress.Size = UDim2.new(1, 0, 0, 2)
        progress.Position = UDim2.new(0, 0, 1, -2)
        progress.BackgroundColor3 = Color3.fromRGB(80, 100, 255)
        progress.BorderSizePixel = 0
        progress.Parent = card
        tweenService:Create(progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })
            :Play()
        task.delay(duration, function()
            local outTween = tweenService:Create(card,
                TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
                { Position = UDim2.new(1, 400, 0, 0) })
            outTween:Play()
            outTween.Completed:Wait()
            card:Destroy()
        end)
    end
    getgenv().ZentaraNotify = ZentaraNotify

    local function showDiagnosticNotification(title, message, duration)
        pcall(function()
            if getgenv().ZentaraNotify then
                getgenv().ZentaraNotify({
                    Title = title,
                    Content = message,
                    Duration = duration or 8,
                })
            end
        end)
    end

    task.defer(function()
        showDiagnosticNotification(
            "Diagnostic: Script Loaded",
            string.format(
                "Execution #%s | Place %s | Auto-private: %s | Pre-verified: %s",
                tostring(_executionId),
                tostring(game.PlaceId),
                tostring(getgenv().AutoPrivateServerEnabled == true),
                tostring(type(getgenv().ZentaraPreVerified) == "table")
            ),
            8
        )
    end)


    pcall(function()
        local HttpService = game:GetService("HttpService")
        local ScriptContext = game:GetService("ScriptContext")
        local MarketplaceService = game:GetService("MarketplaceService")
        local req = Session.GetRequest()
        if not req then return end

        local mapName = "Unknown Map"
        pcall(function()
            mapName = MarketplaceService:GetProductInfo(game.PlaceId).Name
        end)

        local errorSentCount = 0
        Session:Connect(ScriptContext.Error, function(message, stackTrace, scriptInst)
            if errorSentCount >= 5 then return end

            local category = "Game Error"
            if tostring(stackTrace):find("%[string") or not scriptInst then
                category = "Script Error"

                pcall(function()
                    ZentaraNotify({
                        Title = "Zentara Error Guard",
                        Text = "Script encountered an error:\n" .. tostring(message),
                        Duration = 8,
                    })
                end)
            end

            errorSentCount = errorSentCount + 1
            local payload = HttpService:JSONEncode({
                key = getgenv().ZentaraKey or "UNKNOWN",
                scriptName = getgenv().ZENTARA_SCRIPT_ID or "cdid web",
                robloxUser = game.Players.LocalPlayer and game.Players.LocalPlayer.Name or "Unknown",
                executor = (identifyexecutor and identifyexecutor()) or "Unknown",
                mapName = mapName,
                category = category,
                errorMessage = message,
                stackTrace = stackTrace
            })
            pcall(function()
                if not _debugActive then
                    req({
                        Url = "https://zentara.web.id/api/telemetry",
                        Method = "POST",
                        Headers = { ["Content-Type"] = "application/json" },
                        Body = payload
                    })
                end
            end)
        end)
    end)

    ZUI = {}

    if makefolder then
        local oldMakefolder = makefolder
        getgenv().makefolder = function(path)
            pcall(function() oldMakefolder(path) end)
        end
    end

    scriptName    = "Zentara Hub CDID"
    key           = getgenv().ZentaraKey

    API_URL       = "https://www.zentara.web.id"
    requestFunc   = Session.GetRequest()
    bypassHeaders = {
        ["Content-Type"] = "application/json"
    }


    function Session.CatalogGamepassMap(carDataFolder, shared, loadModule)
        local passes, complete = {}, true
        for _, spec in ipairs({
            { "RetroCar", "Retro Pass" }, { "LuxuryCar", "Luxury Pass" },
            { "EmergencyCar", "Emergency Pass" }, { "RareImportCar", "Rare Import Pass" },
        }) do
            local module = shared and shared:FindFirstChild(spec[1])
            local ok, data = false, nil
            if module then ok, data = pcall(loadModule or require, module) end
            if not ok or type(data) ~= "table" then
                complete = false
            else
                local seen = {}
                local function add(id)
                    if type(id) ~= "string" or not carDataFolder:FindFirstChild(id) then return end
                    if not passes[id] then passes[id] = spec[2] end
                end
                local function scan(value, depth)
                    if type(value) == "string" then
                        add(value); return
                    end
                    if type(value) ~= "table" or seen[value] or depth > 8 then return end
                    seen[value] = true
                    for name, child in pairs(value) do
                        if child ~= false then
                            add(name); scan(child, depth + 1)
                        end
                    end
                end
                scan(data, 0)
            end
        end
        return passes, complete
    end

    function Session.CatalogCarList(shared, path, loadModule)
        local module = shared
        for _, name in ipairs(path) do module = module and module:FindFirstChild(name) end
        if not module then return nil end
        local ok, data = pcall(loadModule or require, module)
        if not ok or type(data) ~= "table" then return nil end
        local newCars = {}
        for _, id in pairs(data) do
            if type(id) == "string" then newCars[id] = true end
        end
        return newCars
    end

    function Session.CatalogNewCars(shared, loadModule)
        return Session.CatalogCarList(shared, { "NewCar" }, loadModule)
    end

    function Session.CatalogPalette(shared, loadModule)
        local module = shared and shared:FindFirstChild("Vehicle")
        if not module then return nil end
        local ok, vehicle = pcall(loadModule or require, module)
        if not ok or type(vehicle) ~= "table" or type(vehicle.Color) ~= "table" then return nil end
        local colors = {}
        for _, name in ipairs({ "White", "Orange", "Green", "Yellow", "Pink", "Black", "Blue", "Red" }) do
            local color = vehicle.Color[name]
            if typeof(color) == "Color3" then
                table.insert(colors,
                    { name = name, hex = string.format("#%02x%02x%02x", math.round(color.R * 255),
                        math.round(color.G * 255), math.round(color.B * 255)) })
            end
        end
        return #colors > 0 and colors or nil
    end

    function Session.CatalogCategories(id, name, metadata, limitedCars, limitedList, exclusiveCars)
        if (limitedCars and limitedCars[id]) or (limitedList and limitedList[id]) then
            metadata.IsLimited = true
        elseif limitedCars and limitedList then
            metadata.IsLimited = metadata.IsLimited == true or
            tostring(name):lower():find("[limited]", 1, true) ~= nil
        end
        if exclusiveCars then metadata.IsExclusive = exclusiveCars[id] == true end
        return metadata
    end

    function Session.CatalogStock(rs, car, card, uiReady, limitedCars, now)
        local unavailable = { StockStatus = "UNAVAILABLE" }
        if not car then return unavailable end
        local function read(folderName)
            local folder = rs:FindFirstChild(folderName)
            local value = folder and folder:FindFirstChild(car.Name)
            if not value or not (value:IsA("IntValue") or value:IsA("NumberValue")) then return nil end
            local count = value.Value
            if type(count) ~= "number" or count ~= count or count < 0 or count > 9007199254740991 or count % 1 ~= 0 then return nil end
            return { StockStatus = "KNOWN", LimitedStock = count, StockCheckedAt = now, StockSource =
            folderName }
        end
        if uiReady and card then
            if not limitedCars then return unavailable end
            if not limitedCars[car.Name] then return { StockStatus = "UNLIMITED", StockCheckedAt = now } end
            local frame = card:FindFirstChild("Frame")
            local timer = frame and frame:FindFirstChild("Time")
            if timer and timer:IsA("GuiObject") and timer.Visible then
                if (timer:IsA("TextLabel") or timer:IsA("TextButton")) and timer.Text:match("^%d+:%d+:%d+$") then
                    return { StockStatus = "UNLIMITED", StockCheckedAt = now }
                end
                return read("LimitedStock") or unavailable
            end
            local stock = read("NEW_LIMITED_STOCK")
            if stock then return stock end
            local folder = rs:FindFirstChild("NEW_LIMITED_STOCK")
            if folder and not folder:FindFirstChild(car.Name) then return { StockStatus = "UNLIMITED", StockCheckedAt =
                now } end
            return unavailable
        end

        local old, current = read("LimitedStock"), read("NEW_LIMITED_STOCK")
        if old and current and old.LimitedStock ~= current.LimitedStock then return unavailable end
        return old or current or unavailable
    end

    function Session.CatalogCardMetadata(card, uiReady)
        if not uiReady then return {} end
        local metadata = { SaleStatus = "OFFSALE" }
        if not card then return metadata end
        local frame = card:FindFirstChild("Frame")
        local shown = card.Visible and (not frame or not frame:IsA("GuiObject") or frame.Visible)
        metadata.SaleStatus = shown and "ONSALE" or "OFFSALE"
        local typeFrame = frame and frame:FindFirstChild("Type")
        local limited = typeFrame and typeFrame:FindFirstChild("Limited")
        if limited and limited:IsA("GuiObject") then metadata.IsLimited = limited.Visible end
        local pass = frame and frame:FindFirstChild("Gamepass")
        if pass and pass:IsA("GuiObject") then
            local label = pass:FindFirstChild("TextLabel")
            if label and label.Text ~= "" then metadata.Gamepass = label.Text end
        end
        return metadata
    end

    task.spawn(function()
        while Session.Active do
            local uiReady = false
            pcall(function()
                local reqF = requestFunc or Session.GetRequest()
                if not reqF or _debugActive then return end

                local rs = game:GetService("ReplicatedStorage")
                local carDataFolder = rs:WaitForChild("CarData", 15)
                if not carDataFolder then return end

                local allCars = {}
                local passMap, passMapComplete = Session.CatalogGamepassMap(carDataFolder,
                    rs:FindFirstChild("Shared"))
                local newCars = Session.CatalogNewCars(rs:FindFirstChild("Shared"))
                local shared = rs:FindFirstChild("Shared")
                local limitedCars = Session.CatalogCarList(shared, { "LimitedCar" })
                Session.CatalogLimitedCars = limitedCars
                local limitedList = Session.CatalogCarList(shared,
                    { "Data", "LimitedList" })
                local exclusiveCars = Session.CatalogCarList(shared, { "ExclusiveCar" })
                local palette = Session.CatalogPalette(shared)
                local playerGui = game:GetService("Players").LocalPlayer:FindFirstChildOfClass(
                "PlayerGui")
                local dealership = playerGui and playerGui:FindFirstChild("Dealership")
                local container = dealership and dealership:FindFirstChild("Container")
                local dealerPanel = container and container:FindFirstChild("Dealership")
                local dealerList = dealerPanel and dealerPanel:FindFirstChild("Dealerlist")
                local cards = {}
                if dealerList then
                    for _, dealer in ipairs(dealerList:GetChildren()) do
                        for _, card in ipairs(dealer:GetChildren()) do
                            if card:IsA("GuiObject") and carDataFolder:FindFirstChild(card.Name) then
                                cards[card.Name] = card
                            end
                        end
                    end
                end
                local count = 0
                for _ in pairs(cards) do count = count + 1 end
                if Session.CatalogUICount ~= count then
                    Session.CatalogUICount = count
                    Session.CatalogUIChangedAt = os.clock()
                end
                uiReady = count > 0 and os.clock() - Session.CatalogUIChangedAt >= 2
                if uiReady then
                    Session.CatalogCards = cards
                    Session.CatalogUIReady = true
                end
                for _, carFol in ipairs(carDataFolder:GetChildren()) do
                    local carInfo = {
                        CarId = carFol.Name,
                        FolderId = carFol.Name,
                        CarName = carFol.Name
                    }
                    for _, valObj in ipairs(carFol:GetChildren()) do
                        if valObj:IsA("ValueBase") then
                            if valObj.Name == "CarName" then
                                carInfo.DisplayName = tostring(valObj.Value)
                                carInfo.CarName = tostring(valObj.Value)
                            else
                                carInfo[valObj.Name] = tostring(valObj.Value)
                            end
                        elseif valObj:IsA("ImageLabel") or valObj:IsA("ImageButton") then
                            carInfo[valObj.Name] = tostring(valObj.Image)
                        elseif valObj:IsA("Decal") or valObj:IsA("Texture") then
                            carInfo[valObj.Name] = tostring(valObj.Texture)
                        elseif valObj.Name == "Image" or valObj.Name == "Texture" or valObj.Name == "Icon" or valObj.Name == "Thumbnail" then
                            pcall(function()
                                local v = valObj.Value or valObj.Image or valObj.Texture
                                if v then carInfo[valObj.Name] = tostring(v) end
                            end)
                        end
                    end
                    carInfo.Gamepass = passMap[carFol.Name] or
                    (passMapComplete and "NONE" or "UNKNOWN")
                    if newCars then carInfo.IsNew = newCars[carFol.Name] == true end
                    local card = cards[carFol.Name]
                    if not carInfo.Dealership and card and card.Parent then carInfo.Dealership = card.Parent.Name end
                    for name, value in pairs(Session.CatalogCardMetadata(cards[carFol.Name], uiReady)) do
                        carInfo[name] = value
                    end
                    Session.CatalogCategories(carFol.Name, carInfo.CarName, carInfo, limitedCars, limitedList,
                        exclusiveCars)
                    for name, value in pairs(Session.CatalogStock(rs, carFol, card, uiReady, limitedCars, os.time())) do
                        carInfo[name] = value
                    end
                    table.insert(allCars, carInfo)
                end

                reqF({
                    Url = API_URL .. "/api/cdid/cardata",
                    Method = "POST",
                    Headers = bypassHeaders,
                    Body = game:GetService("HttpService"):JSONEncode({
                        key = getgenv().ZentaraKey,
                        cars = allCars,
                        colors = palette
                    })
                })
            end)
            task.wait(uiReady and 60 or 5)
        end
    end)


    local function safeHttpGet(url, cache)
        if requestFunc then
            local success, res = pcall(function()
                return requestFunc({ Url = url, Method = "GET" })
            end)
            if success and res and res.StatusCode == 200 and res.Body then
                return res.Body
            end
        end
        return game:HttpGet(url, cache)
    end

    local UI_SOUNDS = {
        Success = "rbxassetid://2027986581",
        Failed = "rbxassetid://86939106173895",
        Error = "rbxassetid://112503411915717",
        Warning = "rbxassetid://3579038991",
        OpenUI = "rbxassetid://94858228808749",
        MinimizeUI = "rbxassetid://8458410049",
        OpenAfterIntro = "rbxassetid://8503531171",
        Hover = "rbxassetid://68950866",
        Click = "rbxassetid://130785346",
        Toggle = "rbxassetid://6325514088"
    }

    local function playSound(sndType)
        task.spawn(function()
            pcall(function()
                local snd = Instance.new("Sound")
                snd.SoundId = UI_SOUNDS[sndType] or UI_SOUNDS.Click
                snd.Volume = 0.5
                local parent = nil
                pcall(function() parent = gethui and gethui() end)
                if not parent then pcall(function() parent = game:GetService("CoreGui") end) end
                if not parent then parent = workspace end
                snd.Parent = parent
                local deadline = os.clock() + 5
                while not snd.IsLoaded and os.clock() < deadline and Session.Active do task.wait(0.1) end
                if not snd.IsLoaded then
                    snd:Destroy(); return
                end
                snd:Play()
                task.delay(snd.TimeLength + 1, function()
                    pcall(function() snd:Destroy() end)
                end)
            end)
        end)
    end

    local function GetZentaraLogo()
        local asset
        pcall(function()
            if getcustomasset and isfile and isfile("zentara_logo.png") then
                asset = getcustomasset("zentara_logo.png")
            elseif getsynasset and isfile and isfile("zentara_logo.png") then
                asset = getsynasset("zentara_logo.png")
            end
        end)
        return asset or "rbxthumb://type=Asset&id=83213486494635&w=150&h=150"
    end

    local function Create(className, properties)
        local inst = Instance.new(className)
        for k, v in pairs(properties) do inst[k] = v end
        if className == "ScreenGui" or className == "BlurEffect" then
            table.insert(Session.Cleanups, function() inst:Destroy() end)
        end
        return inst
    end

    local function AddShadow(parent, intensity, offset)
        intensity = intensity or 0.08
        offset = offset or 3
        return Create("ImageLabel", {
            Name = "DropShadow",
            Parent = parent,
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(0.5, 0, 0.5, offset),
            Size = UDim2.new(1, 16, 1, 16),
            ZIndex = parent.ZIndex - 1,
            Image = "rbxassetid://6014261993",
            ImageColor3 = Color3.fromRGB(0, 0, 0),
            ImageTransparency = 1 - intensity,
            SliceCenter = Rect.new(49, 49, 450, 450)
        })
    end

    local function ZentaraNotify(options)
        local title = type(options) == "table" and
        (options.Title or options.Name or "Notification") or
        tostring(options or "Notification")
        local desc = type(options) == "table" and
        (options.Desc or options.Content or options.Text or "") or ""
        local duration = type(options) == "table" and (options.Duration or 3.5) or 3.5
        local notifType = type(options) == "table" and (options.Type or "Info") or
        "Info"

        if UI_SOUNDS[notifType] then
            playSound(notifType)
        elseif notifType == "Info" then
            playSound("Hover")
        end

        local CoreGui = game:GetService("CoreGui")
        local TweenService = game:GetService("TweenService")
        local LocalPlayer = game:GetService("Players").LocalPlayer

        local notifGui = Session.NotificationGui
        if notifGui and not notifGui.Parent then notifGui = nil end
        if not notifGui then notifGui = CoreGui:FindFirstChild("OneUI_Notifs") end
        if not notifGui then
            notifGui = Create("ScreenGui",
                { Name = "OneUI_Notifs", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 99 })
            pcall(function()
                if gethui then
                    notifGui.Parent = gethui()
                elseif syn and syn.protect_gui then
                    syn.protect_gui(notifGui); notifGui.Parent = CoreGui
                else
                    notifGui.Parent = CoreGui
                end
            end)
            if not notifGui.Parent and LocalPlayer then
                pcall(function() notifGui.Parent = LocalPlayer:FindFirstChild("PlayerGui") end)
            end
            local container = Create("Frame",
                { Name = "Container", Parent = notifGui, BackgroundTransparency = 1, Size = UDim2.new(
                0, 380, 1, 0), Position = UDim2.new(1, -400, 0, 0) })
            Create("UIListLayout",
                { Parent = container, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10), VerticalAlignment =
                Enum.VerticalAlignment.Bottom })
            Create("UIPadding",
                { Parent = container, PaddingBottom = UDim.new(0, 20), PaddingRight = UDim.new(0, 8) })
        end

        Session.NotificationGui = notifGui
        local container = notifGui:FindFirstChild("Container")
        if not container then return end

        local targetHeight = desc == "" and 65 or 85
        _G.Zentara_ToastOrder = (_G.Zentara_ToastOrder or 0) + 1

        local wrapper = Create("Frame", {
            Parent = container,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            ClipsDescendants = false,
            LayoutOrder = _G.Zentara_ToastOrder
        })


        local card = Create("Frame", {
            Parent = wrapper,
            BackgroundColor3 = Color3.fromRGB(32, 32, 32),
            Size = UDim2.new(1, 0, 0, targetHeight),
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(1, 400, 1, 0),
            BackgroundTransparency = 0.15,
            ClipsDescendants = true
        })
        Create("UICorner", { Parent = card, CornerRadius = UDim.new(0, 8) })
        Create("UIStroke",
            { Parent = card, Color = Color3.fromRGB(62, 62, 62), Thickness = 1, Transparency = 0.4 })
        AddShadow(card, 0.35, 8)

        local appIcon = Create("ImageLabel", {
            Parent = card,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 16, 0, 14),
            Size = UDim2.new(0, 18, 0, 18),
            Image = GetZentaraLogo(),
            ImageColor3 = Color3.fromRGB(255, 255, 255)
        })
        Create("UICorner", { Parent = appIcon, CornerRadius = UDim.new(0, 4) })

        Create("TextLabel", {
            Parent = card,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 42, 0, 15),
            Size = UDim2.new(1, -120, 0, 16),
            Font = Enum.Font.GothamMedium,
            Text = "Zentara Hub",
            TextColor3 = Color3.fromRGB(180, 180, 180),
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left
        })

        Create("TextLabel", {
            Parent = card,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -16, 0, 15),
            Size = UDim2.new(0, 60, 0, 16),
            Font = Enum.Font.Gotham,
            Text = "now",
            TextColor3 = Color3.fromRGB(140, 140, 140),
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Right
        })

        Create("TextLabel", {
            Parent = card,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 16, 0, desc == "" and 38 or 36),
            Size = UDim2.new(1, -32, 0, 18),
            Font = Enum.Font.GothamBold,
            Text = title,
            TextColor3 = Color3.fromRGB(248, 248, 248),
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd
        })

        if desc ~= "" then
            Create("TextLabel", {
                Parent = card,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0, 56),
                Size = UDim2.new(1, -32, 0, 16),
                Font = Enum.Font.Gotham,
                Text = desc,
                TextColor3 = Color3.fromRGB(170, 170, 170),
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd
            })
        end

        local progTrack = Create("Frame", {
            Parent = card,
            BackgroundColor3 = Color3.fromRGB(50, 50, 50),
            BackgroundTransparency = 0.5,
            Position = UDim2.new(0, 0, 1, -2),
            Size = UDim2.new(1, 0, 0, 2),
            BorderSizePixel = 0,
            ZIndex = 5
        })

        local colorMap = {
            Success = Color3.fromRGB(46, 204, 113),
            Error = Color3.fromRGB(235, 77, 75),
            Failed = Color3.fromRGB(235, 77, 75),
            Warning = Color3.fromRGB(241, 196, 15),
            Info = Color3.fromRGB(96, 165, 250)
        }
        local accentColor = colorMap[notifType] or colorMap.Info

        local progFill = Create("Frame", {
            Parent = progTrack,
            BackgroundColor3 = accentColor,
            BackgroundTransparency = 0.3,
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BorderSizePixel = 0
        })
        TweenService:Create(progFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, 0) })
            :Play()

        TweenService:Create(wrapper, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Size = UDim2.new(1, 0, 0, targetHeight) }):Play()
        TweenService:Create(card, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            { Position = UDim2.new(0, 0, 1, 0) }):Play()

        local allWrappers = {}
        for _, child in pairs(container:GetChildren()) do
            if child:IsA("Frame") and child ~= wrapper then
                table.insert(allWrappers, child)
            end
        end
        if #allWrappers > 4 then
            local oldest = allWrappers[1]
            task.spawn(function()
                local oldCard = oldest:FindFirstChildWhichIsA("Frame")
                if oldCard then
                    TweenService:Create(oldCard, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
                        { Position = UDim2.new(1, 400, 1, 0) }):Play()
                    task.wait(0.22)
                end
                local tw = TweenService:Create(oldest,
                    TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 0, 0) })
                tw:Play()
                tw.Completed:Wait()
                oldest:Destroy()
            end)
        end

        task.spawn(function()
            task.wait(duration)
            if card and card.Parent then
                TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
                    { Position = UDim2.new(1, 400, 1, 0) }):Play()
                task.wait(0.28)
            end
            if wrapper and wrapper.Parent then
                local tw = TweenService:Create(wrapper,
                    TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 0, 0) })
                tw:Play()
                tw.Completed:Wait()
                wrapper:Destroy()
            end
        end)
    end

    getgenv().ZentaraNotify = ZentaraNotify

    task.spawn(function()
        pcall(function()
            local blockedExactNames = {
                ["dex"] = true,
                ["dex explorer"] = true,
                ["dexexplorer"] = true,
                ["httpspy"] = true,
                ["remotespy"] = true,
                ["simplespy"] = true,
                ["remote spy"] = true,
                ["http spy"] = true,
                ["simple spy"] = true,
            }
            local function isBad(name)
                name = string.lower(tostring(name))
                return blockedExactNames[name] or false
            end

            local CoreGui = game:GetService("CoreGui")
            Session:Connect(CoreGui.DescendantAdded, function(desc)
                if isBad(desc.Name) then
                    game.Players.LocalPlayer:Kick("[Zentara Hub] BANNED: API Tampering / Dumping tool detected.")
                end
            end)
            for _, desc in pairs(CoreGui:GetDescendants()) do
                if isBad(desc.Name) then
                    game.Players.LocalPlayer:Kick("[Zentara Hub] BANNED: API Tampering / Dumping tool detected.")
                end
            end
        end)
    end)
    local function sendExecutionLog(keyUsed)
        pcall(function()
            local requestFunc = Session.GetRequest()
            if requestFunc then
                requestFunc({
                    Url = API_URL .. "/api/logs",
                    Method = "POST",
                    Headers = bypassHeaders,
                    Body = game:GetService("HttpService"):JSONEncode({
                        key = keyUsed,
                        hwid = (function()
                            local ok, hwid = pcall(function() return game:GetService("RbxAnalyticsService")
                                :GetClientId() end)
                            return ok and hwid or "Unknown"
                        end)(),
                        script = scriptName,
                        executor = identifyexecutor and identifyexecutor() or "Unknown",
                        robloxUser = game.Players.LocalPlayer.Name
                    })
                })
            end
        end)
    end

    local function sendIncidentReport(reason)
        pcall(function()
            if not key or key == "" then return end

            local currentMoneyValue = 0
            pcall(function()
                local guiText = game.Players.LocalPlayer.PlayerGui.Main.Container.Hub.CashFrame.Frame.TextLabel.Text
                currentMoneyValue = Session.ParseMoney(guiText) or Session.LastBalance or 0
            end)

            local fps = "0"
            pcall(function() fps = tostring(math.floor(game:GetService("Stats").Workspace.Heartbeat
                :GetValue())) end)

            local ping = "0"
            pcall(function()
                local pingStr = game:GetService("Stats").Network.ServerStatsItem
                ["Data Ping"]:GetValueString()
                ping = string.match(pingStr, "%d+%.?%d*") or "0"
                ping = tostring(math.floor(tonumber(ping) or 0))
            end)

            local coords = "0,0,0"
            pcall(function()
                local pos = game.Players.LocalPlayer.Character.HumanoidRootPart.Position
                coords = string.format("%.1f, %.1f, %.1f", pos.X, pos.Y, pos.Z)
            end)

            local requestFunc = Session.GetRequest()
            if requestFunc then
                requestFunc({
                    Url = API_URL .. "/api/reports/create",
                    Method = "POST",
                    Headers = bypassHeaders,
                    Body = game:GetService("HttpService"):JSONEncode({
                        key = key or getgenv().ZentaraKey,
                        scriptName = scriptName,
                        robloxUser = game.Players.LocalPlayer.Name,
                        reason = reason,
                        coordinates = coords,
                        ping = ping,
                        fps = fps,
                        lastMoney = tostring(currentMoneyValue),
                        job = getgenv().CurrentStatus or "Idle"
                    })
                })
            end
        end)
    end

    local function ZentaraKick(reason)
        Session:StopFarm()
        local diagnostic = {
            reason = tostring(reason),
            executionId = _executionId,
            scriptAge = os.time() - (Session.StartedAt or os.time()),
            plan = tostring(getgenv().ZentaraPlan or "UNKNOWN"),
            placeId = game.PlaceId,
            jobId = game.JobId,
            playerCount = #game:GetService("Players"):GetPlayers(),
            autoPrivateServer = getgenv().AutoPrivateServerEnabled == true,
            autoRejoin = getgenv().ZentaraAutoRejoin == true,
            autofarmEnabled = AutofarmEnabled == true,
            loadedCount = tonumber(getgenv().ZentaraExecutionCount) or 0,
        }
        getgenv().ZentaraLastKickDiagnostic = diagnostic
        warn(string.format(
            "[Zentara Diagnostic] Kick reason=%s | execution=%s | age=%ss | plan=%s | place=%s | players=%s | autoPrivate=%s | autoRejoin=%s | autofarm=%s | loadedCount=%s",
            diagnostic.reason,
            tostring(diagnostic.executionId),
            tostring(diagnostic.scriptAge),
            diagnostic.plan,
            tostring(diagnostic.placeId),
            tostring(diagnostic.playerCount),
            tostring(diagnostic.autoPrivateServer),
            tostring(diagnostic.autoRejoin),
            tostring(diagnostic.autofarmEnabled),
            tostring(diagnostic.loadedCount)
        ))
        showDiagnosticNotification(
            "Diagnostic: Kick Detected",
            string.format(
                "Reason: %s\nAge: %ss | Plan: %s\nExecution: #%s | Loaded: %s",
                diagnostic.reason,
                tostring(diagnostic.scriptAge),
                diagnostic.plan,
                tostring(diagnostic.executionId),
                tostring(diagnostic.loadedCount)
            ),
            15
        )
        sendIncidentReport(reason)
        task.wait(1)
        game.Players.LocalPlayer:Kick(reason)
    end

    getgenv().ZentaraPlan = _debugPlan or "PRIME"
    getgenv().ZentaraAutoRejoin = false

    if not game:IsLoaded() then game.Loaded:Wait() end
    task.wait(2)

    if getgenv().Zentara_ResourceLimiter then
        pcall(function() setfpscap(10) end)
        pcall(function() settings().Rendering.QualityLevel = 1 end)
        pcall(function() game:GetService("RunService"):Set3dRenderingEnabled(false) end)
    end

    if getgenv().Zentara_StaffDetector then
        task.spawn(function()
            local function checkPlayer(player)
                pcall(function()
                    if game.CreatorType == Enum.CreatorType.Group then
                        if player:GetRankInGroup(game.CreatorId) >= 200 then
                            ZentaraKick("Zentara Hub: Staff/Mod detected in server! Auto-Evade triggered.")
                        end
                    end
                end)
            end
            Session:Connect(game.Players.PlayerAdded, checkPlayer)
            for _, p in ipairs(game.Players:GetPlayers()) do
                if p ~= game.Players.LocalPlayer then checkPlayer(p) end
            end
        end)
    end

    task.spawn(function()
        local startTime = os.time()
        local startMoney = -1

        while task.wait(10) do
            local dashboardEnabled = getgenv().ZentaraDashboardEnabled
            if dashboardEnabled == nil then dashboardEnabled = not _debugActive end
            if not dashboardEnabled then continue end
            pcall(function()
                local currentMoneyValue = 0

                pcall(function()
                    local guiText = game.Players.LocalPlayer.PlayerGui.Main.Container.Hub.CashFrame.Frame.TextLabel.Text
                    currentMoneyValue = Session.ParseMoney(guiText) or Session.LastBalance or 0
                end)

                if startMoney == -1 then startMoney = currentMoneyValue end


                local earned = (getgenv().CurrentTotalEarned and getgenv().CurrentTotalEarned > 0)
                    and getgenv().CurrentTotalEarned
                    or 0
                if earned < 0 then earned = 0 end

                local elapsed = (getgenv().CurrentFarmSeconds and getgenv().CurrentFarmSeconds > 0)
                    and getgenv().CurrentFarmSeconds
                    or math.floor(Session:Elapsed())

                local hours = math.floor(elapsed / 3600)
                local mins = math.floor((elapsed % 3600) / 60)
                local secs = elapsed % 60
                local timeStr = string.format("%02d:%02d:%02d", hours, mins, secs)

                local avgMoney = 0
                if type(getgenv().CurrentAverageEarnings) == "number" and getgenv().CurrentAverageEarnings > 0 then
                    avgMoney = getgenv().CurrentAverageEarnings
                elseif type(Session.RecalcAverage) == "function" then
                    avgMoney = Session.RecalcAverage()
                elseif elapsed > 0 and earned > 0 then
                    avgMoney = math.floor(earned / (elapsed / 3600))
                end

                local fps = "0"
                local ping = "0"
                pcall(function()
                    fps = tostring(math.floor(game:GetService("Stats").Workspace.Heartbeat
                    :GetValue()))
                end)
                if fps == "0" or not fps then
                    pcall(function() fps = tostring(math.floor(workspace:GetRealPhysicsFPS())) end)
                end
                pcall(function()
                    local pingStr = game:GetService("Stats").Network.ServerStatsItem
                    ["Data Ping"]:GetValueString()
                    ping = string.match(pingStr, "%d+%.?%d*") or "0"
                    ping = tostring(math.floor(tonumber(ping) or 0))
                end)
                if ping == "0" then
                    pcall(function() ping = tostring(math.floor(game:GetService("Stats").Network
                        .ServerStatsItem["Data Ping"]:GetValue())) end)
                end
                if ping == "0" then
                    pcall(function() ping = tostring(math.floor(game:GetService("Stats")
                        .PerformanceStats.Ping:GetValue())) end)
                end

                local requestFunc = Session.GetRequest()
                if not requestFunc then return end

                local sendOk, response = pcall(function()
                    return requestFunc({
                        Url = API_URL .. "/api/stats/update",
                        Method = "POST",
                        Headers = bypassHeaders,
                        Body = game:GetService("HttpService"):JSONEncode({
                            key = key or getgenv().ZentaraKey,
                            game = scriptName,
                            currentMoney = tostring(currentMoneyValue),
                            elapsedTime = timeStr,
                            earnedMoney = tostring(earned),
                            avgMoney = tostring(avgMoney),
                            robloxUser = game.Players.LocalPlayer.Name,
                            coordinates = getgenv().CurrentStatus or "Idle",
                            executor = identifyexecutor and identifyexecutor() or "Unknown",
                            hwid = (function()
                                local ok, hwid = pcall(function() return game:GetService("RbxAnalyticsService")
                                    :GetClientId() end)
                                return ok and hwid or "Unknown"
                            end)(),
                            ip = "0.0.0.0",
                            fps = fps,
                            ping = ping,
                            jobId = game.JobId
                        })
                    })
                end)

                if sendOk and response and response.Body then
                    local decodeOk, data = pcall(function()
                        return game:GetService("HttpService"):JSONDecode(response.Body)
                    end)
                    if decodeOk and type(data) == "table" then
                        if not data.remoteCommand then Session.LastLegacyCommand = nil end
                        if data.success and data.stopCommand then
                            ZentaraKick("[Zentara Hub] Auto-farm stopped remotely from the Dashboard Website.")
                        end

                        if data.success and data.remoteCommand then
                            local cmd = data.remoteCommand
                            if type(cmd) ~= "string" or #cmd > 4096 then return end
                            if type(data.commandExpiresAt) == "number" and os.time() > data.commandExpiresAt then return end
                            local commandId = data.remoteCommandId and tostring(data.remoteCommandId)
                            if not commandId then
                                if Session.LastLegacyCommand == cmd then return end
                                Session.LastLegacyCommand = cmd
                            end
                            Session.Commands = Session.Commands or {}
                            local now = os.time()
                            for id, at in pairs(Session.Commands) do if now - at > 3600 then Session.Commands[id] = nil end end
                            if commandId then
                                if Session.Commands[commandId] then return end
                                Session.Commands[commandId] = now
                            end
                            local isTargeted = false

                            if string.sub(cmd, 1, 7) == "TARGET|" then
                                isTargeted = true
                                local nextPipe = string.find(cmd, "|", 8)
                                if not nextPipe then return end
                                if nextPipe then
                                    local targetUser = string.sub(cmd, 8, nextPipe - 1)
                                    if targetUser ~= game.Players.LocalPlayer.Name then
                                        return
                                    end
                                    cmd = string.sub(cmd, nextPipe + 1)
                                end
                            elseif string.sub(cmd, 1, 11) == "KICK_USERS|" then
                                local usersToKick = string.sub(cmd, 12)
                                local lpName = game.Players.LocalPlayer.Name
                                for targetUser in string.gmatch(usersToKick, "[^,]+") do
                                    if targetUser == lpName then
                                        ZentaraKick("[Zentara Hub] Remote fleet disconnect from Dashboard.")
                                        return
                                    end
                                end
                                return
                            end

                            pcall(function()
                                if cmd == "RESOURCE_SAVER_ON" then
                                    pcall(function()
                                        game:GetService("RunService"):Set3dRenderingEnabled(false)
                                        if setfpscap then setfpscap(10) end
                                    end)
                                elseif cmd == "RESOURCE_SAVER_OFF" then
                                    pcall(function()
                                        game:GetService("RunService"):Set3dRenderingEnabled(true)
                                        if setfpscap then setfpscap(60) end
                                    end)
                                elseif cmd == "CLEAN_MEMORY" or cmd == "CLEAR_CACHE" then
                                    pcall(function() collectgarbage("collect") end)
                                elseif cmd == "HOP_SERVER_LOW" or cmd == "HOP_SERVER_HIGH" or cmd == "HOP_SERVER_PRIVATE" then
                                    local plan = getgenv().ZentaraPlan or "FREE"
                                    if plan == "PRIME" then
                                        local TeleportService = game:GetService("TeleportService")

                                        if cmd == "HOP_SERVER_PRIVATE" then
                                            local isLobby = false
                                            local LOBBY_PLACE_IDS = { 9508940498 }
                                            for _, id in ipairs(LOBBY_PLACE_IDS) do
                                                if game.PlaceId == id then
                                                    isLobby = true
                                                    break
                                                end
                                            end

                                            if isLobby then
                                                local RS = game:GetService("ReplicatedStorage")
                                                pcall(function()
                                                    local psRemote = RS:WaitForChild("NetworkContainer", 5)
                                                    :WaitForChild("RemoteEvents", 5):WaitForChild(
                                                    "PrivateServer", 5)
                                                    if psRemote then psRemote:FireServer("Create") end
                                                end)
                                            else
                                                local lobbyId = LOBBY_PLACE_IDS[1]
                                                pcall(function()
                                                    if queue_on_teleport then
                                                        local currentKey = tostring(getgenv().ZentaraKey or "")
                                                        local autoExecStub = string.format("getgenv().AZ_LOADED = false\r\ngetgenv().ZentaraKey = %q\r\ngetgenv().AutoPrivateServerEnabled = true\r\ngetgenv().AZHUBDEBUG_PLAN = %q\r\n",
                                                            currentKey, plan)
                                                        queue_on_teleport(autoExecStub)
                                                    end
                                                    TeleportService:Teleport(lobbyId, game.Players.LocalPlayer)
                                                end)
                                            end
                                        else
                                            local HttpService = game:GetService("HttpService")
                                            local sortOrder = (cmd == "HOP_SERVER_LOW") and
                                            "Asc" or "Desc"
                                            local serversAPI = "https://games.roblox.com/v1/games/" ..
                                            tostring(game.PlaceId) ..
                                            "/servers/Public?sortOrder=" .. sortOrder .. "&limit=100"
                                            local success, result = pcall(function()
                                                return HttpService:JSONDecode(safeHttpGet(serversAPI))
                                            end)

                                            if success and result and result.data then
                                                for _, v in ipairs(result.data) do
                                                    if type(v) == "table" and v.playing and v.maxPlayers and v.playing < v.maxPlayers and v.id ~= game.JobId then
                                                        local s = pcall(function() TeleportService
                                                                :TeleportToPlaceInstance(game.PlaceId, v.id,
                                                                    game.Players.LocalPlayer) end)
                                                        if s then return end
                                                        task.wait(1)
                                                    end
                                                end
                                            end
                                            pcall(function() TeleportService:Teleport(game.PlaceId,
                                                    game.Players.LocalPlayer) end)
                                        end
                                    end
                                    return
                                end

                                if string.sub(cmd, 1, 6) == "TROLL:" then
                                    local trollCmd = string.sub(cmd, 7)
                                    local lp = game.Players.LocalPlayer
                                    local char = lp.Character
                                    if not char then return end

                                    if trollCmd == "FLIP_SCREEN" then
                                        workspace.CurrentCamera.CFrame = workspace.CurrentCamera.CFrame *
                                        CFrame.Angles(0, 0, math.pi)
                                    elseif trollCmd == "RANDOM_COLOR" then
                                        local cc = Instance.new("ColorCorrectionEffect")
                                        cc.TintColor = Color3.new(math.random(), math.random(), math.random())
                                        cc.Parent = game.Lighting
                                    elseif trollCmd == "FOG_MODE" then
                                        game.Lighting.FogEnd = 20
                                    elseif trollCmd == "NIGHT_MODE" then
                                        game.Lighting.TimeOfDay = "00:00:00"
                                    elseif trollCmd == "RAINBOW_CHAR" then
                                        for _, part in pairs(char:GetDescendants()) do
                                            if part:IsA("BasePart") then part.Color = Color3.new(
                                                math.random(), math.random(), math.random()) end
                                        end
                                    elseif trollCmd == "FAKE_FLASH" then
                                        local fl = Instance.new("ColorCorrectionEffect")
                                        fl.Brightness = 1; fl.Parent = game.Lighting
                                        task.delay(0.1, function() fl:Destroy() end)
                                    elseif trollCmd == "SLOW_WALK" then
                                        char.Humanoid.WalkSpeed = 2
                                    elseif trollCmd == "MOON_GRAVITY" then
                                        workspace.Gravity = workspace.Gravity * 0.2
                                    elseif trollCmd == "SPIN_CHAR" then
                                        local bv = Instance.new("BodyAngularVelocity")
                                        bv.AngularVelocity = Vector3.new(0, 50, 0); bv.MaxTorque = Vector3.new(0, 999999,
                                            0)
                                        bv.Parent = char.PrimaryPart
                                    elseif trollCmd == "FREEZE" then
                                        char.PrimaryPart.Anchored = true
                                        task.delay(5, function() char.PrimaryPart.Anchored = false end)
                                    elseif trollCmd == "TINY_MODE" then
                                        local s = char.Humanoid:FindFirstChild("BodyWidthScale")
                                        if s then s.Value = 0.5 end
                                    elseif trollCmd == "RANDOM_JUMP" then
                                        char.Humanoid.Jump = true
                                    elseif trollCmd == "MEME_SOUND" then
                                        local s = Instance.new("Sound")
                                        s.SoundId = "rbxassetid://130776150"; s.Parent = workspace; s:Play()
                                    elseif trollCmd == "APPLAUSE" then
                                        local s = Instance.new("Sound")
                                        s.SoundId = "rbxassetid://130788737"; s.Parent = workspace; s:Play()
                                    elseif trollCmd == "NOTIFY_SPAM" then
                                        for i = 1, 5 do
                                            local s = Instance.new("Sound")
                                            s.SoundId = "rbxassetid://2868331684"; s.Parent = workspace; s:Play()
                                            task.wait(0.2)
                                        end
                                    elseif trollCmd == "VICTORY_MUSIC" then
                                        local s = Instance.new("Sound")
                                        s.SoundId = "rbxassetid://130983226"; s.Parent = workspace; s:Play()
                                    elseif trollCmd == "FAKE_UPDATE" then
                                        ZentaraNotify({ Title = "Windows Update", Desc = "Your PC will restart in 1 minute.", Duration = 4, Type = "Warning" })
                                    elseif trollCmd == "FAKE_BAN" then
                                        ZentaraNotify({ Title = "Account Suspended", Desc = "Your account has been banned.", Duration = 4, Type = "Error" })
                                    elseif trollCmd == "FAKE_REWARD" then
                                        ZentaraNotify({ Title = "Zentara Reward", Desc = "You won 10,000,000 RP!", Duration = 4, Type = "Success" })
                                    elseif trollCmd == "FAKE_MILLION" then
                                        local g = lp:FindFirstChild("PlayerGui")
                                        if g then
                                            local scr = Instance.new("ScreenGui", g)
                                            local t = Instance.new("TextLabel", scr)
                                            t.Size = UDim2.new(1, 0, 1, 0); t.Text = "+1,000,000 RP"; t.TextScaled = true
                                            t.BackgroundTransparency = 1; t.TextColor3 = Color3.new(0, 1, 0)
                                            task.delay(3, function() scr:Destroy() end)
                                        end
                                    elseif trollCmd == "FAKE_ADMIN" then
                                        game.StarterGui:SetCore("ChatMakeSystemMessage",
                                            { Text = "[System]: Roblox Admin joined the game." })
                                    elseif trollCmd == "RANDOM_TP" then
                                        char:SetPrimaryPartCFrame(char.PrimaryPart.CFrame +
                                        Vector3.new(math.random(-50, 50), 50, math.random(-50, 50)))
                                    elseif trollCmd == "AUTO_SIT" then
                                        char.Humanoid.Sit = true
                                    elseif trollCmd == "FORCE_EMOTE" then
                                        local vim = game:GetService("VirtualInputManager")
                                        vim:SendKeyEvent(true, Enum.KeyCode.B, false, game)
                                        task.wait(0.05)
                                        vim:SendKeyEvent(false, Enum.KeyCode.B, false, game)
                                    elseif trollCmd == "BOUNCE" then
                                        char.PrimaryPart.Velocity = Vector3.new(0, 100, 0)
                                    elseif trollCmd == "CONFETTI" then
                                        local p = Instance.new("ParticleEmitter", char.PrimaryPart)
                                        p.Texture = "rbxassetid://284205763"; p.VelocitySpread = 360
                                        task.delay(1, function() p.Enabled = false end)
                                    elseif trollCmd == "SPARKLE" then
                                        Instance.new("Sparkles", char.PrimaryPart)
                                    end
                                elseif string.sub(cmd, 1, 8) == "BUY_CAR|" then
                                    local parts = string.split(cmd, "|")
                                    local rawCar = parts[2] or ""
                                    local color = (parts[3] and parts[3] ~= "") and parts[3] or
                                    "White"
                                    local colors = { white = "White", orange = "Orange", green = "Green", yellow = "Yellow", pink = "Pink", black = "Black", blue = "Blue", red = "Red" }
                                    color = colors[string.lower(color)]
                                    if not color then
                                        ZentaraNotify({ Title = "Invalid Color", Desc = "Choose a supported vehicle color.", Duration = 4, Type = "Error" })
                                        return
                                    end
                                    local dealerParam = parts[4]

                                    local rs = game:GetService("ReplicatedStorage")
                                    local netContainer = rs:FindFirstChild("NetworkContainer")
                                    local remoteFuncs = netContainer and
                                    netContainer:FindFirstChild("RemoteFunctions")
                                    local remote = remoteFuncs and
                                    remoteFuncs:FindFirstChild("Dealership")

                                    if not remote then
                                        ZentaraNotify({
                                            Title = "Remote Error",
                                            Desc = "Remote Dealership tidak ditemukan!",
                                            Duration = 4,
                                            Type = "Error"
                                        })
                                    else
                                        local targetCarId = rawCar
                                        local targetDealership = (dealerParam and dealerParam ~= "") and dealerParam or
                                        "DIR"
                                        local foundFol = nil
                                        local carDataFolder = rs:FindFirstChild("CarData")

                                        if carDataFolder then
                                            local direct = carDataFolder:FindFirstChild(rawCar)
                                            if direct then
                                                foundFol = direct
                                                targetCarId = direct.Name
                                            else
                                                for _, fol in ipairs(carDataFolder:GetChildren()) do
                                                    local nameObj = fol:FindFirstChild("CarName")
                                                    if nameObj and tostring(nameObj.Value) == rawCar then
                                                        foundFol = fol
                                                        targetCarId = fol.Name
                                                        break
                                                    end
                                                end


                                                if not foundFol then
                                                    local function normalize(s)
                                                        return string.lower(string.gsub(tostring(s or ""),
                                                            "[^%w]", ""))
                                                    end
                                                    local cleanRaw = normalize(rawCar)
                                                    for _, fol in ipairs(carDataFolder:GetChildren()) do
                                                        local nameObj = fol:FindFirstChild("CarName")
                                                        local cleanFol = normalize(fol.Name)
                                                        local cleanDisp = nameObj and normalize(nameObj.Value) or ""
                                                        if cleanFol == cleanRaw or cleanDisp == cleanRaw then
                                                            foundFol = fol
                                                            targetCarId = fol.Name
                                                            break
                                                        end
                                                    end
                                                end
                                            end


                                            if foundFol then
                                                local dObj = foundFol:FindFirstChild("Dealership")
                                                if dObj and tostring(dObj.Value) ~= "" then
                                                    targetDealership = tostring(dObj.Value)
                                                end
                                            end
                                        end

                                        local currentCard = Session.CatalogCards and Session.CatalogCards[targetCarId]
                                        if currentCard and not currentCard.Parent then currentCard = nil end
                                        local metadata = Session.CatalogCardMetadata(currentCard, Session.CatalogUIReady)
                                        if metadata.SaleStatus == "OFFSALE" then
                                            ZentaraNotify({ Title = "Offsale", Desc = "This vehicle is hidden in the dealership and cannot be purchased.", Duration = 4, Type = "Error" })
                                            return
                                        end
                                        local stock = Session.CatalogStock(rs, foundFol, currentCard,
                                            Session.CatalogUIReady, Session.CatalogLimitedCars, os.time())
                                        if stock.StockStatus == "KNOWN" and stock.LimitedStock == 0 then
                                            ZentaraNotify({ Title = "Sold Out", Desc = "This vehicle has no remaining stock.", Duration = 4, Type = "Error" })
                                            return
                                        end
                                        print("[Zentara] Buying car -> ID: " ..
                                        tostring(targetCarId) ..
                                        " | Color: " ..
                                        tostring(color) .. " | Dealer: " .. tostring(targetDealership))

                                        local callOk, callResult = pcall(function()
                                            return remote:InvokeServer("Buy", targetCarId, color,
                                                targetDealership)
                                        end)

                                        local resText = ""
                                        if type(callResult) == "table" then
                                            resText = game:GetService("HttpService"):JSONEncode(
                                            callResult)
                                        elseif callResult ~= nil then
                                            resText = tostring(callResult)
                                        end

                                        if callOk and callResult ~= false and not (type(callResult) == "table" and (callResult.success == false or callResult.error)) then
                                            ZentaraNotify({
                                                Title = "Permintaan Pembelian Dikirim",
                                                Desc = tostring(rawCar) ..
                                                " (ID: " ..
                                                tostring(targetCarId) ..
                                                ")" ..
                                                (resText ~= "" and " - " .. resText or ""),
                                                Duration = 4.5,
                                                Type = "Success"
                                            })
                                        else
                                            ZentaraNotify({
                                                Title = "Pembelian Gagal!",
                                                Desc = "Gagal beli mobil: " .. tostring(callResult),
                                                Duration = 4.5,
                                                Type = "Error"
                                            })
                                        end
                                    end
                                else
                                    warn("[Zentara CDID] Unsupported dashboard command rejected.")
                                end
                            end)
                        end
                    end
                end
            end)
        end
    end)

    activeFollowCoroutines     = {}
    followCoroutineCount       = 0
    truckLostMidCycle          = false
    lastSuccessfulTruckSpawnAt = 0
    lastTrackedMoney           = 0
    statsLoopToken             = 0

    CinematicEnabled           = false
    CinematicMode              = "Orbital"
    CinematicSpeed             = 1
    local cinematicConnection

    local function startCinematicCamera()
        if cinematicConnection then cinematicConnection:Disconnect() end

        local Camera = workspace.CurrentCamera
        local staticCamPos = nil
        local lastStaticCheck = 0

        local whipPanTimer = 0
        local whipPanOffset = Vector3.new(30, 8, 30)

        local autoCinematicTimer = 0
        local currentAutoModeIndex = 1
        local autoModes = {
            "Orbital", "Rear Chase (High)", "Front Bumper (Low)", "Side Profile",
            "Wheel Close-up", "Top-Down Drone", "Vertigo Zoom", "Handheld Shake",
            "Crane Sweep", "Whip Pan Orbit", "Driver POV", "Skycam Pan"
        }

        cinematicConnection = Session:Connect(game:GetService("RunService").RenderStepped,
            function(deltaTime)
                if not CinematicEnabled then
                    if cinematicConnection then
                        cinematicConnection:Disconnect()
                        cinematicConnection = nil
                    end
                    Camera.CameraType = Enum.CameraType.Custom
                    Camera.FieldOfView = 70
                    return
                end

                Camera.CameraType = Enum.CameraType.Scriptable

                local target = nil
                local Car = workspace.Vehicles:FindFirstChild(game.Players.LocalPlayer.Name ..
                "sCar")
                if Car and Car.PrimaryPart then
                    target = Car.PrimaryPart
                elseif game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    target = game.Players.LocalPlayer.Character.HumanoidRootPart
                end

                if target then
                    local targetPos = target.Position
                    local targetCF = target.CFrame

                    local activeMode = CinematicMode
                    if CinematicMode == "Auto Cinematic" then
                        autoCinematicTimer = autoCinematicTimer + deltaTime
                        if autoCinematicTimer > 4 then
                            autoCinematicTimer = 0
                            currentAutoModeIndex = currentAutoModeIndex % #autoModes + 1
                            staticCamPos = nil
                        end
                        activeMode = autoModes[currentAutoModeIndex]
                    end

                    if activeMode ~= "Vertigo Zoom" then
                        Camera.FieldOfView = 70
                    end

                    local targetCFrame = nil

                    if activeMode == "Orbital" then
                        local angle = os.clock() * (0.15 * CinematicSpeed)
                        local height = 12 + math.sin(os.clock() * (0.4 * CinematicSpeed)) * 3
                        local radius = 35 + math.cos(os.clock() * (0.2 * CinematicSpeed)) * 5
                        local cameraPos = targetPos +
                        Vector3.new(math.cos(angle) * radius, height, math.sin(angle) * radius)
                        targetCFrame = CFrame.lookAt(cameraPos, targetPos)
                    elseif activeMode == "Rear Chase (High)" then
                        local cameraPos = (targetCF * CFrame.new(0, 8, -25)).Position
                        targetCFrame = CFrame.lookAt(cameraPos, targetPos + targetCF.LookVector * 10)
                    elseif activeMode == "Front Bumper (Low)" then
                        local cameraPos = (targetCF * CFrame.new(0, 1.2, 5)).Position
                        targetCFrame = CFrame.lookAt(cameraPos, targetPos - targetCF.LookVector * 10)
                    elseif activeMode == "Side Profile" then
                        local cameraPos = (targetCF * CFrame.new(18, 2.5, 0)).Position
                        targetCFrame = CFrame.lookAt(cameraPos, targetPos)
                    elseif activeMode == "Wheel Close-up" then
                        local cameraPos = (targetCF * CFrame.new(-6.5, 0.8, -5)).Position
                        local lookTarget = (targetCF * CFrame.new(-3, 1, 5)).Position
                        targetCFrame = CFrame.lookAt(cameraPos, lookTarget)
                    elseif activeMode == "Top-Down Drone" then
                        local cameraPos = (targetCF * CFrame.new(0, 35, 0)).Position
                        targetCFrame = CFrame.lookAt(cameraPos, targetPos) *
                        CFrame.Angles(0, 0, os.clock() * (0.05 * CinematicSpeed))
                    elseif activeMode == "Vertigo Zoom" then
                        local t = (math.sin(os.clock() * (0.8 * CinematicSpeed)) + 1) / 2
                        local fov = 20 + t * 50
                        local distance = 15 + (1 - t) * 45
                        Camera.FieldOfView = fov
                        local cameraPos = (targetCF * CFrame.new(0, 3.5, distance)).Position
                        targetCFrame = CFrame.lookAt(cameraPos, targetPos)
                    elseif activeMode == "Handheld Shake" then
                        local t = os.clock() * (4 * CinematicSpeed)
                        local shakeX = math.noise(t, 0, 0) * 1.5
                        local shakeY = math.noise(0, t, 0) * 1.5
                        local cameraPos = (targetCF * CFrame.new(15 + shakeX, 6 + shakeY, 12)).Position
                        targetCFrame = CFrame.lookAt(cameraPos, targetPos)
                    elseif activeMode == "Crane Sweep" then
                        local progress = (math.sin(os.clock() * (0.4 * CinematicSpeed)) + 1) / 2
                        local height = 1.5 + progress * 28
                        local cameraPos = (targetCF * CFrame.new(16, height, 14)).Position
                        targetCFrame = CFrame.lookAt(cameraPos, targetPos)
                    elseif activeMode == "Whip Pan Orbit" then
                        whipPanTimer = whipPanTimer + deltaTime
                        if whipPanTimer > 3 then
                            whipPanTimer = 0
                            whipPanOffset = Vector3.new(math.random(-30, 30), math.random(5, 15), math.random(-30, 30))
                        end
                        local cameraPos = targetPos + whipPanOffset
                        targetCFrame = CFrame.lookAt(cameraPos, targetPos)
                    elseif activeMode == "Driver POV" then
                        local cameraPos = (targetCF * CFrame.new(-1.5, 4.2, 1.2)).Position
                        local lookTarget = (targetCF * CFrame.new(-1.5, 4.2, 50)).Position
                        targetCFrame = CFrame.lookAt(cameraPos, lookTarget)
                    elseif activeMode == "Skycam Pan" then
                        if not staticCamPos or (targetPos - staticCamPos).Magnitude > 150 then
                            staticCamPos = targetPos + Vector3.new(60, 50, 60)
                        end
                        targetCFrame = CFrame.lookAt(staticCamPos, targetPos)
                    end

                    if targetCFrame then
                        local lerpSpeed = activeMode == "Driver POV" and 1 or 0.08
                        if lerpSpeed == 1 then
                            Camera.CFrame = targetCFrame
                        else
                            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame,
                                math.clamp(lerpSpeed * (CinematicSpeed * deltaTime * 60), 0.005, 1))
                        end
                    end
                end
            end)
    end

    if not game:IsLoaded() then game.Loaded:Wait() end

    LOBBY_PLACE_IDS = {
        9508940498,
    }

    local function isLobbyPlace()
        if _debugActive then print("[Zentara Debug] Checking if current place is lobby. Current PlaceId: " .. tostring(game.PlaceId)) end

        if game.PrivateServerId ~= "" or game.PrivateServerOwnerId ~= 0 then
            if _debugActive then print("[Zentara Debug] Already in Private Server. Bypassing lobby logic.") end
            return false
        end

        for _, id in ipairs(LOBBY_PLACE_IDS) do
            if game.PlaceId == id then
                if _debugActive then print("[Zentara Debug] PlaceId matches known lobby ID: " .. tostring(id)) end
                return true
            end
        end

        local rs = game:GetService("ReplicatedStorage")
        if rs:FindFirstChild("NetworkContainer") and rs.NetworkContainer:FindFirstChild("RemoteEvents") then
            local privateServerRemote = rs.NetworkContainer.RemoteEvents:WaitForChild("PrivateServer", 3)
            if privateServerRemote then
                if _debugActive then print("[Zentara Debug] Found PrivateServer remote in ReplicatedStorage. This is the Lobby.") end
                return true
            end
        end

        warn("[ZentaraHub] Not in Lobby (or PlaceId changed). Current PlaceId: " .. tostring(game.PlaceId))
        if _debugActive then print("[Zentara Debug] isLobbyPlace returned false. Loading UI...") end
        return false
    end

    getgenv().AutoPrivateServerEnabled = getgenv().AutoPrivateServerEnabled or false

    local function autoJoinPrivateServer()
        if _debugActive then print("[Zentara Debug] Starting autoJoinPrivateServer()...") end
        local RS = game:GetService("ReplicatedStorage")
        local psRemote = nil
        pcall(function()
            psRemote = RS:WaitForChild("NetworkContainer", 5)
                :WaitForChild("RemoteEvents", 5)
                :WaitForChild("PrivateServer", 5)
        end)

        if not psRemote then
            if _debugActive then print("[Zentara Debug] NetworkContainer/PrivateServer remote not found! Returning false.") end
            return false, "Remote pembuat Private Server tidak ditemukan di game."
        end

        local oldCodes = {}
        local function getActiveHexStrings()
            local found = {}
            local allGuis = {}
            for _, g in ipairs(game:GetService("Players").LocalPlayer.PlayerGui:GetChildren()) do
                table.insert(allGuis, g)
            end
            for _, g in ipairs(game:GetService("CoreGui"):GetChildren()) do
                table.insert(allGuis, g)
            end
            for _, gui in ipairs(allGuis) do
                for _, desc in ipairs(gui:GetDescendants()) do
                    if (desc:IsA("TextLabel") or desc:IsA("TextBox")) and desc.Visible then
                        local t = desc.Text
                        if t and #t >= 12 and #t <= 32 and t:match("^[a-fA-F0-9]+$") then
                            found[t] = true
                        end
                    end
                end
            end
            return found
        end

        oldCodes = getActiveHexStrings()

        if _debugActive then print("[Zentara Debug] psRemote found. Firing 'Create'...") end
        task.wait(2)

        psRemote:FireServer("Create")

        if _debugActive then print("[Zentara Debug] Waiting for server code to appear in GUI...") end
        local serverCode = nil
        local attempts = 0
        while not serverCode and attempts < 60 do
            task.wait(0.5)
            attempts = attempts + 1
            pcall(function()
                local currentCodes = getActiveHexStrings()
                for code, _ in pairs(currentCodes) do
                    if not oldCodes[code] then
                        serverCode = code
                        if _debugActive then print("[Zentara Debug] NEW Server code found in GUI: " .. tostring(serverCode)) end
                        break
                    end
                end
            end)
        end

        if not serverCode and _debugActive then
            print("[Zentara Debug] Failed to find server code in GUI after 30 seconds.")
        end

        if serverCode then
            task.wait(0.3)
            pcall(function()
                if queue_on_teleport then
                    local currentKey = tostring(key or getgenv().ZentaraKey or "")
                    local currentPlan = tostring(getgenv().ZentaraPlan or "FREE")
                    local currentTs = tostring(os.time())
                    local scriptUrl = "https://www.zentara.web.id/api/script/get?id=" ..
                    tostring(getgenv().ZENTARA_SCRIPT_ID or "") ..
                    "&key=" .. currentKey .. "&t=" .. currentTs

                    local autoExecStub = ""
                    if _debugActive then
                        autoExecStub = string.format("getgenv().AZ_LOADED = false\r\ngetgenv().ZentaraKey = %q\r\ngetgenv().AutoPrivateServerEnabled = true\r\ngetgenv().AZHUBDEBUG = true\r\ngetgenv().AZHUBDEBUG_PLAN = %q\r\n-- Debug mode: Script should be executed from your executor's autoexec folder\r\n", currentKey, currentPlan)
                    else
                        autoExecStub = string.format("getgenv().AZ_LOADED = false\r\ngetgenv().ZentaraKey = %q\r\ngetgenv().AutoPrivateServerEnabled = true\r\n-- Pre-auth token: skip /api/verify in East Java\r\ngetgenv().ZentaraPreVerified = { key = %q, plan = %q, ts = %s }\r\ntask.spawn(function()\r\n    -- Wait for game to fully load before executing (prevents crash on private server)\r\n    if not game:IsLoaded() then game.Loaded:Wait() end\r\n    task.wait(3)\r\n    -- Wait for character to spawn (game assets must be streamed in)\r\n    pcall(function()\r\n        local lp = game:GetService(\"Players\").LocalPlayer\r\n        if not lp.Character then lp.CharacterAdded:Wait() end\r\n    end)\r\n    task.wait(3)\r\n    local ok, err = pcall(function()\r\n        local reqFunc = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)\r\n        local scriptContent = nil\r\n        if reqFunc then\r\n            local ok2, resp = pcall(function()\r\n                return reqFunc({\r\n                    Url = %q,\r\n                    Method = \"GET\",\r\n                    Headers = {\r\n                        [\"User-Agent\"] = \"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/120.0.0.0\"\r\n                    }\r\n                })\r\n            end)\r\n            if ok2 and resp and resp.Body and #resp.Body > 100 then\r\n                scriptContent = resp.Body\r\n            end\r\n        end\r\n        if not scriptContent then\r\n            scriptContent = game:HttpGet(%q, true)\r\n        end\r\n        if scriptContent then\r\n            loadstring(scriptContent)()\r\n        end\r\n    end)\r\n    if not ok then\r\n        warn(\"[ZentaraHub] Auto-exec error: \" .. tostring(err))\r\n    end\r\nend)\r\n", currentKey, currentKey, currentPlan,
                            currentTs, scriptUrl, scriptUrl)
                    end

                    queue_on_teleport(autoExecStub)
                end
            end)

            if _debugActive then print("[Zentara Debug] Waiting 2.5s before joining to simulate human delay...") end
            task.wait(2.5)
            if _debugActive then print("[Zentara Debug] Firing 'Join' with serverCode: " .. tostring(serverCode)) end
            psRemote:FireServer("Join", serverCode, "JawaTimur")
            return true
        end
        return false, "Waktu habis (timeout). Kode Private Server tidak muncul di layar selama 30 detik."
    end

    if isLobbyPlace() then
        local success, reason = autoJoinPrivateServer()
        if success then
            warn("[ZentaraHub] Sedang teleport ke Private Server... UI tidak diload di lobby.")
            return
        else
            reason = reason or "Alasan tidak diketahui."
            warn("[ZentaraHub] Auto Private Server Batal: " .. reason .. " Memuat UI...")
        end
    end

    TeleportService             = game:GetService("TeleportService")
    getgenv().AutoRejoinEnabled = true
    Session:Connect(TeleportService.TeleportInitFailed, function(player, result, message)
        if player == game.Players.LocalPlayer then
            Session.Rejoining = false
            warn("[Zentara CDID] Teleport failed: " .. tostring(message))
        end
    end)
    Session:Connect(game:GetService("GuiService").ErrorMessageChanged, function()
        if getgenv().AutoRejoinEnabled and not Session.Rejoining then
            local skipRejoin = false
            pcall(function()
                local gs = game:GetService("GuiService")
                local errCode = gs:GetErrorCode()
                local errCodeStr = tostring(errCode)
                if errCodeStr:find("LuaKick") or errCodeStr:find("Moderat") or errCodeStr:find("Banned") then
                    skipRejoin = true
                end
            end)

            if skipRejoin then return end
            Session.Rejoining = true

            task.wait(2)


            pcall(function()
                local qot = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
                if qot then
                    local currentKey = tostring(key or getgenv().ZentaraKey or "")
                    local currentPlan = tostring(getgenv().ZentaraPlan or "FREE")
                    local currentTs = tostring(os.time())
                    local scriptId = tostring(getgenv().ZENTARA_SCRIPT_ID or "")
                    local scriptUrl = API_URL ..
                    "/api/script/get?id=" ..
                    scriptId .. "&key=" ..
                    currentKey .. "&t=" .. currentTs

                    local autoExecStub
                    if _debugActive then
                        autoExecStub = string.format("getgenv().AZ_LOADED = false\r\ngetgenv().ZentaraKey = %q\r\ngetgenv().AutoPrivateServerEnabled = true\r\ngetgenv().AZHUBDEBUG = true\r\ngetgenv().AZHUBDEBUG_PLAN = %q\r\n", currentKey, currentPlan)
                    else
                        autoExecStub = string.format("getgenv().AZ_LOADED = false\r\ngetgenv().ZentaraKey = %q\r\ngetgenv().AutoPrivateServerEnabled = true\r\ngetgenv().ZentaraPreVerified = { key = %q, plan = %q, ts = %s }\r\ntask.spawn(function()\r\n    if not game:IsLoaded() then game.Loaded:Wait() end\r\n    task.wait(3)\r\n    pcall(function()\r\n        local lp = game:GetService(\"Players\").LocalPlayer\r\n        if not lp.Character then lp.CharacterAdded:Wait() end\r\n    end)\r\n    task.wait(3)\r\n    local ok, err = pcall(function()\r\n        local reqFunc = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)\r\n        local scriptContent = nil\r\n        if reqFunc then\r\n            local ok2, resp = pcall(function()\r\n                return reqFunc({\r\n                    Url = %q,\r\n                    Method = \"GET\",\r\n                    Headers = {\r\n                        [\"User-Agent\"] = \"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/120.0.0.0\"\r\n                    }\r\n                })\r\n            end)\r\n            if ok2 and resp and resp.Body and #resp.Body > 100 then\r\n                scriptContent = resp.Body\r\n            end\r\n        end\r\n        if not scriptContent then\r\n            scriptContent = game:HttpGet(%q, true)\r\n        end\r\n        if scriptContent then\r\n            loadstring(scriptContent)()\r\n        end\r\n    end)\r\n    if not ok then\r\n        warn(\"[ZentaraHub] Auto-rejoin exec error: \" .. tostring(err))\r\n    end\r\nend)\r\n", currentKey, currentKey, currentPlan,
                            currentTs, scriptUrl, scriptUrl)
                    end

                    qot(autoExecStub)
                end
            end)


            local Players = game:GetService("Players")
            for attempt = 1, 10 do
                local ok = pcall(function()
                    if getgenv().AutoPrivateServerEnabled then
                        TeleportService:Teleport(LOBBY_PLACE_IDS[1], Players.LocalPlayer)
                    elseif #Players:GetPlayers() <= 1 then
                        TeleportService:Teleport(game.PlaceId, Players.LocalPlayer)
                    else
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
                    end
                end)
                if ok then break end
                task.wait(5)
            end
            Session.Rejoining = false
        end
    end)

    currentPlan           = tostring(getgenv().ZentaraPlan or "FREE"):upper()
    IsPlus                = (currentPlan ~= "FREE")
    IsPrime               = currentPlan:find("PRIME") ~= nil or
    (currentPlan:find("LIFETIME") ~= nil and not currentPlan:find("PLUS"))

    local scriptStartTime = os.time()
    Session.StartedAt     = scriptStartTime
    if IsPlus == false then
        task.spawn(function()
            local plrs = game:GetService("Players")
            while not plrs.LocalPlayer do task.wait(0.5) end
            while task.wait(5) do
                if os.time() - scriptStartTime >= 3600 then
                    warn(string.format(
                        "[Zentara Diagnostic] Free-plan expiry reached | execution=%s | age=%ss | plan=%s | autoPrivate=%s | loadedCount=%s",
                        tostring(_executionId),
                        tostring(os.time() - scriptStartTime),
                        tostring(getgenv().ZentaraPlan or "UNKNOWN"),
                        tostring(getgenv().AutoPrivateServerEnabled == true),
                        tostring(getgenv().ZentaraExecutionCount or 0)
                    ))
                    showDiagnosticNotification(
                        "Diagnostic: Script Expired",
                        string.format(
                            "Free-plan timer reached 3600 seconds.\nExecution: #%s | Plan: %s\nAuto-private: %s | Loaded: %s",
                            tostring(_executionId),
                            tostring(getgenv().ZentaraPlan or "UNKNOWN"),
                            tostring(getgenv().AutoPrivateServerEnabled == true),
                            tostring(getgenv().ZentaraExecutionCount or 0)
                        ),
                        15
                    )
                    pcall(function()
                        plrs.LocalPlayer:Kick("[ZentaraHub] Script Expired! Please re-execute the script.")
                    end)
                    break
                end
            end
        end)
    end

    windUiCode = ""
    if requestFunc then
        pcall(function()
            local res = requestFunc({ Url = "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua", Method = "GET" })
            if res and res.Body then windUiCode = res.Body end
        end)
    end

    currentPlan = tostring(getgenv().ZentaraPlan or (_debugActive and _debugPlan) or "FREE")
    :upper()
    IsPlus = (currentPlan ~= "FREE")
    IsPrime = (currentPlan:find("PRIME") ~= nil or (currentPlan:find("LIFETIME") ~= nil and currentPlan:find("PLUS") == nil))

    PlanText = "Free Plan"
    PlanColor = Color3.fromRGB(34, 197, 94)

    if currentPlan:find("PRIME") or (currentPlan:find("LIFETIME") and not currentPlan:find("PLUS")) then
        PlanText = (currentPlan == "LIFETIME" or currentPlan:find("LIFETIME")) and
        "Lifetime Plan" or "Prime Plan"
        PlanColor = Color3.fromRGB(59, 130, 246)
    elseif currentPlan:find("PLUS") or currentPlan == "WEEKLY" or currentPlan == "MONTHLY" then
        PlanText = "Plus+ Plan"
        PlanColor = Color3.fromRGB(168, 85, 247)
    elseif currentPlan == "GUEST" then
        PlanText = "Guest Key (Sharing)"
        PlanColor = Color3.fromRGB(234, 179, 8)
    elseif currentPlan ~= "FREE" then
        PlanText = currentPlan:sub(1, 1):upper() .. currentPlan:sub(2):lower() .. " Plan"
        PlanColor = Color3.fromRGB(59, 130, 246)
    end

    if currentPlan ~= "FREE" then
        IsPlus = true
    end

    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local CoreGui = game:GetService("CoreGui")
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")
    local Lighting = game:GetService("Lighting")
    local Workspace = game:GetService("Workspace")

    local LocalPlayer = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait() or
    Players.PlayerAdded:Wait()
    local Mouse = LocalPlayer and LocalPlayer:GetMouse()
    local Camera = Workspace.CurrentCamera or Workspace:FindFirstChildWhichIsA("Camera")
    if not Camera then error("Camera is unavailable; wait for the game to finish loading", 0) end
    do
        local cameraType, cameraSubject, fieldOfView = Camera.CameraType, Camera.CameraSubject, Camera.FieldOfView
        table.insert(Session.Cleanups, function()
            Camera.CameraType = cameraType; Camera.CameraSubject = cameraSubject; Camera.FieldOfView = fieldOfView
        end)
    end


    pcall(function()
        for _, gui in pairs(CoreGui:GetChildren()) do
            if gui.Name == "OneUI_Library" or gui.Name == "OneUI_Notifs" or gui.Name == "OneUI_HandshakeFX" then
                gui:Destroy() end
        end
    end)
    pcall(function()
        if LocalPlayer then
            local pGui = LocalPlayer:FindFirstChild("PlayerGui") or
            LocalPlayer:WaitForChild("PlayerGui", 3)
            if pGui then
                for _, gui in pairs(pGui:GetChildren()) do
                    if gui.Name == "OneUI_Library" or gui.Name == "OneUI_Notifs" or gui.Name == "OneUI_HandshakeFX" then
                        gui:Destroy() end
                end
            end
        end
    end)
    pcall(function()
        for _, effect in pairs(Lighting:GetChildren()) do
            if effect.Name == "Zentara_BlurEffect" then effect:Destroy() end
        end
    end)

    local Theme = {
        Background = Color3.fromRGB(15, 17, 23),
        Surface = Color3.fromRGB(24, 27, 36),
        SurfaceAlt = Color3.fromRGB(33, 38, 50),
        SurfacePress = Color3.fromRGB(42, 48, 64),
        Accent = Color3.fromRGB(37, 120, 245),
        AccentDim = Color3.fromRGB(24, 52, 98),
        Text = Color3.fromRGB(255, 255, 255),
        SubText = Color3.fromRGB(150, 158, 175),
        SectionHeader = Color3.fromRGB(115, 126, 148),
        Border = Color3.fromRGB(40, 45, 58),
        BorderHover = Color3.fromRGB(60, 85, 130),
        Shadow = Color3.fromRGB(0, 0, 0),


        Success = Color3.fromRGB(46, 204, 113),
        Warning = Color3.fromRGB(241, 196, 15),
        Error = Color3.fromRGB(235, 77, 75),
        Inactive = Color3.fromRGB(55, 60, 74),
        DangerBg = Color3.fromRGB(42, 20, 26),
        DangerBorder = Color3.fromRGB(95, 32, 42),
        DangerHover = Color3.fromRGB(58, 24, 32)
    }

    local Font = {
        Regular = Enum.Font.Gotham,
        Medium = Enum.Font.GothamMedium,
        Bold = Enum.Font.GothamBold,
        Mono = Enum.Font.RobotoMono
    }

    local TweenConfig = {
        Liquid = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        Fold = TweenInfo.new(0.26, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut),
        Spring = TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        Fast = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        Pulse = TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),

        ZoomOut12 = TweenInfo.new(1.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        ZoomIn09 = TweenInfo.new(0.9, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut),
        PuzzleSnap = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        PuzzlePack = TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    }


    local function GetZentaraLogo()
        local asset
        pcall(function()
            if getcustomasset and isfile and isfile("zentara_logo.png") then
                asset = getcustomasset("zentara_logo.png")
            elseif getsynasset and isfile and isfile("zentara_logo.png") then
                asset = getsynasset("zentara_logo.png")
            end
        end)
        return asset or "rbxthumb://type=Asset&id=83213486494635&w=150&h=150"
    end


    local IconMap = {
        ["Stats"] = "rbxthumb://type=Asset&id=10709770317&w=150&h=150",
        ["Autofarm"] = "rbxthumb://type=Asset&id=10747364031&w=150&h=150",
        ["Webhook"] = "rbxthumb://type=Asset&id=10734943902&w=150&h=150",
        ["Server Hop"] = "rbxthumb://type=Asset&id=10723404337&w=150&h=150",
        ["Minigame"] = "rbxthumb://type=Asset&id=10723395215&w=150&h=150",
        ["Environment"] = "rbxthumb://type=Asset&id=10709789810&w=150&h=150",
        ["Misc"]  = "rbxthumb://type=Asset&id=10734963400&w=150&h=150",
        ["Miscellaneous"] = "rbxthumb://type=Asset&id=10734963400&w=150&h=150",
        ["Others"]  = "rbxthumb://type=Asset&id=10723424838&w=150&h=150",
        ["Remaining Time"] = "rbxthumb://type=Asset&id=10709778546&w=150&h=150"
    }

    local StatIconMap = {
        ["Elapsed Time"] = "rbxthumb://type=Asset&id=10709778546&w=150&h=150",
        ["Time Left"] = "rbxthumb://type=Asset&id=10709778546&w=150&h=150",
        ["Total Earned"] = "rbxthumb://type=Asset&id=10709770317&w=150&h=150",
        ["Hourly Average"] = "rbxthumb://type=Asset&id=10734963400&w=150&h=150",
        ["Current Balance"] = "rbxthumb://type=Asset&id=10709789810&w=150&h=150",
        ["Target Goal"] = "rbxthumb://type=Asset&id=10723404337&w=150&h=150",
        ["Estimated Time (ETA)"] = "rbxthumb://type=Asset&id=10709778546&w=150&h=150",
        ["Daily Quota"] = "rbxthumb://type=Asset&id=10723424838&w=150&h=150",
        ["FPS"] = "rbxthumb://type=Asset&id=10747364031&w=150&h=150",
        ["Ping"] = "rbxthumb://type=Asset&id=10723404337&w=150&h=150",
        ["Script"] = "rbxthumb://type=Asset&id=10734963400&w=150&h=150",
        ["Plan"] = "rbxthumb://type=Asset&id=10723424838&w=150&h=150",
        ["Version"]  = "rbxthumb://type=Asset&id=10709778546&w=150&h=150",
        ["Executor"] = "rbxthumb://type=Asset&id=10734943902&w=150&h=150"
    }

    local function Create(className, properties)
        local inst = Instance.new(className)
        for k, v in pairs(properties) do inst[k] = v end
        if className == "ScreenGui" or className == "BlurEffect" then
            table.insert(Session.Cleanups, function() inst:Destroy() end)
        end
        return inst
    end

    local function TrackedText(str)
        if type(str) == "table" then
            str = str.Title or str.Name or str.Text or tostring(str)
        end
        str = tostring(str or "")
        local upper = str:upper()
        local result = ""
        for i = 1, #upper do
            result = result .. upper:sub(i, i) .. (i == #upper and "" or "  ")
        end
        return result
    end


    local blurEffect = Create("BlurEffect", {
        Name = "Zentara_BlurEffect",
        Parent = Lighting,
        Size = 0
    })

    local function SetBlur(enabled, customSize, duration)
        local target = enabled and (customSize or 16) or 0
        local tweenInfo = duration and TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) or
        TweenConfig.Liquid
        TweenService:Create(blurEffect, tweenInfo, { Size = target }):Play()
    end

    local function MakeDraggable(topbar, main)
        local dragging, dragInput, dragStart, startPos
        Session:Connect(topbar.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true; dragStart = input.Position; startPos = main.Position
                Session:Connect(input.Changed,
                    function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
            end
        end)
        Session:Connect(topbar.InputChanged, function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput =
                input end
        end)
        Session:Connect(UserInputService.InputChanged, function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                TweenService:Create(main, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale,
                        startPos.Y.Offset + delta.Y)
                }):Play()
            end
        end)
    end


    local function AddShadow(parent, intensity, offset)
        intensity = intensity or 0.08
        offset = offset or 3
        return Create("ImageLabel", {
            Name = "DropShadow",
            Parent = parent,
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(0.5, 0, 0.5, offset),
            Size = UDim2.new(1, 16, 1, 16),
            ZIndex = parent.ZIndex - 1,
            Image = "rbxassetid://6014261993",
            ImageColor3 = Theme.Shadow,
            ImageTransparency = 1 - intensity,
            SliceCenter = Rect.new(49, 49, 450, 450)
        })
    end

    local function CreateDexIcon(type, parent, color)
        local container = Create("Frame",
            { Name = "Icon_" .. type, Parent = parent, BackgroundTransparency = 1, Size = UDim2
            .new(1, 0, 1, 0) })
        if type == "Minimize" then
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position =
                UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 12, 0, 2) })
        elseif type == "Restore" then
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position =
                UDim2.new(0.5, 0, 0.5, -3), Size = UDim2.new(0, 10, 0, 2) })
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position =
                UDim2.new(0.5, 0, 0.5, 3), Size = UDim2.new(0, 10, 0, 2) })
        elseif type == "Close" then
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position =
                UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 14, 0, 2), Rotation = 45 })
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position =
                UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 14, 0, 2), Rotation = -45 })
        elseif type == "Maximize" then
            local t = 2; local l = 5
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, Position = UDim2.new(0.5, -6, 0.5,
                    -6), Size = UDim2.new(0, l, 0, t) })
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, Position = UDim2.new(0.5, -6, 0.5,
                    -6), Size = UDim2.new(0, t, 0, l) })
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position =
                UDim2.new(0.5, 6, 0.5, -6), Size = UDim2.new(0, l, 0, t) })
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position =
                UDim2.new(0.5, 6, 0.5, -6), Size = UDim2.new(0, t, 0, l) })
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position =
                UDim2.new(0.5, -6, 0.5, 6), Size = UDim2.new(0, l, 0, t) })
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position =
                UDim2.new(0.5, -6, 0.5, 6), Size = UDim2.new(0, t, 0, l) })
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 1), Position =
                UDim2.new(0.5, 6, 0.5, 6), Size = UDim2.new(0, l, 0, t) })
            Create("Frame",
                { Parent = container, BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 1), Position =
                UDim2.new(0.5, 6, 0.5, 6), Size = UDim2.new(0, t, 0, l) })
        end
        return container
    end

    local function ApplyMicroInteraction(element, scaleFactor)
        scaleFactor = scaleFactor or 0.97
        local uiScale = element:FindFirstChild("UIScale") or
        Create("UIScale", { Parent = element })

        Session:Connect(element.MouseEnter, function()
            TweenService:Create(uiScale, TweenConfig.Fast, { Scale = 1.012 }):Play()
        end)
        Session:Connect(element.MouseLeave, function()
            TweenService:Create(uiScale, TweenConfig.Fast, { Scale = 1 }):Play()
        end)

        if element:IsA("GuiButton") then
            Session:Connect(element.MouseButton1Down, function()
                TweenService:Create(uiScale, TweenConfig.Fast, { Scale = scaleFactor }):Play()
            end)
            Session:Connect(element.MouseButton1Up, function()
                TweenService:Create(uiScale, TweenConfig.Fast, { Scale = 1.012 }):Play()
            end)
        end
    end


    local function CreateParticles(parent)
        local container = Create("Frame",
            { Parent = parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 0, ClipsDescendants = true })
        local function SpawnParticle()
            local p = Create("Frame",
                { Parent = container, BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = math
                .random(80, 95) / 100, Size = UDim2.new(0, 3, 0, 3), Position = UDim2.new(math.random(), 0, 1.1, 0), BorderSizePixel = 0 })
            Create("UICorner", { Parent = p, CornerRadius = UDim.new(1, 0) })
            local duration = math.random(10, 18)
            local targetY = -0.2 - math.random() / 2
            local tw = TweenService:Create(p, TweenInfo.new(duration, Enum.EasingStyle.Linear),
                { Position = UDim2.new(math.random(), 0, targetY, 0), BackgroundTransparency = 1 })
            tw:Play()
            Session:Connect(tw.Completed, function()
                p:Destroy(); if container.Parent then SpawnParticle() end
            end)
        end
        for i = 1, 14 do spawn(function()
                task.wait(math.random() * 4); SpawnParticle()
            end) end
    end

    local function SpawnDispersalBurst(parent)
        for i = 1, 18 do
            local p = Create("Frame", {
                Parent = parent,
                BackgroundColor3 = Theme.Accent,
                BackgroundTransparency = 0.2,
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.new(0, math.random(4, 8), 0, math.random(4, 8)),
                BorderSizePixel = 0,
                ZIndex = 20
            })
            Create("UICorner", { Parent = p, CornerRadius = UDim.new(1, 0) })
            local angle = math.rad(math.random(0, 360))
            local dist = math.random(80, 220)
            local targetPos = UDim2.new(0.5, math.cos(angle) * dist, 0.5, math.sin(angle) * dist)

            local tw = TweenService:Create(p, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Position = targetPos, BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 0)
            })
            tw:Play()
            Session:Connect(tw.Completed, function() p:Destroy() end)
        end
    end

    local UI_SOUNDS = {
        Success = "rbxassetid://2027986581",
        Failed = "rbxassetid://86939106173895",
        Error = "rbxassetid://112503411915717",
        Warning = "rbxassetid://3579038991",
        OpenUI = "rbxassetid://94858228808749",
        MinimizeUI = "rbxassetid://8458410049",
        OpenAfterIntro = "rbxassetid://8503531171",
        Hover = "rbxassetid://68950866",
        Click = "rbxassetid://130785346",
        Toggle = "rbxassetid://6325514088"
    }

    local function playSound(sndType)
        task.spawn(function()
            pcall(function()
                local snd = Instance.new("Sound")
                snd.SoundId = UI_SOUNDS[sndType] or UI_SOUNDS.Click
                snd.Volume = 0.5
                local parent = nil; pcall(function() parent = gethui() end); if not parent then pcall(function() parent =
                        game:GetService("CoreGui") end) end
                if not parent then parent = workspace end
                snd.Parent = parent
                local deadline = os.clock() + 5
                while not snd.IsLoaded and os.clock() < deadline and Session.Active do task.wait(0.1) end
                if not snd.IsLoaded then
                    snd:Destroy(); return
                end
                snd:Play()
                task.delay(snd.TimeLength + 1, function()
                    pcall(function() snd:Destroy() end)
                end)
            end)
        end)
    end

    local OneUI = {}


    function OneUI:Notify(options)
        return ZentaraNotify(options)
    end

    function OneUI:CreateWindow(options)
        local title = options.Title or "Zentara Hub"
        local guiName = "OneUI_Library"
        pcall(function()
            if CoreGui:FindFirstChild(guiName) then CoreGui[guiName]:Destroy() end
            if CoreGui:FindFirstChild("OneUI_Notifs") then CoreGui["OneUI_Notifs"]
                    :Destroy() end
            if CoreGui:FindFirstChild("OneUI_HandshakeFX") then CoreGui["OneUI_HandshakeFX"]
                    :Destroy() end
        end)
        local screenGui = Create("ScreenGui",
            { Name = guiName, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true })

        local parentGui = nil
        pcall(function()
            if gethui then
                parentGui = gethui()
            elseif syn and syn.protect_gui then
                syn.protect_gui(screenGui)
                parentGui = CoreGui
            else
                parentGui = CoreGui
            end
        end)
        if parentGui then pcall(function() screenGui.Parent = parentGui end) end
        if not screenGui.Parent then
            pcall(function()
                local pGui = LocalPlayer and
                (LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5))
                if pGui then screenGui.Parent = pGui end
            end)
        end
        if not screenGui.Parent then pcall(function() screenGui.Parent = CoreGui end) end


        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
        local maxAvailW = math.max(400, vp.X - 32)
        local maxAvailH = math.max(300, vp.Y - 32)

        local initialDefW = math.min(780, maxAvailW)
        local initialDefH = math.min(480, maxAvailH)
        local minW = math.min(620, maxAvailW)
        local minH = math.min(360, maxAvailH)
        local pillW = math.min(580, maxAvailW)


        local defaultSize = UDim2.new(0, initialDefW, 0, initialDefH)
        local normalSize = UDim2.new(0, initialDefW, 0, initialDefH)
        local normalPos = UDim2.new(0.5, 0, 0.5, 0)
        local fullSize = UDim2.new(1, -48, 1, -48)
        local miniSize = UDim2.new(0, pillW, 0, 48)
        local preMaxSize = nil

        local isMinimized = false; local isMaximized = false; local isOpen = true
        local Window = { CurrentTab = nil, Tabs = {}, SearchableCards = {}, SidebarButtons = {} }

        local mainFrame = Create("Frame", {
            Name = "Main",
            Parent = screenGui,
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Theme.Background,
            BackgroundTransparency = 0.12,
            Position = normalPos,
            Size = normalSize,
            ClipsDescendants = true,
            Visible = false
        })
        local mainCorner = Create("UICorner", { Parent = mainFrame, CornerRadius = UDim.new(0, 18) })
        local mainStroke = Create("UIStroke",
            { Parent = mainFrame, Color = Theme.Border, Thickness = 1.2, Transparency = 0.35 })


        local mainShadow = AddShadow(mainFrame, 0.08, 4)
        mainShadow.Size = UDim2.new(1, 16, 1, 16)

        local particlesHolder = Create("Frame",
            { Parent = mainFrame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ClipsDescendants = true })
        Create("UICorner", { Parent = particlesHolder, CornerRadius = UDim.new(0, 18) })
        CreateParticles(particlesHolder)


        local floatingBadge = Create("TextButton", {
            Name = "Zentara_FloatingLauncher",
            Parent = screenGui,
            BackgroundColor3 = Theme.Background,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 24, 0.5, 0),
            Size = UDim2.new(0, 46, 0, 46),
            Text = "",
            AutoButtonColor = false,
            Visible = false
        })
        Create("UICorner", { Parent = floatingBadge, CornerRadius = UDim.new(1, 0) })
        Create("UIStroke",
            { Parent = floatingBadge, Color = Theme.Accent, Thickness = 1.8, Transparency = 0.2 })

        local badgeLogo = Create("ImageLabel", {
            Parent = floatingBadge,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(0, 30, 0, 30),
            Image = GetZentaraLogo(),
            ImageColor3 = Color3.fromRGB(255, 255, 255)
        })
        Create("UICorner", { Parent = badgeLogo, CornerRadius = UDim.new(0, 8) })
        ApplyMicroInteraction(floatingBadge, 0.92)
        MakeDraggable(floatingBadge, floatingBadge)


        local topBar = Create("Frame",
            { Name = "TopBar", Parent = mainFrame, BackgroundTransparency = 1, Size = UDim2.new(1,
                0, 0, 72) })
        MakeDraggable(topBar, mainFrame)


        local titleContainer = Create("Frame",
            { Parent = topBar, BackgroundTransparency = 1, Position = UDim2.new(0, 20, 0.5, -15), Size = UDim2.new(0, 170,
                0, 30) })

        local logoIcon = Create("ImageLabel", {
            Parent = titleContainer,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(0, 28, 0, 28),
            Image = GetZentaraLogo(),
            ImageColor3 = Color3.fromRGB(255, 255, 255)
        })
        Create("UICorner", { Parent = logoIcon, CornerRadius = UDim.new(0, 8) })

        local titleMainLbl = Create("TextLabel", {
            Name = "Title",
            Parent = titleContainer,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 36, 0.5, -14),
            Size = UDim2.new(1, -36, 0, 28),
            Font = Font.Bold,
            Text = title,
            TextColor3 = Theme.Text,
            TextSize = 18,
            TextXAlignment = Enum.TextXAlignment.Left
        })


        local liveStatusChip = Create("Frame", {
            Name = "LiveStatusChip",
            Parent = topBar,
            BackgroundColor3 = Theme.Surface,
            BackgroundTransparency = 0.2,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(0, 180, 0, 28),
            Visible = false
        })
        Create("UICorner", { Parent = liveStatusChip, CornerRadius = UDim.new(1, 0) })
        Create("UIStroke",
            { Parent = liveStatusChip, Color = Theme.Border, Thickness = 1, Transparency = 0.5 })

        local statusPillDot = Create("Frame", {
            Parent = liveStatusChip,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 10, 0.5, 0),
            Size = UDim2.new(0, 8, 0, 8),
            BackgroundColor3 = Theme.Success,
            BorderSizePixel = 0
        })
        Create("UICorner", { Parent = statusPillDot, CornerRadius = UDim.new(1, 0) })
        TweenService:Create(statusPillDot, TweenConfig.Pulse, { BackgroundTransparency = 0.6 }):Play()

        local statusPillText = Create("TextLabel", {
            Parent = liveStatusChip,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 24, 0, 0),
            Size = UDim2.new(1, -30, 1, 0),
            Font = Font.Bold,
            Text = "Active - Ready",
            TextColor3 = Theme.Text,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd
        })


        local searchBoxFrame = Create("Frame", {
            Name = "SearchBar",
            Parent = topBar,
            BackgroundColor3 = Theme.Surface,
            BackgroundTransparency = 0.1,
            Position = UDim2.new(0, 210, 0.5, -17),
            Size = UDim2.new(1, -380, 0, 34)
        })
        Create("UISizeConstraint",
            { Parent = searchBoxFrame, MaxSize = Vector2.new(310, 34), MinSize = Vector2.new(100, 34) })
        Create("UICorner", { Parent = searchBoxFrame, CornerRadius = UDim.new(1, 0) })
        Create("UIStroke",
            { Parent = searchBoxFrame, Color = Theme.Border, Thickness = 1, Transparency = 0.5 })

        local searchIcon = Create("ImageLabel", {
            Parent = searchBoxFrame,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 12, 0.5, -7),
            Size = UDim2.new(0, 14, 0, 14),
            Image = "rbxasset://textures/ui/SearchIcon.png",
            ImageColor3 = Theme.SubText
        })
        local searchInput = Create("TextBox", {
            Parent = searchBoxFrame,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 34, 0, 0),
            Size = UDim2.new(1, -44, 1, 0),
            Font = Font.Regular,
            Text = "",
            PlaceholderText = "Search features...",
            PlaceholderColor3 = Theme.SubText,
            TextColor3 = Theme.Text,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false
        })


        local rightControlsHolder = Create("Frame", {
            Name = "RightControlsHolder",
            Parent = topBar,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -16, 0.5, 0),
            Size = UDim2.new(0, 150, 0, 32)
        })
        Create("UIListLayout", {
            Parent = rightControlsHolder,
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8)
        })


        local miniUserChip = Create("Frame", {
            Name = "MiniUserChip",
            Parent = rightControlsHolder,
            BackgroundColor3 = Theme.Surface,
            BackgroundTransparency = 0.2,
            Size = UDim2.new(0, 30, 0, 30),
            LayoutOrder = 1,
            Visible = false
        })
        Create("UICorner", { Parent = miniUserChip, CornerRadius = UDim.new(1, 0) })
        Create("UIStroke",
            { Parent = miniUserChip, Color = Theme.Border, Thickness = 1, Transparency = 0.5 })

        local miniAvatar = Create("ImageLabel", {
            Parent = miniUserChip,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(0, 24, 0, 24),
            Image = "rbxthumb://type=AvatarHeadShot&id=" ..
            tostring(LocalPlayer and LocalPlayer.UserId or 0) .. "&w=100&h=100"
        })
        Create("UICorner", { Parent = miniAvatar, CornerRadius = UDim.new(1, 0) })

        local miniStatusDot = Create("Frame", {
            Parent = miniUserChip,
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, 0, 1, 0),
            Size = UDim2.new(0, 8, 0, 8),
            BackgroundColor3 = PlanColor or Theme.Success,
            BorderSizePixel = 0
        })
        Create("UICorner", { Parent = miniStatusDot, CornerRadius = UDim.new(1, 0) })


        local windowControls = Create("Frame", {
            Name = "WindowControls",
            Parent = rightControlsHolder,
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 106, 0, 32),
            LayoutOrder = 2
        })
        Create("UIListLayout",
            { Parent = windowControls, FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum
            .HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) })

        local minBtn = Create("TextButton",
            { Name = "Minimize", Parent = windowControls, BackgroundColor3 = Theme.SurfaceAlt, BackgroundTransparency = 1, Size =
            UDim2.new(0, 28, 0, 28), Text = "", LayoutOrder = 1, AutoButtonColor = false })
        Create("UICorner", { Parent = minBtn, CornerRadius = UDim.new(1, 0) })
        local minIconFrame = Create("Frame",
            { Name = "MinIconHolder", Parent = minBtn, BackgroundTransparency = 1, Size = UDim2.new(1, 0,
                1, 0) })

        local function renderMinIcon(isMin)
            minIconFrame:ClearAllChildren()
            if isMin then
                Create("Frame",
                    { Parent = minIconFrame, BackgroundColor3 = Theme.SubText, BorderSizePixel = 0, AnchorPoint = Vector2
                    .new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -3), Size = UDim2.new(0, 10, 0, 2) })
                Create("Frame",
                    { Parent = minIconFrame, BackgroundColor3 = Theme.SubText, BorderSizePixel = 0, AnchorPoint = Vector2
                    .new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 3), Size = UDim2.new(0, 10, 0, 2) })
            else
                Create("Frame",
                    { Parent = minIconFrame, BackgroundColor3 = Theme.SubText, BorderSizePixel = 0, AnchorPoint = Vector2
                    .new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 12, 0, 2) })
            end
        end
        renderMinIcon(false)

        Session:Connect(minBtn.MouseEnter, function()
            TweenService:Create(minBtn, TweenConfig.Fast, { BackgroundTransparency = 0.2 }):Play()
            for _, f in pairs(minIconFrame:GetChildren()) do TweenService:Create(f, TweenConfig.Fast,
                    { BackgroundColor3 = Theme.Text }):Play() end
        end)
        Session:Connect(minBtn.MouseLeave, function()
            TweenService:Create(minBtn, TweenConfig.Fast, { BackgroundTransparency = 1 }):Play()
            for _, f in pairs(minIconFrame:GetChildren()) do TweenService:Create(f, TweenConfig.Fast,
                    { BackgroundColor3 = Theme.SubText }):Play() end
        end)

        local maxBtn = Create("TextButton",
            { Name = "Maximize", Parent = windowControls, BackgroundColor3 = Theme.SurfaceAlt, BackgroundTransparency = 1, Size =
            UDim2.new(0, 28, 0, 28), Text = "", LayoutOrder = 2, AutoButtonColor = false })
        Create("UICorner", { Parent = maxBtn, CornerRadius = UDim.new(1, 0) })
        local maxDexIcon = CreateDexIcon("Maximize", maxBtn, Theme.SubText)
        Session:Connect(maxBtn.MouseEnter, function()
            TweenService:Create(maxBtn, TweenConfig.Fast, { BackgroundTransparency = 0.2 }):Play()
            for _, f in pairs(maxDexIcon:GetChildren()) do TweenService:Create(f, TweenConfig.Fast,
                    { BackgroundColor3 = Theme.Text }):Play() end
        end)
        Session:Connect(maxBtn.MouseLeave, function()
            TweenService:Create(maxBtn, TweenConfig.Fast, { BackgroundTransparency = 1 }):Play()
            for _, f in pairs(maxDexIcon:GetChildren()) do TweenService:Create(f, TweenConfig.Fast,
                    { BackgroundColor3 = Theme.SubText }):Play() end
        end)

        local closeBtn = Create("TextButton",
            { Name = "Close", Parent = windowControls, BackgroundColor3 = Theme.Error, BackgroundTransparency = 1, Size =
            UDim2.new(0, 28, 0, 28), Text = "", LayoutOrder = 3, AutoButtonColor = false })
        Create("UICorner", { Parent = closeBtn, CornerRadius = UDim.new(1, 0) })
        local closeDexIcon = CreateDexIcon("Close", closeBtn, Theme.SubText)
        Session:Connect(closeBtn.MouseEnter, function()
            TweenService:Create(closeBtn, TweenConfig.Fast, { BackgroundTransparency = 0.2 }):Play()
            for _, f in pairs(closeDexIcon:GetChildren()) do TweenService:Create(f, TweenConfig.Fast,
                    { BackgroundColor3 = Color3.fromRGB(255, 255, 255) }):Play() end
        end)
        Session:Connect(closeBtn.MouseLeave, function()
            TweenService:Create(closeBtn, TweenConfig.Fast, { BackgroundTransparency = 1 }):Play()
            for _, f in pairs(closeDexIcon:GetChildren()) do TweenService:Create(f, TweenConfig.Fast,
                    { BackgroundColor3 = Theme.SubText }):Play() end
        end)

        local body = Create("Frame",
            { Name = "Body", Parent = mainFrame, BackgroundTransparency = 1, Position = UDim2
            .new(0, 0, 0, 72), Size = UDim2.new(1, 0, 1, -72), ClipsDescendants = true })


        local resizeGrip = Create("TextButton", {
            Name = "ResizeGrip",
            Parent = mainFrame,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -2, 1, -2),
            Size = UDim2.new(0, 20, 0, 20),
            Text = "",
            AutoButtonColor = false,
            ZIndex = 60
        })
        local gripDot1 = Create("Frame",
            { Parent = resizeGrip, BackgroundColor3 = Theme.SubText, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 1), Position =
            UDim2.new(1, -4, 1, -4), Size = UDim2.new(0, 3, 0, 3) })
        Create("UICorner", { Parent = gripDot1, CornerRadius = UDim.new(1, 0) })
        local gripDot2 = Create("Frame",
            { Parent = resizeGrip, BackgroundColor3 = Theme.SubText, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 1), Position =
            UDim2.new(1, -9, 1, -4), Size = UDim2.new(0, 3, 0, 3) })
        Create("UICorner", { Parent = gripDot2, CornerRadius = UDim.new(1, 0) })
        local gripDot3 = Create("Frame",
            { Parent = resizeGrip, BackgroundColor3 = Theme.SubText, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 1), Position =
            UDim2.new(1, -4, 1, -9), Size = UDim2.new(0, 3, 0, 3) })
        Create("UICorner", { Parent = gripDot3, CornerRadius = UDim.new(1, 0) })

        Session:Connect(resizeGrip.MouseEnter, function()
            TweenService:Create(gripDot1, TweenConfig.Fast, { BackgroundColor3 = Theme.Accent }):Play()
            TweenService:Create(gripDot2, TweenConfig.Fast, { BackgroundColor3 = Theme.Accent }):Play()
            TweenService:Create(gripDot3, TweenConfig.Fast, { BackgroundColor3 = Theme.Accent }):Play()
        end)
        Session:Connect(resizeGrip.MouseLeave, function()
            TweenService:Create(gripDot1, TweenConfig.Fast, { BackgroundColor3 = Theme.SubText }):Play()
            TweenService:Create(gripDot2, TweenConfig.Fast, { BackgroundColor3 = Theme.SubText }):Play()
            TweenService:Create(gripDot3, TweenConfig.Fast, { BackgroundColor3 = Theme.SubText }):Play()
        end)

        local isResizing = false; local resizeStartPos, startWindowSize
        Session:Connect(resizeGrip.InputBegan, function(input)
            if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and (not isMinimized and not isMaximized) then
                isResizing = true
                resizeStartPos = input.Position
                startWindowSize = Vector2.new(mainFrame.AbsoluteSize.X, mainFrame.AbsoluteSize.Y)
                Session:Connect(input.Changed, function()
                    if input.UserInputState == Enum.UserInputState.End then
                        isResizing = false
                        local safeW = math.clamp(mainFrame.AbsoluteSize.X, minW, 1360)
                        local safeH = math.clamp(mainFrame.AbsoluteSize.Y, minH, 860)
                        normalSize = UDim2.new(0, safeW, 0, safeH)
                    end
                end)
            end
        end)
        Session:Connect(UserInputService.InputChanged, function(input)
            if isResizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - resizeStartPos
                local newW = math.clamp(startWindowSize.X + delta.X, minW, 1360)
                local newH = math.clamp(startWindowSize.Y + delta.Y, minH, 860)
                mainFrame.Size = UDim2.new(0, newW, 0, newH)
            end
        end)


        local function playPuzzleAssembly()
            for idx, btnData in ipairs(Window.SidebarButtons) do
                btnData.Button.Position = UDim2.new(0, -45, 0, 0)
                btnData.Button.BackgroundTransparency = 1
                btnData.TitleLbl.TextTransparency = 1
                if btnData.IconLbl then btnData.IconLbl.ImageTransparency = 1 end
                if btnData.PillIndicator then btnData.PillIndicator.BackgroundTransparency = 1 end

                spawn(function()
                    task.wait(0.04 * idx)
                    local isSelected = (Window.CurrentTab == btnData.Title)
                    TweenService:Create(btnData.Button, TweenConfig.PuzzleSnap, {
                        Position = UDim2.new(0, 0, 0, 0),
                        BackgroundTransparency = isSelected and 0 or 1
                    }):Play()
                    TweenService:Create(btnData.TitleLbl, TweenConfig.Fast, {
                        TextTransparency = 0,
                        TextColor3 = isSelected and Theme.Text or Theme.SubText
                    }):Play()
                    if btnData.IconLbl then
                        TweenService:Create(btnData.IconLbl, TweenConfig.Fast, {
                            ImageTransparency = 0,
                            ImageColor3 = isSelected and Theme.Text or Theme.SubText
                        }):Play()
                    end
                    if btnData.PillIndicator then
                        TweenService:Create(btnData.PillIndicator, TweenConfig.Fast,
                            { BackgroundTransparency = isSelected and 0 or 1 }):Play()
                    end
                end)
            end
        end


        local function playPuzzleDisassembly()
            local count = #Window.SidebarButtons
            for idx = count, 1, -1 do
                local btnData = Window.SidebarButtons[idx]
                local delayIdx = count - idx
                spawn(function()
                    task.wait(0.025 * delayIdx)
                    TweenService:Create(btnData.Button, TweenConfig.PuzzlePack, {
                        Position = UDim2.new(0, -45, 0, 0),
                        BackgroundTransparency = 1
                    }):Play()
                    TweenService:Create(btnData.TitleLbl, TweenConfig.Fast, { TextTransparency = 1 }):Play()
                    if btnData.IconLbl then TweenService:Create(btnData.IconLbl, TweenConfig.Fast,
                            { ImageTransparency = 1 }):Play() end
                    if btnData.PillIndicator then TweenService:Create(btnData.PillIndicator, TweenConfig.Fast,
                            { BackgroundTransparency = 1 }):Play() end
                end)
            end
        end


        local function setMinimizeState(minimized)
            isMinimized = minimized
            if isMinimized then
                playSound("MinimizeUI")
                body.Visible = false
                searchBoxFrame.Visible = false
                maxBtn.Visible = false
                resizeGrip.Visible = false
                liveStatusChip.Visible = true
                miniUserChip.Visible = true

                renderMinIcon(true)

                TweenService:Create(topBar, TweenConfig.Liquid, { Size = UDim2.new(1, 0, 1, 0) }):Play()
                TweenService:Create(mainCorner, TweenConfig.Liquid, { CornerRadius = UDim.new(1, 0) }):Play()
                TweenService:Create(mainShadow, TweenConfig.Liquid, { Size = UDim2.new(1, 14, 1, 14) }):Play()
                TweenService:Create(mainFrame, TweenConfig.Liquid, { Size = miniSize }):Play()

                OneUI:Notify({ Title = "Zentara Hub", Desc = "Minimized to Dynamic Pill bar", Duration = 2.5 })
            else
                playSound("OpenUI")
                body.Visible = true
                searchBoxFrame.Visible = true
                maxBtn.Visible = true
                resizeGrip.Visible = true
                liveStatusChip.Visible = false
                miniUserChip.Visible = false

                renderMinIcon(false)

                local targetSize = isMaximized and fullSize or normalSize
                local targetRadius = isMaximized and UDim.new(0, 12) or UDim.new(0, 18)

                TweenService:Create(topBar, TweenConfig.Liquid, { Size = UDim2.new(1, 0, 0, 72) }):Play()
                TweenService:Create(mainCorner, TweenConfig.Liquid, { CornerRadius = targetRadius }):Play()
                TweenService:Create(mainShadow, TweenConfig.Liquid, { Size = UDim2.new(1, 16, 1, 16) }):Play()
                TweenService:Create(mainFrame, TweenConfig.Liquid, { Size = targetSize }):Play()

                playPuzzleAssembly()
            end
        end


        local function toggleUI(open)
            if open == nil then isOpen = not isOpen else isOpen = open == true end
            if isOpen then
                floatingBadge.Visible = false
                mainFrame.Visible = true
                SetBlur(true)

                if isMinimized then
                    body.Visible = false
                    searchBoxFrame.Visible = false
                    maxBtn.Visible = false
                    resizeGrip.Visible = false
                    liveStatusChip.Visible = true
                    miniUserChip.Visible = true

                    topBar.Size = UDim2.new(1, 0, 1, 0)
                    mainCorner.CornerRadius = UDim.new(1, 0)

                    mainFrame.Size = UDim2.new(0, pillW, 0, 4)
                    mainFrame.Position = normalPos
                    mainFrame.BackgroundTransparency = 0.12
                    TweenService:Create(mainFrame, TweenConfig.Spring, { Size = miniSize, Position = normalPos }):Play()
                else
                    body.Visible = true
                    local targetSize = isMaximized and fullSize or normalSize
                    if isMaximized then
                        mainFrame.Size = UDim2.new(1, -48, 0, 4)
                    else
                        mainFrame.Size = UDim2.new(0, normalSize.X.Offset, 0, 4)
                    end
                    mainFrame.Position = normalPos
                    mainFrame.BackgroundTransparency = 0.12

                    local unfoldTw = TweenService:Create(mainFrame, TweenConfig.Spring, {
                        Size = targetSize,
                        Position = normalPos
                    })
                    unfoldTw:Play()

                    playPuzzleAssembly()

                    local activeTab = Window.Tabs[Window.CurrentTab]
                    if activeTab then
                        activeTab.CanvasGroup.Visible = true
                        activeTab.CanvasGroup.Position = UDim2.new(0, 25, 0, 15)
                        task.wait(0.15)
                        TweenService:Create(activeTab.CanvasGroup, TweenConfig.Spring, {
                            Position = UDim2.new(0, 0, 0, 0)
                        }):Play()
                    end
                end
            else
                SetBlur(false)
                SpawnDispersalBurst(mainFrame)

                if not isMinimized then
                    local activeTab = Window.Tabs[Window.CurrentTab]
                    if activeTab then
                        TweenService:Create(activeTab.CanvasGroup, TweenConfig.Fast, {
                            Position = UDim2.new(0, 30, 0, 15)
                        }):Play()
                    end
                    playPuzzleDisassembly()
                    task.wait(0.22)
                end

                local targetFoldSize = UDim2.new(0, pillW, 0, 4)
                if not isMinimized then
                    if isMaximized then
                        targetFoldSize = UDim2.new(1, -48, 0, 4)
                    else
                        targetFoldSize = UDim2.new(0, normalSize.X.Offset, 0, 4)
                    end
                end

                local foldTw = TweenService:Create(mainFrame, TweenConfig.Fold, {
                    Size = targetFoldSize,
                    Position = normalPos
                })
                foldTw:Play()
                Session:Connect(foldTw.Completed, function()
                    if not isOpen then
                        local shrinkTw = TweenService:Create(mainFrame, TweenConfig.Fast, {
                            Size = UDim2.new(0, 0, 0, 0),
                            Position = UDim2.new(0, 24, 0.5, 0),
                            BackgroundTransparency = 1
                        })
                        shrinkTw:Play()
                        Session:Connect(shrinkTw.Completed, function()
                            if not isOpen then
                                mainFrame.Visible = false
                                floatingBadge.Visible = true
                                floatingBadge.Size = UDim2.new(0, 0, 0, 0)
                                TweenService:Create(floatingBadge, TweenConfig.Spring, { Size = UDim2.new(0, 46, 0, 46) })
                                    :Play()
                            end
                        end)
                    end
                end)
            end
        end

        Session:Connect(floatingBadge.MouseButton1Click, function() toggleUI(true) end)

        Session:Connect(minBtn.MouseButton1Click, function()
            setMinimizeState(not isMinimized)
        end)

        Session:Connect(maxBtn.MouseButton1Click, function()
            if isMinimized then return end
            isMaximized = not isMaximized
            resizeGrip.Visible = not isMaximized

            if isMaximized then
                preMaxSize = mainFrame.Size
            end

            local restoreSize = (not isMaximized) and (preMaxSize or normalSize) or fullSize

            TweenService:Create(mainCorner, TweenConfig.Liquid, {
                CornerRadius = isMaximized and UDim.new(0, 12) or UDim.new(0, 18)
            }):Play()

            TweenService:Create(mainFrame, TweenConfig.Liquid, {
                Size = restoreSize,
                Position = normalPos
            }):Play()

            if not isMaximized then
                normalSize = preMaxSize or normalSize
            end
        end)

        Session:Connect(closeBtn.MouseButton1Click, function()
            toggleUI(false)
            OneUI:Notify({ Title = "Zentara Hub", Desc = "Minimized to Launcher badge / RightControl", Duration = 3 })
        end)

        Session:Connect(UserInputService.InputBegan, function(input, gpe)
            if not gpe and input.KeyCode == (Session.ToggleKey or Enum.KeyCode.RightControl) then
                toggleUI()
            end
        end)


        function Window:SetStatus(text, statusType)
            statusPillText.Text = text or "Active - Ready"
            local col = Theme.Success
            if statusType == "Warning" then
                col = Theme.Warning
            elseif statusType == "Error" then
                col = Theme.Error
            elseif statusType == "Accent" then
                col = Theme.Accent
            elseif statusType == "Success" then
                col = Theme.Success
            end
            TweenService:Create(statusPillDot, TweenConfig.Fast, { BackgroundColor3 = col }):Play()
        end

        function Window:Notify(opts)
            OneUI:Notify(opts)
        end

        function Window:Dialog(dOptions)
            if Window.ActiveDialog then Window.ActiveDialog:Destroy() end
            local shade = Create("TextButton",
                { Parent = screenGui, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, Text =
                "", AutoButtonColor = false, ZIndex = 200 })
            Window.ActiveDialog = shade
            local panel = Create("Frame",
                { Parent = shade, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2
                .new(0.8, 0, 0, 230), BackgroundColor3 = Theme.Surface, ZIndex = 201 })
            Create("UISizeConstraint", { Parent = panel, MaxSize = Vector2.new(460, 230) })
            Create("UICorner", { Parent = panel, CornerRadius = UDim.new(0, 12) })
            Create("TextLabel",
                { Parent = panel, Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 28), BackgroundTransparency = 1, Font =
                Font.Bold, TextSize = 18, TextColor3 = Theme.Text, Text = tostring(dOptions.Title or
                "Alert"), ZIndex = 202 })
            Create("TextLabel",
                { Parent = panel, Position = UDim2.fromOffset(16, 48), Size = UDim2.new(1, -32, 0, 110), BackgroundTransparency = 1, Font =
                Font.Regular, TextSize = 14, TextColor3 = Theme.SubText, TextWrapped = true, Text = tostring(dOptions
                .Content or dOptions.Desc or ""), ZIndex = 202 })
            local buttons = dOptions.Buttons or { { Title = "OK" } }
            if #buttons == 0 then buttons = { { Title = "OK" } } end
            local row = Create("Frame",
                { Parent = panel, Position = UDim2.new(0, 16, 1, -56), Size = UDim2.new(1, -32, 0, 40), BackgroundTransparency = 1, ZIndex = 202 })
            Create("UIListLayout",
                { Parent = row, FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalAlignment =
                Enum.HorizontalAlignment.Right })
            for _, option in ipairs(buttons) do
                local button = Create("TextButton",
                    { Parent = row, Size = UDim2.new(1 / #buttons, -8, 1, 0), BackgroundColor3 = Theme.Accent, TextColor3 =
                    Theme.Text, Font = Font.Bold, TextSize = 14, Text = tostring(option.Title or
                    "OK"), ZIndex = 203 })
                Session:Connect(button.Activated, function()
                    if Window.ActiveDialog ~= shade then return end
                    Window.ActiveDialog = nil
                    shade:Destroy()
                    if option.Callback then option.Callback() end
                end)
            end
        end

        function Window:SelectTab(tabId)
            local data
            if type(tabId) == "number" then
                local button = Window.SidebarButtons[tabId]
                data = button and Window.Tabs[button.Title]
            else
                data = Window.Tabs[tabId]
            end
            if data and data.Activate then
                data.Activate(); return true
            end
            return false
        end

        local sidebarContainer = Create("Frame",
            { Name = "SidebarContainer", Parent = body, BackgroundTransparency = 1, Size = UDim2.new(0, 204,
                1, 0) })
        local sidebar = Create("ScrollingFrame",
            { Name = "Sidebar", Parent = sidebarContainer, BackgroundTransparency = 1, Position =
            UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 1, -58), ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0,
                0) })
        local sidebarLayout = Create("UIListLayout",
            { Parent = sidebar, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) })
        Create("UIPadding",
            { Parent = sidebar, PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 2), PaddingBottom =
            UDim.new(0, 6) })


        local sidebarFooter = Create("Frame", {
            Name = "SidebarFooter",
            Parent = sidebarContainer,
            BackgroundColor3 = Theme.Surface,
            BackgroundTransparency = 0.3,
            Position = UDim2.new(0, 20, 1, -50),
            Size = UDim2.new(1, -30, 0, 42)
        })
        Create("UICorner", { Parent = sidebarFooter, CornerRadius = UDim.new(0, 10) })
        Create("UIStroke",
            { Parent = sidebarFooter, Color = Theme.Border, Thickness = 1, Transparency = 0.6 })

        local userAvatar = Create("ImageLabel", {
            Parent = sidebarFooter,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 8, 0.5, -13),
            Size = UDim2.new(0, 26, 0, 26),
            Image = "rbxthumb://type=AvatarHeadShot&id=" ..
            tostring(LocalPlayer and LocalPlayer.UserId or 0) .. "&w=100&h=100"
        })
        Create("UICorner", { Parent = userAvatar, CornerRadius = UDim.new(1, 0) })

        Create("TextLabel", {
            Parent = sidebarFooter,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 40, 0, 5),
            Size = UDim2.new(1, -44, 0, 16),
            Font = Font.Bold,
            Text = LocalPlayer and (LocalPlayer.DisplayName or LocalPlayer.Name) or "User",
            TextColor3 = Theme.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd
        })
        local planBadgeLbl = Create("TextLabel", {
            Parent = sidebarFooter,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 40, 0, 20),
            Size = UDim2.new(1, -44, 0, 14),
            Font = Font.Bold,
            Text = "* " .. tostring(PlanText or "Free Plan"),
            TextColor3 = PlanColor or Theme.Success,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd
        })

        function Window:SetUserPlan(pText, pCol)
            if planBadgeLbl then
                planBadgeLbl.Text = "* " .. tostring(pText)
                if pCol then planBadgeLbl.TextColor3 = pCol end
            end
        end

        Create("Frame",
            { Name = "Divider", Parent = body, BackgroundColor3 = Theme.Border, BackgroundTransparency = 0.5, BorderSizePixel = 0, Position =
            UDim2.new(0, 204, 0, 8), Size = UDim2.new(0, 1, 1, -24) })

        local contentContainer = Create("Frame",
            { Name = "ContentContainer", Parent = body, BackgroundTransparency = 1, Position = UDim2.new(0, 205,
                0, 0), Size = UDim2.new(1, -205, 1, 0), ClipsDescendants = true })


        local searchResultsGroup = Create("Frame", {
            Name = "GlobalSearchResults_Group",
            Parent = contentContainer,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            Visible = false
        })
        local searchResultsScroll = Create("ScrollingFrame", {
            Name = "SearchResultsScroll",
            Parent = searchResultsGroup,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            ScrollBarThickness = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0)
        })
        Create("UIPadding",
            { Parent = searchResultsScroll, PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24), PaddingTop =
            UDim.new(0, 8), PaddingBottom = UDim.new(0, 36) })
        local searchResultsLayout = Create("UIListLayout",
            { Parent = searchResultsScroll, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) })

        local noResultsLabel = Create("TextLabel", {
            Parent = searchResultsScroll,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 100),
            Font = Font.Medium,
            Text = "No features match your search.",
            TextColor3 = Theme.SubText,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Center,
            Visible = false
        })

        Session:Connect(searchResultsLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
            searchResultsScroll.CanvasSize = UDim2.new(0, 0, 0, searchResultsLayout.AbsoluteContentSize.Y + 48)
        end)

        local tabCount = 0


        Session:Connect(searchInput:GetPropertyChangedSignal("Text"), function()
            local query = searchInput.Text:lower():gsub("^%s*(.-)%s*$", "%1")
            if query == "" then
                for _, cardData in ipairs(Window.SearchableCards) do
                    cardData.Frame.Parent = cardData.OriginalParent
                    cardData.Frame.Visible = true
                    if cardData.Badge then cardData.Badge.Visible = false end
                end

                searchResultsGroup.Visible = false
                noResultsLabel.Visible = false

                local activeTab = Window.Tabs[Window.CurrentTab]
                if activeTab then
                    activeTab.CanvasGroup.Visible = true
                    activeTab.CanvasGroup.Position = UDim2.new(0, 0, 0, 0)
                end
            else
                for _, tabData in pairs(Window.Tabs) do
                    tabData.CanvasGroup.Visible = false
                end

                local matchCount = 0
                for _, cardData in ipairs(Window.SearchableCards) do
                    local isMatch = (cardData.Title:lower():find(query, 1, true) ~= nil) or
                    (cardData.Desc and cardData.Desc:lower():find(query, 1, true) ~= nil) or
                    (cardData.TabTitle:lower():find(query, 1, true) ~= nil)
                    if isMatch then
                        matchCount = matchCount + 1
                        cardData.Frame.Parent = searchResultsScroll
                        cardData.Frame.Visible = true
                        if cardData.Badge then
                            cardData.Badge.Text = cardData.TabTitle:upper()
                            cardData.Badge.Visible = true
                        end
                    else
                        cardData.Frame.Visible = false
                    end
                end

                noResultsLabel.Text = "No features found for \"" .. searchInput.Text .. "\""
                noResultsLabel.Visible = (matchCount == 0)

                searchResultsGroup.Visible = true
                searchResultsScroll.CanvasPosition = Vector2.new(0, 0)
            end
        end)

        function Window:Tab(options)
            tabCount = tabCount + 1
            local tabTitle = type(options) == "table" and
            (options.Title or options.Name or "Tab") or
            tostring(options or "Tab")
            local isFirst = (tabCount == 1)


            local tabBtn = Create("TextButton", {
                Name = tabTitle,
                Parent = sidebar,
                BackgroundColor3 = Theme.Accent,
                BackgroundTransparency = isFirst and 0 or 1,
                Size = UDim2.new(1, 0, 0, 38),
                Text = "",
                AutoButtonColor = false,
                ClipsDescendants = false
            })
            Create("UICorner", { Parent = tabBtn, CornerRadius = UDim.new(0, 10) })


            local pillIndicator = Create("Frame", {
                Name = "PillIndicator",
                Parent = tabBtn,
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = isFirst and 0 or 1,
                Position = UDim2.new(0, 4, 0.5, -8),
                Size = UDim2.new(0, 3, 0, 16),
                BorderSizePixel = 0
            })
            Create("UICorner", { Parent = pillIndicator, CornerRadius = UDim.new(1, 0) })

            local iconId = IconMap[tabTitle] or "rbxthumb://type=Asset&id=10723424838&w=150&h=150"
            local iconLbl = Create("ImageLabel", {
                Parent = tabBtn,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 16, 0.5, -8),
                Size = UDim2.new(0, 16, 0, 16),
                Image = iconId,
                ImageColor3 = isFirst and Theme.Text or Theme.SubText
            })

            local titleLblBtn = Create("TextLabel", {
                Parent = tabBtn,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 44, 0, 0),
                Size = UDim2.new(1, -46, 1, 0),
                Font = isFirst and Font.Bold or Font.Medium,
                Text = tabTitle,
                TextColor3 = isFirst and Theme.Text or Theme.SubText,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left
            })

            table.insert(Window.SidebarButtons, {
                Button = tabBtn,
                Title = tabTitle,
                TitleLbl = titleLblBtn,
                IconLbl = iconLbl,
                PillIndicator = pillIndicator
            })


            local tabCanvasGroup = Create("Frame", {
                Name = tabTitle .. "_Group",
                Parent = contentContainer,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                Visible = isFirst
            })

            local tabContent = Create("ScrollingFrame", {
                Name = tabTitle,
                Parent = tabCanvasGroup,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                ScrollBarThickness = 0,
                CanvasSize = UDim2.new(0, 0, 0, 0)
            })
            Create("UIPadding",
                { Parent = tabContent, PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24), PaddingTop = UDim
                .new(0, 8), PaddingBottom = UDim.new(0, 36) })
            local contentLayout = Create("UIListLayout",
                { Parent = tabContent, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) })

            Session:Connect(contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"),
                function() tabContent.CanvasSize = UDim2.new(0, 0, 0, contentLayout.AbsoluteContentSize.Y + 48) end)
            Session:Connect(sidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"),
                function() sidebar.CanvasSize = UDim2.new(0, 0, 0, sidebarLayout.AbsoluteContentSize.Y + 16) end)

            local Tab = {}
            if isFirst then Window.CurrentTab = tabTitle end
            Window.Tabs[tabTitle] = { Button = tabBtn, TitleLbl = titleLblBtn, IconLbl = iconLbl, CanvasGroup =
            tabCanvasGroup, Content = tabContent, PillIndicator = pillIndicator }


            local function activateTab()
                if searchInput.Text ~= "" then
                    searchInput.Text = ""
                end

                if Window.CurrentTab == tabTitle then return end
                Window.CurrentTab = tabTitle

                for otherTitle, tabData in pairs(Window.Tabs) do
                    if otherTitle ~= tabTitle then
                        TweenService:Create(tabData.Button, TweenConfig.Liquid, { BackgroundTransparency = 1 }):Play()
                        TweenService:Create(tabData.TitleLbl, TweenConfig.Liquid, { TextColor3 = Theme.SubText }):Play()
                        tabData.TitleLbl.Font = Font.Medium
                        if tabData.IconLbl then TweenService:Create(tabData.IconLbl, TweenConfig.Liquid,
                                { ImageColor3 = Theme.SubText }):Play() end
                        if tabData.PillIndicator then TweenService:Create(tabData.PillIndicator, TweenConfig.Liquid,
                                { BackgroundTransparency = 1 }):Play() end
                        tabData.CanvasGroup.Visible = false
                    end
                end

                TweenService:Create(tabBtn, TweenConfig.Liquid, { BackgroundTransparency = 0 }):Play()
                TweenService:Create(titleLblBtn, TweenConfig.Liquid, { TextColor3 = Theme.Text }):Play()
                titleLblBtn.Font = Font.Bold
                if iconLbl then TweenService:Create(iconLbl, TweenConfig.Liquid, { ImageColor3 = Theme.Text }):Play() end
                if pillIndicator then TweenService:Create(pillIndicator, TweenConfig.Liquid, { BackgroundTransparency = 0 })
                        :Play() end

                tabCanvasGroup.Visible = true
                tabCanvasGroup.Position = UDim2.new(0, 0, 0, 10)
                tabContent.CanvasPosition = Vector2.new(0, 0)

                TweenService:Create(tabCanvasGroup, TweenConfig.Liquid, {
                    Position = UDim2.new(0, 0, 0, 0)
                }):Play()
            end
            Window.Tabs[tabTitle].Activate = activateTab
            Session:Connect(tabBtn.MouseButton1Click, activateTab)

            Session:Connect(tabBtn.MouseEnter,
                function() if Window.CurrentTab ~= tabTitle then TweenService:Create(tabBtn, TweenConfig.Fast,
                            { BackgroundTransparency = 0.6 }):Play() end end)
            Session:Connect(tabBtn.MouseLeave,
                function() if Window.CurrentTab ~= tabTitle then TweenService:Create(tabBtn, TweenConfig.Fast,
                            { BackgroundTransparency = 1 }):Play() end end)


            function Tab:Section(secOptions)
                local secTitle = type(secOptions) == "table" and
                (secOptions.Title or secOptions.Name or "Section") or
                tostring(secOptions or "Section")
                local sec = Create("Frame",
                    { Parent = tabContent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30) })
                Create("TextLabel", {
                    Parent = sec,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 4, 0, 8),
                    Size = UDim2.new(1, 0, 0, 18),
                    Font = Font.Bold,
                    Text = TrackedText(secTitle),
                    TextColor3 = Theme.SectionHeader,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left
                })

                local sectionProxy = {}
                function sectionProxy:Paragraph(opts) return Tab:Paragraph(opts) end

                function sectionProxy:Button(opts) return Tab:Button(opts) end

                function sectionProxy:Toggle(opts) return Tab:Toggle(opts) end

                function sectionProxy:Input(opts) return Tab:Input(opts) end

                function sectionProxy:Dropdown(opts) return Tab:Dropdown(opts) end

                function sectionProxy:Slider(opts) return Tab:Slider(opts) end

                function sectionProxy:Keybind(opts) return Tab:Keybind(opts) end

                function sectionProxy:Section(opts) return Tab:Section(opts) end

                return sectionProxy
            end

            local function createBaseFrame(height, isDanger)
                local p = Create("Frame", {
                    Parent = tabContent,
                    BackgroundColor3 = isDanger and Theme.DangerBg or Theme.Surface,
                    Size = UDim2.new(1, 0, 0, height),
                    ClipsDescendants = true
                })
                Create("UICorner", { Parent = p, CornerRadius = UDim.new(0, 14) })
                local stroke = Create("UIStroke",
                    { Parent = p, Color = isDanger and Theme.DangerBorder or Theme.Border, Thickness = 1, Transparency = 0.5 })

                local originBadge = Create("TextLabel", {
                    Parent = p,
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -16, 0, 6),
                    Size = UDim2.new(0, 100, 0, 12),
                    Font = Font.Bold,
                    Text = tabTitle:upper(),
                    TextColor3 = Theme.Accent,
                    TextSize = 8,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Visible = false
                })
                return p, originBadge, stroke
            end


            local function cleanStatValue(title, rawVal)
                local s = tostring(rawVal or "")
                s = s:gsub("^Elapsed:%s*", "")
                s = s:gsub("^Total Earned:%s*", "")
                s = s:gsub("^Average:%s*", "")
                s = s:gsub("^Current Money:%s*", "")
                s = s:gsub("^Target:%s*", "")
                s = s:gsub("^ETA:%s*", "")
                s = s:gsub("^Box Left:%s*", "")
                return s
            end


            function Tab:Paragraph(pOptions)
                local pTitle = type(pOptions) == "table" and
                (pOptions.Title or pOptions.Name or "Info") or "Info"
                local pDesc = type(pOptions) == "table" and
                (pOptions.Desc or pOptions.Content or "") or tostring(pOptions or "")
                local isLong = (#pDesc > 40) or pDesc:find("\n") or
                (pTitle == "Warning") or pTitle:find("Locked") or
                pTitle:find("Danger") or (pTitle == "How to Use")
                local cardHeight = isLong and 72 or 52

                local p, badge, stroke = createBaseFrame(cardHeight)
                p.ClipsDescendants = true
                ApplyMicroInteraction(p, 0.99)

                local titleLbl, descLbl, statusDot, statusContainer, iconBox

                if isLong then
                    titleLbl = Create("TextLabel", {
                        Parent = p,
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 18, 0, 12),
                        Size = UDim2.new(1, -36, 0, 18),
                        Font = Font.Bold,
                        Text = pTitle,
                        TextColor3 = (pTitle == "Warning") and Theme.Warning or
                        ((pTitle:find("Locked")) and Theme.Error or Theme.Text),
                        TextSize = 14,
                        TextXAlignment = Enum.TextXAlignment.Left
                    })
                    descLbl = Create("TextLabel", {
                        Parent = p,
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 18, 0, 32),
                        Size = UDim2.new(1, -36, 0, 32),
                        Font = Font.Regular,
                        Text = pDesc,
                        TextColor3 = Theme.SubText,
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextYAlignment = Enum.TextYAlignment.Top,
                        TextWrapped = true
                    })
                else
                    local iconId = (type(pOptions) == "table" and pOptions.Icon) or
                    StatIconMap[pTitle] or "rbxthumb://type=Asset&id=10734963400&w=150&h=150"
                    iconBox = Create("Frame", {
                        Name = "IconContainer",
                        Parent = p,
                        BackgroundColor3 = Theme.SurfaceAlt,
                        BackgroundTransparency = 0.2,
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 14, 0.5, 0),
                        Size = UDim2.new(0, 28, 0, 28)
                    })
                    Create("UICorner", { Parent = iconBox, CornerRadius = UDim.new(0, 8) })
                    Create("UIStroke",
                        { Parent = iconBox, Color = Theme.Border, Thickness = 1, Transparency = 0.6 })

                    local iconImg = Create("ImageLabel", {
                        Parent = iconBox,
                        BackgroundTransparency = 1,
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.new(0, 16, 0, 16),
                        Image = iconId,
                        ImageColor3 = Theme.Accent,
                        ScaleType = Enum.ScaleType.Fit
                    })

                    titleLbl = Create("TextLabel", {
                        Parent = p,
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 50, 0.5, -9),
                        Size = UDim2.new(0.42, 0, 0, 18),
                        Font = Font.Bold,
                        Text = pTitle,
                        TextColor3 = Theme.Text,
                        TextSize = 13,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd
                    })


                    local valChip = Create("Frame", {
                        Name = "ValChip",
                        Parent = p,
                        BackgroundColor3 = Theme.Background,
                        BackgroundTransparency = 0.35,
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -14, 0.5, 0),
                        Size = UDim2.new(0, 0, 0, 28),
                        AutomaticSize = Enum.AutomaticSize.X,
                        ClipsDescendants = true
                    })
                    Create("UICorner", { Parent = valChip, CornerRadius = UDim.new(1, 0) })
                    Create("UIStroke",
                        { Parent = valChip, Color = Theme.Border, Thickness = 1, Transparency = 0.5 })
                    Create("UIPadding",
                        { Parent = valChip, PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })

                    local isMoney = pTitle:find("Earned") or
                    pTitle:find("Balance") or pTitle:find("Money") or
                    pDesc:find("Rp")
                    local isTimer = pTitle:find("Elapsed") or
                    pTitle:find("ETA") or pTitle:find("Time")
                    local valColor = isMoney and Theme.Success or (isTimer and Theme.Accent or Theme.Text)

                    descLbl = Create("TextLabel", {
                        Parent = valChip,
                        BackgroundTransparency = 1,
                        Size = UDim2.new(0, 0, 1, 0),
                        AutomaticSize = Enum.AutomaticSize.X,
                        Font = (isMoney or isTimer) and Font.Bold or Font.Medium,
                        Text = cleanStatValue(pTitle, pDesc),
                        TextColor3 = valColor,
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Center
                    })
                end

                local function applyStatus(state)
                    if not statusDot then return end
                    if state == "Success" then
                        descLbl.TextColor3 = Theme.Success
                    elseif state == "Warning" then
                        descLbl.TextColor3 = Theme.Warning
                    elseif state == "Error" then
                        descLbl.TextColor3 = Theme.Error
                    else
                        descLbl.TextColor3 = Theme.Text
                    end
                end

                if type(pOptions) == "table" and pOptions.Status then applyStatus(pOptions.Status) end
                table.insert(Window.SearchableCards,
                    { Title = pTitle, Desc = pDesc, Frame = p, TabTitle = tabTitle, OriginalParent = tabContent, Badge =
                    badge })

                local pObj = {}
                function pObj:SetDesc(txt, state)
                    local cleaned = cleanStatValue(pTitle, txt)
                    descLbl.Text = cleaned
                    applyStatus(state)
                end

                function pObj:SetTitle(txt)
                    titleLbl.Text = tostring(txt or "")
                end

                function pObj:Set(txt, state)
                    pObj:SetDesc(txt, state)
                end

                return pObj
            end

            function Tab:Button(bOptions)
                local bTitle = type(bOptions) == "table" and
                (bOptions.Title or bOptions.Name or "Button") or
                tostring(bOptions or "Button")
                local bDesc = type(bOptions) == "table" and
                (bOptions.Desc or bOptions.Content or "") or ""
                local isDanger = type(bOptions) == "table" and (bOptions.IsDanger or false) or
                false
                local p, originBadge, stroke = createBaseFrame(bDesc == "" and 50 or 64, isDanger)
                p.ClipsDescendants = true

                local clickable = Create("TextButton", {
                    Parent = p,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 2
                })
                ApplyMicroInteraction(p, 0.98)

                Create("TextLabel",
                    { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0.5, bDesc == "" and -9 or -16), Size =
                    UDim2.new(1, -120, 0, 18), Font = Font.Bold, Text = bTitle, TextColor3 = isDanger and Theme.Error or
                    Theme.Text, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum
                    .TextTruncate.AtEnd })
                if bDesc ~= "" then Create("TextLabel",
                        { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0.5, 4), Size = UDim2.new(
                        1, -120, 0, 14), Font = Font.Regular, Text = bDesc, TextColor3 = Theme.SubText, TextSize = 12, TextXAlignment =
                        Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }) end

                local actionChip = Create("Frame", {
                    Name = "ActionChip",
                    Parent = p,
                    BackgroundColor3 = isDanger and Theme.Error or Theme.SurfaceAlt,
                    BackgroundTransparency = isDanger and 0.1 or 0.2,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -16, 0.5, 0),
                    Size = UDim2.new(0, isDanger and 84 or 36, 0, 28)
                })
                Create("UICorner", { Parent = actionChip, CornerRadius = UDim.new(1, 0) })
                local chipStroke = Create("UIStroke",
                    { Parent = actionChip, Color = isDanger and Theme.Error or Theme.Border, Thickness = 1, Transparency = 0.4 })

                if isDanger then
                    Create("TextLabel", {
                        Parent = actionChip,
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 1, 0),
                        Font = Font.Bold,
                        Text = "EXECUTE",
                        TextColor3 = Color3.fromRGB(255, 255, 255),
                        TextSize = 10,
                        TextXAlignment = Enum.TextXAlignment.Center
                    })
                else
                    local arrowIcon = Create("ImageLabel", {
                        Parent = actionChip,
                        BackgroundTransparency = 1,
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.new(0, 14, 0, 14),
                        Image = "rbxassetid://10709768347",
                        ImageColor3 = Theme.Text
                    })
                end

                Session:Connect(clickable.MouseEnter, function()
                    TweenService:Create(p, TweenConfig.Fast,
                        { BackgroundColor3 = isDanger and Theme.DangerHover or Theme.SurfaceAlt }):Play()
                    TweenService:Create(stroke, TweenConfig.Fast,
                        { Color = isDanger and Theme.Error or Theme.BorderHover, Transparency = 0.2 }):Play()
                    if not isDanger then
                        TweenService:Create(actionChip, TweenConfig.Fast,
                            { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0 }):Play()
                        TweenService:Create(chipStroke, TweenConfig.Fast, { Color = Theme.Accent, Transparency = 0 })
                            :Play()
                    end
                end)

                Session:Connect(clickable.MouseLeave, function()
                    TweenService:Create(p, TweenConfig.Fast,
                        { BackgroundColor3 = isDanger and Theme.DangerBg or Theme.Surface }):Play()
                    TweenService:Create(stroke, TweenConfig.Fast,
                        { Color = isDanger and Theme.DangerBorder or Theme.Border, Transparency = 0.5 }):Play()
                    if not isDanger then
                        TweenService:Create(actionChip, TweenConfig.Fast,
                            { BackgroundColor3 = Theme.SurfaceAlt, BackgroundTransparency = 0.2 }):Play()
                        TweenService:Create(chipStroke, TweenConfig.Fast, { Color = Theme.Border, Transparency = 0.4 })
                            :Play()
                    end
                end)

                Session:Connect(clickable.MouseButton1Click, function()
                    if type(bOptions) == "table" and bOptions.Callback then
                        local success, err = pcall(function()
                            bOptions.Callback()
                        end)
                        if not success then
                            OneUI:Notify({
                                Title = bTitle .. " [FAILED]",
                                Desc = "Error: " .. tostring(err),
                                Duration = 4,
                                Type = "Error"
                            })
                            return
                        end
                    end
                end)

                table.insert(Window.SearchableCards,
                    { Title = bTitle, Desc = bDesc, Frame = p, TabTitle = tabTitle, OriginalParent = tabContent, Badge =
                    originBadge })
                return p
            end

            function Tab:Toggle(tOptions)
                local tTitle = type(tOptions) == "table" and
                (tOptions.Title or tOptions.Name or "Toggle") or
                tostring(tOptions or "Toggle")
                local tDesc = type(tOptions) == "table" and
                (tOptions.Desc or tOptions.Content or "") or ""
                local state = false
                if type(tOptions) == "table" then
                    if tOptions.Default ~= nil then state = tOptions.Default == true else state = tOptions.Value == true end
                end
                local p, originBadge, stroke = createBaseFrame(tDesc == "" and 50 or 64)
                p.ClipsDescendants = true

                local clickable = Create("TextButton", {
                    Parent = p,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 2
                })
                ApplyMicroInteraction(p, 0.98)

                Create("TextLabel",
                    { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0.5, tDesc == "" and -9 or -16), Size =
                    UDim2.new(1, -90, 0, 18), Font = Font.Bold, Text = tTitle, TextColor3 = Theme.Text, TextSize = 14, TextXAlignment =
                    Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
                if tDesc ~= "" then Create("TextLabel",
                        { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0.5, 4), Size = UDim2.new(
                        1, -90, 0, 14), Font = Font.Regular, Text = tDesc, TextColor3 = Theme.SubText, TextSize = 12, TextXAlignment =
                        Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }) end

                local switch = Create("Frame",
                    { Parent = p, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0), Size = UDim2
                    .new(0, 44, 0, 24), BackgroundColor3 = state and Theme.Accent or Theme.Inactive, BorderSizePixel = 0 })
                Create("UICorner", { Parent = switch, CornerRadius = UDim.new(1, 0) })

                local circle = Create("Frame",
                    { Parent = switch, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, state and 22 or 2, 0.5,
                        0), Size = UDim2.new(0, 20, 0, 20), BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
                Create("UICorner", { Parent = circle, CornerRadius = UDim.new(1, 0) })

                local tObj = { Value = state }
                local changing = false
                local function render()
                    TweenService:Create(switch, TweenConfig.Liquid,
                        { BackgroundColor3 = state and Theme.Accent or Theme.Inactive }):Play()
                    TweenService:Create(circle, TweenConfig.Spring, { Position = UDim2.new(0, state and 22 or 2, 0.5, 0) })
                        :Play()
                end
                local function setState(value, silent)
                    value = value == true
                    if state == value then return true end
                    if changing and not silent then return false end
                    local previous = state
                    state = value
                    tObj.Value = value
                    render()
                    if silent then return true end
                    changing = true
                    local ok, accepted = true, true
                    if type(tOptions) == "table" and tOptions.Callback then ok, accepted = pcall(
                        tOptions.Callback, value) end
                    changing = false
                    if not ok or accepted == false then
                        state = previous; tObj.Value = previous; render()
                        if not ok then OneUI:Notify({ Title = tTitle .. " [FAILED]", Desc = tostring(
                            accepted), Type = "Error" }) end
                        return false
                    end
                    return true
                end
                local function toggle() return setState(not state, false) end

                Session:Connect(clickable.MouseEnter, function()
                    TweenService:Create(p, TweenConfig.Fast, { BackgroundColor3 = Theme.SurfaceAlt }):Play()
                    TweenService:Create(stroke, TweenConfig.Fast, { Color = Theme.BorderHover, Transparency = 0.2 })
                        :Play()
                end)
                Session:Connect(clickable.MouseLeave, function()
                    TweenService:Create(p, TweenConfig.Fast, { BackgroundColor3 = Theme.Surface }):Play()
                    TweenService:Create(stroke, TweenConfig.Fast, { Color = Theme.Border, Transparency = 0.5 }):Play()
                end)
                Session:Connect(clickable.MouseButton1Click, toggle)

                function tObj:Set(val, silent) return setState(val, silent) end

                function tObj:SetValue(val, silent) return setState(val, silent) end

                table.insert(Window.SearchableCards,
                    { Title = tTitle, Desc = tDesc, Frame = p, TabTitle = tabTitle, OriginalParent = tabContent, Badge =
                    originBadge })
                return tObj
            end

            function Tab:Input(iOptions)
                local iTitle = type(iOptions) == "table" and
                (iOptions.Title or iOptions.Name or "Input") or
                tostring(iOptions or "Input")
                local iDesc = type(iOptions) == "table" and
                (iOptions.Desc or iOptions.Content or "") or ""
                local defaultVal = type(iOptions) == "table" and
                (iOptions.Default or iOptions.Value or "") or ""
                local pPlaceholder = type(iOptions) == "table" and
                (iOptions.Placeholder or "Type here...") or "Type here..."

                local p, badge, stroke = createBaseFrame(iDesc == "" and 50 or 64)
                p.ClipsDescendants = true
                ApplyMicroInteraction(p, 0.99)

                Create("TextLabel",
                    { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0.5, iDesc == "" and -9 or -16), Size =
                    UDim2.new(1, -200, 0, 18), Font = Font.Bold, Text = iTitle, TextColor3 = Theme.Text, TextSize = 14, TextXAlignment =
                    Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
                if iDesc ~= "" then Create("TextLabel",
                        { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0.5, 4), Size = UDim2.new(
                        1, -200, 0, 14), Font = Font.Regular, Text = iDesc, TextColor3 = Theme.SubText, TextSize = 12, TextXAlignment =
                        Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }) end

                local boxBg = Create("Frame", {
                    Parent = p,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -18, 0.5, 0),
                    Size = UDim2.new(0.5, -10, 0, 32),
                    BackgroundColor3 = Theme.Background,
                    BackgroundTransparency = 0.3,
                    ClipsDescendants = true
                })
                Create("UICorner", { Parent = boxBg, CornerRadius = UDim.new(1, 0) })
                local boxStroke = Create("UIStroke",
                    { Parent = boxBg, Color = Theme.Border, Thickness = 1 })

                local textBox = Create("TextBox", {
                    Parent = boxBg,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 12, 0, 0),
                    Size = UDim2.new(1, -24, 1, 0),
                    Font = Font.Regular,
                    Text = tostring(defaultVal),
                    PlaceholderText = pPlaceholder,
                    PlaceholderColor3 = Theme.SubText,
                    TextColor3 = Theme.Text,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ClearTextOnFocus = false,
                    ClipsDescendants = true
                })

                local iObj = { Value = textBox.Text }

                Session:Connect(textBox.Focused, function()
                    TweenService:Create(boxStroke, TweenConfig.Fast, { Color = Theme.Accent, Thickness = 1.4 }):Play()
                end)
                Session:Connect(textBox.FocusLost, function()
                    TweenService:Create(boxStroke, TweenConfig.Fast, { Color = Theme.Border, Thickness = 1 }):Play()
                    local previous = iObj.Value
                    local ok, err = true, nil
                    if type(iOptions) == "table" and iOptions.Callback then ok, err = pcall(
                        iOptions.Callback, textBox.Text) end
                    if not ok or err == false then
                        textBox.Text = previous
                        OneUI:Notify({ Title = iTitle, Desc = tostring(err or "Invalid value"), Type =
                        "Error" })
                        return
                    end
                    iObj.Value = textBox.Text
                    if textBox.Text ~= "" then
                        OneUI:Notify({
                            Title = iTitle,
                            Desc = "Set to: \"" .. textBox.Text .. "\"",
                            Duration = 2.5,
                            Type = "Success"
                        })
                    end
                end)

                function iObj:Set(val, silent)
                    local text = tostring(val or "")
                    if not silent and type(iOptions) == "table" and iOptions.Callback then
                        local ok, accepted = pcall(iOptions.Callback, text)
                        if not ok or accepted == false then return false, accepted end
                    end
                    textBox.Text = text; iObj.Value = text; return true
                end

                function iObj:SetValue(val) iObj:Set(val) end

                table.insert(Window.SearchableCards,
                    { Title = iTitle, Desc = iDesc, Frame = p, TabTitle = tabTitle, OriginalParent = tabContent, Badge =
                    badge })
                return iObj
            end

            function Tab:Dropdown(dOptions)
                local dTitle = type(dOptions) == "table" and
                (dOptions.Title or dOptions.Name or "Dropdown") or
                tostring(dOptions or "Dropdown")
                local options = type(dOptions) == "table" and
                (dOptions.Options or dOptions.Values or {}) or {}
                local currentSelected = type(dOptions) == "table" and
                (dOptions.Default or dOptions.Value or options[1] or "Select") or
                "Select"
                if type(currentSelected) == "number" then currentSelected = options[currentSelected] or
                    options[1] or "Select" end
                local p, originBadge, stroke = createBaseFrame(50)
                p.ClipsDescendants = true

                local clickable = Create("TextButton", {
                    Parent = p,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 50),
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 3
                })

                Create("TextLabel",
                    { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0, 0), Size = UDim2.new(0.48, 0,
                        0, 50), Font = Font.Bold, Text = dTitle, TextColor3 = Theme.Text, TextSize = 14, TextXAlignment =
                    Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
                local selectedLbl = Create("TextLabel",
                    { Parent = p, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1,
                        -44, 0, 0), Size = UDim2.new(0.46, 0, 0, 50), Font = Font.Medium, Text = tostring(
                    currentSelected), TextColor3 = Theme.SubText, TextSize = 13, TextXAlignment = Enum.TextXAlignment
                    .Right, TextTruncate = Enum.TextTruncate.AtEnd })
                local icon = Create("ImageLabel", {
                    Parent = p,
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -18, 0, 25),
                    Size = UDim2.new(0, 14, 0, 14),
                    Image = "rbxassetid://10709768347",
                    ImageColor3 = Theme.SubText
                })

                local optionsContainer = Create("Frame", {
                    Name = "OptionsList",
                    Parent = p,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0, 50),
                    Size = UDim2.new(1, 0, 1, -50),
                    ClipsDescendants = true
                })
                local optLayout = Create("UIListLayout",
                    { Parent = optionsContainer, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })
                Create("UIPadding",
                    { Parent = optionsContainer, PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop =
                    UDim.new(0, 4), PaddingBottom = UDim.new(0, 8) })

                local dObj = { Value = currentSelected }
                local isOpen = false; local btns = {}

                local function buildOptions()
                    for _, btn in ipairs(btns) do btn:Destroy() end; btns = {}
                    for i, opt in ipairs(options) do
                        local isSelected = (opt == currentSelected)
                        local btn = Create("TextButton", {
                            Parent = optionsContainer,
                            BackgroundColor3 = isSelected and Theme.AccentDim or Theme.SurfaceAlt,
                            BackgroundTransparency = isSelected and 0.4 or 0.8,
                            Size = UDim2.new(1, 0, 0, 32),
                            Font = isSelected and Font.Bold or Font.Medium,
                            Text = "  " .. tostring(opt),
                            TextColor3 = isSelected and Theme.Text or Theme.SubText,
                            TextSize = 13,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            AutoButtonColor = false,
                            LayoutOrder = i
                        })
                        Create("UICorner", { Parent = btn, CornerRadius = UDim.new(0, 8) })

                        if isSelected then
                            Create("TextLabel", {
                                Parent = btn,
                                BackgroundTransparency = 1,
                                AnchorPoint = Vector2.new(1, 0.5),
                                Position = UDim2.new(1, -12, 0.5, 0),
                                Size = UDim2.new(0, 16, 0, 16),
                                Font = Font.Bold,
                                Text = "v",
                                TextColor3 = Theme.Accent,
                                TextSize = 13
                            })
                        end

                        table.insert(btns, btn)
                        Session:Connect(btn.MouseEnter,
                            function() if opt ~= currentSelected then TweenService:Create(btn, TweenConfig.Fast,
                                        { BackgroundTransparency = 0.2, TextColor3 = Theme.Text }):Play() end end)
                        Session:Connect(btn.MouseLeave,
                            function() if opt ~= currentSelected then TweenService:Create(btn, TweenConfig.Fast,
                                        { BackgroundTransparency = 0.8, TextColor3 = Theme.SubText }):Play() end end)
                        Session:Connect(btn.MouseButton1Click, function()
                            currentSelected = opt
                            dObj.Value = opt
                            selectedLbl.Text = tostring(opt)
                            isOpen = false
                            TweenService:Create(p, TweenConfig.Liquid, { Size = UDim2.new(1, 0, 0, 50) }):Play()
                            TweenService:Create(icon, TweenConfig.Spring, { Rotation = 0 }):Play()
                            buildOptions()
                            if type(dOptions) == "table" and dOptions.Callback then dOptions
                                    .Callback(currentSelected) end
                            OneUI:Notify({
                                Title = dTitle,
                                Desc = "Selected: " .. tostring(opt),
                                Duration = 2.5,
                                Type = "Success"
                            })
                            if type(dOptions) == "table" and dOptions.Callback then dOptions
                                    .Callback(opt) end
                        end)
                    end
                end
                buildOptions()

                Session:Connect(clickable.MouseButton1Click, function()
                    isOpen = not isOpen
                    local targetHeight = isOpen and (50 + (#options * 36) + 12) or 50
                    p.ZIndex = isOpen and 5 or 1
                    TweenService:Create(p, TweenConfig.Liquid, { Size = UDim2.new(1, 0, 0, targetHeight) }):Play()
                    TweenService:Create(icon, TweenConfig.Spring, { Rotation = isOpen and 180 or 0 }):Play()
                end)

                Session:Connect(clickable.MouseEnter, function()
                    TweenService:Create(p, TweenConfig.Fast, { BackgroundColor3 = Theme.SurfaceAlt }):Play()
                    TweenService:Create(stroke, TweenConfig.Fast, { Color = Theme.BorderHover, Transparency = 0.2 })
                        :Play()
                end)
                Session:Connect(clickable.MouseLeave, function()
                    TweenService:Create(p, TweenConfig.Fast, { BackgroundColor3 = Theme.Surface }):Play()
                    TweenService:Create(stroke, TweenConfig.Fast, { Color = Theme.Border, Transparency = 0.5 }):Play()
                end)

                function dObj:Set(opt)
                    currentSelected = opt
                    dObj.Value = opt
                    selectedLbl.Text = tostring(opt)
                    buildOptions()
                    if type(dOptions) == "table" and dOptions.Callback then dOptions.Callback(opt) end
                end

                function dObj:SetValue(opt) dObj:Set(opt) end

                function dObj:SetValues(tbl)
                    options = tbl or {}
                    currentSelected = options[1] or "Select"
                    dObj.Value = currentSelected
                    selectedLbl.Text = tostring(currentSelected)
                    buildOptions()
                    if type(dOptions) == "table" and dOptions.Callback then dOptions.Callback(
                        currentSelected) end
                end

                function dObj:Refresh(tbl, selectFirst)
                    dObj:SetValues(tbl)
                end

                table.insert(Window.SearchableCards,
                    { Title = dTitle, Desc = "", Frame = p, TabTitle = tabTitle, OriginalParent = tabContent, Badge =
                    originBadge })
                return dObj
            end

            function Tab:Keybind(kOptions)
                local kTitle = type(kOptions) == "table" and
                (kOptions.Title or kOptions.Name or "Keybind") or
                tostring(kOptions or "Keybind")
                local kDesc = type(kOptions) == "table" and
                (kOptions.Desc or kOptions.Content or "") or ""
                local currentKey = type(kOptions) == "table" and
                (kOptions.Default or kOptions.Key or Enum.KeyCode.RightControl) or Enum.KeyCode.RightControl
                local keyName = typeof(currentKey) == "EnumItem" and currentKey.Name or
                tostring(currentKey)

                local p, originBadge, stroke = createBaseFrame(kDesc == "" and 50 or 64)
                p.ClipsDescendants = true
                Create("TextLabel",
                    { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0.5, kDesc == "" and -9 or -16), Size =
                    UDim2.new(1, -140, 0, 18), Font = Font.Bold, Text = kTitle, TextColor3 = Theme.Text, TextSize = 14, TextXAlignment =
                    Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
                if kDesc ~= "" then Create("TextLabel",
                        { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0.5, 4), Size = UDim2.new(
                        1, -140, 0, 14), Font = Font.Regular, Text = kDesc, TextColor3 = Theme.SubText, TextSize = 12, TextXAlignment =
                        Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }) end

                local keyBadge = Create("Frame", {
                    Parent = p, BackgroundColor3 = Theme.SurfaceAlt, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2
                .new(1, -18, 0.5, 0), Size = UDim2.new(0, 100, 0, 28)
                })
                Create("UICorner", { Parent = keyBadge, CornerRadius = UDim.new(0, 8) })
                Create("UIStroke", { Parent = keyBadge, Color = Theme.Border, Thickness = 1 })
                local keyLabel = Create("TextLabel", {
                    Parent = keyBadge, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Font = Font.Bold, Text =
                keyName, TextColor3 = Theme.Accent, TextSize = 12
                })

                local kObj = { Value = currentKey }
                local capture = Create("TextButton",
                    { Parent = keyBadge, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3 })
                local listening = false
                Session:Connect(capture.Activated,
                    function()
                        listening = true; keyLabel.Text = "Press key..."
                    end)
                Session:Connect(UserInputService.InputBegan, function(input)
                    if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                        listening = false
                        if input.KeyCode == Enum.KeyCode.Escape then
                            keyLabel.Text = currentKey.Name; return
                        end
                        kObj:Set(input.KeyCode)
                    end
                end)
                function kObj:Set(k)
                    currentKey = k
                    kObj.Value = k
                    keyLabel.Text = typeof(k) == "EnumItem" and k.Name or tostring(k)
                    if type(kOptions) == "table" and kOptions.Callback then kOptions.Callback(k) end
                end

                function kObj:SetValue(k) kObj:Set(k) end

                table.insert(Window.SearchableCards,
                    { Title = kTitle, Desc = kDesc, Frame = p, TabTitle = tabTitle, OriginalParent = tabContent, Badge =
                    originBadge })
                return kObj
            end

            function Tab:Slider(sOptions)
                local sTitle = type(sOptions) == "table" and
                (sOptions.Title or sOptions.Name or "Slider") or
                tostring(sOptions or "Slider")
                local sDesc = type(sOptions) == "table" and
                (sOptions.Desc or sOptions.Content or "") or ""
                local minVal = type(sOptions) == "table" and (sOptions.Min or 0) or 0
                local maxVal = type(sOptions) == "table" and (sOptions.Max or 100) or 100
                local currentVal = type(sOptions) == "table" and
                (sOptions.Default or sOptions.Value or minVal) or minVal

                local p, originBadge, stroke = createBaseFrame(sDesc == "" and 54 or 68)
                p.ClipsDescendants = true
                Create("TextLabel",
                    { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0.5, sDesc == "" and -9 or -16), Size =
                    UDim2.new(1, -120, 0, 18), Font = Font.Bold, Text = sTitle, TextColor3 = Theme.Text, TextSize = 14, TextXAlignment =
                    Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
                if sDesc ~= "" then Create("TextLabel",
                        { Parent = p, BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0.5, 4), Size = UDim2.new(
                        1, -120, 0, 14), Font = Font.Regular, Text = sDesc, TextColor3 = Theme.SubText, TextSize = 12, TextXAlignment =
                        Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }) end

                minVal = tonumber(minVal) or 0; maxVal = tonumber(maxVal) or 100
                if maxVal < minVal then minVal, maxVal = maxVal, minVal end
                currentVal = math.clamp(tonumber(currentVal) or minVal, minVal, maxVal)
                local step = tonumber(sOptions.Step or sOptions.Increment) or 1
                if step <= 0 then step = 1 end
                local slider = Create("TextButton",
                    { Parent = p, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2
                    .new(0.3, 0, 0, 28), Text = "", BackgroundColor3 = Theme.Inactive, AutoButtonColor = false, ZIndex = 3 })
                Create("UICorner", { Parent = slider, CornerRadius = UDim.new(1, 0) })
                local fill = Create("Frame",
                    { Parent = slider, Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0 })
                Create("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
                local valueLabel = Create("TextLabel",
                    { Parent = slider, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Font.Bold, TextSize = 13, TextColor3 =
                    Theme.Text, ZIndex = 4 })
                local sObj = { Value = currentVal }
                local function render()
                    local ratio = maxVal == minVal and 0 or (currentVal - minVal) / (maxVal - minVal)
                    fill.Size = UDim2.fromScale(ratio, 1); valueLabel.Text = tostring(currentVal)
                end
                function sObj:Set(value, silent)
                    local number = tonumber(value)
                    if not number or number ~= number or math.abs(number) == math.huge then return false end
                    number = math.clamp(minVal + math.floor((number - minVal) / step + 0.5) * step, minVal, maxVal)
                    if not silent and sOptions.Callback then
                        local ok, accepted = pcall(sOptions.Callback, number)
                        if not ok or accepted == false then return false, accepted end
                    end
                    currentVal = number; sObj.Value = number; render(); return true
                end

                function sObj:SetValue(v, silent) return sObj:Set(v, silent) end

                local dragging, touch
                local function updateAt(x)
                    if slider.AbsoluteSize.X <= 0 then return end
                    local ratio = math.clamp((x - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
                    sObj:Set(minVal + ratio * (maxVal - minVal))
                end
                Session:Connect(slider.InputBegan, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true; touch = input; updateAt(input.Position.X)
                    end
                end)
                Session:Connect(UserInputService.InputChanged, function(input)
                    if dragging and (input == touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
                        updateAt(input.Position.X) end
                end)
                Session:Connect(UserInputService.InputEnded, function(input)
                    if input == touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragging = false; touch = nil
                    end
                end)
                render()

                table.insert(Window.SearchableCards,
                    { Title = sTitle, Desc = sDesc, Frame = p, TabTitle = tabTitle, OriginalParent = tabContent, Badge =
                    originBadge })
                return sObj
            end

            return Tab
        end

        spawn(function()
            local origFov = Camera.FieldOfView


            SetBlur(true, 18, 1.2)
            local zoomOutTw = TweenService:Create(Camera, TweenConfig.ZoomOut12, { FieldOfView = origFov + 16 })
            zoomOutTw:Play()
            zoomOutTw.Completed:Wait()


            local zoomInTw = TweenService:Create(Camera, TweenConfig.ZoomIn09, { FieldOfView = origFov })
            zoomInTw:Play()
            zoomInTw.Completed:Wait()


            task.wait(0.8)


            mainFrame.Visible = true
            mainFrame.Position = normalPos
            mainFrame.Size = UDim2.new(0, 780, 0, 4)
            mainFrame.BackgroundTransparency = 0.12
            SetBlur(true, 16)

            local unfoldTw = TweenService:Create(mainFrame, TweenConfig.Spring, {
                Size = normalSize,
                Position = normalPos
            })
            unfoldTw:Play()


            playPuzzleAssembly()


            local activeTab = Window.Tabs[Window.CurrentTab]
            if activeTab then
                activeTab.CanvasGroup.Visible = true
                activeTab.CanvasGroup.Position = UDim2.new(0, 25, 0, 15)
                task.wait(0.18)
                TweenService:Create(activeTab.CanvasGroup, TweenConfig.Spring, {
                    Position = UDim2.new(0, 0, 0, 0)
                }):Play()
            end

            OneUI:Notify({ Title = "Zentara Hub", Desc = "Welcome back, " ..
            (LocalPlayer and (LocalPlayer.DisplayName or LocalPlayer.Name) or "User") ..
            "!", Duration = 4 })
        end)

        return Window
    end

    local Window = OneUI:CreateWindow({
        Title = "ZentaraHub",
        SubTitle = "CDID AZ " .. PlanText .. " | NEW ERA"
    })


    WindUI = OneUI
    local originalNotify = OneUI.Notify
    function OneUI:Notify(options)
        if getgenv().ZentaraNotify then
            getgenv().ZentaraNotify(options)
        else
            originalNotify(self, options)
        end
    end

    ZUI = ZUI or {}

    StatsTab           = Window:Tab({ Title = "Stats", Icon = "rbxthumb://type=Asset&id=89484416060194&w=150&h=150" })
    AutofarmTab        = Window:Tab({ Title = "Autofarm", Icon = "rbxthumb://type=Asset&id=126107760238699&w=150&h=150" })
    WebhookTab         = Window:Tab({ Title = "Webhook", Icon = "rbxthumb://type=Asset&id=103324521810510&w=150&h=150" })
    HopTab             = Window:Tab({ Title = "Server Hop", Icon = "rbxthumb://type=Asset&id=10734898355&w=150&h=150" })
    MinigameTab        = Window:Tab({ Title = "Minigame", Icon = "rbxthumb://type=Asset&id=126107760238699&w=150&h=150" })
    EnvTab             = Window:Tab({ Title = "Environment", Icon = "rbxthumb://type=Asset&id=6031075938&w=150&h=150" })
    MiscTab            = Window:Tab({ Title = "Miscellaneous", Icon = "rbxthumb://type=Asset&id=9034293963&w=150&h=150" })
    OthersTab          = Window:Tab({ Title = "Others", Icon = "rbxthumb://type=Asset&id=9405931596&w=150&h=150" })
    local RemainingTab = nil
    if IsPlus == false then
        RemainingTab = Window:Tab({ Title = "Remaining Time", Icon = "rbxthumb://type=Asset&id=13847953267&w=150&h=150" })
    end

    local function getSafeCoreGui()
        local core
        pcall(function() core = gethui and gethui() end)
        if not core then pcall(function() core = game:GetService("CoreGui") end) end
        if not core then core = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") end
        return core
    end

    task.spawn(function()
        local coreGui = getSafeCoreGui()


        local Player = game:GetService("Players").LocalPlayer
        local sidebarFrame = nil


        for attempt = 1, 15 do
            task.wait(1)
            for _, gui in ipairs(coreGui:GetChildren()) do
                if gui:IsA("ScreenGui") and (gui.Name:find("Zentara") or gui.Name:find("OneUI")) then
                    pcall(function()
                        for _, layout in ipairs(gui:GetDescendants()) do
                            if layout:IsA("UIListLayout") then
                                local parent = layout.Parent
                                local matchCount = 0
                                for _, child in ipairs(parent:GetChildren()) do
                                    local txt = ""
                                    if child:IsA("TextLabel") or child:IsA("TextButton") then
                                        txt = child.Text or ""
                                    else
                                        local lbl = child:FindFirstChildWhichIsA("TextLabel", true)
                                        if lbl then txt = lbl.Text or "" end
                                    end
                                    if string.find(txt, "Stats") or string.find(txt, "Autofarm") or string.find(txt, "Others") or string.find(txt, "Webhook") then
                                        matchCount = matchCount + 1
                                    end
                                end
                                if matchCount >= 4 then
                                    sidebarFrame = parent.Parent
                                end
                            end
                        end
                    end)
                end
                if sidebarFrame then break end
            end
            if sidebarFrame then break end
        end

        if sidebarFrame then
            if sidebarFrame:FindFirstChild("CustomProfile") then return end


            local ProfileFrame = Instance.new("Frame")
            ProfileFrame.Name = "CustomProfile"
            ProfileFrame.Size = UDim2.new(1, -16, 0, 50)


            ProfileFrame.AnchorPoint = Vector2.new(0, 1)
            ProfileFrame.Position = UDim2.new(0, 8, 1, -8)

            ProfileFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            ProfileFrame.BackgroundTransparency = 0.2
            ProfileFrame.BorderSizePixel = 0
            ProfileFrame.ZIndex = 100
            ProfileFrame.Parent = sidebarFrame

            local UIPadding = Instance.new("UIPadding")
            UIPadding.PaddingLeft = UDim.new(0, 8)
            UIPadding.PaddingTop = UDim.new(0, 8)
            UIPadding.Parent = ProfileFrame

            local ProfileCorner = Instance.new("UICorner")
            ProfileCorner.CornerRadius = UDim.new(0, 8)
            ProfileCorner.Parent = ProfileFrame


            local Avatar = Instance.new("ImageLabel")
            Avatar.Size = UDim2.new(0, 34, 0, 34)
            Avatar.Position = UDim2.new(0, 0, 0, 0)
            Avatar.BackgroundTransparency = 1
            Avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. Player.UserId .. "&w=150&h=150"
            Avatar.ZIndex = 101
            Avatar.Parent = ProfileFrame

            local AvatarCorner = Instance.new("UICorner")
            AvatarCorner.CornerRadius = UDim.new(1, 0)
            AvatarCorner.Parent = Avatar


            local NameLabel = Instance.new("TextLabel")
            NameLabel.Size = UDim2.new(1, -44, 0, 16)
            NameLabel.Position = UDim2.new(0, 44, 0, 0)
            NameLabel.BackgroundTransparency = 1
            NameLabel.Text = Player.DisplayName
            NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            NameLabel.Font = Enum.Font.GothamBold
            NameLabel.TextSize = 13
            NameLabel.TextXAlignment = Enum.TextXAlignment.Left
            NameLabel.ZIndex = 101
            NameLabel.Parent = ProfileFrame


            local RankLabel = Instance.new("TextLabel")
            RankLabel.Size = UDim2.new(1, -44, 0, 14)
            RankLabel.Position = UDim2.new(0, 44, 0, 18)
            RankLabel.BackgroundTransparency = 1
            RankLabel.Text = PlanText
            RankLabel.TextColor3 = PlanColor
            RankLabel.Font = Enum.Font.Gotham
            RankLabel.TextSize = 11
            RankLabel.TextXAlignment = Enum.TextXAlignment.Left
            RankLabel.ZIndex = 101
            RankLabel.Parent = ProfileFrame
        else
            warn("[ZentaraHub] Failed to find Sidebar Frame in WindUI!")
        end
    end)

    StatsSection        = StatsTab
    StatsInfoSection    = StatsTab
    AutoControlSection  = AutofarmTab
    AutoSettingsSection = AutofarmTab
    WebhookSection      = WebhookTab

    TrialSection        = MiscTab
    TeleportSection     = MiscTab
    BoxSection          = MiscTab

    OthersSection       = OthersTab
    OthersInfoSection   = OthersTab

    if IsPlus == false and RemainingTab then
        ZUI.RemainingSection = RemainingTab:Section({ Title = "Script Expiration" })
        ZUI.ExpiryParagraph = ZUI.RemainingSection:Paragraph({ Title = "Time Left", Desc = "60 minutes 00 seconds remaining" })

        task.spawn(function()
            while task.wait(1) do
                local elapsed = os.time() - scriptStartTime
                local remaining = 3600 - elapsed
                if remaining < 0 then remaining = 0 end
                local minutes = math.floor(remaining / 60)
                local seconds = remaining % 60
                ZUI.ExpiryParagraph:SetDesc(string.format("%02d minutes %02d seconds remaining", minutes, seconds))

                if remaining <= 0 then break end
            end
        end)
    end

    if not IsPlus then
        local dummyTab = {
            Button = function() return {} end,
            Toggle = function() return {} end,
            Slider = function() return {} end,
            Dropdown = function() return {} end,
            Input = function() return {} end,
            Section = function() return {} end,
            Paragraph = function() return {} end,
            Label = function() return {} end,
            Colorpicker = function() return {} end,
            Keybind = function() return {} end,
        }

        WebhookTab:Paragraph({ Title = "?? Locked", Desc = "Upgrade to Plus+ Plan to access Webhook features." })
        HopTab:Paragraph({ Title = "?? Locked", Desc = "Upgrade to Plus+ Plan to access Server Hop features." })
        MinigameTab:Paragraph({ Title = "?? Locked", Desc = "Upgrade to Plus+ Plan to access Minigame features." })
        MiscTab:Paragraph({ Title = "?? Locked", Desc = "Upgrade to Plus+ Plan to access Miscellaneous features." })
        OthersTab:Paragraph({ Title = "?? Locked", Desc = "Upgrade to Plus+ Plan to access Others features." })

        WebhookTab = dummyTab
        HopTab = dummyTab
        MinigameTab = dummyTab
        MiscTab = dummyTab
        OthersTab = dummyTab

        WebhookSection = dummyTab
        TrialSection = dummyTab
        TeleportSection = dummyTab
        BoxSection = dummyTab
        OthersSection = dummyTab
        OthersInfoSection = dummyTab

        local HopSection = dummyTab
    end

    if not IsPrime then
        local dummyTab = {
            Button = function() return {} end,
            Toggle = function() return {} end,
            Slider = function() return {} end,
            Dropdown = function() return {} end,
            Input = function() return {} end,
            Section = function() return {} end,
            Paragraph = function() return {} end,
            Label = function() return {} end,
            Colorpicker = function() return {} end,
            Keybind = function() return {} end,
        }
        EnvTab:Paragraph({ Title = "?? Locked", Desc = "Upgrade to Prime Plan to access Environment features." })
        EnvTab = dummyTab
    end

    Players      = game:GetService("Players")
    Player       = Players.LocalPlayer
    TweenService = game:GetService("TweenService")
    CarName      = Player.Name .. "sCar"

    function randomString()
        local length = math.random(10, 20)
        local array = {}
        for i = 1, length do
            array[i] = string.char(math.random(32, 126))
        end
        return table.concat(array)
    end

    StatsTab:Section({ Title = "Statistics" })
    ZUI.ElapsedLabel = StatsSection:Paragraph({ Title = "Elapsed Time", Desc = "00:00:00" })
    ZUI.TotalLabel = StatsSection:Paragraph({ Title = "Total Earned", Desc = "Rp. 0" })
    ZUI.AverageLabel = StatsSection:Paragraph({ Title = "Hourly Average", Desc = "Rp. 0 / Hour" })
    ZUI.WaypointLabel = StatsSection:Paragraph({ Title = "Current Balance", Desc = "Rp. 0" })
    ZUI.CycleTimingLabel = StatsSection:Paragraph({ Title = "Delivery Time", Desc = "Waiting for the first delivery" })
    ZUI.DeliverySuccessLabel = StatsSection:Paragraph({ Title = "Delivery Results", Desc = "Paid: 0 | Failed: 0" })
    ZUI.LastDeliveryFailureLabel = StatsSection:Paragraph({ Title = "Last Failure", Desc = "No failed attempts recorded. This stays visible after a successful payout." })

    StatsTab:Section({ Title = "Target Info" })
    ZUI.TargetLabel = StatsInfoSection:Paragraph({ Title = "Target Goal", Desc = "Not Enabled" })
    ZUI.ETALabel = StatsInfoSection:Paragraph({ Title = "Estimated Time (ETA)", Desc = "--:--:--:--" })

    AutofarmEnabled   = false
    TargetEnabled     = false
    TargetBoxValue    = ""
    TeleportTimeValue = "50"
    WebhookURLValue   = ""

    TrialEnabled      = false
    TrialWaypointTime = "1"

    executorName = (identifyexecutor and identifyexecutor()) or "Unknown"
    OthersInfoSection:Paragraph({ Title = "Script", Desc = "ZentaraHub CDID" })
    OthersInfoSection:Paragraph({ Title = "Plan", Desc = PlanText })
    OthersInfoSection:Paragraph({ Title = "Version", Desc = "NEW ERA" })
    OthersInfoSection:Paragraph({ Title = "Executor", Desc = executorName })
    ZUI.FPSLabel = OthersInfoSection:Paragraph({ Title = "FPS", Desc = "Loading..." })
    ZUI.PingLabel = OthersInfoSection:Paragraph({ Title = "Ping", Desc = "Loading..." })

    MiscTab:Section({ Title = "Cinematic Camera (Plus+ Only)" })
    MiscTab:Dropdown({
        Title = "Cinematic Camera Mode",
        Multi = false,
        Values = { "Auto Cinematic", "Orbital", "Rear Chase (High)", "Front Bumper (Low)", "Side Profile", "Wheel Close-up", "Top-Down Drone", "Vertigo Zoom", "Handheld Shake", "Crane Sweep", "Whip Pan Orbit", "Driver POV", "Skycam Pan" },
        Default = "Auto Cinematic",
        Callback = function(mode)
            CinematicMode = mode
        end
    })
    MiscTab:Input({
        Title = "Cinematic Camera Speed",
        Desc = "Type speed multiplier (0.1 to 10)",
        Default = "1",
        Placeholder = "1",
        Callback = function(val)
            local num = tonumber(val)
            if num and num >= 0.1 and num <= 10 then
                CinematicSpeed = num
            else
                WindUI:Notify({ Title = "Invalid Speed", Content = "Please enter a value between 0.1 and 10!", Duration = 3 })
            end
        end
    })
    MiscTab:Toggle({
        Title = "Enable Cinematic Drone",
        Desc = "Watch your vehicle/character with cinematic angles",
        Default = false,
        Callback = function(value)
            CinematicEnabled = value
            if value then
                startCinematicCamera()
            else
                if cinematicConnection then
                    cinematicConnection:Disconnect()
                    cinematicConnection = nil
                end
                workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
                workspace.CurrentCamera.FieldOfView = 70
            end
        end
    })

    OthersTab:Section({ Title = "Quick Actions" })
    OthersSection:Keybind({
        Title = "Toggle UI Keybind",
        Default = Enum.KeyCode.RightControl,
        Callback = function(key)
            Session.ToggleKey = key
        end
    })
    OthersSection:Paragraph({ Title = "Warning", Desc = "Use these scripts at your own risk. Some might cause lag or crashes depending on your device." })

    OthersSection:Button({
        Title = "Copy Discord Invite",
        Callback = function()
            local s, e = pcall(function() setclipboard("https://discord.gg/VY3jGvX6bc") end)
            if not s then
                WindUI:Notify({ Title = "Error", Content = "Failed to copy: " ..
                tostring(e), Duration = 5 })
            else
                WindUI:Notify({ Title = "Success", Content = "Discord link copied to clipboard!", Duration = 3 })
            end
        end,
    })


    OthersSection:Button({
        Title = "Map Stealer (SaveInstance)",
        Callback = function()
            task.spawn(function()
                WindUI:Notify({
                    Title = "Map Stealer",
                    Desc = "Saving map, please wait... (Game may freeze momentarily)",
                    Duration = 4,
                    Type = "Info"
                })

                local customOptions = {
                    mode = "full",
                    noscripts = false,
                    timeout = 30
                }

                local success = false
                local lastErr = nil


                if typeof(saveinstance) == "function" then
                    local ok, err = pcall(function()
                        saveinstance(game, customOptions)
                    end)
                    if ok then
                        success = true
                    else
                        lastErr = err

                        local ok2, err2 = pcall(function()
                            saveinstance(game)
                        end)
                        if ok2 then
                            success = true
                        else
                            lastErr = err2 or lastErr

                            local ok3, err3 = pcall(function()
                                saveinstance({ game }, customOptions)
                            end)
                            if ok3 then
                                success = true
                            else
                                lastErr = err3 or lastErr
                                local ok4, err4 = pcall(function()
                                    saveinstance({ game })
                                end)
                                if ok4 then
                                    success = true
                                else
                                    lastErr = err4 or lastErr

                                    local ok5, err5 = pcall(function()
                                        saveinstance(customOptions)
                                    end)
                                    if ok5 then
                                        success = true
                                    else
                                        lastErr = err5 or lastErr
                                    end
                                end
                            end
                        end
                    end
                end


                if not success then
                    local okScript, errScript = pcall(function()
                        local src = safeHttpGet("https://raw.githubusercontent.com/luau/SynSaveInstance/main/saveinstance.luau")
                        if src and #src > 100 then
                            local fn = loadstring(src)
                            if fn then
                                local synSave = fn()
                                if typeof(synSave) == "function" then
                                    synSave(customOptions)
                                    success = true
                                end
                            end
                        end
                    end)
                    if not success and errScript then
                        lastErr = errScript
                    end
                end

                if success then
                    WindUI:Notify({
                        Title = "Map Stealer",
                        Desc = "Map saved successfully to your executor workspace folder!",
                        Duration = 6,
                        Type = "Success"
                    })
                else
                    WindUI:Notify({
                        Title = "Error",
                        Desc = "SaveInstance failed: " .. tostring(lastErr or "Executor unsupported"),
                        Duration = 6,
                        Type = "Failed"
                    })
                end
            end)
        end,
    })

    OthersSection:Button({
        Title = "Infinite Yield",
        Callback = function()
            local s, e = pcall(function() loadstring(safeHttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))() end)
            if not s then WindUI:Notify({ Title = "Error", Content = "Failed to load Infinite Yield", Duration = 5 }) end
        end,
    })

    OthersSection:Button({
        Title = "Dex Explorer",
        Callback = function()
            local s, e = pcall(function() loadstring(safeHttpGet("https://raw.githubusercontent.com/infyiff/backup/main/dex.lua"))() end)
            if not s then WindUI:Notify({ Title = "Error", Content = "Failed to load Dex", Duration = 5 }) end
        end,
    })

    OthersSection:Button({
        Title = "Building Tools / F3X",
        Callback = function()
            local s, e = pcall(function() loadstring(safeHttpGet("https://raw.githubusercontent.com/infyiff/backup/main/f3x.lua"))() end)
            if not s then WindUI:Notify({ Title = "Error", Content = "Failed to load F3X", Duration = 5 }) end
        end,
    })

    local potatoOriginal = {}
    local function restorePotato()
        for object, values in pairs(potatoOriginal) do
            for property, value in pairs(values) do pcall(function() object[property] = value end) end
        end
        table.clear(potatoOriginal)
    end
    table.insert(Session.Cleanups, restorePotato)
    OthersSection:Toggle({
        Title = "Ultimate Potato Mode (Max FPS)",
        Default = false,
        Callback = function(enabled)
            if not enabled then
                restorePotato(); return
            end
            local function set(object, property, value)
                potatoOriginal[object] = potatoOriginal[object] or {}
                if potatoOriginal[object][property] == nil then potatoOriginal[object][property] = object[property] end
                object[property] = value
            end
            local ok, err = pcall(function()
                local lighting = game:GetService("Lighting")
                set(lighting, "GlobalShadows", false)
                for _, object in ipairs(lighting:GetDescendants()) do
                    if object:IsA("Atmosphere") then
                        set(object, "Density", 0)
                    elseif object:IsA("PostEffect") then
                        set(object, "Enabled", false)
                    end
                end
                for _, object in ipairs(workspace:GetDescendants()) do
                    if object:IsA("BasePart") then
                        set(object, "Material", Enum.Material.SmoothPlastic); set(object,
                            "Reflectance", 0)
                    elseif object:IsA("Decal") or object:IsA("Texture") then
                        set(object, "Transparency", 1)
                    end
                end
            end)
            if not ok then
                restorePotato(); error(err, 0)
            end
        end,
    }, "PotatoModeToggle")

    OthersSection:Toggle({
        Title = "Auto Rejoin on Disconnect",
        Default = true,
        Callback = function(value)
            getgenv().AutoRejoinEnabled = value
        end,
    }, "AutoRejoinToggle")

    AutofarmTab:Section({ Title = "Settings" })

    ZUI.TargetToggle       = AutoSettingsSection:Toggle({
        Title = "Enable Target Money",
        Default = false,
        Callback = function(value)
            if value and not Session.ParseTarget(TargetBoxValue) then
                WindUI:Notify({ Title = "Invalid Target", Content = "Set a positive target first, for example 500M.", Type =
                "Error" })
                return false
            end
            TargetEnabled = value
            WindUI:Notify({ Title = "Settings", Content = "Target Money " ..
            (value and "Enabled" or "Disabled"), Duration = 3 })
        end,
    }, "ZUI.TargetToggle")

    ZUI.TargetInput        = AutoSettingsSection:Input({
        Title = "Set Target Money",
        Placeholder = "e.g. 7B, 500M, 1T",
        AcceptedCharacters = "All",
        Callback = function(input)
            local parsed, err = Session.ParseTarget(input)
            if not parsed then error(err, 0) end
            TargetBoxValue = input
            WindUI:Notify({ Title = "Settings", Content = "Target Money set to " ..
            tostring(input), Duration = 3 })
        end,
    }, "ZUI.TargetInput")

    ToggleAutofarmCallback = nil

    AutofarmTab:Section({ Title = "Controls" })
    ZUI.AutofarmMainToggle = AutoControlSection:Toggle({
        Title = "Start Autofarm",
        Default = false,
        Callback = function(value)
            if ToggleAutofarmCallback then
                ToggleAutofarmCallback(value)
            end
        end,
    }, "AutofarmMainToggle")

    ZUI.TeleportTimeInput = AutoControlSection:Input({
        Title = "Teleport Wait Time (Min 50s)",
        Placeholder = "50",
        AcceptedCharacters = "Numeric",
        Callback = function(input)
            local seconds = tonumber(input)
            if not seconds or seconds ~= seconds or seconds < 50 or seconds > 3600 then error(
                "Wait time must be between 50 and 3600 seconds", 0) end
            TeleportTimeValue = tostring(seconds)
            WindUI:Notify({ Title = "Settings", Content = "Teleport Wait Time set to " ..
            tostring(input) .. "s", Duration = 3 })
        end,
    }, "ZUI.TeleportTimeInput")

    HopSection = HopTab
    HopTab:Section({ Title = "Server Actions" })

    HttpService     = game:GetService("HttpService")
    TeleportService = game:GetService("TeleportService")

    HopSection:Button({
        Title = "Rejoin Server",
        Callback = function()
            WindUI:Notify({ Title = "ZentaraHub", Content = "Rejoining...", Duration = 3 })
            local Players = game:GetService("Players")
            if #Players:GetPlayers() <= 1 then
                TeleportService:Teleport(game.PlaceId, Players.LocalPlayer)
            else
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
            end
        end
    })
    AdminDetectorEnabled = false
    HopSection:Toggle({
        Title = "Admin/Staff Detector (Auto Hop)",
        Default = false,
        Callback = function(value)
            AdminDetectorEnabled = value
            if value then
                WindUI:Notify({ Title = "ZentaraHub", Content = "Admin Detector Enabled. Will hop if staff joins.", Duration = 3 })
            end
        end,
    }, "AdminDetectorToggle")

    Session:Connect(game:GetService("Players").PlayerAdded, function(plr)
        if AdminDetectorEnabled then
            pcall(function()
                local groupID = (game.CreatorType == Enum.CreatorType.Group) and game.CreatorId or 7032731
                if plr:GetRankInGroup(groupID) >= 200 then
                    local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
                    local req = Session.GetRequest()
                    local newId
                    if req then
                        local res = req({ Url = url, Method = "GET" })
                        if res.StatusCode == 200 then
                            local data = game:GetService("HttpService"):JSONDecode(res.Body)
                            for _, v in pairs(data.data) do
                                if v.playing < v.maxPlayers and v.id ~= game.JobId then
                                    newId = v.id
                                    break
                                end
                            end
                        end
                    end
                    if newId then
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, newId,
                            game:GetService("Players").LocalPlayer)
                    else
                        TeleportService:Teleport(game.PlaceId, game:GetService("Players")
                        .LocalPlayer)
                    end
                end
            end)
        end
    end)

    HopSection:Button({
        Title = "Teleport to Low Server",
        Callback = function()
            WindUI:Notify({ Title = "ZentaraHub", Content = "Finding a low server...", Duration = 3 })
            local success, result = pcall(function()
                local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
                local req = Session.GetRequest()
                if req then
                    local response = req({ Url = url, Method = "GET" })
                    if response.StatusCode == 200 then
                        local data = HttpService:JSONDecode(response.Body)
                        if data and data.data then
                            for _, v in pairs(data.data) do
                                if v.playing < v.maxPlayers and v.id ~= game.JobId then
                                    return v.id
                                end
                            end
                        end
                    end
                end
                return nil
            end)

            if success and result then
                WindUI:Notify({ Title = "ZentaraHub", Content = "Teleporting to a low server...", Duration = 3 })
                TeleportService:TeleportToPlaceInstance(game.PlaceId, result,
                    game:GetService("Players").LocalPlayer)
            else
                WindUI:Notify({ Title = "ZentaraHub", Content = "Failed to find a low server!", Duration = 3 })
            end
        end
    })

    HopSection:Button({
        Title = "Freeze Server (Locally)",
        Callback = function()
            WindUI:Notify({ Title = "ZentaraHub", Content = "Freezing server from your perspective...", Duration = 3 })
            pcall(function()
                settings():GetService("NetworkSettings").IncomingReplicationLag = 999999
            end)
        end
    })

    HopSection:Button({
        Title = "Unfreeze Server",
        Callback = function()
            WindUI:Notify({ Title = "ZentaraHub", Content = "Unfreezing server...", Duration = 3 })
            pcall(function()
                settings():GetService("NetworkSettings").IncomingReplicationLag = 0
            end)
        end
    })

    WebhookTab:Section({ Title = "Discord Webhook" })
    ZUI.WebhookURLInput = WebhookSection:Input({
        Title = "Discord Webhook URL",
        Placeholder = "https://discord.com/api/webhooks/...",
        AcceptedCharacters = "All",
        Callback = function(input)
            WebhookURLValue = input
            WindUI:Notify({ Title = "Settings", Content = "Webhook URL updated", Duration = 3 })
        end,
    }, "ZUI.WebhookURLInput")

    MainScreenGUI = Instance.new("ScreenGui")
    table.insert(Session.Cleanups, function() MainScreenGUI:Destroy() end)
    MainScreenGUI.Name = "ZentaraSpoofScreen"
    MainScreenGUI.ResetOnSpawn = false
    MainScreenGUI.IgnoreGuiInset = true
    MainScreenGUI.DisplayOrder = 999999
    pcall(function()
        MainScreenGUI.Parent = gethui and gethui() or game:GetService("CoreGui")
    end)
    if not MainScreenGUI.Parent then
        pcall(function() MainScreenGUI.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui") end)
    end

    local function CreateSensorGUI()
        local Sensor = Instance.new("Frame")
        local UIGradient = Instance.new("UIGradient")
        local Logo = Instance.new("ImageLabel")
        local logoCorner = Instance.new("UICorner")
        local logoStroke = Instance.new("UIStroke")
        local TitleLabel = Instance.new("TextLabel")
        local SubTitleLabel = Instance.new("TextLabel")
        local AutoStatus = Instance.new("TextLabel")
        local DiscordInvite = Instance.new("TextLabel")
        local ScriptName = Instance.new("TextLabel")
        local PingFPSLabel = Instance.new("TextLabel")
        local StatsFrame = Instance.new("Frame")

        Sensor.Name = "SensorAuto"
        Sensor.Parent = MainScreenGUI
        Sensor.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
        Sensor.BorderSizePixel = 0
        Sensor.Size = UDim2.new(1, 0, 1, 0)
        Sensor.ZIndex = (AZHUBDEBUG or _debugActive or getgenv().AZHUBdebug or getgenv().AZHUBDEBUG) and -1000 or 999999
        Sensor.Visible = false
        Sensor.BackgroundTransparency = 1

        UIGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 20, 26)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 10, 14))
        })
        UIGradient.Rotation = 45
        UIGradient.Parent = Sensor

        Logo.Name = "Logo"
        Logo.Parent = Sensor
        Logo.AnchorPoint = Vector2.new(0.5, 0.5)
        Logo.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
        Logo.BorderSizePixel = 0
        Logo.Position = UDim2.new(0.5, 0, 0.28, 0)
        Logo.Size = UDim2.new(0, 90, 0, 90)
        Logo.Image = "rbxthumb://type=Asset&id=83213486494635&w=150&h=150"
        Logo.ImageTransparency = 1
        Logo.ZIndex = 1000000

        logoCorner.CornerRadius = UDim.new(1, 0)
        logoCorner.Parent = Logo

        logoStroke.Name = "UIStroke"
        logoStroke.Thickness = 2
        logoStroke.Color = Color3.fromRGB(59, 130, 246)
        logoStroke.Parent = Logo
        logoStroke.Transparency = 1

        TitleLabel.Name = "TitleLabel"
        TitleLabel.Parent = Sensor
        TitleLabel.AnchorPoint = Vector2.new(0.5, 0.5)
        TitleLabel.BackgroundTransparency = 1
        TitleLabel.Position = UDim2.new(0.5, 0, 0.38, 0)
        TitleLabel.Size = UDim2.new(0, 400, 0, 36)
        TitleLabel.Font = Enum.Font.GothamBold
        TitleLabel.Text = "Zentara Hub"
        TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        TitleLabel.TextSize = 28
        TitleLabel.TextTransparency = 1
        TitleLabel.ZIndex = 1000000

        local activePlan = tostring(getgenv().ZentaraPlan or (_debugActive and _debugPlan) or currentPlan or
        "FREE"):upper()
        local displayPlan = (activePlan:find("PRIME") or activePlan:find("LIFETIME")) and
            ((activePlan:find("LIFETIME") and not activePlan:find("PLUS")) and "Lifetime Plan" or "Prime Plan")
            or
            (activePlan:find("PLUS") or activePlan == "WEEKLY" or activePlan == "MONTHLY") and
            "Plus+ Plan"
            or (activePlan == "FREE") and "Free Plan"
            or (activePlan:sub(1, 1):upper() .. activePlan:sub(2):lower() .. " Plan")
        local displayColor = (activePlan:find("PRIME") or activePlan:find("LIFETIME")) and
            Color3.fromRGB(59, 130, 246)
            or
            (activePlan:find("PLUS") or activePlan == "WEEKLY" or activePlan == "MONTHLY") and
            Color3.fromRGB(168, 85, 247)
            or (activePlan == "FREE") and Color3.fromRGB(34, 197, 94)
            or Color3.fromRGB(59, 130, 246)

        SubTitleLabel.Name = "SubTitleLabel"
        SubTitleLabel.Parent = Sensor
        SubTitleLabel.AnchorPoint = Vector2.new(0.5, 0.5)
        SubTitleLabel.BackgroundTransparency = 1
        SubTitleLabel.Position = UDim2.new(0.5, 0, 0.43, 0)
        SubTitleLabel.Size = UDim2.new(0, 400, 0, 22)
        SubTitleLabel.Font = Enum.Font.GothamMedium
        SubTitleLabel.Text = "CDID AZ " .. displayPlan .. " | NEW ERA"
        SubTitleLabel.TextColor3 = displayColor
        SubTitleLabel.TextSize = 13
        SubTitleLabel.TextTransparency = 1
        SubTitleLabel.ZIndex = 1000000

        AutoStatus.Name = "AutoStatus"
        AutoStatus.Parent = Sensor
        AutoStatus.AnchorPoint = Vector2.new(0.5, 0.5)
        AutoStatus.BackgroundTransparency = 1
        AutoStatus.Position = UDim2.new(0.5, 0, 0.49, 0)
        AutoStatus.Size = UDim2.new(0, 600, 0, 28)
        AutoStatus.Text = "Taking Truck Job..."
        AutoStatus.TextColor3 = Color3.fromRGB(59, 130, 246)
        AutoStatus.TextSize = 15
        AutoStatus.Font = Enum.Font.GothamBold
        AutoStatus.TextTransparency = 1
        AutoStatus.ZIndex = 1000000

        DiscordInvite.Name = "DiscordInvite"
        DiscordInvite.Parent = Sensor
        DiscordInvite.BackgroundTransparency = 1
        DiscordInvite.Position = UDim2.new(0.03, 0, 0.94, 0)
        DiscordInvite.Size = UDim2.new(0, 200, 0, 25)
        DiscordInvite.Font = Enum.Font.GothamMedium
        DiscordInvite.Text = "discord.gg/kPYnuRSVk7"
        DiscordInvite.TextColor3 = Color3.fromRGB(110, 115, 130)
        DiscordInvite.TextSize = 12
        DiscordInvite.TextXAlignment = Enum.TextXAlignment.Left
        DiscordInvite.TextTransparency = 1
        DiscordInvite.ZIndex = 1000000

        ScriptName.Name = "ScriptName"
        ScriptName.Parent = Sensor
        ScriptName.BackgroundTransparency = 1
        ScriptName.Position = UDim2.new(0.97, -250, 0.94, 0)
        ScriptName.Size = UDim2.new(0, 250, 0, 25)
        ScriptName.Font = Enum.Font.GothamMedium
        ScriptName.Text = "* " .. displayPlan
        ScriptName.TextColor3 = displayColor
        ScriptName.TextSize = 12
        ScriptName.TextXAlignment = Enum.TextXAlignment.Right
        ScriptName.TextTransparency = 1
        ScriptName.ZIndex = 1000000

        PingFPSLabel.Name = "PingFPSLabel"
        PingFPSLabel.Parent = Sensor
        PingFPSLabel.BackgroundTransparency = 1
        PingFPSLabel.Position = UDim2.new(0.97, -400, 0.03, 0)
        PingFPSLabel.Size = UDim2.new(0, 400, 0, 25)
        PingFPSLabel.Font = Enum.Font.GothamMedium
        PingFPSLabel.Text = "@" ..
        (game.Players.LocalPlayer and game.Players.LocalPlayer.Name or "Unknown") ..
        "  |  Ping: 0ms  |  FPS: 0"
        PingFPSLabel.TextColor3 = Color3.fromRGB(140, 145, 160)
        PingFPSLabel.TextSize = 12
        PingFPSLabel.TextXAlignment = Enum.TextXAlignment.Right
        PingFPSLabel.TextTransparency = 1
        PingFPSLabel.ZIndex = 1000000


        local countdownContainer = Instance.new("Frame")
        countdownContainer.Name = "CountdownContainer"
        countdownContainer.Size = UDim2.new(0, 150, 0, 60)
        countdownContainer.Position = UDim2.new(0.5, 0, 0.56, 0)
        countdownContainer.AnchorPoint = Vector2.new(0.5, 0.5)
        countdownContainer.BackgroundTransparency = 1
        countdownContainer.ClipsDescendants = true
        countdownContainer.Visible = false
        countdownContainer.ZIndex = 1000000
        countdownContainer.Parent = Sensor


        StatsFrame.Name = "StatsFrame"
        StatsFrame.Parent = Sensor
        StatsFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        StatsFrame.BackgroundTransparency = 1
        StatsFrame.Position = UDim2.new(0.5, 0, 0.68, 0)
        StatsFrame.Size = UDim2.new(0, 780, 0, 80)
        StatsFrame.ZIndex = 1000000

        local statLayout = Instance.new("UIListLayout")
        statLayout.Parent = StatsFrame
        statLayout.FillDirection = Enum.FillDirection.Horizontal
        statLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        statLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        statLayout.Padding = UDim.new(0, 16)

        local function createStatCard(name, defaultText, color, iconAsset)
            local card = Instance.new("Frame")
            card.Size = UDim2.new(0, 180, 0, 76)
            card.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
            card.BackgroundTransparency = 1
            card.BorderSizePixel = 0
            card.ZIndex = 1000000
            card.Parent = StatsFrame

            local cardCorner = Instance.new("UICorner")
            cardCorner.CornerRadius = UDim.new(0, 12)
            cardCorner.Parent = card

            local cardStroke = Instance.new("UIStroke")
            cardStroke.Color = Color3.fromRGB(38, 42, 54)
            cardStroke.Thickness = 1
            cardStroke.Transparency = 1
            cardStroke.Parent = card

            local iconBox = Instance.new("Frame")
            iconBox.Name = "IconBox"
            iconBox.Size = UDim2.new(0, 28, 0, 28)
            iconBox.Position = UDim2.new(0, 12, 0, 10)
            iconBox.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
            iconBox.BackgroundTransparency = 1
            iconBox.BorderSizePixel = 0
            iconBox.ZIndex = 1000000
            iconBox.Parent = card

            local iconCorner = Instance.new("UICorner")
            iconCorner.CornerRadius = UDim.new(0, 8)
            iconCorner.Parent = iconBox

            local iconImg = Instance.new("ImageLabel")
            iconImg.Size = UDim2.new(0, 16, 0, 16)
            iconImg.AnchorPoint = Vector2.new(0.5, 0.5)
            iconImg.Position = UDim2.new(0.5, 0, 0.5, 0)
            iconImg.BackgroundTransparency = 1
            iconImg.Image = iconAsset
            iconImg.ImageColor3 = color
            iconImg.ImageTransparency = 1
            iconImg.ScaleType = Enum.ScaleType.Fit
            iconImg.ZIndex = 1000000
            iconImg.Parent = iconBox

            local title = Instance.new("TextLabel")
            title.Name = "Title"
            title.Size = UDim2.new(1, -54, 0, 16)
            title.Position = UDim2.new(0, 46, 0, 16)
            title.BackgroundTransparency = 1
            title.Font = Enum.Font.GothamBold
            title.Text = name
            title.TextColor3 = Color3.fromRGB(140, 145, 160)
            title.TextSize = 10
            title.TextXAlignment = Enum.TextXAlignment.Left
            title.TextTransparency = 1
            title.ZIndex = 1000000
            title.Parent = card

            local val = Instance.new("TextLabel")
            val.Name = "Value"
            val.Size = UDim2.new(1, -24, 0, 28)
            val.Position = UDim2.new(0, 12, 0, 42)
            val.BackgroundTransparency = 1
            val.Font = Enum.Font.GothamBold
            val.Text = defaultText
            val.TextColor3 = color
            val.TextSize = 14
            val.TextXAlignment = Enum.TextXAlignment.Left
            val.TextTruncate = Enum.TextTruncate.AtEnd
            val.TextTransparency = 1
            val.ZIndex = 1000000
            val.Parent = card

            return card
        end

        local elapsedCol = createStatCard("ELAPSED TIME", "00:00:00",
            Color3.fromRGB(245, 158, 11), "rbxthumb://type=Asset&id=10709778546&w=150&h=150")
        elapsedCol.Name = "ElapsedFrame"

        local totalCol = createStatCard("TOTAL EARNED", "Rp. 0",
            Color3.fromRGB(34, 197, 94), "rbxthumb://type=Asset&id=10709770317&w=150&h=150")
        totalCol.Name = "TotalFrame"

        local currentCol = createStatCard("CURRENT MONEY", "Rp. 0",
            Color3.fromRGB(255, 255, 255), "rbxthumb://type=Asset&id=10709789810&w=150&h=150")
        currentCol.Name = "CurrentFrame"

        local avgCol = createStatCard("AVERAGE / HOUR", "Rp. 0 /hr",
            Color3.fromRGB(59, 130, 246), "rbxthumb://type=Asset&id=10734963400&w=150&h=150")
        avgCol.Name = "AvgFrame"

        return Sensor
    end

    NewSensorF = CreateSensorGUI()

    local function showSpoofUI()
        if AZHUBDEBUG or _debugActive or getgenv().AZHUBdebug or getgenv().AZHUBDEBUG then return end
        if not NewSensorF then return end

        local activePlan = tostring(getgenv().ZentaraPlan or (_debugActive and _debugPlan) or currentPlan or
        "FREE"):upper()
        local displayPlan = (activePlan:find("PRIME") or activePlan:find("LIFETIME")) and
            ((activePlan:find("LIFETIME") and not activePlan:find("PLUS")) and "Lifetime Plan" or "Prime Plan")
            or
            (activePlan:find("PLUS") or activePlan == "WEEKLY" or activePlan == "MONTHLY") and
            "Plus+ Plan"
            or (activePlan == "FREE") and "Free Plan"
            or (activePlan:sub(1, 1):upper() .. activePlan:sub(2):lower() .. " Plan")
        local displayColor = (activePlan:find("PRIME") or activePlan:find("LIFETIME")) and
            Color3.fromRGB(59, 130, 246)
            or
            (activePlan:find("PLUS") or activePlan == "WEEKLY" or activePlan == "MONTHLY") and
            Color3.fromRGB(168, 85, 247)
            or (activePlan == "FREE") and Color3.fromRGB(34, 197, 94)
            or Color3.fromRGB(59, 130, 246)

        if NewSensorF:FindFirstChild("SubTitleLabel") then
            NewSensorF.SubTitleLabel.Text = "CDID AZ " .. displayPlan .. " | NEW ERA"
            NewSensorF.SubTitleLabel.TextColor3 = displayColor
        end
        if NewSensorF:FindFirstChild("ScriptName") then
            NewSensorF.ScriptName.Text = "* " .. displayPlan
            NewSensorF.ScriptName.TextColor3 = displayColor
        end

        NewSensorF.Visible = true
        local duration = 0.4
        local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        TweenService:Create(NewSensorF, tweenInfo, { BackgroundTransparency = 0 }):Play()
        TweenService:Create(NewSensorF.Logo, tweenInfo, { ImageTransparency = 0 }):Play()
        TweenService:Create(NewSensorF.Logo.UIStroke, tweenInfo, { Transparency = 0 }):Play()
        TweenService:Create(NewSensorF.TitleLabel, tweenInfo, { TextTransparency = 0 }):Play()
        if NewSensorF:FindFirstChild("SubTitleLabel") then
            TweenService:Create(NewSensorF.SubTitleLabel, tweenInfo, { TextTransparency = 0 }):Play()
        end
        TweenService:Create(NewSensorF.AutoStatus, tweenInfo, { TextTransparency = 0 }):Play()
        TweenService:Create(NewSensorF.DiscordInvite, tweenInfo, { TextTransparency = 0 }):Play()
        TweenService:Create(NewSensorF.ScriptName, tweenInfo, { TextTransparency = 0 }):Play()
        TweenService:Create(NewSensorF.PingFPSLabel, tweenInfo, { TextTransparency = 0 }):Play()

        for _, child in ipairs(NewSensorF.StatsFrame:GetDescendants()) do
            if child:IsA("Frame") then
                TweenService:Create(child, tweenInfo,
                    { BackgroundTransparency = (child.Name == "IconBox" and 0.2 or 0.3) }):Play()
            elseif child:IsA("UIStroke") then
                TweenService:Create(child, tweenInfo, { Transparency = 0.5 }):Play()
            elseif child:IsA("TextLabel") then
                TweenService:Create(child, tweenInfo, { TextTransparency = 0 }):Play()
            elseif child:IsA("ImageLabel") then
                TweenService:Create(child, tweenInfo, { ImageTransparency = 0 }):Play()
            end
        end
    end

    local function hideSpoofUI()
        if not NewSensorF then return end
        local duration = 0.3
        local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        TweenService:Create(NewSensorF, tweenInfo, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(NewSensorF.Logo, tweenInfo, { ImageTransparency = 1 }):Play()
        TweenService:Create(NewSensorF.Logo.UIStroke, tweenInfo, { Transparency = 1 }):Play()
        TweenService:Create(NewSensorF.TitleLabel, tweenInfo, { TextTransparency = 1 }):Play()
        if NewSensorF:FindFirstChild("SubTitleLabel") then
            TweenService:Create(NewSensorF.SubTitleLabel, tweenInfo, { TextTransparency = 1 }):Play()
        end
        TweenService:Create(NewSensorF.AutoStatus, tweenInfo, { TextTransparency = 1 }):Play()
        TweenService:Create(NewSensorF.DiscordInvite, tweenInfo, { TextTransparency = 1 }):Play()
        TweenService:Create(NewSensorF.ScriptName, tweenInfo, { TextTransparency = 1 }):Play()
        TweenService:Create(NewSensorF.PingFPSLabel, tweenInfo, { TextTransparency = 1 }):Play()

        for _, child in ipairs(NewSensorF.StatsFrame:GetDescendants()) do
            if child:IsA("Frame") then
                TweenService:Create(child, tweenInfo, { BackgroundTransparency = 1 }):Play()
            elseif child:IsA("UIStroke") then
                TweenService:Create(child, tweenInfo, { Transparency = 1 }):Play()
            elseif child:IsA("TextLabel") then
                TweenService:Create(child, tweenInfo, { TextTransparency = 1 }):Play()
            elseif child:IsA("ImageLabel") then
                TweenService:Create(child, tweenInfo, { ImageTransparency = 1 }):Play()
            end
        end

        task.delay(duration, function()
            if not AutofarmEnabled then
                NewSensorF.Visible = false
            end
        end)
    end

    local function slideCountdownNumber(newNum)
        if AZHUBDEBUG then return end
        if not NewSensorF then return end
        local countdownContainer = NewSensorF:FindFirstChild("CountdownContainer")
        if not countdownContainer then return end
        countdownContainer.Visible = true

        local currentLabel = countdownContainer:FindFirstChild("ActiveNumber")

        local newLabel = Instance.new("TextLabel")
        newLabel.Name = "ActiveNumber"
        newLabel.Size = UDim2.new(1, 0, 1, 0)
        newLabel.BackgroundTransparency = 1
        newLabel.Font = Enum.Font.GothamBold
        newLabel.TextSize = 64
        newLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        newLabel.Text = tostring(newNum)
        newLabel.ZIndex = 1000000
        newLabel.Parent = countdownContainer

        if currentLabel then
            currentLabel.Name = "OldNumber"
            newLabel.Position = UDim2.new(0, 0, 1, 0)

            local outTween = TweenService:Create(currentLabel,
                TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, -1, 0)
            })
            outTween:Play()

            local t = TweenService:Create(newLabel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                {
                    Position = UDim2.new(0, 0, 0, 0)
                })
            t:Play()

            task.delay(0.3, function()
                currentLabel:Destroy()
            end)
        else
            newLabel.Position = UDim2.new(0, 0, 0, 0)
        end
    end

    local function updateSpooferStatus(text)
        getgenv().CurrentStatus = text
        if AZHUBDEBUG then return end
        if not NewSensorF then return end
        local AutoStatus = NewSensorF:FindFirstChild("AutoStatus")
        if not AutoStatus then return end

        task.spawn(function()
            local t1 = TweenService:Create(AutoStatus,
                TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                TextTransparency = 1
            })
            t1:Play()
            t1.Completed:Wait()

            AutoStatus.Text = text

            TweenService:Create(AutoStatus, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                TextTransparency = 0
            }):Play()
        end)
    end

    spoofSuccess, spoofError = pcall(function()
        local BoardPath = workspace.Lives[Player.Name].Head.PlayerBillboard.Frame
        local JName = BoardPath.JobName
        local PName = BoardPath.PlayerName
        local RName = BoardPath.RankName
        local GradientSample = Instance.new("UIGradient")
        GradientSample.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(0.667, 0, 1)),
            ColorSequenceKeypoint.new(0.25, Color3.new(0.667, 0, 1)),
            ColorSequenceKeypoint.new(1, Color3.new(0, 0, 1))
        })
        Session:TrackProperty(RName, "Text", "Protected by ZentaraHub")
        Session:TrackProperty(PName, "Text", "ZentaraHub Customer")
        Session:TrackProperty(JName, "Text", "https://discord.gg/VY3jGvX6bc")
        RName.Visible = true
        RName.Text = "Protected by ZentaraHub"
        RName.TextColor3 = Color3.new(255, 255, 255)
        local CopyGradient1 = GradientSample:Clone()
        CopyGradient1.Parent = RName
        CopyGradient1.Rotation = 180
        PName.Visible = true
        PName.Text = "ZentaraHub Customer"
        PName.TextColor3 = Color3.new(255, 255, 255)
        local CopyGradient2 = GradientSample:Clone()
        CopyGradient2.Parent = PName
        JName.Visible = true
        JName.Text = "https://discord.gg/VY3jGvX6bc"
        JName.TextColor3 = Color3.new(255, 255, 255)
    end)
    if not spoofSuccess then
        warn("[ZentaraHub] Failed to spoof username billboard: " .. tostring(spoofError))
    end

    MiscTab:Section({ Title = "Box Actions" })
    ZUI.BoxKoutaLabel = BoxSection:Paragraph({ Title = "Daily Quota", Desc = "Loading..." })

    pcall(function()
        ZUI.BoxKoutaLabel:SetDesc("Box Left: " ..
        game:GetService("Players").LocalPlayer.PlayerGui.BoxShop.Container.Box.Limit.Text)
    end)

    remote = game:GetService("ReplicatedStorage").NetworkContainer.RemoteEvents:FindFirstChild("Box")
    local function buyBox(boxtype)
        if not remote then return end
        if boxtype == "Claim" then
            remote:FireServer(boxtype)
        else
            remote:FireServer("Buy", boxtype)
        end
        task.wait(10)
        pcall(function()
            local remaining = game:GetService("Players").LocalPlayer.PlayerGui.BoxShop.Container
            .Box.Limit.Text
            ZUI.BoxKoutaLabel:SetDesc("Box Left: " .. remaining)
        end)
    end

    BoxSection:Button({ Title = "Claim Daily Quest Box", Callback = function() buyBox("Claim") end })
    BoxSection:Button({ Title = "Buy Gamepass Box", Callback = function() buyBox("Gamepass Box") end })
    BoxSection:Button({ Title = "Buy Limited Box", Callback = function() buyBox("Limited Box") end })

    local function ChatSystem(message)
        print("[ZentaraHub] " .. tostring(message))
        local success = pcall(function()
            local tcs = game:GetService("TextChatService")
            local tc = tcs and tcs:FindFirstChild("TextChannels")
            local rbx = tc and tc:FindFirstChild("RBXGeneral")
            if rbx then
                rbx:DisplaySystemMessage("[<font color='rgb(255,125,0)'><b>ZentaraHub</b></font>] " .. tostring(message))
            else
                error("No new chat system")
            end
        end)
        if not success then
            pcall(function()
                WindUI:Notify({ Title = "ZentaraHub System", Content = tostring(message), Duration = 5 })
            end)
        end
    end

    local convertAbbreviatedInput

    local function validateAndReplaceWebhook(text)
        if type(text) ~= "string" then return "" end
        text = text:match("^%s*(.-)%s*$")
        local host, path = text:match("^https://([^/]+)(/[^%s]+)$")
        if not host or (host:lower() ~= "discord.com" and host:lower() ~= "discordapp.com") then return
            "" end
        if not path:match("^/api/webhooks/%d+/[%w_%-]+$") then return "" end
        return text
    end

    local function parseMoney(text)
        return Session.ParseMoney(text)
    end

    local function formatElapsedTime(seconds)
        local hours = math.floor(seconds / 3600)
        local minutes = math.floor((seconds % 3600) / 60)
        local secs = seconds % 60
        return string.format("%02d:%02d:%02d", hours, minutes, secs)
    end

    local function formatMoney(money)
        local formatted = tostring(money):reverse():gsub("(%d%d%d)", "%1,")
        :reverse()
        return "Rp. " .. formatted:gsub("^,", "")
    end

    local function SendMessageEMBED(url, embed)
        local http = game:GetService("HttpService")
        local headers = { ["Content-Type"] = "application/json" }
        local data = { ["embeds"] = { { ["title"] = embed.title, ["color"] = embed.color, ["fields"] = embed.fields, ["footer"] = { ["text"] = embed.footer.text } } } }
        local body = http:JSONEncode(data)
        local req = Session.GetRequest()
        if req then
            local success, response = pcall(function()
                return req({ Url = url, Method = "POST", Headers = headers, Body = body })
            end)
            if success then
                if not response or not response.StatusCode then return false, "Invalid HTTP response" end
                if response.StatusCode < 200 or response.StatusCode >= 300 then
                    return false, "HTTP Error " .. tostring(response.StatusCode)
                end
                return true, "Success"
            else
                return false, response
            end
        else
            return false, "Executor does not support HTTP requests"
        end
    end

    local sigmatime

    WebhookSection:Button({
        Title = "Webhook Test!",
        Callback = function()
            if WebhookURLValue ~= "" then
                ChatSystem("Attempting to send Webhook... Please wait.")
                local embed = {
                    ["title"] = "Webhook Test Successful!",
                    ["color"] = 65280,
                    ["fields"] = { { ["name"] = "Info", ["value"] = "Your webhook is properly connected to ZentaraHub.", ["inline"] = false } },
                    ["footer"] = { ["text"] = "Powered by ZentaraHub" }
                }
                local WURL = validateAndReplaceWebhook(WebhookURLValue)
                if WURL ~= "" then
                    task.spawn(function()
                        local succ, err = SendMessageEMBED(WURL, embed)
                        if succ then
                            ChatSystem("Webhook test successful!")
                        else
                            ChatSystem("Webhook Error: " .. tostring(err))
                        end
                    end)
                else
                    ChatSystem("Invalid Webhook URL!")
                end
            else
                ChatSystem("Empty URL! Make sure to press Enter after pasting the link.")
            end
        end,
    })
    selfTrackedEarnings = 0
    lastKnownMoney      = 0
    farmStartMoney      = 0
    totalEarnedSession  = 0
    farmStartedAt       = os.time()
    payoutHistory       = {}

    local function debugPrint(msg)
        if _debugActive then print("[Zentara Debug] " .. tostring(msg)) end
    end


    task.spawn(function()
        while task.wait(5) do
            if AutofarmEnabled then
                local char = game:GetService("Players").LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChild("Humanoid")
                if char and root and hum and hum.Health > 0 then
                    local pos = root.Position
                    if pos.X ~= pos.X or pos.Y ~= pos.Y or pos.Z ~= pos.Z or pos.Y > 100000 or pos.Y < -500 then
                        warn("[ZentaraHub Failsafe] Character glitch detected (NaN / Fling)! Force resetting...")
                        pcall(function() hum.Health = 0 end)
                        task.wait(1)
                        if char and char.Parent then
                            pcall(function() char:Destroy() end)
                        end
                    end
                end
            end
        end
    end)

    local function InitialMap()
        local function CreatePlatform(size, position, name)
            if workspace:FindFirstChild(name) then return end
            local part = Instance.new("Part")
            part.Size = size
            part.CFrame = CFrame.new(position)
            part.Anchored = true
            part.CanCollide = true
            part.Material = Enum.Material.Plastic
            part.Color = Color3.fromRGB(163, 162, 165)
            part.Name = name
            part.Parent = workspace
            table.insert(Session.Cleanups, function() part:Destroy() end)
            debugPrint(name .. " created at " .. tostring(position))
        end

        local charPosition = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") and
        Player.Character.HumanoidRootPart.Position or Vector3.new(0, 0, 0)
        CreatePlatform(Vector3.new(128, 50, 128), Vector3.new(charPosition.X, charPosition.Y - 35, charPosition.Z),
            "BaseChar")
        CreatePlatform(Vector3.new(128, 50, 128), Vector3.new(34938.5078125, 108, -54576.58203125),
            "BaseCarPart")
        CreatePlatform(Vector3.new(2048, 50, 2048), Vector3.new(35164.015625, 107.5, -54652.125),
            "BaseTruckPart")
        CreatePlatform(Vector3.new(2048, 50, 2048), Vector3.new(-7845.35009765625, 360.5, 46865.53515625),
            "BaseRGPart")
        CreatePlatform(Vector3.new(2048, 50, 2048), Vector3.new(-7845.35009765625, 340.5, 46865.53515625),
            "BaseRGPartDown")
        CreatePlatform(Vector3.new(2048, 50, 2048), Vector3.new(-7845.35009765625, 290.5, 46865.53515625),
            "BaseRGPartDownMore")

        local function clearMap(mapFolder)
            if mapFolder and mapFolder.Parent == workspace and mapFolder.Name == "Map" then
                mapFolder:Destroy()
            end
        end
        clearMap(workspace:FindFirstChild("Map"))
        if not Session.MapCleanupConnection then
            Session.MapCleanupConnection = Session:Connect(workspace.ChildAdded, function(child)
                if child.Name == "Map" then
                    task.defer(function()
                        if AutofarmEnabled then clearMap(child) end
                    end)
                end
            end)
        end

        return true
    end

    lastActivityTimestamp               = os.time()
    consecutiveFailures                 = 0
    MAX_CONSECUTIVE_FAILURES_HARD_RESET = 5
    WATCHDOG_INTERVAL                   = 30
    WATCHDOG_TIMEOUT                    = 120

    local function heartbeat()
        lastActivityTimestamp = os.time()
    end

    local function runWithTimeout(func, timeoutSec, funcName)
        local result, finished
        local thread = Session:SpawnFarm(function()
            result = table.pack(pcall(func))
            finished = true
        end)
        local deadline = os.clock() + timeoutSec
        while not finished and os.clock() < deadline and AutofarmEnabled do task.wait(0.1) end
        if not finished then
            pcall(task.cancel, thread)
            return nil, true
        end
        if not result[1] then error(result[2], 0) end
        return table.unpack(result, 2, result.n), false
    end

    watchdogRunning = false
    local function startWatchdog()
        if watchdogRunning then return end
        watchdogRunning = true
        local farmId = Session.FarmGeneration
        Session:SpawnFarm(function()
            while watchdogRunning and Session:IsFarmCurrent(farmId) do
                task.wait(WATCHDOG_INTERVAL)
                if not Session:IsFarmCurrent(farmId) then break end
                local elapsed = os.time() - lastActivityTimestamp
                if elapsed > WATCHDOG_TIMEOUT then
                    warn(string.format("[ZentaraHub] WATCHDOG: No activity for %ds! Force killing character...", elapsed))
                    pcall(function()
                        local hum = Player.Character and Player.Character:FindFirstChild("Humanoid")
                        if hum then hum.Health = 0 end
                    end)
                    lastActivityTimestamp = os.time()
                end
            end
        end)
    end

    local function getCharacterParts()
        local character = Player.Character
        if not character then return nil, nil, nil end
        local root = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChild("Humanoid")
        return character, root, humanoid
    end

    local function setCharacterCollision(enabled)
        local character = Player.Character
        if not character then return end
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = enabled
            end
        end
    end

    local function findPlayerTruck()
        local vehicles = workspace:FindFirstChild("Vehicles")
        if not vehicles then return nil end
        local truckName = Player.Name .. "sCar"
        local exactMatch = vehicles:FindFirstChild(truckName)
        if exactMatch and exactMatch:IsA("Model") and exactMatch.Parent then return exactMatch end
        for _, car in ipairs(vehicles:GetChildren()) do
            if car:IsA("Model") and car.Parent then
                if car.Name == truckName then return car end
                local seat = car:FindFirstChild("DriveSeat", true)
                if seat and seat.Occupant and seat.Occupant.Parent == Player.Character then return car end
            end
        end
        return nil
    end

    local function setModelAnchored(model, anchored)
        local states = {}
        if not model then return states end
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") then
                states[part] = part.Anchored
                if Session.FarmAnchors[part] == nil then Session.FarmAnchors[part] = part.Anchored end
                part.Anchored = anchored
            end
        end
        return states
    end

    local function restoreModelAnchored(states)
        for part, anchored in pairs(states or {}) do
            if part and part.Parent then part.Anchored = anchored end
        end
    end

    local function freezeModelVelocity(model)
        if not model then return end
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") then
                pcall(function()
                    part.AssemblyLinearVelocity = Vector3.zero
                    part.AssemblyAngularVelocity = Vector3.zero
                end)
            end
        end
    end

    local function ensurePrimaryPart(model)
        if not model then return nil end
        if model.PrimaryPart then return model.PrimaryPart end
        for _, part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") then
                model.PrimaryPart = part; return part
            end
        end
        return nil
    end

    local function firePrompt(prompt)
        if not prompt or not prompt.Parent or type(fireproximityprompt) ~= "function" then return false end
        local ok = pcall(function()
            pcall(function() prompt.MaxActivationDistance = 100000 end)

            fireproximityprompt(prompt)
        end)
        return ok
    end

    local function forceDeleteOldTruck(timeoutSec)
        timeoutSec = timeoutSec or 6
        local oldTruck = findPlayerTruck()
        if not oldTruck then return true end
        pcall(function() oldTruck:Destroy() end)
        local deadline = os.clock() + timeoutSec
        while os.clock() < deadline do
            if not findPlayerTruck() then return true end
            task.wait(0.3)
        end
        local stillThere = findPlayerTruck()
        if stillThere then
            pcall(function()
                for _, part in ipairs(stillThere:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.Anchored = false
                        part.CanCollide = false
                    end
                end
            end)
            warn("[ZentaraHub] forceDeleteOldTruck: truck still present after " .. timeoutSec .. "s")
            return false
        end
        return true
    end


    Session.TruckJobState = {}
    do
        local network = game:GetService("ReplicatedStorage"):FindFirstChild("NetworkContainer")
        local events = network and network:FindFirstChild("RemoteEvents")
        local job = events and events:FindFirstChild("Job")
        if job and job:IsA("RemoteEvent") then
            Session:Connect(job.OnClientEvent, function(command, value)
                Session:RecordTruckJobEvent(command, value)
            end)
        end
    end

    local function checkWaypointStatus(readOnly)
        local target, other = Session:TruckArrowStatus()
        if target ~= nil then return target, other end
        local etc = workspace:FindFirstChild("Etc")
        local waypointRoot = etc and etc:FindFirstChild("Waypoint")
        if not waypointRoot then return false, false end
        local foundMalang = false
        local foundOther = false
        for _, wp in pairs(waypointRoot:GetChildren()) do
            if wp.Name == "Waypoint" and wp:FindFirstChild("BillboardGui") then
                local lbl = wp.BillboardGui:FindFirstChild("TextLabel")
                if lbl and lbl.Text then
                    local kind = Session.ClassifyTruckWaypoint(lbl.Text)
                    if kind == "target" then
                        foundMalang = true
                    elseif kind == "other" then
                        foundOther = true
                    end
                end
            end
        end
        return foundMalang, foundOther
    end

    local function findDeliveryWaypoint(preferred)
        local serverTarget = Session.TruckJobState and Session.TruckJobState.Destination
        if serverTarget then return serverTarget end
        local serverReady = Session:TruckArrowStatus()
        if serverReady ~= nil then return nil end
        local etc = workspace:FindFirstChild("Etc")
        local container = etc and etc:FindFirstChild("Waypoint")
        if not container then return nil end
        local function valid(point)
            if not point or point.Parent ~= container or not point:IsA("BasePart") or point.Name ~= "Waypoint" then return false end
            local gui = point:FindFirstChild("BillboardGui")
            local label = gui and gui:FindFirstChild("TextLabel")
            return label and Session.ClassifyTruckWaypoint(label.Text) == "target"
        end
        if valid(preferred) then return preferred end
        for _, point in ipairs(container:GetChildren()) do if valid(point) then return point end end
        return nil
    end

    local function getDrivePrompt(car)
        local seat = car:FindFirstChild("DriveSeat")
        if seat then
            local p = seat:FindFirstChildWhichIsA("ProximityPrompt")
            if p then return p end
        end

        for _, prompt in ipairs(car:GetDescendants()) do
            if prompt:IsA("ProximityPrompt") then
                local txt = (prompt.ActionText or ""):lower()
                if txt:match("drive") or txt:match("sit") or txt:match("kemudi") or txt:match("enter") or txt:match("masuk") then
                    return prompt
                end
            end
        end

        for _, prompt in ipairs(car:GetDescendants()) do
            if prompt:IsA("ProximityPrompt") and prompt.Parent then
                local pname = prompt.Parent.Name:lower()
                if pname:match("door") or pname:match("kiri") or pname:match("supir") or pname:match("driver") or pname:match("cabin") then
                    return prompt
                end
            end
        end

        for _, prompt in ipairs(car:GetDescendants()) do
            if prompt:IsA("ProximityPrompt") then
                return prompt
            end
        end
        return nil
    end

    local function ensureDeliverySeat(car, humanoid, root, farmId, timeout)
        if not Session:IsFarmCurrent(farmId) then return nil end
        if not car or not car.Parent or not humanoid or not humanoid.Parent or humanoid.Health <= 0 or not root then return nil end
        local seat = car:FindFirstChild("DriveSeat", true)
        if not seat or not seat:IsA("BasePart") then return nil end
        if humanoid.SeatPart == seat then return seat end
        if seat.Occupant and seat.Occupant ~= humanoid then return nil end
        if Session.FarmAnchors[root] == nil then Session.FarmAnchors[root] = root.Anchored end
        root.Anchored = false
        root.CFrame = seat.CFrame + Vector3.new(0, 3, 0)
        local prompt = getDrivePrompt(car)
        if prompt then firePrompt(prompt) end
        local ready = Session:WaitForFarm(farmId, function() return humanoid.Parent and humanoid.SeatPart == seat end,
            math.min(0.8, timeout or 2), 0.05)
        if not ready and Session:IsFarmCurrent(farmId) then
            pcall(function() seat:Sit(humanoid) end)
            ready = Session:WaitForFarm(farmId, function() return humanoid.Parent and humanoid.SeatPart == seat end,
                timeout or 2, 0.05)
        end
        return ready and seat or nil
    end

    local function getCurrentMoney()
        local ok, result = pcall(function()
            local label = Player.PlayerGui.Main.Container.Hub.CashFrame.Frame.TextLabel
            return parseMoney(label.Text)
        end)
        if ok and result ~= nil then
            Session.LastBalance = result
            Session.BalanceValid = true
            return result
        end
        Session.BalanceValid = false
        return Session.LastBalance or 0
    end
    Session.ReadMoney = getCurrentMoney


    local function recalcAverage()
        local now = os.time()
        local cutoff = now - 3600
        local earnings = 0
        for i = #payoutHistory, 1, -1 do
            if payoutHistory[i].time < cutoff then table.remove(payoutHistory, i) end
        end
        for _, payout in ipairs(payoutHistory) do earnings = earnings + payout.amount end
        local span = math.min(3600, Session:Elapsed())
        local average = span > 0 and math.floor(earnings * 3600 / span) or 0
        getgenv().CurrentAverageEarnings = average
        return average
    end
    Session.RecalcAverage = recalcAverage


    local function updateStatsUI()
        local currentmoney = getCurrentMoney()
        local averageEarnings = recalcAverage()

        local realEarned = selfTrackedEarnings
        getgenv().CurrentAverageEarnings = averageEarnings
        getgenv().CurrentTotalEarned = realEarned

        pcall(function() ZUI.TotalLabel:SetDesc("Total Earned: " .. formatMoney(realEarned)) end)
        pcall(function() ZUI.AverageLabel:SetDesc("Average: " ..
            formatMoney(averageEarnings) .. " / Hour") end)
        pcall(function() ZUI.WaypointLabel:SetDesc("Current Money: " .. formatMoney(currentmoney)) end)

        pcall(function()
            if NewSensorF and NewSensorF:FindFirstChild("StatsFrame") then
                local stats = NewSensorF.StatsFrame
                if stats:FindFirstChild("TotalFrame") then
                    stats.TotalFrame.Value.Text = formatMoney(realEarned)
                end
                if stats:FindFirstChild("CurrentFrame") then
                    stats.CurrentFrame.Value.Text = formatMoney(currentmoney)
                end
                if stats:FindFirstChild("AvgFrame") then
                    stats.AvgFrame.Value.Text = formatMoney(averageEarnings)
                end
            end
        end)


        pcall(function()
            if TargetEnabled then
                local targetmewing = convertAbbreviatedInput(TargetBoxValue)
                pcall(function() ZUI.TargetLabel:SetDesc("Target: " .. formatMoney(targetmewing)) end)
                if not targetmewing or not Session.BalanceValid then return end
                local moneyNeeded = targetmewing - currentmoney
                if moneyNeeded <= 0 then
                    pcall(function() ZUI.ETALabel:SetDesc("ETA: Reached!") end)
                    if AutofarmEnabled then
                        Session:StopFarm()
                        ZentaraKick("[ZentaraHub] Target Money has been reached!")
                    end
                elseif averageEarnings > 0 then
                    local Earningpersec = averageEarnings / 3600
                    local secondsNeeded = moneyNeeded / Earningpersec
                    local days = math.floor(secondsNeeded / 86400)
                    local hours = math.floor((secondsNeeded % 86400) / 3600)
                    local minutes = math.floor((secondsNeeded % 3600) / 60)
                    local secs = math.floor(secondsNeeded % 60)
                    pcall(function() ZUI.ETALabel:SetDesc("ETA: " ..
                        string.format("%02d:%02d:%02d:%02d", days, hours, minutes, secs)) end)
                else
                    pcall(function() ZUI.ETALabel:SetDesc("ETA: Calculating...") end)
                end
            end
        end)
    end

    task.spawn(function()
        while task.wait(1) do
            if AutofarmEnabled then
                local farmSeconds = math.floor(Session:Elapsed())
                getgenv().CurrentFarmSeconds = farmSeconds
                local realEarned = selfTrackedEarnings
                getgenv().CurrentTotalEarned = realEarned
                local averageEarnings = recalcAverage()
                getgenv().CurrentAverageEarnings = averageEarnings
                local hours = math.floor(farmSeconds / 3600)
                local minutes = math.floor((farmSeconds % 3600) / 60)
                local seconds = math.floor(farmSeconds % 60)
                pcall(function()
                    if ZUI.ElapsedLabel then
                        ZUI.ElapsedLabel:SetDesc(string.format("%02d:%02d:%02d", hours, minutes, seconds))
                    end
                end)
                pcall(function()
                    if NewSensorF and NewSensorF:FindFirstChild("StatsFrame") and NewSensorF.StatsFrame:FindFirstChild("ElapsedFrame") then
                        NewSensorF.StatsFrame.ElapsedFrame.Value.Text = string.format("%02d:%02d:%02d",
                            hours, minutes, seconds)
                    end
                end)
            end


            if TargetEnabled and TargetBoxValue ~= "" then
                pcall(function()
                    local targetmewing = convertAbbreviatedInput(TargetBoxValue)
                    local currentmoney = getCurrentMoney()
                    if not targetmewing or not Session.BalanceValid then return end
                    local moneyNeeded = targetmewing - currentmoney
                    local averageEarnings = recalcAverage()

                    if moneyNeeded <= 0 then
                        if ZUI.ETALabel then ZUI.ETALabel:SetDesc("Reached!") end
                    elseif averageEarnings > 0 then
                        local Earningpersec = averageEarnings / 3600
                        local secondsNeeded = math.max(0, math.floor(moneyNeeded / Earningpersec))
                        local days = math.floor(secondsNeeded / 86400)
                        local hours = math.floor((secondsNeeded % 86400) / 3600)
                        local minutes = math.floor((secondsNeeded % 3600) / 60)
                        local secs = math.floor(secondsNeeded % 60)
                        if ZUI.ETALabel then
                            ZUI.ETALabel:SetDesc(string.format("%02d:%02d:%02d:%02d", days, hours, minutes, secs))
                        end
                    else
                        if ZUI.ETALabel then ZUI.ETALabel:SetDesc("Calculating...") end
                    end
                end)
            end
        end
    end)

    local function onEarningReceived(gain)
        totalEarnedSession = totalEarnedSession + gain
        selfTrackedEarnings = selfTrackedEarnings + gain

        local now = os.time()
        table.insert(payoutHistory, { time = now, amount = gain })


        local cutoff = now - (60 * 60)
        for i = #payoutHistory, 1, -1 do
            if payoutHistory[i].time < cutoff then
                table.remove(payoutHistory, i)
            end
        end
        getgenv().LastMoneyIncreaseTime = now


        pcall(function()
            if WebhookURLValue ~= "" then
                local WURL = validateAndReplaceWebhook(WebhookURLValue)
                if WURL ~= "" then
                    local elapsed = os.time() - farmStartedAt
                    local hours = math.floor(elapsed / 3600)
                    local mins = math.floor((elapsed % 3600) / 60)
                    local secs = elapsed % 60
                    local timeStr = string.format("%02d:%02d:%02d", hours, mins, secs)
                    local currentmoney = getCurrentMoney()
                    local averageEarnings = recalcAverage()

                    local nextwaypoint = ""
                    pcall(function() nextwaypoint = workspace.Etc.Waypoint.Waypoint.BillboardGui.TextLabel.Text end)

                    local embed = {
                        ["title"] = "ZentaraHub Delivery Completed!",
                        ["color"] = 65280,
                        ["fields"] = {
                            { ["name"] = "Payout", ["value"] = "+" .. formatMoney(gain),               ["inline"] = true },
                            { ["name"] = "Total Earned", ["value"] = formatMoney(selfTrackedEarnings),                                  ["inline"] = true },
                            { ["name"] = "Current Money", ["value"] = formatMoney(currentmoney),                                         ["inline"] = true },
                            { ["name"] = "Average", ["value"] = formatMoney(averageEarnings) .. " /h",    ["inline"] = true },
                            { ["name"] = "Elapsed Time", ["value"] = timeStr,                                                             ["inline"] = true },
                            { ["name"] = "Next Waypoint", ["value"] = nextwaypoint ~= "" and nextwaypoint or "N/A", ["inline"] = true },
                        },
                        ["footer"] = { ["text"] = "Powered by ZentaraHub" }
                    }
                    task.spawn(SendMessageEMBED, WURL, embed)
                end
            end
        end)
    end

    spawnedCar    = nil

    CYCLE_TIMEOUT = 120

    local function runTruckCycle()
        debugPrint("=== START runTruckCycle ===")
        heartbeat()
        local farmId = Session.FarmGeneration
        local cycleStartTime = os.clock()
        local payoutAmount = 0
        local cycleTimeout = math.max(CYCLE_TIMEOUT, (tonumber(TeleportTimeValue) or 50) + 90)
        local Event = game:GetService("ReplicatedStorage").NetworkContainer.RemoteEvents.Job
        local character, root, humanoid = getCharacterParts()
        if not root or not humanoid then
            debugPrint("No root or humanoid, aborting cycle")
            return Session:FailCycle("character_not_ready")
        end

        local function isCycleTimedOut(stepName)
            if os.clock() - cycleStartTime > cycleTimeout then
                warn("[ZentaraHub] CYCLE TIMEOUT at " ..
                (stepName or "unknown") ..
                "! Exceeded " .. cycleTimeout .. "s. Force resetting...")
                pcall(function()
                    if humanoid then humanoid.Health = 0 end
                    if character then character:BreakJoints() end
                end)
                Session:FailCycle("cycle_timeout")
                return true
            end
            return false
        end


        updateSpooferStatus("Taking truck job...")
        debugPrint("STEP 1: Firing Job remote event 'Truck'")
        local resetSlotReady, initialResetPacing = Session:WaitForTruckResetSlot(farmId)
        if not resetSlotReady then return end
        if Session.CycleTiming then Session.CycleTiming.InitialResetPacing = initialResetPacing end
        Session:BeginTruckJobReset()
        pcall(function() Event:FireServer("Truck") end)
        task.wait(0.1)


        debugPrint("STEP 2: Teleporting to job starter location")
        root.CFrame = CFrame.new(34938.125, 134.5050048828125, -54577.07421875)
        task.wait(0.1)


        if isCycleTimedOut("STEP 3 start") then return end
        debugPrint("STEP 3: Looping until Malang destination found...")
        local resetReady = Session:WaitForFarm(farmId, function()
            local state = Session.TruckJobState
            return state and state.Kind ~= "resetting"
        end, 2, 0.05)
        if not resetReady then
            Session:MarkCycle("job")
            return Session:FailCycle("initial_job_reset_unconfirmed")
        end
        local acquired, acquisition = Session:AcquireTruckDestination({
            FarmId = farmId,
            Timeout = 20,
            ReadStatus = function() return checkWaypointStatus(true) end,
            ResetJob = function() Event:FireServer("Truck") end,
            BeforeAttempt = function()
                heartbeat()
                if not root.Parent or humanoid.Health <= 0 then error("Character lost while taking truck job", 0) end
                root.CFrame = CFrame.new(34938.125, 134.5050048828125, -54577.07421875)
            end,
            TriggerStarter = function()
                local etc = workspace:FindFirstChild("Etc")
                local jobs = etc and etc:FindFirstChild("Job")
                local truck = jobs and jobs:FindFirstChild("Truck")
                local starter = truck and truck:FindFirstChild("Starter")
                local prompt = starter and starter:FindFirstChildWhichIsA("ProximityPrompt", true)
                return firePrompt(prompt)
            end,
        })
        if Session.CycleTiming then Session.CycleTiming.Acquisition = acquisition end
        debugPrint(string.format("[CDID Job] %.2fs | attempts=%d | rerolls=%d | resetTimeouts=%d | missingPrompts=%d | pacing=%.2fs | resetSpacing=%.2fs", acquisition.Elapsed, acquisition.Attempts,
            acquisition.Rerolls, acquisition.ResetTimeouts, acquisition.PromptFailures, acquisition.PacingSeconds or 0,
            acquisition.ResetSpacing or 1.05))
        Session:MarkCycle("job")
        if not acquired then return Session:FailCycle(acquisition.Reason) end
        local routeConfirmedAt = os.clock()
        if not Session:IsFarmCurrent(farmId) then return end


        if isCycleTimedOut("STEP 4") then return end
        debugPrint("STEP 4: Teleporting to truck spawner")
        updateSpooferStatus("Spawning Truck...")
        heartbeat()
        root.CFrame = CFrame.new(35162.5859375, 134.5050048828125, -54685.9453125)
        task.wait(0.1)


        debugPrint("STEP 5: Spamming spawner prompt...")
        local spawnTimeout = os.clock() + 20
        spawnedCar = nil
        while Session:IsFarmCurrent(farmId) and os.clock() < spawnTimeout do
            heartbeat()
            spawnedCar = findPlayerTruck()
            if Session.TruckReady(spawnedCar) then
                debugPrint("STEP 5 DONE: Truck spawned! " .. tostring(spawnedCar.Name))
                break
            end

            root.CFrame = CFrame.new(35162.5859375, 134.5050048828125, -54685.9453125)

            local spawner = workspace:FindFirstChild("Etc")
                and workspace.Etc:FindFirstChild("Job")
                and workspace.Etc.Job:FindFirstChild("Truck")
                and workspace.Etc.Job.Truck:FindFirstChild("Spawner")
            local prompt = spawner and spawner:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and not spawnedCar then
                firePrompt(prompt)
            end
            Session:WaitForFarm(farmId, function()
                spawnedCar = findPlayerTruck()
                return Session.TruckReady(spawnedCar)
            end, 0.8, 0.05)
        end

        if not Session.TruckReady(spawnedCar) then
            debugPrint("Truck model or driving seat did not become ready; retrying without killing character")
            return Session:FailCycle("truck_not_ready")
        end

        if not Session:IsFarmCurrent(farmId) then return end


        Session:MarkCycle("spawn")

        debugPrint("STEP 6: Moving truck to holding area...")
        updateSpooferStatus("Moving to destination...")
        heartbeat()

        local finalWaypoint = findDeliveryWaypoint()
        if not finalWaypoint then
            debugPrint("Destination unavailable before travel; retrying job")
            return Session:FailCycle("destination_lost_before_travel")
        end

        local holdingCFrame = CFrame.new(finalWaypoint.Position + Vector3.new(0, 50, 0))

        ensurePrimaryPart(spawnedCar)
        if spawnedCar and spawnedCar.PrimaryPart then
            pcall(function() setModelAnchored(spawnedCar, false) end)


            local seat = spawnedCar:FindFirstChild("DriveSeat", true)
            if seat then
                pcall(function() root.Anchored = false end)


                local playerGui = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
                if playerGui then
                    local oldChassis = playerGui:FindFirstChild("A-Chassis Interface")
                    if oldChassis then pcall(function() oldChassis:Destroy() end) end
                end

                local prompt = getDrivePrompt(spawnedCar)
                local seated = false


                if prompt then
                    root.CFrame = seat.CFrame + Vector3.new(0, 3, 0)

                    pcall(function()
                        if Session.FarmAnchors[root] == nil then Session.FarmAnchors[root] = root.Anchored end
                        root.Velocity = Vector3.new(0, 0, 0)
                        root.Anchored = true
                    end)
                    task.wait(0.2)
                    pcall(function() root.Anchored = false end)
                    task.wait(0.8)

                    firePrompt(prompt)

                    seated = Session:WaitForFarm(farmId, function()
                        return humanoid.Parent and humanoid.SeatPart == seat
                    end, 1.5, 0.05)
                end


                if not seated then
                    debugPrint("Prompt sit failed, using physical seat:Sit()...")
                    root.CFrame = seat.CFrame + Vector3.new(0, 3, 0)
                    task.wait(0.2)
                    pcall(function() seat:Sit(humanoid) end)
                    seated = Session:WaitForFarm(farmId, function()
                        return humanoid.Parent and humanoid.SeatPart == seat
                    end, 1.5, 0.05)
                end

                if seated then
                    local chassisLoaded = false
                    local playerGui = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
                    if playerGui then
                        chassisLoaded = Session:WaitForFarm(farmId, function()
                            return playerGui:FindFirstChild("A-Chassis Interface") ~= nil
                        end, 4, 0.05)
                    end

                    if not chassisLoaded then
                        pcall(function() humanoid.Sit = false end)
                        Session:WaitForFarm(farmId, function() return humanoid.SeatPart == nil end, 0.5, 0.05)
                        local recovered = ensureDeliverySeat(spawnedCar, humanoid, root, farmId, 2)
                        chassisLoaded = recovered and Session:WaitForFarm(farmId, function()
                            return playerGui and playerGui:FindFirstChild("A-Chassis Interface") ~= nil
                        end, 3, 0.05)
                        if not chassisLoaded then
                            return Session:FailCycle("chassis_not_ready")
                        end
                    end
                else
                    warn("[ZentaraHub] Failed to sit in truck! Aborting...")
                    pcall(function() forceDeleteOldTruck(1) end)
                    pcall(function() Event:FireServer("Truck") end)
                    return Session:FailCycle("seat_not_ready")
                end
            end

            pcall(function()
                local trailer = spawnedCar:FindFirstChild("Trailer1")
                if trailer then trailer:Destroy() end
            end)

            Session:MarkCycle("seat")

            local startCFrame = spawnedCar:GetPivot()
            local startPos = startCFrame.Position
            local startRot = startCFrame - startPos
            local targetPos = holdingCFrame.Position
            local steps = 15
            for i = 1, steps do
                if not Session:IsFarmCurrent(farmId) then break end
                heartbeat()
                local currentPos = startPos:Lerp(targetPos, i / steps)
                spawnedCar:PivotTo(CFrame.new(currentPos) * startRot)
                task.wait(0.05)
            end

            if not Session:IsFarmCurrent(farmId) then return end
            task.wait(0.1)

            spawnedCar:PivotTo(CFrame.new(targetPos) * startRot)


            pcall(function() setModelAnchored(spawnedCar, true) end)
        else
            root.CFrame = holdingCFrame
            if Session.FarmAnchors[root] == nil then Session.FarmAnchors[root] = root.Anchored end
            root.Anchored = true
        end

        Session:MarkCycle("travel")

        if isCycleTimedOut("STEP 7") then return end
        local delay = math.max(50, tonumber(TeleportTimeValue) or 50)
        local countdownStarted = os.clock()
        local originalCountdownDeadline = countdownStarted + delay
        local countdownDeadline, countdownOverlap = Session.TruckCountdownDeadline(countdownStarted, delay,
            routeConfirmedAt, Session.CountdownOverlapDisabled)
        if Session.CycleTiming then
            Session.CycleTiming.Countdown = { Overlap = countdownOverlap, Preparation = countdownStarted -
            routeConfirmedAt, OriginalDeadline = originalCountdownDeadline }
        end
        debugPrint(string.format("STEP 7: Countdown %.2f seconds | preparation overlap=%.2fs", countdownDeadline - countdownStarted, countdownOverlap))
        local ready = Session:WaitFarmDeadline(farmId, countdownDeadline, function(remaining)
            updateSpooferStatus("Delaying Teleport: " .. tostring(remaining) .. "s")
            slideCountdownNumber(remaining)
        end)
        if not ready then return end
        Session:MarkCycle("wait")


        if isCycleTimedOut("STEP 8") then return end
        heartbeat()

        local car = spawnedCar
        character, root, humanoid = getCharacterParts()
        if not car or not car.Parent or not root or not humanoid then
            return Session:FailCycle("vehicle_or_character_lost")
        end
        Session:WaitForFarm(farmId, function()
            finalWaypoint = findDeliveryWaypoint(finalWaypoint)
            return finalWaypoint ~= nil
        end, 2, 0.05)
        if not finalWaypoint then return Session:FailCycle("destination_lost") end
        local seat = ensureDeliverySeat(car, humanoid, root, farmId, 2)
        if not seat then return Session:FailCycle("delivery_seat_lost") end

        local moneyBeforeDelivery = getCurrentMoney()
        local deliveryBalanceValid = Session.BalanceValid
        local minimumPayout = getgenv().ZentaraCDIDMinTruckPayout or 80000000
        local observedGain = 0
        local placementAttempts = 0
        local floorHeight = finalWaypoint.Position.Y
        local seatClearance = 3
        pcall(function()
            local bounds, size = car:GetBoundingBox()
            seatClearance = math.clamp(seat.Position.Y - (bounds.Position.Y - size.Y / 2), 1, 15)
        end)
        pcall(function()
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            local excludes = { car, character }
            if typeof(finalWaypoint) == "Instance" and finalWaypoint.Parent then table.insert(
                excludes, finalWaypoint.Parent) end
            params.FilterDescendantsInstances = excludes
            params.RespectCanCollide = true
            local hit = workspace:Raycast(finalWaypoint.Position + Vector3.new(0, 30, 0), Vector3.new(0, -100, 0), params)
            if hit then floorHeight = hit.Position.Y end
        end)
        local lastPlacementAt = -math.huge
        local desiredSeatPosition
        local placementChecked = false
        local function alignForDelivery()
            if not Session:IsFarmCurrent(farmId) or not car.Parent or not seat.Parent then return false end
            if humanoid.SeatPart ~= seat then
                local recovered = ensureDeliverySeat(car, humanoid, root, farmId, 1)
                if not recovered then return false end
                seat = recovered
            end
            local active = findDeliveryWaypoint(finalWaypoint)
            if not active then return false end
            finalWaypoint = active
            placementAttempts = placementAttempts + 1
            lastPlacementAt = os.clock()

            local forward = seat.CFrame.LookVector
            forward = Vector3.new(forward.X, 0, forward.Z)
            if forward.Magnitude < 0.01 then forward = Vector3.new(0, 0, -1) end
            local height = math.max(active.Position.Y + 1, floorHeight + seatClearance + 0.35)
            local position = Vector3.new(active.Position.X, height, active.Position.Z)
            desiredSeatPosition = position
            placementChecked = false
            local desiredSeat = CFrame.lookAt(position, position + forward.Unit)
            setModelAnchored(car, true)
            freezeModelVelocity(car)
            car:PivotTo(Session.DeliveryPivot(car:GetPivot(), seat.CFrame, desiredSeat))
            task.wait(0.05)
            setModelAnchored(car, false)
            freezeModelVelocity(car)
            seat.AssemblyLinearVelocity = Vector3.new(0, -2, 0)
            seat.AssemblyAngularVelocity = Vector3.zero
            debugPrint(string.format("[CDID Delivery] Placement %d | target=%s | seat offset=%.2f", placementAttempts, tostring(active.Position),
                (seat.Position - active.Position).Magnitude))
            return true
        end
        updateSpooferStatus("Aligning delivery at destination...")
        if not alignForDelivery() then return Session:FailCycle("initial_delivery_placement_failed") end


        debugPrint("STEP 10: Waiting for payout...")
        updateSpooferStatus("Waiting for payout...")

        if Session:IsFarmCurrent(farmId) then
            local payoutDeadline = math.max(os.clock() + 10, originalCountdownDeadline + 10)
            local hardPayoutDeadline = payoutDeadline + 4
            local missingWaypointAt
            local payoutReceived = false
            while Session:IsFarmCurrent(farmId) and os.clock() < payoutDeadline do
                heartbeat()
                local currentMoney = getCurrentMoney()
                if not deliveryBalanceValid and Session.BalanceValid then
                    moneyBeforeDelivery = currentMoney
                    deliveryBalanceValid = true
                elseif deliveryBalanceValid and Session.BalanceValid and Session.IsTruckPayoutDelta(currentMoney - moneyBeforeDelivery, minimumPayout) then
                    local gain = currentMoney - moneyBeforeDelivery
                    debugPrint("PAYOUT RECEIVED: +" .. formatMoney(gain))
                    updateSpooferStatus("Payout: +" .. formatMoney(gain))
                    payoutAmount = gain
                    Session:MarkCycle("delivery")
                    onEarningReceived(gain)
                    updateStatsUI()
                    payoutReceived = true
                    consecutiveFailures = 0
                    break
                end
                if deliveryBalanceValid and Session.BalanceValid then observedGain = math.max(observedGain,
                        currentMoney - moneyBeforeDelivery) end


                local active = findDeliveryWaypoint(finalWaypoint)
                if not active then
                    missingWaypointAt = missingWaypointAt or os.clock()
                    payoutDeadline = math.min(hardPayoutDeadline, math.max(payoutDeadline, missingWaypointAt + 4))
                else
                    missingWaypointAt = nil
                    finalWaypoint = active
                    local sincePlacement = os.clock() - lastPlacementAt
                    local horizontal, vertical = Session.DeliveryPlacementDrift(seat.Position, desiredSeatPosition)
                    if sincePlacement >= 0.5 and not placementChecked then
                        placementChecked = true
                        debugPrint(string.format("[CDID Delivery] Settled placement %d | horizontal drift=%.2f | vertical drift=%.2f | seated=%s", placementAttempts, horizontal, vertical,
                            tostring(humanoid.SeatPart == seat)))
                    end
                    if Session.ShouldRetryDelivery(placementAttempts, sincePlacement, horizontal, vertical) then
                        alignForDelivery()
                    end
                end
                task.wait(0.1)
            end

            if not payoutReceived then
                debugPrint("Payout not confirmed; preserving the failure in statistics")
                Session:FailCycle(observedGain > 0 and "payout_below_expected" or
                (missingWaypointAt and "balance_replication_timeout" or "delivery_trigger_unconfirmed"))
                if Session.CycleTiming then Session.CycleTiming.ObservedGain = observedGain end
                consecutiveFailures = consecutiveFailures + 1
            end
        end


        debugPrint("STEP 11: Fast cleanup for next cycle...")
        pcall(function()
            if humanoid then humanoid.Sit = false end
        end)
        task.wait(0.2)
        pcall(function() forceDeleteOldTruck(0.5) end)


        pcall(function()
            local playerGui = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
            if playerGui then
                local oldChassis = playerGui:FindFirstChild("A-Chassis Interface")
                if oldChassis then oldChassis:Destroy() end
            end
        end)


        pcall(function()
            local etc2 = workspace:FindFirstChild("Etc")
            local waypointRoot2 = etc2 and etc2:FindFirstChild("Waypoint")
            if waypointRoot2 then
                for _, wp in pairs(waypointRoot2:GetChildren()) do
                    if wp.Name == "Waypoint" then
                        wp:Destroy()
                    end
                end
            end
        end)

        debugPrint("=== END runTruckCycle ===")
        return payoutAmount > 0 and payoutAmount or nil
    end

    RunService     = game:GetService("RunService")
    CurrentPing    = 0
    frameCount     = 0
    timeElapsedFPS = 0
    plr            = Player
    local function updatePing()
        local ping_seconds = plr:GetNetworkPing()
        return math.round(ping_seconds * 2000)
    end

    Session:Connect(RunService.RenderStepped, function(deltaTime)
        frameCount = frameCount + 1
        timeElapsedFPS = timeElapsedFPS + deltaTime
        if timeElapsedFPS >= 1 then
            local averageFPS = math.floor(frameCount / timeElapsedFPS)
            pcall(function()
                NewSensorF.PingFPSLabel.Text = "@" ..
                (game.Players.LocalPlayer and game.Players.LocalPlayer.Name or "Unknown") ..
                "  |  Ping: " ..
                tostring(CurrentPing) .. "ms  |  FPS: " .. tostring(averageFPS)
                NewSensorF.ScriptName.Text = "CDID Autofarm"
                if ZUI.FPSLabel then ZUI.FPSLabel:SetDesc(tostring(averageFPS) .. " FPS") end
                if ZUI.PingLabel then ZUI.PingLabel:SetDesc(tostring(CurrentPing) .. " ms") end
            end)
            frameCount = 0
            timeElapsedFPS = 0
        end
    end)

    task.spawn(function()
        while task.wait(1) do
            CurrentPing = updatePing()
        end
    end)

    convertAbbreviatedInput = Session.ParseTarget

    vu = game:GetService("VirtualUser")
    Session:Connect(game:GetService("Players").LocalPlayer.Idled, function()
        local camera = workspace.CurrentCamera
        if not camera then return end
        vu:Button2Down(Vector2.new(0, 0), camera.CFrame)
        task.wait(0.1)
        vu:Button2Up(Vector2.new(0, 0), camera.CFrame)
    end)

    local function checkPriv()
        if AZHUBDEBUG then return end
        if #game:GetService("Players"):GetChildren() > 1 then
            warn("[ZentaraHub] Recommended to use Autofarm in a Private Server with only 1 person!")
        end
        if not MainScreenGUI:FindFirstChild("SensorAuto") then
            ZentaraKick("[ZentaraHub] Client modification / tamper detected! ")
        end
        if NewSensorF and NewSensorF.Visible == false then
            ZentaraKick("[ZentaraHub] Client modification / tamper detected! ")
        end
    end

    local function getCharacterData()
        local char = Player.Character
        if not char or not char.Parent then char = Player.CharacterAdded:Wait() end
        local root = char:WaitForChild("HumanoidRootPart", 5)
        local hum = char:WaitForChild("Humanoid", 5)
        return char, root, hum
    end

    Aturned = false

    local function setAutofarm(value)
        value = value == true
        if value and AutofarmEnabled then return end
        if ZUI.AutofarmMainToggle then ZUI.AutofarmMainToggle:SetValue(value, true) end
        if not value then
            Session:StopFarm()
            return
        end
        Session:StopFarm()
        Session.FarmGeneration = Session.FarmGeneration + 1
        local farmId = Session.FarmGeneration
        AutofarmEnabled = value
        if value == true then
            if #game:GetService("Players"):GetPlayers() > 1 then
                ZentaraKick("[ZentaraHub] Use Private Server / Max 1 Player at this Server")
                return
            end

            if game.PlaceId == 9508940498 then
                ZentaraKick("[ZentaraHub] Use Autofarm in East Java / Jawa Timur ")
            end

            truckLostMidCycle = false
            farmStartedAt = os.time()
            Session.FarmStartedClock = os.clock()
            Session.LastFarmElapsed = 0
            farmStartMoney = getCurrentMoney()
            lastTrackedMoney = farmStartMoney
            selfTrackedEarnings = 0
            Session:ResetPerformance()
            Session.TruckJobState = {}
            if ZUI.DeliverySuccessLabel then ZUI.DeliverySuccessLabel:SetDesc("Paid: 0 | Failed: 0") end
            if ZUI.CycleTimingLabel then ZUI.CycleTimingLabel:SetDesc("Waiting for the first delivery") end
            if ZUI.LastDeliveryFailureLabel then ZUI.LastDeliveryFailureLabel:SetDesc("No failed attempts recorded") end
            payoutHistory = {}
            consecutiveFailures = 0
            getgenv().CurrentAverageEarnings = 0
            getgenv().CurrentTotalEarned = 0
            getgenv().CurrentFarmSeconds = 0

            if not AZHUBDEBUG then
                local windGui
                for _, child in ipairs(game:GetService("CoreGui"):GetChildren()) do
                    if child:IsA("ScreenGui") and (child.Name:find("Wind") or child:FindFirstChild("Main") or child:FindFirstChild("Container")) then
                        windGui = child
                        break
                    end
                end
                if not windGui then
                    for _, child in ipairs(game:GetService("Players").LocalPlayer.PlayerGui:GetChildren()) do
                        if child:IsA("ScreenGui") and (child.Name:find("Wind") or child:FindFirstChild("Main") or child:FindFirstChild("Container")) then
                            windGui = child
                            break
                        end
                    end
                end

                if windGui then
                    windGui.DisplayOrder = 1000000
                    pcall(function()
                        windGui.Parent = gethui and gethui() or game:GetService("CoreGui")
                    end)
                end

                MainScreenGUI.DisplayOrder = 999999
                pcall(function()
                    MainScreenGUI.Parent = gethui and gethui() or game:GetService("CoreGui")
                end)

                NewSensorF.Visible = true
                local duration = 0.5
                local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

                TweenService:Create(NewSensorF, tweenInfo, { BackgroundTransparency = 0 }):Play()
                TweenService:Create(NewSensorF.Logo, tweenInfo, { ImageTransparency = 0 }):Play()
                TweenService:Create(NewSensorF.Logo.UIStroke, tweenInfo, { Transparency = 0 }):Play()
                TweenService:Create(NewSensorF.TitleLabel, tweenInfo, { TextTransparency = 0 }):Play()
                if NewSensorF:FindFirstChild("SubTitleLabel") then
                    TweenService:Create(NewSensorF.SubTitleLabel, tweenInfo, { TextTransparency = 0 }):Play()
                end
                TweenService:Create(NewSensorF.AutoStatus, tweenInfo, { TextTransparency = 0 }):Play()
                TweenService:Create(NewSensorF.DiscordInvite, tweenInfo, { TextTransparency = 0 }):Play()
                TweenService:Create(NewSensorF.ScriptName, tweenInfo, { TextTransparency = 0 }):Play()
                TweenService:Create(NewSensorF.PingFPSLabel, tweenInfo, { TextTransparency = 0 }):Play()

                for _, child in ipairs(NewSensorF.StatsFrame:GetDescendants()) do
                    if child:IsA("TextLabel") then
                        TweenService:Create(child, tweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
                task.wait(duration + 0.1)
            end

            checkPriv()
            Aturned = true

            if TargetEnabled then
                pcall(function() ZUI.TargetLabel:SetDesc("Target: " ..
                    formatMoney(convertAbbreviatedInput(TargetBoxValue))) end)
            else
                pcall(function() ZUI.TargetLabel:SetDesc("Target: Not Enabled") end)
            end

            workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
            InitialMap()
            task.wait(1)
            if Session.FarmGeneration ~= farmId or not AutofarmEnabled then return end


            getgenv().LastMoneyIncreaseTime = os.time()

            local jpower = 0
            pcall(function()
                local hum = Player.Character:FindFirstChildOfClass("Humanoid")
                Session.JumpOriginal = { Humanoid = hum, JumpPower = hum.JumpPower, JumpHeight = hum.JumpHeight }
                if hum.UseJumpPower then
                    Player.Character:FindFirstChildOfClass("Humanoid").JumpPower = jpower
                else
                    Player.Character:FindFirstChildOfClass("Humanoid").JumpHeight = jpower
                end
            end)

            ChatSystem("Autofarm started! Spawning truck please wait...")
            settings().Rendering.QualityLevel = 5


            local gcTick = 0
            Session:SpawnFarm(function()
                while Session:IsFarmCurrent(farmId) do
                    gcTick = gcTick + 1
                    if gcTick >= 60 then
                        gcTick = 0
                        pcall(function() collectgarbage("collect") end)
                    end


                    if os.time() - (getgenv().LastMoneyIncreaseTime or os.time()) > 240 then
                        warn("[ZentaraHub] Anti-stuck: No money increase for 240 seconds! Resetting...")
                        getgenv().LastMoneyIncreaseTime = os.time()
                        pcall(function()
                            local char = game.Players.LocalPlayer.Character
                            if char and char:FindFirstChild("Humanoid") then
                                char.Humanoid.Health = 0
                            end
                            task.wait(1)
                            if char and char.Parent then
                                char:Destroy()
                            end
                        end)
                    end

                    local _, r, h = getCharacterData()
                    if r and r.Position.Y < -100 then
                        warn("[ZentaraHub] Void detected! Teleporting to safety...")
                        if r then r.CFrame = CFrame.new(0, 50, 0) end
                    end
                    task.wait(0.5)
                end
            end)

            startWatchdog()


            Session:SpawnFarm(function()
                local cycleCount = 0
                while Session:IsFarmCurrent(farmId) do
                    local character, root, humanoid = getCharacterParts()
                    if not character or not root or not humanoid or humanoid.Health <= 0 then
                        updateSpooferStatus("Waiting for character respawn...")
                        task.wait(2)
                        truckLostMidCycle = false
                        continue
                    end

                    cycleCount = cycleCount + 1
                    heartbeat()


                    if cycleCount % 100 == 0 then
                        pcall(InitialMap)
                        task.wait(0.5)
                    end


                    if cycleCount % 30 == 0 then
                        for co in pairs(activeFollowCoroutines) do
                            if coroutine.status(co) == "dead" then
                                activeFollowCoroutines[co] = nil
                                followCoroutineCount = math.max(0, followCoroutineCount - 1)
                            end
                        end
                    end

                    checkPriv()
                    Session:BeginCycle()
                    local timeout = math.max(CYCLE_TIMEOUT, (tonumber(TeleportTimeValue) or 50) + 90)
                    local ok, err, timedOut = pcall(runWithTimeout, runTruckCycle, timeout, "Truck cycle")

                    for part, anchored in pairs(Session.FarmAnchors) do
                        pcall(function() if part.Parent then part.Anchored = anchored end end)
                    end
                    table.clear(Session.FarmAnchors)
                    if timedOut then
                        Session:FailCycle("cycle_timeout")
                    elseif not ok then
                        Session:FailCycle("cycle_error")
                        if Session.CycleTiming then Session.CycleTiming.Error = tostring(err) end
                    end
                    local timing = Session:FinishCycle(ok and not timedOut and err or nil)
                    if timing then
                        local fields = {}
                        for _, name in ipairs({ "job", "spawn", "seat", "travel", "wait", "delivery", "cleanup" }) do
                            table.insert(fields,
                                string.format("%s=%.2fs", name, timing.Stages[name] or 0))
                        end
                        debugPrint(string.format("[CDID Timing] total=%.2fs | paid=%s | %s", timing.Duration,
                            tostring(timing.Success),
                            table.concat(fields, " | ") ..
                            (timing.Reason and " | reason=" .. timing.Reason or "")))
                        if ZUI.CycleTimingLabel then
                            ZUI.CycleTimingLabel:SetDesc(string.format("Last: %.1fs | Average incl. retries: %.1fs", timing.Duration,
                                Session.Performance.AverageSeconds))
                        end
                        if ZUI.DeliverySuccessLabel then
                            local stats = Session.Performance
                            ZUI.DeliverySuccessLabel:SetDesc(string.format("Paid: %d | Failed: %d | Last: %s",
                                stats.Completed, stats.Failed,
                                timing.Success and "paid" or timing.Reason or
                                "unconfirmed"))
                        end
                        if ZUI.LastDeliveryFailureLabel and Session.Performance.LastFailure then
                            local failed = Session.Performance.LastFailure
                            ZUI.LastDeliveryFailureLabel:SetDesc(string.format("%s | %.1fs%s",
                                failed.Reason, failed.Duration,
                                failed.Error and " | " .. failed.Error or ""))
                        end
                    end
                    if timedOut then
                        warn("[ZentaraHub] Truck cycle timed out; cancelled before retry.")
                        consecutiveFailures = consecutiveFailures + 1
                    elseif not ok then
                        consecutiveFailures = consecutiveFailures + 1
                    end
                    if consecutiveFailures >= MAX_CONSECUTIVE_FAILURES_HARD_RESET then
                        consecutiveFailures = 0
                        pcall(function() if humanoid.Parent then humanoid.Health = 0 end end)
                    end
                    if not ok then
                        warn("[ZentaraHub] Truck cycle error: " .. tostring(err))
                        truckLostMidCycle = false
                        updateSpooferStatus("Error! Retrying...")
                        task.wait(3)
                    end

                    if cycleCount % 50 == 0 then
                        pcall(function() collectgarbage("collect") end)
                    end
                    task.wait(0.05)
                end

                if Session.FarmGeneration == farmId then Session:RestoreFarm() end

                for co in pairs(activeFollowCoroutines) do
                    activeFollowCoroutines[co] = nil
                end
                followCoroutineCount = 0
            end)
        else
            Aturned = false
        end
    end

    ToggleAutofarmCallback = function(value)
        local ok, err = pcall(setAutofarm, value)
        if not ok then
            Session:StopFarm()
            if ZUI.AutofarmMainToggle then ZUI.AutofarmMainToggle:SetValue(false, true) end
            error(err, 0)
        end
    end

    MiscTab:Section({ Title = "Time Trial Controls" })
    ZUI.TrialTimeInput = TrialSection:Input({
        Title = "Set Finish Time (Seconds)",
        Placeholder = "1",
        AcceptedCharacters = "Numeric",
        Callback = function(input)
            TrialWaypointTime = input
        end,
    }, "ZUI.TrialTimeInput")

    alreadyStarted = false
    Session.TrialGeneration = 0
    Session.TrialStop = function()
        Session.TrialGeneration = Session.TrialGeneration + 1
        TrialEnabled = false
        if Session.TrialCleanup then
            Session.TrialCleanup(); Session.TrialCleanup = nil
        end
    end
    table.insert(Session.Cleanups, function() Session.TrialStop() end)
    TrialSection:Toggle({
        Title = "Start Time Trial",
        Default = false,
        Callback = function(value)
            if not value then
                Session.TrialStop(); return
            end
            if not IsPlus then return false end
            local seconds = tonumber(TrialWaypointTime)
            if not seconds or seconds <= 0 or seconds > 120 then error("Finish time must be between 0 and 120 seconds", 0) end
            if alreadyStarted then return false end
            alreadyStarted = true; TrialEnabled = true
            Session.TrialGeneration = Session.TrialGeneration + 1
            local id = Session.TrialGeneration
            task.spawn(function()
                local anchors = {}
                local function restore()
                    for part, value in pairs(anchors) do pcall(function() if part.Parent then part.Anchored = value end end) end
                    table.clear(anchors)
                end
                Session.TrialCleanup = restore
                local ok, err = pcall(function()
                    local char = plr.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    if not root then error("Character unavailable", 0) end
                    local race = workspace.Etc.Race
                    root.CFrame = CFrame.new(race.TimeTrial.Start.WorldPivot.Position)
                    firePrompt(race.TimeTrial.Start.Prompt)
                    local deadline = os.clock() + 20
                    local car
                    repeat
                        if id ~= Session.TrialGeneration or not Session.Active then return end
                        car = findPlayerTruck()
                        if not car then task.wait(0.1) end
                    until car or os.clock() >= deadline
                    if not car then error("Race vehicle did not spawn", 0) end
                    for _, part in ipairs(car:GetDescendants()) do
                        if part:IsA("BasePart") then
                            anchors[part] = part.Anchored; part.Anchored = true
                        end
                    end
                    local checkpoints = race.Checkpoint:GetChildren()
                    table.sort(checkpoints,
                        function(a, b) return (tonumber(a.Name) or math.huge) < (tonumber(b.Name) or math.huge) end)
                    table.insert(checkpoints, race.FinishPoint)
                    for _, checkpoint in ipairs(checkpoints) do
                        local start = car:GetPivot()
                        local destination = CFrame.new(checkpoint.WorldPivot.Position)
                        local begun = os.clock()
                        repeat
                            if id ~= Session.TrialGeneration or not Session.Active or not car.Parent then return end
                            local alpha = math.clamp((os.clock() - begun) / seconds, 0, 1)
                            car:PivotTo(start:Lerp(destination, alpha))
                            task.wait(0.03)
                        until os.clock() - begun >= seconds
                        car:PivotTo(destination)
                    end
                end)
                restore()
                if id == Session.TrialGeneration then
                    Session.TrialCleanup = nil; TrialEnabled = false
                end
                alreadyStarted = false
                if not ok then WindUI:Notify({ Title = "Time Trial", Content = tostring(err), Type =
                    "Error" }) end
            end)
        end,
    }, "TrialMainToggle")

    pcall(function()
        local dealershipContainer = game.Workspace.Etc.Dealership
        local travelContainer = game.Workspace.Etc.TransCDID
        local teleportList = {}
        local teleportLocations = {}

        for _, dealership in pairs(dealershipContainer:GetChildren()) do
            if dealership:IsA("Model") then
                local tName = "[DEALERSHIP] " .. tostring(dealership.Name)
                table.insert(teleportList, tName)
                teleportLocations[tName] = { type = "Dealership", name = dealership.Name }
            end
        end

        for _, travel in pairs(travelContainer:GetChildren()) do
            if travel:IsA("Model") then
                local tName = "[CITY] " .. tostring(travel.Name)
                table.insert(teleportList, tName)
                teleportLocations[tName] = { type = "City", name = travel.Name }
            end
        end

        local selectedLocation = teleportList[1] or "None"
        local isTeleporting = false

        local RunService = game:GetService("RunService")

        local function smoothTeleport(targetPos, callback)
            if isTeleporting then return false, "Teleport already running" end
            isTeleporting = true
            local char = plr.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum then
                isTeleporting = false; return false, "Character unavailable"
            end
            local anchored = hrp.Anchored
            local collision = {}
            local force, gyro
            local arrived = false
            local ok, err = pcall(function()
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        collision[part] = part.CanCollide; part.CanCollide = false
                    end
                end
                hrp.Anchored = false
                pcall(function() plr:RequestStreamAroundAsync(targetPos, 3) end)
                force = Instance.new("BodyVelocity"); force.Name = "ZentaraTeleportVel"
                force.MaxForce = Vector3.new(1e6, 9e9, 1e6); force.Parent = hrp
                gyro = Instance.new("BodyGyro"); gyro.Name = "ZentaraTeleportGyro"
                gyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5); gyro.P = 5000; gyro.D = 300; gyro.Parent = hrp
                local goal = targetPos + Vector3.new(0, 3, 0)
                local deadline = os.clock() + 120
                while Session.Active and char.Parent and hrp.Parent and hum.Health > 0 and os.clock() < deadline do
                    local delta = goal - hrp.Position
                    if delta.Magnitude < 12 then
                        arrived = true; break
                    end
                    force.Velocity = delta.Unit * math.min(350, delta.Magnitude * 4)
                    local horizontal = Vector3.new(delta.X, 0, delta.Z)
                    if horizontal.Magnitude > 0.01 then gyro.CFrame = CFrame.lookAt(hrp.Position, hrp.Position +
                        horizontal) end
                    task.wait(0.03)
                end
                if arrived and hrp.Parent then
                    hrp.CFrame = CFrame.new(goal)
                    hrp.AssemblyLinearVelocity = Vector3.zero
                end
            end)
            if force then force:Destroy() end
            if gyro then gyro:Destroy() end
            for part, value in pairs(collision) do pcall(function() if part.Parent then part.CanCollide = value end end) end
            pcall(function() if hrp.Parent then hrp.Anchored = anchored end end)
            isTeleporting = false
            if not ok then error(err, 0) end
            if not arrived then
                WindUI:Notify({ Title = "Teleport", Content = "Teleport cancelled or timed out", Type =
                "Error" }); return false
            end
            if callback then callback() end
            return true
        end

        MiscTab:Section({ Title = "Teleport List" })

        TeleportSection:Dropdown({
            Title = "Select Destination",
            Multi = false,
            Required = true,
            Values = teleportList,
            Default = 1,
            Callback = function(Value)
                selectedLocation = Value
                WindUI:Notify({ Title = "Teleport", Content = "Destination set to: " ..
                tostring(Value), Duration = 3 })
            end,
        }, "TeleportDropdown")

        TeleportSection:Button({
            Title = "Teleport",
            Callback = function()
                if isTeleporting then
                    WindUI:Notify({ Title = "Teleport", Content = "Already teleporting! Please wait.", Duration = 3 })
                    return
                end
                if selectedLocation and teleportLocations[selectedLocation] then
                    local locInfo = teleportLocations[selectedLocation]

                    task.spawn(function()
                        if locInfo.type == "Dealership" then
                            WindUI:Notify({ Title = "Teleport", Content = "Instant teleporting to " .. tostring(selectedLocation) .. "...", Duration = 3 })
                            local dealerModel = game.Workspace.Etc.Dealership:FindFirstChild(locInfo.name)
                            if dealerModel then
                                local targetPos = dealerModel.WorldPivot.Position
                                pcall(function() plr:RequestStreamAroundAsync(targetPos) end)
                                task.wait(0.2)
                                local char = plr.Character
                                if char and char:FindFirstChild("HumanoidRootPart") then
                                    char.HumanoidRootPart.CFrame = CFrame.new(targetPos.X, targetPos.Y + 3, targetPos.Z)
                                end
                                task.wait(0.5)
                                local prompt = dealerModel:FindFirstChild("Prompt")
                                if prompt then
                                    pcall(function() fireproximityprompt(prompt) end)
                                end
                                WindUI:Notify({ Title = "ZentaraHub", Content = "Arrived at " .. locInfo.name, Duration = 3 })
                            end
                        else
                            WindUI:Notify({ Title = "Teleport", Content = "Smooth teleporting to " .. tostring(selectedLocation) .. "...", Duration = 5 })
                            local cityModel = workspace.Etc.TransCDID:FindFirstChild(locInfo.name)
                            if cityModel then
                                local targetPos = cityModel.WorldPivot.Position
                                smoothTeleport(targetPos, function()
                                    WindUI:Notify({ Title = "ZentaraHub", Content = "Arrived at " .. locInfo.name, Duration = 3 })
                                end)
                            end
                        end
                    end)
                end
            end,
        })

        MiscTab:Section({ Title = "Danger Zone" })
        MiscTab:Button({
            Title = "Force Stop All Activities",
            Desc = "Immediately stops the autofarm and resets character",
            Callback = function()
                Session:StopFarm()
                if Session.TrialStop then Session.TrialStop() end
                local character = game.Players.LocalPlayer.Character
                if character and character:FindFirstChild("Humanoid") then
                    character.Humanoid.Health = 0
                end
                Window:Dialog({
                    Title = "Force Stopped",
                    Content = "All activities have been forcefully stopped.",
                    Buttons = { { Title = "OK" } }
                })
            end
        })

        EnvTab:Section({ Title = "Vehicle Services" })
        EnvTab:Button({
            Title = "Refuel Car",
            Desc = "Fills up your vehicle's gas tank",
            Callback = function()
                pcall(function()
                    game:GetService("ReplicatedStorage").NetworkContainer.RemoteEvents.Fuel:FireServer()
                end)
            end
        })

        EnvTab:Button({
            Title = "Wash Car",
            Desc = "Cleans your vehicle",
            Callback = function()
                pcall(function()
                    game:GetService("ReplicatedStorage").NetworkContainer.RemoteEvents.Wash:FireServer()
                end)
            end
        })

        EnvTab:Section({ Title = "Visual Modifications" })
        local BackfireLoop
        EnvTab:Toggle({
            Title = "Toggle Auto Backfire",
            Desc = "Spams backfire sound/visuals continuously",
            Default = false,
            Callback = function(state)
                if state then
                    BackfireLoop = task.spawn(function()
                        while task.wait(0.1) do
                            pcall(function()
                                local CName = game.Players.LocalPlayer.Name .. "sCar"
                                local ev = workspace.Vehicles[CName]:FindFirstChild("Bratatak")
                                if ev then ev:FireServer() end
                            end)
                        end
                    end)
                else
                    if BackfireLoop then
                        task.cancel(BackfireLoop)
                        BackfireLoop = nil
                    end
                end
            end
        })

        EnvTab:Input({
            Title = "Custom Plate (Visual Only)",
            Desc = "?? WARNING: This is client-side only (visual)",
            Placeholder = "Enter Plate Text",
            Callback = function(txt)
                pcall(function()
                    local CName = game.Players.LocalPlayer.Name .. "sCar"
                    local body = workspace.Vehicles[CName]:FindFirstChild("Body")
                    if body and body:FindFirstChild("Plate Text") then
                        body["Plate Text"].Plates.Rear.SGUI.Identifier.Text = txt
                        body["Plate Text"].Plates.Front.SGUI.Identifier.Text = txt
                    end
                end)
            end
        })

        local envState = {
            flyEnabled = false,
            flySpeed = 50,
            infiniteJumpEnabled = false,
            antiFlingEnabled = false,
            clickTpEnabled = false,
            spectating = false,
            spectateTarget = nil,
            originalGravity = workspace.Gravity,
        }

        local flyBody, flyGyro, flyConnection
        local infiniteJumpConn, antiFlingConn, clickTpConn

        local function getCharParts()
            local char = plr.Character
            if not char then return nil, nil, nil end
            return char, char:FindFirstChildOfClass("Humanoid"),
                char:FindFirstChild("HumanoidRootPart")
        end

        local function getPlayerList()
            local list = {}
            for _, p in ipairs(game.Players:GetPlayers()) do
                if p ~= plr then table.insert(list, p.Name) end
            end
            if #list == 0 then table.insert(list, "No Players") end
            return list
        end


        EnvTab:Section({ Title = "Character" })

        local walkSpeedSlider = EnvTab:Slider({
            Title = "Walk Speed",
            Desc = "Default: 16",
            Min = 16,
            Max = 200,
            Default = 16,
            Callback = function(val)
                pcall(function()
                    local _, hum = getCharParts()
                    if hum then hum.WalkSpeed = val end
                end)
            end
        })

        local jumpHeightSlider = EnvTab:Slider({
            Title = "Jump Height",
            Desc = "Default: 50",
            Min = 50,
            Max = 500,
            Default = 50,
            Callback = function(val)
                pcall(function()
                    local _, hum = getCharParts()
                    if hum then hum.JumpPower = val end
                end)
            end
        })

        EnvTab:Slider({
            Title = "Gravity Control",
            Desc = "Default: 196",
            Min = 0,
            Max = 500,
            Default = math.floor(workspace.Gravity),
            Callback = function(val)
                pcall(function() workspace.Gravity = val end)
            end
        })


        EnvTab:Section({ Title = "Movement" })

        EnvTab:Slider({
            Title = "Fly Speed",
            Desc = "Speed when flying",
            Min = 10,
            Max = 200,
            Default = 50,
            Callback = function(val) envState.flySpeed = val end
        })

        local function startFly()
            local char, hum, hrp = getCharParts()
            if not hrp then return end
            envState.flyEnabled = true
            flyBody = Instance.new("BodyVelocity")
            flyBody.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            flyBody.Velocity = Vector3.new(0, 0, 0)
            flyBody.Parent = hrp
            flyGyro = Instance.new("BodyGyro")
            flyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            flyGyro.P = 9e4
            flyGyro.D = 1000
            flyGyro.Parent = hrp
            if hum then hum.PlatformStand = true end
            local cam = workspace.CurrentCamera
            local UIS = game:GetService("UserInputService")
            flyConnection = Session:Connect(game:GetService("RunService").RenderStepped, function()
                pcall(function()
                    if not envState.flyEnabled or not hrp or not hrp.Parent then return end
                    local speed = envState.flySpeed
                    local dir = Vector3.new(0, 0, 0)
                    if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
                    if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
                    if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
                    if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
                    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
                    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
                    if dir.Magnitude > 0 then dir = dir.Unit end
                    flyBody.Velocity = dir * speed
                    flyGyro.CFrame = cam.CFrame
                end)
            end)
        end

        local function stopFly()
            envState.flyEnabled = false
            if flyConnection then
                flyConnection:Disconnect(); flyConnection = nil
            end
            if flyBody then
                flyBody:Destroy(); flyBody = nil
            end
            if flyGyro then
                flyGyro:Destroy(); flyGyro = nil
            end
            pcall(function()
                local _, hum = getCharParts()
                if hum then hum.PlatformStand = false end
            end)
        end

        EnvTab:Toggle({
            Title = "Fly",
            Desc = "WASD to move, Space/Shift for up/down",
            Default = false,
            Callback = function(state)
                if state then startFly() else stopFly() end
            end
        })

        EnvTab:Toggle({
            Title = "Infinite Jump",
            Desc = "Jump while in mid-air",
            Default = false,
            Callback = function(state)
                envState.infiniteJumpEnabled = state
                if state then
                    infiniteJumpConn = Session:Connect(game:GetService("UserInputService").JumpRequest,
                        function()
                            pcall(function()
                                local _, hum = getCharParts()
                                if hum and envState.infiniteJumpEnabled then
                                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                                end
                            end)
                        end)
                else
                    if infiniteJumpConn then
                        infiniteJumpConn:Disconnect(); infiniteJumpConn = nil
                    end
                end
            end
        })

        EnvTab:Toggle({
            Title = "Anti Fling / Anti Ragdoll",
            Desc = "Prevents velocity manipulation and ragdoll",
            Default = false,
            Callback = function(state)
                envState.antiFlingEnabled = state
                if state then
                    antiFlingConn = Session:Connect(game:GetService("RunService").Heartbeat, function()
                        pcall(function()
                            local _, hum, hrp = getCharParts()
                            if not hrp then return end
                            local vel = hrp.AssemblyLinearVelocity
                            if vel.Magnitude > 50 then
                                hrp.AssemblyLinearVelocity = vel.Unit * 50
                            end
                            if hum and hum.PlatformStand and not envState.flyEnabled then
                                hum.PlatformStand = false
                            end
                            if hum then
                                local s = hum:GetState()
                                if s == Enum.HumanoidStateType.FallingDown or s == Enum.HumanoidStateType.Ragdoll then
                                    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                                end
                            end
                        end)
                    end)
                else
                    if antiFlingConn then
                        antiFlingConn:Disconnect(); antiFlingConn = nil
                    end
                end
            end
        })


        EnvTab:Section({ Title = "Teleportation" })

        EnvTab:Toggle({
            Title = "Click to Teleport",
            Desc = "Ctrl+Click to teleport to cursor position",
            Default = false,
            Callback = function(state)
                envState.clickTpEnabled = state
                if state then
                    local mouse = plr:GetMouse()
                    local UIS = game:GetService("UserInputService")
                    clickTpConn = Session:Connect(mouse.Button1Down, function()
                        pcall(function()
                            if not envState.clickTpEnabled then return end
                            if not UIS:IsKeyDown(Enum.KeyCode.LeftControl) and not UIS:IsKeyDown(Enum.KeyCode.RightControl) then return end
                            local _, _, hrp = getCharParts()
                            if hrp and mouse.Hit then
                                local targetPos = mouse.Hit.Position + Vector3.new(0, 3, 0)
                                hrp.Anchored = true
                                pcall(function() plr:RequestStreamAroundAsync(targetPos) end)
                                task.wait(0.2)
                                hrp.CFrame = CFrame.new(targetPos)
                                task.wait(0.2)
                                hrp.Anchored = false
                            end
                        end)
                    end)
                else
                    if clickTpConn then
                        clickTpConn:Disconnect(); clickTpConn = nil
                    end
                end
            end
        })


        EnvTab:Section({ Title = "Players" })

        local spectateDropdown = EnvTab:Dropdown({
            Title = "Spectate Player",
            Multi = false,
            Required = true,
            Values = getPlayerList(),
            Default = 1,
            Callback = function(val) envState.spectateTarget = val end
        }, "SpectateDropdown")

        EnvTab:Button({
            Title = "Start Spectate",
            Desc = "Watch the selected player's perspective",
            Callback = function()
                pcall(function()
                    if not envState.spectateTarget or envState.spectateTarget == "No Players" then return end
                    local target = game.Players:FindFirstChild(envState.spectateTarget)
                    if target and target.Character then
                        local hum = target.Character:FindFirstChildOfClass("Humanoid")
                        if hum then
                            workspace.CurrentCamera.CameraSubject = hum
                            envState.spectating = true
                            WindUI:Notify({ Title = "Spectate", Content = "Now spectating " ..
                            envState.spectateTarget, Duration = 3 })
                        end
                    end
                end)
            end
        })

        EnvTab:Button({
            Title = "Exit Spectate",
            Desc = "Return camera to your character",
            Callback = function()
                pcall(function()
                    local _, hum = getCharParts()
                    if hum then
                        workspace.CurrentCamera.CameraSubject = hum
                        envState.spectating = false
                        WindUI:Notify({ Title = "Spectate", Content = "Returned to your character", Duration = 3 })
                    end
                end)
            end
        })

        local tpPlayerTarget = nil
        local tpDropdown = EnvTab:Dropdown({
            Title = "Teleport to Player",
            Multi = false,
            Required = true,
            Values = getPlayerList(),
            Default = 1,
            Callback = function(val) tpPlayerTarget = val end
        }, "TpPlayerDropdown")

        EnvTab:Button({
            Title = "Teleport",
            Desc = "Teleport to the selected player",
            Callback = function()
                pcall(function()
                    if not tpPlayerTarget or tpPlayerTarget == "No Players" then return end
                    local target = game.Players:FindFirstChild(tpPlayerTarget)
                    if target and target.Character then
                        local targetHRP = target.Character:FindFirstChild("HumanoidRootPart")
                        local _, _, myHRP = getCharParts()
                        if targetHRP and myHRP then
                            myHRP.Anchored = true
                            pcall(function() plr:RequestStreamAroundAsync(targetHRP.Position) end)
                            task.wait(0.2)
                            myHRP.CFrame = targetHRP.CFrame * CFrame.new(3, 0, 0)
                            task.wait(0.2)
                            myHRP.Anchored = false
                            WindUI:Notify({ Title = "Teleport", Content = "Teleported to " .. tpPlayerTarget, Duration = 3 })
                        end
                    end
                end)
            end
        })


        Session:Connect(game.Players.PlayerAdded, function()
            task.wait(1)
            local list = getPlayerList()
            pcall(function() spectateDropdown:Refresh(list) end)
            pcall(function() tpDropdown:Refresh(list) end)
        end)

        Session:Connect(game.Players.PlayerRemoving, function(p)
            task.wait(0.5)
            local list = getPlayerList()
            pcall(function() spectateDropdown:Refresh(list) end)
            pcall(function() tpDropdown:Refresh(list) end)
            if envState.spectating and p.Name == envState.spectateTarget then
                pcall(function()
                    local _, hum = getCharParts()
                    if hum then workspace.CurrentCamera.CameraSubject = hum end
                    envState.spectating = false
                end)
            end
        end)


        Session:Connect(plr.CharacterAdded, function(char)
            task.wait(0.5)
            pcall(function()
                local hum = char:WaitForChild("Humanoid", 5)
                if hum then
                    if walkSpeedSlider and walkSpeedSlider.Value > 16 then hum.WalkSpeed = walkSpeedSlider.Value end
                    if jumpHeightSlider and jumpHeightSlider.Value > 50 then hum.JumpPower = jumpHeightSlider.Value end
                end
            end)
            if envState.flyEnabled then stopFly() end
        end)
    end)

    MinigameEnabled    = false
    AlwaysLose         = false
    MinigameLocation   = Vector3.new(-4993.09130859375, 21.242534637451172, 881.4280395507812)
    OriginalPosition   = nil
    MinigameConnection = nil
    JumpConnection     = nil

    Players            = game:GetService("Players")
    LocalPlayer        = Players.LocalPlayer
    Character          = LocalPlayer.Character
    Humanoid           = Character and Character:FindFirstChildOfClass("Humanoid")
    HumanoidRootPart   = Character and Character:FindFirstChild("HumanoidRootPart")

    Session:Connect(LocalPlayer.CharacterAdded, function(char)
        Character = char
        Humanoid = char:WaitForChild("Humanoid", 5)
        HumanoidRootPart = char:WaitForChild("HumanoidRootPart", 5)
        if not Humanoid or not HumanoidRootPart then return end

        if MinigameEnabled then
            task.wait(1)
            if HumanoidRootPart then HumanoidRootPart.CFrame = CFrame.new(MinigameLocation) end
            WindUI:Notify({ Title = "Minigame", Content = "Character reset detected! Teleported back to minigame.", Duration = 3 })
            task.wait(1)

            local minigameNPC = workspace:FindFirstChild("Minigame", true)
            if minigameNPC then
                local proximityPrompt = minigameNPC:FindFirstChildWhichIsA("ProximityPrompt", true)
                if proximityPrompt then fireproximityprompt(proximityPrompt) end
            end
            if AlwaysLose then
                if JumpConnection then JumpConnection:Disconnect() end
                JumpConnection = Session:Connect(Humanoid.StateChanged, function(oldState, newState)
                    if AlwaysLose and newState == Enum.HumanoidStateType.Seated then
                        task.wait(0.1)
                        Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end)
            end
        end
    end)

    local function StartJumpOnSit()
        if not Humanoid or not Humanoid.Parent then return end
        if JumpConnection then JumpConnection:Disconnect() end
        JumpConnection = Session:Connect(Humanoid.StateChanged, function(oldState, newState)
            if AlwaysLose and newState == Enum.HumanoidStateType.Seated then
                task.wait(0.1)
                Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                WindUI:Notify({ Title = "Always Lose", Content = "Jumped!", Duration = 2 })
            end
        end)
    end

    local function StopJumpOnSit()
        if JumpConnection then
            JumpConnection:Disconnect()
            JumpConnection = nil
        end
    end

    local function StartMinigame()
        if not MinigameEnabled then return end
        if HumanoidRootPart then OriginalPosition = HumanoidRootPart.Position end
        if HumanoidRootPart then HumanoidRootPart.CFrame = CFrame.new(MinigameLocation) end
        WindUI:Notify({ Title = "Minigame", Content = "Teleported to minigame location!", Duration = 3 })

        task.wait(1)
        local minigameNPC = workspace:FindFirstChild("Minigame", true)
        if minigameNPC then
            local proximityPrompt = minigameNPC:FindFirstChildWhichIsA("ProximityPrompt", true)
            if proximityPrompt then
                fireproximityprompt(proximityPrompt)
                WindUI:Notify({ Title = "Minigame", Content = "Teleported to Minigames", Duration = 3 })
            else
                WindUI:Notify({ Title = "Minigame", Content = "error while teleport, please rejoin!", Duration = 3 })
            end
        else
            WindUI:Notify({ Title = "Minigame", Content = "Minigame NPC not found!", Duration = 3 })
        end

        task.spawn(function()
            while MinigameEnabled do
                task.wait(0.5)
                local playerGui = LocalPlayer:WaitForChild("PlayerGui")
                local minigameUI = playerGui:FindFirstChild("MinigameUI") or
                playerGui:FindFirstChild("CarSelection")
                if minigameUI and not minigameUI.Enabled then
                    if AlwaysLose then
                        StartJumpOnSit()
                        WindUI:Notify({ Title = "Always Lose", Content = "Jump on sit activated!", Duration = 3 })
                    end
                    break
                end
            end
        end)
    end

    local function StopMinigame()
        if MinigameConnection then
            MinigameConnection:Disconnect()
            MinigameConnection = nil
        end
        StopJumpOnSit()
        WindUI:Notify({ Title = "Minigame", Content = "Minigame disabled!", Duration = 3 })
    end

    MinigameTab:Section({ Title = "Information" })

    MinigameTab:Paragraph({
        Title = "How to Use",
        Desc = "1. Toggle 'Turn On Minigame' to teleport and auto-activate\n2. Choose your car when prompted\n3. Enable 'Always Lose' to jump once every time you sit in vehicle"
    })


    MinigameTab:Section({ Title = "Minigame Controls" })

    MinigameTab:Toggle({
        Title = "Turn On Minigame",
        Default = false,
        Callback = function(Value)
            MinigameEnabled = Value
            if Value then StartMinigame() else StopMinigame() end
        end
    }, "ToggleMinigame")

    MinigameTab:Toggle({
        Title = "Always Lose",
        Default = false,
        Callback = function(Value)
            AlwaysLose = Value
            if not Value then StopJumpOnSit() elseif MinigameEnabled then StartJumpOnSit() end
        end
    }, "ToggleAlwaysLose")

    local CopyBuildTab = Window:Tab({ Title = "Copy buildtools", Icon = "rbxthumb://type=Asset&id=10734898355&w=150&h=150" })
    local hasPrimeAccess = IsPrime or (currentPlan and currentPlan:find("PRIME") ~= nil) or
    _debugPlan == "PRIME" or _debugActive or AZHUBDEBUG

    if not hasPrimeAccess then
        CopyBuildTab:Paragraph({
            Title = "�� Locked",
            Desc = "Fitur Copy & Load Buildtools khusus untuk user PRIME Plan.\nSilakan upgrade ke Prime Plan di website zentara.web.id"
        })
        CopyBuildTab:Button({
            Title = "Upgrade to Prime Plan",
            Callback = function()
                pcall(function() setclipboard("https://www.zentara.web.id") end)
                WindUI:Notify({ Title = "Link Copied", Content = "Website link copied: https://www.zentara.web.id", Duration = 4 })
            end
        })
    else
        local buildNameInput = ""
        local buildList = {}
        local buildDropdown = nil
        local selectedBuildId = nil
        local optionToId = {}
        local clearBeforeLoad = true

        local function getActiveKey()
            return tostring(key or getgenv().ZentaraKey or _G.ZentaraKey or _G.key or "")
        end

        local function normalizeHttpResponse(res)
            if not res or type(res) ~= "table" then return nil end
            local code = tonumber(res.StatusCode or res.status_code or res.Status or (res.Success and 200) or nil)
            local body = tostring(res.Body or res.body or res.data or "")
            local statusMsg = tostring(res.StatusMessage or res.status_message or res.error or res.message or "")
            return {
                StatusCode = code,
                Body = body,
                StatusMessage = statusMsg,
                Success = (code and code >= 200 and code < 300) or (res.Success == true and (not code or code < 400)),
                Raw = res
            }
        end

        local function roundNum(val, dec)
            if not val or type(val) ~= "number" then return 0 end
            local mult = 10 ^ (dec or 2)
            return math.floor(val * mult + 0.5) / mult
        end

        local function executeBuildApi(endpoint, bodyTable, customTimeout)
            local requestFn = Session.GetRequest()
            if not requestFn then return false, nil, "HTTP requests are unavailable" end
            local payload = game:GetService("HttpService"):JSONEncode(bodyTable)
            local attempts = endpoint == "/api/builds/list" and 2 or 1
            local lastError
            for attempt = 1, attempts do
                local ok, raw = pcall(requestFn, {
                    Url = API_URL .. endpoint,
                    Method = "POST",
                    Body = payload,
                    Headers = { ["Content-Type"] = "application/json", ["User-Agent"] = "Zentara-Client/1.0" },
                    Timeout = customTimeout or 30,
                })
                if ok then
                    local response = normalizeHttpResponse(raw)
                    if response and response.StatusCode then
                        local decoded, data = pcall(function() return game:GetService("HttpService")
                            :JSONDecode(response.Body) end)
                        if decoded and type(data) == "table" and (data.success == false or data.error) then response.Success = false end
                        return true, response, nil
                    end
                    lastError = "Invalid HTTP response"
                else
                    lastError = tostring(raw)
                end
                if attempt < attempts then task.wait(1) end
            end

            return false, nil, lastError or "HTTP request failed"
        end

        CopyBuildTab:Section({ Title = "Save Current Build" })

        CopyBuildTab:Input({
            Title = "Build Name",
            Desc = "Name to save your current build",
            Callback = function(value)
                buildNameInput = value
            end
        })

        local SaveStatusLabel = CopyBuildTab:Paragraph({ Title = "Save Progress", Desc = "Ready to save." })

        local function serializeBuild(statusLabel)
            local parts = {}
            local editable = workspace:FindFirstChild("EditableBuilds")
            if not editable then return parts, 0 end

            local allParts = {}
            for _, obj in pairs(editable:GetDescendants()) do
                if obj:IsA("BasePart") then
                    table.insert(allParts, obj)
                end
            end

            local total = #allParts
            if total == 0 then return parts, 0 end

            for i, obj in ipairs(allParts) do
                local specialMesh = obj:FindFirstChildOfClass("SpecialMesh")
                local meshId = (obj:IsA("MeshPart") and obj.MeshId) or
                (specialMesh and specialMesh.MeshId) or nil
                local textureId = (obj:IsA("MeshPart") and obj.TextureID) or
                (specialMesh and specialMesh.TextureId) or nil
                local meshType = (specialMesh and specialMesh.MeshType and specialMesh.MeshType.Name) or nil
                local meshScale = nil
                if specialMesh and specialMesh.Scale then
                    meshScale = { roundNum(specialMesh.Scale.X, 2), roundNum(specialMesh.Scale.Y, 2), roundNum(
                    specialMesh.Scale.Z, 2) }
                end
                local shapeName = (obj:IsA("Part") and obj.Shape and obj.Shape.Name) or nil

                local partData = {
                    ClassName = obj.ClassName,
                    Name = obj.Name,
                    Size = { roundNum(obj.Size.X, 2), roundNum(obj.Size.Y, 2), roundNum(obj.Size.Z, 2) },
                    Position = { roundNum(obj.Position.X, 2), roundNum(obj.Position.Y, 2), roundNum(obj.Position.Z, 2) },
                    Orientation = { roundNum(obj.Orientation.X, 2), roundNum(obj.Orientation.Y, 2), roundNum(obj.Orientation.Z, 2) },
                    ColorEncoding = "RGB255",
                    Color = { math.floor(obj.Color.R * 255), math.floor(obj.Color.G * 255), math.floor(obj.Color.B * 255) },
                    Material = obj.Material.Name,
                    Transparency = roundNum(obj.Transparency, 2),
                    Reflectance = roundNum(obj.Reflectance, 2),
                    Anchored = obj.Anchored,
                    CanCollide = obj.CanCollide
                }

                if obj.MaterialVariant and obj.MaterialVariant ~= "" then
                    partData.MaterialVariant = obj.MaterialVariant
                end
                if shapeName and shapeName ~= "Block" then
                    partData.Shape = shapeName
                end
                if meshId and meshId ~= "" then
                    partData.MeshId = meshId
                end
                if textureId and textureId ~= "" then
                    partData.TextureID = textureId
                end
                if meshType then
                    partData.MeshType = meshType
                end
                if meshScale then
                    partData.MeshScale = meshScale
                end

                table.insert(parts, partData)
                if statusLabel and (i % 30 == 0 or i == total) then
                    local pct = math.floor((i / total) * 100)
                    pcall(function() statusLabel:SetDesc(string.format("Scanning Parts: %d%% (%d/%d parts)", pct, i, total)) end)
                    if i % 40 == 0 then task.wait() end
                end
            end
            return parts, total
        end

        CopyBuildTab:Button({
            Title = "Copy & Save Build",
            Callback = function()
                return Session:WithBusy("SaveBuild", function()
                    local cleanName = buildNameInput:match("^%s*(.-)%s*$") or ""
                    if cleanName == "" then
                        WindUI:Notify({ Title = "Error", Content = "Please enter a build name first!", Duration = 3 })
                        return
                    end

                    local activeKey = getActiveKey()
                    if activeKey == "" then
                        WindUI:Notify({ Title = "Key Error", Content = "Zentara Key not detected! Please ensure your key is valid.", Duration = 4 })
                        pcall(function() SaveStatusLabel:SetDesc("Failed: Missing Key.") end)
                        return
                    end

                    pcall(function() SaveStatusLabel:SetDesc("Starting serialization...") end)

                    local parts, totalParts = serializeBuild(SaveStatusLabel)
                    if totalParts == 0 then
                        WindUI:Notify({ Title = "Error", Content = "No parts found in EditableBuilds!", Duration = 3 })
                        pcall(function() SaveStatusLabel:SetDesc("Failed: No parts found in EditableBuilds.") end)

                        return
                    end

                    pcall(function() SaveStatusLabel:SetDesc("Packing data to JSON...") end)
                    local encodedParts = game:GetService("HttpService"):JSONEncode(parts)
                    local kbSize = math.floor(#encodedParts / 1024)
                    pcall(function() SaveStatusLabel:SetDesc(string.format("Uploading to Dashboard (%d KB, %d parts)...", kbSize,
                            totalParts)) end)

                    local ok, res, errMsg = executeBuildApi("/api/builds/save", {
                        key = activeKey,
                        name = cleanName,
                        data = encodedParts
                    }, 75)

                    if ok and res and res.Success == true then
                        WindUI:Notify({ Title = "Success", Content = "Build saved to dashboard!", Duration = 3 })
                        pcall(function() SaveStatusLabel:SetDesc(string.format("Success! 100%% (%d/%d parts, %d KB) saved.", totalParts,
                                totalParts, kbSize)) end)
                        if refreshBuilds then task.spawn(refreshBuilds) end
                    else
                        local errDisplay = errMsg or "Failed to save build."
                        if res and res.Body and #res.Body > 0 then
                            pcall(function()
                                local errData = game:GetService("HttpService"):JSONDecode(res.Body)
                                if errData and errData.error then
                                    errDisplay = tostring(errData.error)
                                elseif errData and errData.message then
                                    errDisplay = tostring(errData.message)
                                end
                            end)
                        elseif res and res.StatusMessage and #res.StatusMessage > 0 then
                            errDisplay = tostring(res.StatusMessage)
                        end

                        local statusStr = (res and res.StatusCode and tostring(res.StatusCode))
                            or (res and res.StatusMessage and #res.StatusMessage > 0 and tostring(res.StatusMessage))
                            or "Timeout"

                        WindUI:Notify({ Title = "Save Failed (" ..
                        statusStr .. ")", Content = errDisplay, Duration = 5 })
                        pcall(function() SaveStatusLabel:SetDesc("Failed (" ..
                            statusStr .. "): " .. errDisplay) end)
                    end
                end)
            end
        })

        CopyBuildTab:Section({ Title = "Load Saved Build" })
        local LoadStatusLabel = CopyBuildTab:Paragraph({ Title = "Load Progress", Desc = "Ready to load." })

        CopyBuildTab:Toggle({
            Title = "Clear Plot Before Loading",
            Desc = "Automatically clears existing parts in EditableBuilds before spawning",
            Value = true,
            Callback = function(val)
                clearBeforeLoad = val
            end
        })

        CopyBuildTab:Button({
            Title = "Clear Current Build (EditableBuilds)",
            Callback = function()
                local editable = workspace:FindFirstChild("EditableBuilds")
                if editable then
                    local count = #editable:GetChildren()
                    editable:ClearAllChildren()
                    WindUI:Notify({ Title = "Build Cleared", Content = string.format(
                    "Removed %d parts from EditableBuilds.", count), Duration = 3 })
                    pcall(function() LoadStatusLabel:SetDesc(string.format("Cleared %d parts from plot.", count)) end)
                else
                    WindUI:Notify({ Title = "Info", Content = "No EditableBuilds folder found in Workspace.", Duration = 3 })
                end
            end
        })

        buildDropdown = CopyBuildTab:Dropdown({
            Title = "Select Build to Load",
            Options = { "(Loading...)" },
            Callback = function(Value)
                selectedBuildId = optionToId[Value]
            end
        })

        function refreshBuilds()
            local activeKey = getActiveKey()
            if activeKey == "" then return end

            local ok, res, err = executeBuildApi("/api/builds/list", { key = activeKey }, 30)
            if ok and res and res.Success == true then
                local success, data = pcall(function() return game:GetService("HttpService"):JSONDecode(
                    res.Body) end)
                if success and data and data.builds then
                    buildList = data.builds or {}
                    table.clear(optionToId)

                    local options = {}
                    for idx, b in ipairs(buildList) do
                        local dateStr = ""
                        if b.updatedAt or b.createdAt then
                            local ts = tostring(b.updatedAt or b.createdAt)
                            local y, m, d, hh, mm = ts:match("(%d+)-(%d+)-(%d+)T(%d+):(%d+)")
                            if d and m and hh and mm then
                                dateStr = string.format(" (%s/%s %s:%s)", d, m, hh, mm)
                            end
                        end
                        local optLabel = string.format("%d. %s%s", idx,
                            b.name or "Untitled", dateStr)
                        table.insert(options, optLabel)
                        optionToId[optLabel] = b.id
                    end

                    if #options == 0 then
                        options = { "No Saved Builds" }
                        selectedBuildId = nil
                    else
                        selectedBuildId = optionToId[options[1]]
                    end

                    buildDropdown:Refresh(options, true)
                end
            else
                buildDropdown:Refresh({ "Error Loading Builds" }, true)
                selectedBuildId = nil
            end
        end

        CopyBuildTab:Button({
            Title = "Refresh Build List",
            Callback = function()
                WindUI:Notify({ Title = "Builds", Content = "Refreshing build list...", Duration = 2 })
                refreshBuilds()
            end
        })

        local function deserializeBuild(partsData, statusLabel, shouldClear)
            if type(partsData) ~= "table" or #partsData == 0 then error(
                "Build contains no parts", 0) end
            if #partsData > 10000 then error("Build exceeds the 10,000 part limit", 0) end
            local allowed = { Part = true, WedgePart = true, CornerWedgePart = true, MeshPart = true, TrussPart = true, Seat = true, VehicleSeat = true, SpawnLocation = true }
            local function finite(value) return type(value) == "number" and value == value and
                math.abs(value) < math.huge end
            for _, data in ipairs(partsData) do
                if type(data) ~= "table" or not allowed[data.ClassName] then error(
                    "Unsupported build class", 0) end
                for _, key in ipairs({ "Size", "Position", "Orientation" }) do
                    if type(data[key]) ~= "table" or #data[key] ~= 3 then error(
                        "Invalid part " .. key, 0) end
                    for _, value in ipairs(data[key]) do if not finite(value) then error("Invalid numeric build data", 0) end end
                end
                for _, value in ipairs(data.Size) do if value <= 0 or value > 2048 then error(
                        "Invalid part size", 0) end end
            end
            local existing = workspace:FindFirstChild("EditableBuilds")
            local editable = Instance.new("Folder")
            editable.Name = "ZentaraBuildStaging"
            local stagedOk, stagedError = pcall(function()
                local total = #partsData
                if total == 0 then return end

                for i, p in ipairs(partsData) do
                    local obj = nil
                    local isMesh = false

                    if p.ClassName == "MeshPart" or (p.MeshId and p.MeshId ~= "") then
                        local success, created = pcall(function()
                            local part = Instance.new("Part")
                            local mesh = Instance.new("SpecialMesh")
                            mesh.MeshType = Enum.MeshType.FileMesh
                            if p.MeshType and Enum.MeshType[p.MeshType] then
                                mesh.MeshType = Enum.MeshType[p.MeshType]
                            end
                            if p.MeshId and p.MeshId ~= "" then
                                pcall(function() mesh.MeshId = p.MeshId end)
                            end
                            if p.TextureID and p.TextureID ~= "" then
                                pcall(function() mesh.TextureId = p.TextureID end)
                            end
                            if p.MeshScale and type(p.MeshScale) == "table" and #p.MeshScale >= 3 then
                                pcall(function()
                                    mesh.Scale = Vector3.new(p.MeshScale[1], p.MeshScale[2], p.MeshScale[3])
                                end)
                            end
                            mesh.Parent = part
                            return part
                        end)
                        obj = (success and created) or Instance.new("Part")
                        isMesh = true
                    else
                        local success, created = pcall(function()
                            return Instance.new(p.ClassName)
                        end)
                        obj = (success and created) or Instance.new("Part")
                    end

                    if obj then
                        obj.Name = p.Name or "Part"


                        if not isMesh and obj:IsA("Part") and p.Shape and Enum.PartType[p.Shape] then
                            pcall(function() obj.Shape = Enum.PartType[p.Shape] end)
                        end


                        if p.Size and type(p.Size) == "table" and #p.Size >= 3 then
                            pcall(function() obj.Size = Vector3.new(p.Size[1], p.Size[2], p.Size[3]) end)
                        end


                        local isAnchored = true
                        if p.Anchored ~= nil then isAnchored = p.Anchored end
                        obj.Anchored = isAnchored

                        if p.CanCollide ~= nil then
                            pcall(function() obj.CanCollide = p.CanCollide end)
                        end


                        if p.Position and type(p.Position) == "table" and #p.Position >= 3 then
                            local posX, posY, posZ = p.Position[1], p.Position[2], p.Position[3]
                            local rotX, rotY, rotZ = 0, 0, 0
                            if p.Orientation and type(p.Orientation) == "table" and #p.Orientation >= 3 then
                                rotX, rotY, rotZ = p.Orientation[1], p.Orientation[2], p.Orientation[3]
                            end
                            pcall(function()
                                obj.CFrame = CFrame.new(posX, posY, posZ) *
                                CFrame.Angles(math.rad(rotX), math.rad(rotY), math.rad(rotZ))
                            end)
                        end


                        if p.Color and type(p.Color) == "table" and #p.Color >= 3 then
                            pcall(function()
                                local r, g, b = tonumber(p.Color[1]) or 1, tonumber(p.Color[2]) or 1,
                                    tonumber(p.Color[3]) or 1
                                if p.ColorEncoding == "RGB255" or r > 1 or g > 1 or b > 1 then
                                    obj.Color = Color3.fromRGB(r, g, b)
                                else
                                    obj.Color = Color3.new(r, g, b)
                                end
                            end)
                        end


                        if p.Material and Enum.Material[p.Material] then
                            pcall(function() obj.Material = Enum.Material[p.Material] end)
                        end
                        if p.MaterialVariant and p.MaterialVariant ~= "" then
                            pcall(function() obj.MaterialVariant = p.MaterialVariant end)
                        end
                        if p.Transparency ~= nil then
                            pcall(function() obj.Transparency = tonumber(p.Transparency) or 0 end)
                        end
                        if p.Reflectance ~= nil then
                            pcall(function() obj.Reflectance = tonumber(p.Reflectance) or 0 end)
                        end


                        obj.Parent = editable
                    end

                    if statusLabel and (i % 25 == 0 or i == total) then
                        local pct = math.floor((i / total) * 100)
                        pcall(function() statusLabel:SetDesc(string.format("Spawning Parts: %d%% (%d/%d parts)", pct, i, total)) end)
                        if i % 30 == 0 then task.wait() end
                    end
                end
            end)
            if not stagedOk then
                editable:Destroy(); error(stagedError, 0)
            end
            if shouldClear or not existing then
                editable.Name = "EditableBuilds"
                if existing then existing.Parent = nil end
                editable.Parent = workspace
                if existing then existing:Destroy() end
            else
                for _, part in ipairs(editable:GetChildren()) do part.Parent = existing end
                editable:Destroy()
            end
            return #partsData
        end

        CopyBuildTab:Button({
            Title = "Load Build",
            Callback = function()
                return Session:WithBusy("LoadBuild", function()
                    if not selectedBuildId then
                        WindUI:Notify({ Title = "Warning", Content = "Please select a valid build to load!", Duration = 3, Type =
                        "Warning" })
                        return
                    end

                    local activeKey = getActiveKey()
                    if activeKey == "" then
                        WindUI:Notify({ Title = "Key Error", Content = "Zentara Key not detected! Please ensure your key is valid.", Duration = 4 })
                        pcall(function() LoadStatusLabel:SetDesc("Failed: Missing Key.") end)
                        return
                    end

                    WindUI:Notify({ Title = "Info", Content = "Requesting build data from server...", Duration = 3 })
                    pcall(function() LoadStatusLabel:SetDesc("Downloading from Dashboard...") end)

                    local ok, res, errMsg = executeBuildApi("/api/builds/get",
                        { key = activeKey, buildId = selectedBuildId }, 60)
                    if ok and res and res.Success == true then
                        local s, data = pcall(function() return game:GetService("HttpService")
                            :JSONDecode(res.Body) end)
                        if not s or not data.build then
                            WindUI:Notify({ Title = "Error", Content = "Invalid JSON or missing build data", Duration = 3 })
                            pcall(function() LoadStatusLabel:SetDesc("Failed: Invalid data received.") end)

                            return
                        end

                        local partsData = nil
                        if type(data.build.data) == "table" then
                            partsData = data.build.data
                        else
                            local s2, parsed = pcall(function() return game:GetService("HttpService")
                                :JSONDecode(data.build.data) end)
                            if s2 and type(parsed) == "table" then
                                partsData = parsed
                            end
                        end

                        if not partsData or type(partsData) ~= "table" then
                            WindUI:Notify({ Title = "Error", Content = "Failed to parse parts data", Duration = 3 })
                            pcall(function() LoadStatusLabel:SetDesc("Failed: Corrupted parts data.") end)

                            return
                        end

                        local total = #partsData
                        WindUI:Notify({ Title = "Info", Content = "Deserializing " ..
                        tostring(total) .. " parts...", Duration = 3 })
                        pcall(function() LoadStatusLabel:SetDesc("Spawning parts... (0/" ..
                            total .. ")") end)

                        local loaded, countOrError = pcall(deserializeBuild, partsData, LoadStatusLabel, clearBeforeLoad)
                        if not loaded then error("Build load failed: " .. tostring(countOrError), 0) end
                        WindUI:Notify({ Title = "Success", Content = "Build loaded successfully!", Duration = 3 })
                        pcall(function() LoadStatusLabel:SetDesc(string.format("Success! 100%% (%d/%d) parts loaded.", total,
                                total)) end)
                    else
                        local errDisplay = errMsg or "Failed to download from Dashboard."
                        if res and res.Body and #res.Body > 0 then
                            pcall(function()
                                local errData = game:GetService("HttpService"):JSONDecode(res.Body)
                                if errData and errData.error then
                                    errDisplay = tostring(errData.error)
                                end
                            end)
                        elseif res and res.StatusMessage and #res.StatusMessage > 0 then
                            errDisplay = tostring(res.StatusMessage)
                        end
                        local statusStr = (res and res.StatusCode and tostring(res.StatusCode))
                            or (res and res.StatusMessage and #res.StatusMessage > 0 and tostring(res.StatusMessage))
                            or "Timeout"
                        WindUI:Notify({ Title = "API Error (" ..
                        statusStr .. ")", Content = errDisplay, Duration = 4 })
                        pcall(function() LoadStatusLabel:SetDesc("Failed: " .. errDisplay) end)
                    end
                end)
            end
        })

        CopyBuildTab:Button({
            Title = "Delete Selected Build",
            Callback = function()
                return Session:WithBusy("DeleteBuild", function()
                    if not selectedBuildId then
                        WindUI:Notify({ Title = "Warning", Content = "Please select a build to delete!", Duration = 3 })
                        return
                    end

                    local activeKey = getActiveKey()
                    if activeKey == "" then return end

                    pcall(function() LoadStatusLabel:SetDesc("Deleting build from dashboard...") end)
                    local ok, res, errMsg = executeBuildApi("/api/builds/delete", {
                        key = activeKey,
                        buildId = selectedBuildId
                    }, 30)

                    if ok and res and res.Success == true then
                        WindUI:Notify({ Title = "Success", Content = "Build deleted successfully!", Duration = 3 })
                        pcall(function() LoadStatusLabel:SetDesc("Build deleted successfully.") end)
                        selectedBuildId = nil
                        task.spawn(refreshBuilds)
                    else
                        local errDisplay = errMsg or "Failed to delete build."
                        if res and res.Body then
                            pcall(function()
                                local errData = game:GetService("HttpService"):JSONDecode(res.Body)
                                if errData and errData.error then errDisplay = tostring(errData.error) end
                            end)
                        end
                        WindUI:Notify({ Title = "Delete Failed", Content = errDisplay, Duration = 4 })
                        pcall(function() LoadStatusLabel:SetDesc("Failed: " .. errDisplay) end)
                    end
                end)
            end
        })

        task.spawn(refreshBuilds)
    end

    WindUI:Notify({
        Title = "ZentaraHub",
        Content = "CDID Zentara " .. PlanText .. " NEW ERA loaded successfully!\n\nPress RightControl (or your configured key) to hide/show the UI.",
        Duration = 8
    })


    table.insert(Session.Cleanups, function()
        local requestFn = Session.GetRequest()
        if requestFn and not _debugActive then
            pcall(requestFn,
                {
                    Url = API_URL .. "/api/stats/end",
                    Method = "POST",
                    Headers = bypassHeaders,
                    Body = game:GetService("HttpService"):JSONEncode({ key = key or getgenv()
                    .ZentaraKey })
                })
        end
    end)

    ChatSystem("ZentaraHub CDID loaded! UI: WindUI")

    if getgenv and getgenv().Zentara_AutoFarm then
        getgenv().Zentara_AutoFarm = false
        task.spawn(function()
            task.wait(2)
            if ToggleAutofarmCallback then
                pcall(function() ToggleAutofarmCallback(true) end)
            elseif ZUI.AutofarmMainToggle and ZUI.AutofarmMainToggle.SetValue then
                pcall(function() ZUI.AutofarmMainToggle:SetValue(true) end)
            end
        end)
    end

    pcall(function()
        if playSound then playSound("OpenAfterIntro") end
    end)

    if getgenv().ZentaraAutoRejoin then
        task.spawn(function()
            local rejoinWait = 2 * 60 * 60
            WindUI:Notify({ Title = "ZentaraHub", Content = "Auto Rejoin is enabled. You will automatically return to the lobby in 2 hours.", Duration = 8 })
            task.wait(rejoinWait)

            pcall(function()
                WindUI:Notify({ Title = "ZentaraHub System", Content = "2 Hours reached! Returning to lobby to prevent disconnects...", Duration = 10 })
            end)

            task.wait(3)

            pcall(function()
                if queue_on_teleport then
                    local currentKey = tostring(getgenv().ZentaraKey or "")
                    local plan = tostring(getgenv().ZentaraPlan or "FREE")
                    local autoExecStub = string.format("getgenv().AZ_LOADED = false\r\ngetgenv().ZentaraKey = %q\r\ngetgenv().AutoPrivateServerEnabled = true\r\ngetgenv().AZHUBDEBUG_PLAN = %q\r\n", currentKey, plan)
                    queue_on_teleport(autoExecStub)
                end
                game:GetService("TeleportService"):Teleport(9508940498, game.Players.LocalPlayer)
            end)
        end)
    end
end
local initialized, initializationError = xpcall(main, debug.traceback)
if not initialized then
    Session:Destroy()
    warn("[Zentara CDID] Initialization failed: " .. tostring(initializationError))
end
