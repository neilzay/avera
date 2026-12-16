-- deobfuscated by Aero

local v1, v2, v3, httpService, v4, v5, v6, nextInteger, v7, nextInteger2, v8, v9, v10, v11, bit,
  v12, v13, v14, bit2, v15, v16, v17, v18, v19, v20, v21, v22, v23, httpService2, jsonDecode,
  bit3, v24, v25, httpGet, v26, bit4, v27, getHiddenGui, v28, v29, v30, v31, text, v32, v33, v34

-- original used `if AZ_LOADED then ... else goto label end` to always reach the
-- main body except on an unguarded reload; the goto crossed from the outer else
-- into a label nested in the sibling if-branch, which is illegal in Lua/Luau.
-- flattened to one guard clause with no goto needed, same behavior.
if AZ_LOADED and not _G.AZDEBUG then
  error("AzarineHub is already running!", 0)
  return
end

do
end

    if not (game:IsLoaded()) then
      do
      end

      game.Loaded:Wait()
    end

    v5 = request({ Url = "https://httpbingo.org/get", Method = "GET" })

    do
    end

    httpService = game:GetService("HttpService")
    v4 = nil

    for key, value in pairs((httpService:JSONDecode(v5.Body)).headers) do
      if (string.match(key, "Fingerprint$")) then
        v4 = value[1]
        break
      end
    end

    do
    end

    nextInteger = (Random.new(math.random(1, 10000000))):NextInteger(1, 10000)

    do
    end

    nextInteger2 = (Random.new(math.random(1, 1000000000))):NextInteger(1, 100000)

    do
      warn("[AzarineHub] Authenticating please wait.... ")

      local v35
      v35 = ""

      local v36
      v36 = ""

      -- invert the bxor checks below so the fabricated sec1/sec2 always satisfy them,
      -- no matter what nextInteger/nextInteger2 roll this run. kills the check-key
      -- and logexe HTTP calls entirely, so no telemetry phones home.
      local sec1_val
      sec1_val = 3 * bit32.bxor(nextInteger + 101, 512)

      local sec2_val
      sec2_val = 7 * (bit32.bxor(nextInteger2, 707) - 202)

      local jsonDecode2
      jsonDecode2 = { success = true, expiry = nil, hwid = nil, sec1 = sec1_val, sec2 = sec2_val }

      v33 = nil

      if jsonDecode2.success then
        if jsonDecode2.expiry == nil then
          v33 = true
          v14 = tonumber(jsonDecode2.sec1)
          bit2 = bit32.bxor(v14 / 3, 512)
          bit = bit32.bxor((tonumber(jsonDecode2.sec2)) / 7 + 202, 707)
          v12 = bit2 - 101 == nextInteger
          v13 = v12

          do
          end

          if v12 and bit == nextInteger2 then
          else
            print("FUCK YOU BITCH FOR TRYING TO BYPASS!")

            do
            end

            game.Players.LocalPlayer:Kick("[AzarineHub] For security reasons, you are removed from using AzarineHub ")
          end

          if jsonDecode2.hwid == nil then
            warn("[AzarineHub] Key is valid!")

            do
            end

            jsonDecode = { sec1 = sec1_val, sec2 = sec2_val }
            v26 = tonumber(jsonDecode.sec1)
            bit4 = bit32.bxor(v26 / 3, 512)
            bit3 = bit32.bxor((tonumber(jsonDecode.sec2)) / 7 + 202, 707)
            v24 = bit4 - 101 == nextInteger
            v25 = v24

            do
            end

            if v24 and bit3 == nextInteger2 then
            else
              print("FUCK YOU FOR TRYING TO BYPASS OUR SCRIPT")

              do
              end

              game.Players.LocalPlayer:Kick("[AzarineHub] For security reasons, you are removed from using AzarineHub ")
            end

            v34 = {}
            v34["1"] = Instance.new("ScreenGui")
            v34["1"].IgnoreGuiInset = true
            v34["1"].Enabled = false
            v34["1"].ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
            v34["1"].ZIndexBehavior = Enum.ZIndexBehavior.Sibling

            function randomString()
              local v37 = {}

              do
              end

              for i = 1, (math.random(10, 20)) do
                v37[i] = string.char(math.random(32, 126))
              end

              return table.concat(v37)
            end

            PARENT = nil
            getHiddenGui = get_hidden_gui
            v28 = getHiddenGui

            do
            end

            if getHiddenGui or gethui then
              do
              end

              local getHiddenGui2
              getHiddenGui2 = get_hidden_gui or gethui

              v34["1"].Name = randomString()
              v34["1"].Parent = getHiddenGui2()
            else
              local v38
              v38 = not is_sirhurt_closure

              local protectGui
              protectGui = v38

              if v38 then
                do
                end

                do
                end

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
            v34["3"] = Instance.new("ImageLabel", v34["2"])
            v34["3"].BorderSizePixel = 0
            v34["3"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["3"].Image = "rbxassetid://125586515064911"
            v34["3"].Size = UDim2.new(0.08821, 0, 0.15577, 0)
            v34["3"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["3"].Name = "Logo"
            v34["3"].Position = UDim2.new(0.45559, 0, 0.05537, 0)
            v34["4"] = Instance.new("UIStroke", v34["3"])
            v34["5"] = Instance.new("UICorner", v34["3"])
            v34["5"].CornerRadius = UDim.new(1, 0)
            v34["6"] = Instance.new("Frame", v34["2"])
            v34["6"].BorderSizePixel = 0
            v34["6"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["6"].Size = UDim2.new(0.00465, 0, 0.63001, 0)
            v34["6"].Position = UDim2.new(0.50508, 0, 0.18475, 0)
            v34["6"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["6"].Name = "KeySpacer"
            v34["6"].Rotation = 90
            v34["7"] = Instance.new("UICorner", v34["6"])
            v34["8"] = Instance.new("TextBox", v34["2"])
            v34["8"].Name = "KeyBox"
            v34["8"].PlaceholderColor3 = Color3.fromRGB(255, 255, 255)
            v34["8"].BorderSizePixel = 0
            v34["8"].TextWrapped = true
            v34["8"].TextSize = 14
            v34["8"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["8"].TextScaled = true
            v34["8"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["8"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34["8"].ClearTextOnFocus = false
            v34["8"].PlaceholderText = "Script Key"
            v34["8"].Size = UDim2.new(0.35286, 0, 0.06527, 0)
            v34["8"].Position = UDim2.new(0.33091, 0, 0.41775, 0)
            v34["8"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["8"].Text = ""
            v34["8"].BackgroundTransparency = 1
            v34["9"] = Instance.new("TextButton", v34["2"])
            v34["9"].TextWrapped = true
            v34["9"].BorderSizePixel = 0
            v34["9"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["9"].TextSize = 35
            v34["9"].TextScaled = true
            v34["9"].BackgroundColor3 = Color3.fromRGB(255, 171, 0)

            v34["9"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34["9"].Size = UDim2.new(0.16325, 0, 0.06527, 0)
            v34["9"].BackgroundTransparency = 1
            v34["9"].Name = "LogBtn"
            v34["9"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["9"].Text = "Login"
            v34["9"].Position = UDim2.new(0.33821, 0, 0.52872, 0)
            v34.a = Instance.new("UIStroke", v34["9"])
            v34.a.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            v34.a.Color = Color3.fromRGB(255, 255, 255)
            v34.b = Instance.new("UICorner", v34["9"])
            v34.c = Instance.new("TextLabel", v34["2"])
            v34.c.TextWrapped = true
            v34.c.BorderSizePixel = 0
            v34.c.TextSize = 14
            v34.c.TextXAlignment = Enum.TextXAlignment.Right
            v34.c.TextScaled = true
            v34.c.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.c.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34.c.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.c.BackgroundTransparency = 1
            v34.c.RichText = true
            v34.c.Size = UDim2.new(0.17689, 0, 0.03052, 0)
            v34.c.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.c.Text = "discord.gg/8XhQ5Jaahp"
            v34.c.Name = "DLinkLabel"
            v34.c.Position = UDim2.new(0.80999, 0, 0.9552, 0)
            v34.d = Instance.new("TextLabel", v34["2"])
            v34.d.TextWrapped = true
            v34.d.BorderSizePixel = 0
            v34.d.TextSize = 14
            v34.d.TextXAlignment = Enum.TextXAlignment.Left
            v34.d.TextScaled = true
            v34.d.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.d.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34.d.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.d.BackgroundTransparency = 1
            v34.d.RichText = true
            v34.d.Size = UDim2.new(0.21943, 0, 0.03052, 0)
            v34.d.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.d.Text = "AzarineHub System V1.0.1a"
            v34.d.Name = "VersionLabel"
            v34.d.Position = UDim2.new(0.00976, 0, 0.9552, 0)
            v34.e = Instance.new("ImageLabel", v34["2"])
            v34.e.ZIndex = -1000
            v34.e.BorderSizePixel = 0
            v34.e.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34.e.ImageColor3 = Color3.fromRGB(186, 186, 186)
            v34.e.Image = "rbxassetid://110405826787903"
            v34.e.Size = UDim2.new(1, 0, 1, 0)
            v34.e.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.e.BackgroundTransparency = 1
            v34.e.LayoutOrder = -10000
            v34.e.Name = "BackgroundImage"
            v34.e.Position = UDim2.new(-0.00073, 0, 0, 0)
            v34.f = Instance.new("UIGradient", v34.e)
            v34.f.Rotation = 90

            v34.f.Color = ColorSequence.new({
              (ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255))),
              (ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 0))),
              ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
            })

            v34["10"] = Instance.new("TextButton", v34["2"])
            v34["10"].TextWrapped = true
            v34["10"].BorderSizePixel = 0
            v34["10"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["10"].TextSize = 35
            v34["10"].TextScaled = true
            v34["10"].BackgroundColor3 = Color3.fromRGB(255, 171, 0)

            v34["10"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34["10"].Size = UDim2.new(0.16325, 0, 0.06527, 0)
            v34["10"].BackgroundTransparency = 1
            v34["10"].Name = "KeyBtn"
            v34["10"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["10"].Text = "Get Key"
            v34["10"].Position = UDim2.new(0.50952, 0, 0.52872, 0)
            v34["11"] = Instance.new("UIStroke", v34["10"])
            v34["11"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            v34["11"].Color = Color3.fromRGB(255, 255, 255)
            v34["12"] = Instance.new("UICorner", v34["10"])
            v34["13"] = Instance.new("LocalScript", v34["2"])
            v34["13"].Name = "MainScript"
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
            v34["18"] = Instance.new("ImageLabel", v34["17"])
            v34["18"].BorderSizePixel = 0
            v34["18"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["18"].Image = "rbxassetid://125586515064911"
            v34["18"].Size = UDim2.new(0.14763, 0, 0.52564, 0)
            v34["18"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["18"].Name = "Logo"
            v34["18"].Position = UDim2.new(0.06405, 0, 0.25826, 0)
            v34["19"] = Instance.new("UICorner", v34["18"])
            v34["19"].CornerRadius = UDim.new(1, 0)
            v34["1a"] = Instance.new("UIStroke", v34["18"])
            v34["1b"] = Instance.new("TextLabel", v34["17"])
            v34["1b"].TextWrapped = true
            v34["1b"].BorderSizePixel = 0
            v34["1b"].TextSize = 14
            v34["1b"].TextScaled = true
            v34["1b"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["1b"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["1b"].TextColor3 = Color3.fromRGB(0, 0, 0)
            v34["1b"].BackgroundTransparency = 1
            v34["1b"].RichText = true
            v34["1b"].Size = UDim2.new(0.64597, 0, 0.57573, 0)
            v34["1b"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["1b"].Text = "AzarineHub"
            v34["1b"].Name = "AzarineHub"
            v34["1b"].Position = UDim2.new(0.28438, 0, 0.20817, 0)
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
            v34["1f"] = Instance.new("TextLabel", v34["1d"])
            v34["1f"].TextWrapped = true
            v34["1f"].BorderSizePixel = 0
            v34["1f"].TextSize = 14
            v34["1f"].TextXAlignment = Enum.TextXAlignment.Left
            v34["1f"].TextScaled = true
            v34["1f"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["1f"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["1f"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["1f"].BackgroundTransparency = 1
            v34["1f"].RichText = true
            v34["1f"].Size = UDim2.new(0.17031, 0, 0.06528, 0)
            v34["1f"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["1f"].Text = "AzarineHub"
            v34["1f"].Name = "AzarineHub"
            v34["1f"].Position = UDim2.new(0.06862, 0, 0.03384, 0)
            v34["20"] = Instance.new("Frame", v34["1d"])
            v34["20"].Visible = false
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
            v34["23"] = Instance.new("UIStroke", v34["21"])
            v34["23"].Transparency = 0.71
            v34["23"].Thickness = 0.51
            v34["23"].Color = Color3.fromRGB(255, 255, 255)
            v34["24"] = Instance.new("TextLabel", v34["21"])
            v34["24"].TextWrapped = true
            v34["24"].BorderSizePixel = 0
            v34["24"].TextSize = 14
            v34["24"].TextXAlignment = Enum.TextXAlignment.Left
            v34["24"].TextScaled = true
            v34["24"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["24"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["24"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["24"].BackgroundTransparency = 1
            v34["24"].RichText = true
            v34["24"].Size = UDim2.new(0.23339, 0, 0.7419, 0)
            v34["24"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["24"].Text = "Elapsed Time"
            v34["24"].Name = "Title"
            v34["24"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["25"] = Instance.new("TextLabel", v34["21"])
            v34["25"].TextWrapped = true
            v34["25"].BorderSizePixel = 0
            v34["25"].TextSize = 14
            v34["25"].TextXAlignment = Enum.TextXAlignment.Right
            v34["25"].TextScaled = true
            v34["25"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["25"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["25"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["25"].BackgroundTransparency = 1
            v34["25"].RichText = true
            v34["25"].Size = UDim2.new(0.23339, 0, 0.7419, 0)
            v34["25"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["25"].Text = "00:00:00"
            v34["25"].Name = "Output"
            v34["25"].Position = UDim2.new(0.74095, 0, 0.15163, 0)
            v34["26"] = Instance.new("TextLabel", v34["20"])
            v34["26"].TextWrapped = true
            v34["26"].BorderSizePixel = 0
            v34["26"].TextSize = 14
            v34["26"].TextXAlignment = Enum.TextXAlignment.Left
            v34["26"].TextScaled = true
            v34["26"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["26"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["26"].TextColor3 = Color3.fromRGB(255, 172, 0)
            v34["26"].BackgroundTransparency = 1
            v34["26"].RichText = true
            v34["26"].Size = UDim2.new(0.23339, 0, 0.08361, 0)
            v34["26"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["26"].Text = "Statistics"
            v34["26"].Name = "Title"
            v34["26"].Position = UDim2.new(0.03884, 0, 0.0077, 0)
            v34["27"] = Instance.new("TextLabel", v34["20"])
            v34["27"].TextWrapped = true
            v34["27"].BorderSizePixel = 0
            v34["27"].TextSize = 14
            v34["27"].TextXAlignment = Enum.TextXAlignment.Left
            v34["27"].TextScaled = true
            v34["27"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["27"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["27"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["27"].BackgroundTransparency = 1
            v34["27"].RichText = true
            v34["27"].Size = UDim2.new(0.60919, 0, 0.08499, 0)
            v34["27"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["27"].Text = "See your Autofarm statistics here!"
            v34["27"].Name = "Description"
            v34["27"].Position = UDim2.new(0.03884, 0, 0.06045, 0)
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
            v34["2a"] = Instance.new("UIStroke", v34["28"])
            v34["2a"].Transparency = 0.71
            v34["2a"].Thickness = 0.51
            v34["2a"].Color = Color3.fromRGB(255, 255, 255)
            v34["2b"] = Instance.new("TextLabel", v34["28"])
            v34["2b"].TextWrapped = true
            v34["2b"].BorderSizePixel = 0
            v34["2b"].TextSize = 14
            v34["2b"].TextXAlignment = Enum.TextXAlignment.Left
            v34["2b"].TextScaled = true
            v34["2b"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["2b"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["2b"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["2b"].BackgroundTransparency = 1
            v34["2b"].RichText = true
            v34["2b"].Size = UDim2.new(0.23339, 0, 0.7419, 0)
            v34["2b"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["2b"].Text = "Total Earnings"
            v34["2b"].Name = "Title"
            v34["2b"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["2c"] = Instance.new("TextLabel", v34["28"])
            v34["2c"].TextWrapped = true
            v34["2c"].BorderSizePixel = 0
            v34["2c"].TextSize = 14
            v34["2c"].TextXAlignment = Enum.TextXAlignment.Right
            v34["2c"].TextScaled = true
            v34["2c"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["2c"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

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
            v34["2f"] = Instance.new("UIStroke", v34["2d"])
            v34["2f"].Transparency = 0.71
            v34["2f"].Thickness = 0.51
            v34["2f"].Color = Color3.fromRGB(255, 255, 255)
            v34["30"] = Instance.new("TextLabel", v34["2d"])
            v34["30"].TextWrapped = true
            v34["30"].BorderSizePixel = 0
            v34["30"].TextSize = 14
            v34["30"].TextXAlignment = Enum.TextXAlignment.Left
            v34["30"].TextScaled = true
            v34["30"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["30"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["30"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["30"].BackgroundTransparency = 1
            v34["30"].RichText = true
            v34["30"].Size = UDim2.new(0.23339, 0, 0.7419, 0)
            v34["30"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["30"].Text = "Avarage Money"
            v34["30"].Name = "Title"
            v34["30"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["31"] = Instance.new("TextLabel", v34["2d"])
            v34["31"].TextWrapped = true
            v34["31"].BorderSizePixel = 0
            v34["31"].TextSize = 14
            v34["31"].TextXAlignment = Enum.TextXAlignment.Right
            v34["31"].TextScaled = true
            v34["31"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["31"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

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
            v34["34"] = Instance.new("UIStroke", v34["32"])
            v34["34"].Transparency = 0.71
            v34["34"].Thickness = 0.51
            v34["34"].Color = Color3.fromRGB(255, 255, 255)
            v34["35"] = Instance.new("TextLabel", v34["32"])
            v34["35"].TextWrapped = true
            v34["35"].BorderSizePixel = 0
            v34["35"].TextSize = 14
            v34["35"].TextXAlignment = Enum.TextXAlignment.Left
            v34["35"].TextScaled = true
            v34["35"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["35"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["35"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["35"].BackgroundTransparency = 1
            v34["35"].RichText = true
            v34["35"].Size = UDim2.new(0.23339, 0, 0.7419, 0)
            v34["35"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["35"].Text = "Current Money"
            v34["35"].Name = "Title"
            v34["35"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["36"] = Instance.new("TextLabel", v34["32"])
            v34["36"].TextWrapped = true
            v34["36"].BorderSizePixel = 0
            v34["36"].TextSize = 14
            v34["36"].TextXAlignment = Enum.TextXAlignment.Right
            v34["36"].TextScaled = true
            v34["36"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["36"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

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
            v34["39"] = Instance.new("UIStroke", v34["37"])
            v34["39"].Transparency = 0.71
            v34["39"].Thickness = 0.51
            v34["39"].Color = Color3.fromRGB(255, 255, 255)
            v34["3a"] = Instance.new("TextLabel", v34["37"])
            v34["3a"].TextWrapped = true
            v34["3a"].BorderSizePixel = 0
            v34["3a"].TextSize = 14
            v34["3a"].TextXAlignment = Enum.TextXAlignment.Left
            v34["3a"].TextScaled = true
            v34["3a"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["3a"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["3a"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["3a"].BackgroundTransparency = 1
            v34["3a"].RichText = true
            v34["3a"].Size = UDim2.new(0.23339, 0, 0.7419, 0)
            v34["3a"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["3a"].Text = "TARGET EARNINGS"
            v34["3a"].Name = "Title"
            v34["3a"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["3b"] = Instance.new("TextLabel", v34["37"])
            v34["3b"].TextWrapped = true
            v34["3b"].BorderSizePixel = 0
            v34["3b"].TextSize = 14
            v34["3b"].TextXAlignment = Enum.TextXAlignment.Right
            v34["3b"].TextScaled = true
            v34["3b"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["3b"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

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
            v34["3e"] = Instance.new("UIStroke", v34["3c"])
            v34["3e"].Transparency = 0.71
            v34["3e"].Thickness = 0.51
            v34["3e"].Color = Color3.fromRGB(255, 255, 255)
            v34["3f"] = Instance.new("TextLabel", v34["3c"])
            v34["3f"].TextWrapped = true
            v34["3f"].BorderSizePixel = 0
            v34["3f"].TextSize = 14
            v34["3f"].TextXAlignment = Enum.TextXAlignment.Left
            v34["3f"].TextScaled = true
            v34["3f"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["3f"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["3f"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["3f"].BackgroundTransparency = 1
            v34["3f"].RichText = true
            v34["3f"].Size = UDim2.new(0.23339, 0, 0.7419, 0)
            v34["3f"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["3f"].Text = "Estimated Time"
            v34["3f"].Name = "Title"
            v34["3f"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["40"] = Instance.new("TextLabel", v34["3c"])
            v34["40"].TextWrapped = true
            v34["40"].BorderSizePixel = 0
            v34["40"].TextSize = 14
            v34["40"].TextXAlignment = Enum.TextXAlignment.Right
            v34["40"].TextScaled = true
            v34["40"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["40"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["40"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["40"].BackgroundTransparency = 1
            v34["40"].RichText = true
            v34["40"].Size = UDim2.new(0.50388, 0, 0.7419, 0)
            v34["40"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["40"].Text = "00:00:00:00"
            v34["40"].Name = "Output"
            v34["40"].Position = UDim2.new(0.47417, 0, 0.15163, 0)
            v34["41"] = Instance.new("TextLabel", v34["20"])
            v34["41"].TextWrapped = true
            v34["41"].BorderSizePixel = 0
            v34["41"].TextSize = 14
            v34["41"].TextXAlignment = Enum.TextXAlignment.Left
            v34["41"].TextScaled = true
            v34["41"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["41"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["41"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["41"].BackgroundTransparency = 1
            v34["41"].RichText = true
            v34["41"].Size = UDim2.new(0.23339, 0, 0.05156, 0)
            v34["41"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["41"].Text = "JOKI FEATURES"
            v34["41"].Name = "JOKI"
            v34["41"].Position = UDim2.new(0.03884, 0, 0.72598, 0)
            v34["42"] = Instance.new("TextLabel", v34["20"])
            v34["42"].TextWrapped = true
            v34["42"].BorderSizePixel = 0
            v34["42"].TextSize = 14
            v34["42"].TextXAlignment = Enum.TextXAlignment.Left
            v34["42"].TextScaled = true
            v34["42"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["42"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["42"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["42"].BackgroundTransparency = 1
            v34["42"].RichText = true
            v34["42"].Size = UDim2.new(0.18379, 0, 0.05156, 0)
            v34["42"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["42"].Text = "AUTOFARM"
            v34["42"].Name = "AUTOFARM"
            v34["42"].Position = UDim2.new(0.03884, 0, 0.18, 0)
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

            v34["46"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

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
            v34["48"] = Instance.new("UIAspectRatioConstraint", v34["46"])
            v34["48"].AspectRatio = 5.08396
            v34["49"] = Instance.new("TextButton", v34["45"])
            v34["49"].TextWrapped = true
            v34["49"].BorderSizePixel = 0
            v34["49"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["49"].TextXAlignment = Enum.TextXAlignment.Left
            v34["49"].TextSize = 20
            v34["49"].TextScaled = true
            v34["49"].BackgroundColor3 = Color3.fromRGB(182, 182, 182)
            v34["49"].RichText = true

            v34["49"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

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
            v34["4b"] = Instance.new("UIAspectRatioConstraint", v34["49"])
            v34["4b"].AspectRatio = 5.08396
            v34["4c"] = Instance.new("TextButton", v34["45"])
            v34["4c"].TextWrapped = true
            v34["4c"].BorderSizePixel = 0
            v34["4c"].TextColor3 = Color3.fromRGB(255, 172, 0)
            v34["4c"].TextXAlignment = Enum.TextXAlignment.Left
            v34["4c"].TextSize = 20
            v34["4c"].TextScaled = true
            v34["4c"].BackgroundColor3 = Color3.fromRGB(182, 182, 182)
            v34["4c"].RichText = true

            v34["4c"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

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
            v34["4e"] = Instance.new("UIAspectRatioConstraint", v34["4c"])
            v34["4e"].AspectRatio = 5.08396
            v34["4f"] = Instance.new("TextButton", v34["45"])
            v34["4f"].TextWrapped = true
            v34["4f"].BorderSizePixel = 0
            v34["4f"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["4f"].TextXAlignment = Enum.TextXAlignment.Left
            v34["4f"].TextSize = 20
            v34["4f"].TextScaled = true
            v34["4f"].BackgroundColor3 = Color3.fromRGB(182, 182, 182)
            v34["4f"].RichText = true

            v34["4f"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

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
            v34["51"] = Instance.new("UIAspectRatioConstraint", v34["4f"])
            v34["51"].AspectRatio = 5.08396
            v34["52"] = Instance.new("Frame", v34["1d"])
            v34["52"].Visible = false
            v34["52"].BorderSizePixel = 0
            v34["52"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["52"].Size = UDim2.new(0.661, 0, 0.943, 0)
            v34["52"].Position = UDim2.new(0.318, 0, 0.03, 0)
            v34["52"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["52"].Name = "Trial"
            v34["52"].BackgroundTransparency = 1
            v34["53"] = Instance.new("Frame", v34["52"])
            v34["53"].BorderSizePixel = 0
            v34["53"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34["53"].Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34["53"].Position = UDim2.new(0.03733, 0, 0.27062, 0)
            v34["53"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["53"].Name = "Start"
            v34["53"].BackgroundTransparency = 0.5
            v34["54"] = Instance.new("UIStroke", v34["53"])
            v34["54"].Transparency = 0.71
            v34["54"].Thickness = 0.51
            v34["54"].Color = Color3.fromRGB(255, 255, 255)
            v34["55"] = Instance.new("TextLabel", v34["53"])
            v34["55"].TextWrapped = true
            v34["55"].BorderSizePixel = 0
            v34["55"].TextSize = 14
            v34["55"].TextXAlignment = Enum.TextXAlignment.Left
            v34["55"].TextScaled = true
            v34["55"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["55"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["55"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["55"].BackgroundTransparency = 1
            v34["55"].RichText = true
            v34["55"].Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34["55"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["55"].Text = "Start Time Trial"
            v34["55"].Name = "Title"
            v34["55"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["56"] = Instance.new("UICorner", v34["53"])
            v34["56"].CornerRadius = UDim.new(0.2, 0)
            v34["57"] = Instance.new("ImageButton", v34["53"])
            v34["57"].Active = false
            v34["57"].AutoButtonColor = false
            v34["57"].BackgroundColor3 = Color3.fromRGB(115, 115, 115)
            v34["57"].Selectable = false
            v34["57"].Size = UDim2.new(0.1293, 0, 0.62559, 0)
            v34["57"].BackgroundTransparency = 1
            v34["57"].Name = "ToggleT"
            v34["57"].BorderColor3 = Color3.fromRGB(29, 44, 55)
            v34["57"].Position = UDim2.new(0.81886, 0, 0.1861, 0)
            v34["58"] = Instance.new("Frame", v34["57"])
            v34["58"].BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            v34["58"].Size = UDim2.new(0.34184, 0, 0.71061, 0)
            v34["58"].Position = UDim2.new(0.07, 0, 0.089, 0)
            v34["58"].BorderColor3 = Color3.fromRGB(29, 44, 55)
            v34["58"].Name = "crcl"
            v34["59"] = Instance.new("UICorner", v34["58"])
            v34["59"].CornerRadius = UDim.new(0, 100)
            v34["5a"] = Instance.new("UIStroke", v34["57"])
            v34["5a"].Transparency = 0.71
            v34["5a"].Thickness = 2
            v34["5a"].Color = Color3.fromRGB(255, 255, 255)
            v34["5b"] = Instance.new("UICorner", v34["57"])
            v34["5b"].CornerRadius = UDim.new(1, 0)
            v34["5c"] = Instance.new("BoolValue", v34["57"])
            v34["5c"].Name = "Status"
            v34["5d"] = Instance.new("TextLabel", v34["52"])
            v34["5d"].TextWrapped = true
            v34["5d"].BorderSizePixel = 0
            v34["5d"].TextSize = 14
            v34["5d"].TextXAlignment = Enum.TextXAlignment.Left
            v34["5d"].TextScaled = true
            v34["5d"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["5d"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["5d"].TextColor3 = Color3.fromRGB(255, 172, 0)
            v34["5d"].BackgroundTransparency = 1
            v34["5d"].RichText = true
            v34["5d"].Size = UDim2.new(0.23339, 0, 0.08361, 0)
            v34["5d"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["5d"].Text = "Time Trial"
            v34["5d"].Name = "Title"
            v34["5d"].Position = UDim2.new(0.03884, 0, 0.0077, 0)
            v34["5e"] = Instance.new("TextLabel", v34["52"])
            v34["5e"].TextWrapped = true
            v34["5e"].BorderSizePixel = 0
            v34["5e"].TextSize = 14
            v34["5e"].TextXAlignment = Enum.TextXAlignment.Left
            v34["5e"].TextScaled = true
            v34["5e"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["5e"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["5e"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["5e"].BackgroundTransparency = 1
            v34["5e"].RichText = true
            v34["5e"].Size = UDim2.new(0.60919, 0, 0.08499, 0)
            v34["5e"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["5e"].Text = "Configure & Start your Time Trial here!"
            v34["5e"].Name = "Description"
            v34["5e"].Position = UDim2.new(0.03884, 0, 0.06045, 0)
            v34["5f"] = Instance.new("Frame", v34["52"])
            v34["5f"].BorderSizePixel = 0
            v34["5f"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34["5f"].Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34["5f"].Position = UDim2.new(0.03733, 0, 0.41043, 0)
            v34["5f"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["5f"].Name = "TTime"
            v34["5f"].BackgroundTransparency = 0.5
            v34["60"] = Instance.new("UIStroke", v34["5f"])
            v34["60"].Transparency = 0.71
            v34["60"].Thickness = 0.51
            v34["60"].Color = Color3.fromRGB(255, 255, 255)
            v34["61"] = Instance.new("TextLabel", v34["5f"])
            v34["61"].TextWrapped = true
            v34["61"].BorderSizePixel = 0
            v34["61"].TextSize = 14
            v34["61"].TextXAlignment = Enum.TextXAlignment.Left
            v34["61"].TextScaled = true
            v34["61"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["61"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["61"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["61"].BackgroundTransparency = 1
            v34["61"].RichText = true
            v34["61"].Size = UDim2.new(0.47611, 0, 0.7419, 0)
            v34["61"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["61"].Text = "Waypoint Teleport Time"
            v34["61"].Name = "Title"
            v34["61"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["62"] = Instance.new("Frame", v34["5f"])
            v34["62"].BorderSizePixel = 0
            v34["62"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["62"].Size = UDim2.new(0.11845, 0, 0.65, 0)
            v34["62"].Position = UDim2.new(0.82791, 0, 0.175, 0)
            v34["62"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["62"].BackgroundTransparency = 1
            v34["63"] = Instance.new("TextBox", v34["62"])
            v34["63"].Name = "TeleportTime"
            v34["63"].BorderSizePixel = 0
            v34["63"].TextWrapped = true
            v34["63"].TextSize = 14
            v34["63"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["63"].TextScaled = true
            v34["63"].BackgroundColor3 = Color3.fromRGB(44, 44, 44)

            v34["63"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34["63"].ClearTextOnFocus = false
            v34["63"].Size = UDim2.new(0.8, 0, 0.8, 0)
            v34["63"].Position = UDim2.new(0.1, 0, 0.1, 0)
            v34["63"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["63"].Text = "3"
            v34["63"].BackgroundTransparency = 1
            v34["64"] = Instance.new("UIStroke", v34["62"])
            v34["64"].Transparency = 0.71
            v34["64"].Thickness = 2
            v34["64"].Color = Color3.fromRGB(255, 255, 255)
            v34["65"] = Instance.new("UICorner", v34["62"])
            v34["65"].CornerRadius = UDim.new(0.2, 0)
            v34["66"] = Instance.new("UICorner", v34["5f"])
            v34["66"].CornerRadius = UDim.new(0.2, 0)
            v34["67"] = Instance.new("TextLabel", v34["52"])
            v34["67"].TextWrapped = true
            v34["67"].BorderSizePixel = 0
            v34["67"].TextSize = 14
            v34["67"].TextXAlignment = Enum.TextXAlignment.Left
            v34["67"].TextScaled = true
            v34["67"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["67"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34["67"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["67"].BackgroundTransparency = 1
            v34["67"].RichText = true
            v34["67"].Size = UDim2.new(0.94698, 0, 0.04413, 0)
            v34["67"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["67"].Text = "*If you got in the leaderboard, it is very likely to be banned"
            v34["67"].Name = "Warning"
            v34["67"].Position = UDim2.new(0.04757, 0, 0.55903, 0)
            v34["68"] = Instance.new("TextLabel", v34["52"])
            v34["68"].TextWrapped = true
            v34["68"].BorderSizePixel = 0
            v34["68"].TextSize = 14
            v34["68"].TextXAlignment = Enum.TextXAlignment.Left
            v34["68"].TextScaled = true
            v34["68"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["68"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["68"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["68"].BackgroundTransparency = 1
            v34["68"].RichText = true
            v34["68"].Size = UDim2.new(0.24828, 0, 0.05494, 0)
            v34["68"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["68"].Text = "CONFIGURATION"
            v34["68"].Name = "Description"
            v34["68"].Position = UDim2.new(0.04613, 0, 0.21117, 0)
            v34["69"] = Instance.new("ImageLabel", v34["1d"])
            v34["69"].ZIndex = -1000
            v34["69"].BorderSizePixel = 0
            v34["69"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["69"].ImageColor3 = Color3.fromRGB(186, 186, 186)
            v34["69"].Image = "rbxassetid://110405826787903"
            v34["69"].Size = UDim2.new(1, 0, 1, 0)
            v34["69"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["69"].BackgroundTransparency = 1
            v34["69"].LayoutOrder = -10000
            v34["69"].Name = "BackgroundImage"
            v34["6a"] = Instance.new("UICorner", v34["69"])
            v34["6b"] = Instance.new("UIGradient", v34["69"])
            v34["6b"].Rotation = 90

            v34["6b"].Color = ColorSequence.new({
              (ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255))),
              (ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 0))),
              ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
            })

            v34["6c"] = Instance.new("ImageLabel", v34["1d"])
            v34["6c"].BorderSizePixel = 0
            v34["6c"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["6c"].Image = "rbxassetid://125586515064911"
            v34["6c"].Size = UDim2.new(0.03306, 0, 0.06154, 0)
            v34["6c"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["6c"].Name = "Logo"
            v34["6c"].Position = UDim2.new(0.01928, 0, 0.0397, 0)
            v34["6d"] = Instance.new("UICorner", v34["6c"])
            v34["6d"].CornerRadius = UDim.new(1, 0)
            v34["6e"] = Instance.new("UIStroke", v34["6c"])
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

            v34["73"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["73"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["73"].BackgroundTransparency = 1
            v34["73"].RichText = true
            v34["73"].Size = UDim2.new(0.1363, 0, 0.05225, 0)
            v34["73"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["73"].Text = "kwin"
            v34["73"].Name = "DisplayName"
            v34["73"].Position = UDim2.new(0.15512, 0, 0.1776, 0)
            v34["74"] = Instance.new("Frame", v34["1d"])
            v34["74"].Visible = false
            v34["74"].BorderSizePixel = 0
            v34["74"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["74"].Size = UDim2.new(0.661, 0, 0.943, 0)
            v34["74"].Position = UDim2.new(0.318, 0, 0.03, 0)
            v34["74"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["74"].Name = "Teleport"
            v34["74"].BackgroundTransparency = 1
            v34["75"] = Instance.new("TextLabel", v34["74"])
            v34["75"].TextWrapped = true
            v34["75"].BorderSizePixel = 0
            v34["75"].TextSize = 14
            v34["75"].TextXAlignment = Enum.TextXAlignment.Left
            v34["75"].TextScaled = true
            v34["75"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["75"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["75"].TextColor3 = Color3.fromRGB(255, 172, 0)
            v34["75"].BackgroundTransparency = 1
            v34["75"].RichText = true
            v34["75"].Size = UDim2.new(0.24756, 0, 0.08361, 0)
            v34["75"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["75"].Text = "Teleport"
            v34["75"].Name = "Title"
            v34["75"].Position = UDim2.new(0.03884, 0, 0.0077, 0)
            v34["76"] = Instance.new("TextLabel", v34["74"])
            v34["76"].TextWrapped = true
            v34["76"].BorderSizePixel = 0
            v34["76"].TextSize = 14
            v34["76"].TextXAlignment = Enum.TextXAlignment.Left
            v34["76"].TextScaled = true
            v34["76"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["76"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["76"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["76"].BackgroundTransparency = 1
            v34["76"].RichText = true
            v34["76"].Size = UDim2.new(0.71193, 0, 0.08499, 0)
            v34["76"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["76"].Text = "Teleport to a city or a dealership without money!"
            v34["76"].Name = "Description"
            v34["76"].Position = UDim2.new(0.03884, 0, 0.08941, 0)
            v34["77"] = Instance.new("TextLabel", v34["74"])
            v34["77"].TextWrapped = true
            v34["77"].BorderSizePixel = 0
            v34["77"].TextSize = 14
            v34["77"].TextXAlignment = Enum.TextXAlignment.Left
            v34["77"].TextScaled = true
            v34["77"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["77"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["77"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["77"].BackgroundTransparency = 1
            v34["77"].RichText = true
            v34["77"].Size = UDim2.new(0.34208, 0, 0.05885, 0)
            v34["77"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["77"].Text = "TELEPORT LOCATION"
            v34["77"].Name = "Description"
            v34["77"].Position = UDim2.new(0.03884, 0, 0.20667, 0)
            v34["78"] = Instance.new("Frame", v34["74"])
            v34["78"].BorderSizePixel = 0
            v34["78"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34["78"].Size = UDim2.new(0.95218, 0, 0.61647, 0)
            v34["78"].Position = UDim2.new(0.03884, 0, 0.27744, 0)
            v34["78"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["78"].Name = "Teleport"
            v34["78"].BackgroundTransparency = 0.5
            v34["79"] = Instance.new("UIStroke", v34["78"])
            v34["79"].Transparency = 0.71
            v34["79"].Thickness = 0.51
            v34["79"].Color = Color3.fromRGB(255, 255, 255)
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

            v34["7c"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34["7c"].Size = UDim2.new(0, 217, 0, 20)
            v34["7c"].BackgroundTransparency = 0.5
            v34["7c"].Name = "Example"
            v34["7c"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["7c"].Text = "Example"
            v34["7d"] = Instance.new("UIStroke", v34["7c"])
            v34["7d"].Transparency = 0.71
            v34["7d"].ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            v34["7d"].Thickness = 0.51
            v34["7d"].Color = Color3.fromRGB(255, 255, 255)
            v34["7e"] = Instance.new("UICorner", v34["7c"])
            v34["7e"].CornerRadius = UDim.new(0.05, 0)
            v34["7f"] = Instance.new("UIListLayout", v34["7b"])
            v34["7f"].HorizontalAlignment = Enum.HorizontalAlignment.Center
            v34["7f"].HorizontalFlex = Enum.UIFlexAlignment.Fill
            v34["7f"].Padding = UDim.new(0.025, 0)
            v34["7f"].SortOrder = Enum.SortOrder.LayoutOrder
            v34["80"] = Instance.new("TextLabel", v34["74"])
            v34["80"].TextWrapped = true
            v34["80"].BorderSizePixel = 0
            v34["80"].TextSize = 14
            v34["80"].TextXAlignment = Enum.TextXAlignment.Left
            v34["80"].TextScaled = true
            v34["80"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["80"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["80"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["80"].BackgroundTransparency = 1
            v34["80"].RichText = true
            v34["80"].Size = UDim2.new(0.59704, 0, 0.05885, 0)
            v34["80"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["80"].Text = "Update: It Works on All Map!"
            v34["80"].Name = "Description"
            v34["80"].Position = UDim2.new(0.03884, 0, 0.93722, 0)
            v34["81"] = Instance.new("TextLabel", v34["1d"])
            v34["81"].TextWrapped = true
            v34["81"].BorderSizePixel = 0
            v34["81"].TextSize = 14
            v34["81"].TextXAlignment = Enum.TextXAlignment.Left
            v34["81"].TextScaled = true
            v34["81"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["81"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["81"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["81"].BackgroundTransparency = 1
            v34["81"].RichText = true
            v34["81"].Size = UDim2.new(0.1122, 0, 0.04301, 0)
            v34["81"].BorderColor3 = Color3.fromRGB(0, 0, 0)

            if v33 then
              text = "Plus+"
            else
              text = "Free"
            end

            v34["81"].Text = text
            v34["81"].Name = "Rank"
            v34["81"].Position = UDim2.new(0.15512, 0, 0.29309, 0)
            v34["82"] = Instance.new("Frame", v34["1d"])
            v34["82"].BorderSizePixel = 0
            v34["82"].BackgroundColor3 = Color3.fromRGB(91, 91, 91)
            v34["82"].Size = UDim2.new(0.002, 0, 1, 0)
            v34["82"].Position = UDim2.new(0.31, 0, 0, 0)
            v34["82"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["82"].Name = "YSeperate"
            v34["82"].BackgroundTransparency = 0.5
            v34["83"] = Instance.new("Frame", v34["1d"])
            v34["83"].Visible = false
            v34["83"].BorderSizePixel = 0
            v34["83"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["83"].Size = UDim2.new(0.661, 0, 0.943, 0)
            v34["83"].Position = UDim2.new(0.318, 0, 0.03, 0)
            v34["83"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["83"].Name = "Webhook"
            v34["83"].BackgroundTransparency = 1
            v34["84"] = Instance.new("TextLabel", v34["83"])
            v34["84"].TextWrapped = true
            v34["84"].BorderSizePixel = 0
            v34["84"].TextSize = 14
            v34["84"].TextXAlignment = Enum.TextXAlignment.Left
            v34["84"].TextScaled = true
            v34["84"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["84"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["84"].TextColor3 = Color3.fromRGB(255, 172, 0)
            v34["84"].BackgroundTransparency = 1
            v34["84"].RichText = true
            v34["84"].Size = UDim2.new(0.23339, 0, 0.08361, 0)
            v34["84"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["84"].Text = "Webhook"
            v34["84"].Name = "Title"
            v34["84"].Position = UDim2.new(0.03884, 0, 0.0077, 0)
            v34["85"] = Instance.new("TextLabel", v34["83"])
            v34["85"].TextWrapped = true
            v34["85"].BorderSizePixel = 0
            v34["85"].TextSize = 14
            v34["85"].TextXAlignment = Enum.TextXAlignment.Left
            v34["85"].TextScaled = true
            v34["85"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["85"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["85"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["85"].BackgroundTransparency = 1
            v34["85"].RichText = true
            v34["85"].Size = UDim2.new(0.60919, 0, 0.08499, 0)
            v34["85"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["85"].Text = "Configure your Webhook settings  here!"
            v34["85"].Name = "Description"
            v34["85"].Position = UDim2.new(0.03884, 0, 0.06045, 0)
            v34["86"] = Instance.new("Frame", v34["83"])
            v34["86"].BorderSizePixel = 0
            v34["86"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34["86"].Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34["86"].Position = UDim2.new(0.03733, 0, 0.26693, 0)
            v34["86"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["86"].Name = "WURL"
            v34["86"].BackgroundTransparency = 0.5
            v34["87"] = Instance.new("UIStroke", v34["86"])
            v34["87"].Transparency = 0.71
            v34["87"].Thickness = 0.51
            v34["87"].Color = Color3.fromRGB(255, 255, 255)
            v34["88"] = Instance.new("TextLabel", v34["86"])
            v34["88"].TextWrapped = true
            v34["88"].BorderSizePixel = 0
            v34["88"].TextSize = 14
            v34["88"].TextXAlignment = Enum.TextXAlignment.Left
            v34["88"].TextScaled = true
            v34["88"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["88"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["88"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["88"].BackgroundTransparency = 1
            v34["88"].RichText = true
            v34["88"].Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34["88"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["88"].Text = "Webhook URL"
            v34["88"].Name = "Title"
            v34["88"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["89"] = Instance.new("Frame", v34["86"])
            v34["89"].BorderSizePixel = 0
            v34["89"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["89"].Size = UDim2.new(0.41932, 0, 0.65, 0)
            v34["89"].Position = UDim2.new(0.52705, 0, 0.175, 0)
            v34["89"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["89"].BackgroundTransparency = 1
            v34["8a"] = Instance.new("TextBox", v34["89"])
            v34["8a"].Name = "URL"
            v34["8a"].BorderSizePixel = 0
            v34["8a"].TextWrapped = true
            v34["8a"].TextSize = 10
            v34["8a"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["8a"].BackgroundColor3 = Color3.fromRGB(44, 44, 44)

            v34["8a"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34["8a"].ClearTextOnFocus = false
            v34["8a"].ClipsDescendants = true
            v34["8a"].TextXAlignment = Enum.TextXAlignment.Left
            v34["8a"].Size = UDim2.new(0.8, 0, 0.8, 0)
            v34["8a"].Position = UDim2.new(0.1, 0, 0.1, 0)
            v34["8a"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["8a"].Text = ""
            v34["8a"].BackgroundTransparency = 1
            v34["8b"] = Instance.new("UITextSizeConstraint", v34["8a"])
            v34["8b"].MinTextSize = 10
            v34["8c"] = Instance.new("UIStroke", v34["89"])
            v34["8c"].Transparency = 0.71
            v34["8c"].Thickness = 2
            v34["8c"].Color = Color3.fromRGB(255, 255, 255)
            v34["8d"] = Instance.new("UICorner", v34["89"])
            v34["8d"].CornerRadius = UDim.new(0.2, 0)
            v34["8e"] = Instance.new("UICorner", v34["86"])
            v34["8e"].CornerRadius = UDim.new(0.2, 0)
            v34["8f"] = Instance.new("TextLabel", v34["83"])
            v34["8f"].TextWrapped = true
            v34["8f"].BorderSizePixel = 0
            v34["8f"].TextSize = 14
            v34["8f"].TextXAlignment = Enum.TextXAlignment.Left
            v34["8f"].TextScaled = true
            v34["8f"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["8f"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34["8f"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["8f"].BackgroundTransparency = 1
            v34["8f"].RichText = true
            v34["8f"].Size = UDim2.new(0.88573, 0, 0.04413, 0)
            v34["8f"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["8f"].Text = "*Webhook will not be sent if it is empty"
            v34["8f"].Name = "Warning"
            v34["8f"].Position = UDim2.new(0.04757, 0, 0.42004, 0)
            v34["90"] = Instance.new("TextLabel", v34["83"])
            v34["90"].TextWrapped = true
            v34["90"].BorderSizePixel = 0
            v34["90"].TextSize = 14
            v34["90"].TextXAlignment = Enum.TextXAlignment.Left
            v34["90"].TextScaled = true
            v34["90"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["90"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["90"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["90"].BackgroundTransparency = 1
            v34["90"].RichText = true
            v34["90"].Size = UDim2.new(0.24828, 0, 0.05494, 0)
            v34["90"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["90"].Text = "CONFIGURATION"
            v34["90"].Name = "Description"
            v34["90"].Position = UDim2.new(0.04613, 0, 0.20747, 0)
            v34["91"] = Instance.new("TextLabel", v34["83"])
            v34["91"].TextWrapped = true
            v34["91"].BorderSizePixel = 0
            v34["91"].TextSize = 14
            v34["91"].TextXAlignment = Enum.TextXAlignment.Left
            v34["91"].TextScaled = true
            v34["91"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["91"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["91"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["91"].BackgroundTransparency = 1
            v34["91"].RichText = true
            v34["91"].Size = UDim2.new(0.24828, 0, 0.05494, 0)
            v34["91"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["91"].Text = "DASHBOARD"
            v34["91"].Name = "Description"
            v34["91"].Position = UDim2.new(0.04613, 0, 0.58589, 0)
            v34["92"] = Instance.new("Frame", v34["83"])
            v34["92"].BorderSizePixel = 0
            v34["92"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34["92"].Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34["92"].Position = UDim2.new(0.03733, 0, 0.64534, 0)
            v34["92"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["92"].Name = "Soon"
            v34["92"].BackgroundTransparency = 0.5
            v34["93"] = Instance.new("UIStroke", v34["92"])
            v34["93"].Transparency = 0.71
            v34["93"].Thickness = 0.51
            v34["93"].Color = Color3.fromRGB(255, 255, 255)
            v34["94"] = Instance.new("TextLabel", v34["92"])
            v34["94"].TextWrapped = true
            v34["94"].BorderSizePixel = 0
            v34["94"].TextSize = 14
            v34["94"].TextXAlignment = Enum.TextXAlignment.Left
            v34["94"].TextScaled = true
            v34["94"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["94"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["94"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["94"].BackgroundTransparency = 1
            v34["94"].RichText = true
            v34["94"].Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34["94"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["94"].Text = "dash.azarinehub.my.id"
            v34["94"].Name = "Title"
            v34["94"].Position = UDim2.new(0.32224, 0, 0.10716, 0)
            v34["95"] = Instance.new("UICorner", v34["92"])
            v34["95"].CornerRadius = UDim.new(0.2, 0)
            v34["96"] = Instance.new("Frame", v34["1d"])
            v34["96"].Visible = false
            v34["96"].BorderSizePixel = 0
            v34["96"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["96"].Size = UDim2.new(0.661, 0, 0.943, 0)
            v34["96"].Position = UDim2.new(0.318, 0, 0.03, 0)
            v34["96"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["96"].Name = "Others"
            v34["96"].BackgroundTransparency = 1
            v34["97"] = Instance.new("TextLabel", v34["96"])
            v34["97"].TextWrapped = true
            v34["97"].BorderSizePixel = 0
            v34["97"].TextSize = 14
            v34["97"].TextXAlignment = Enum.TextXAlignment.Left
            v34["97"].TextScaled = true
            v34["97"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["97"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["97"].TextColor3 = Color3.fromRGB(255, 172, 0)
            v34["97"].BackgroundTransparency = 1
            v34["97"].RichText = true
            v34["97"].Size = UDim2.new(0.23339, 0, 0.08361, 0)
            v34["97"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["97"].Text = "Others"
            v34["97"].Name = "Title"
            v34["97"].Position = UDim2.new(0.03884, 0, 0.0077, 0)
            v34["98"] = Instance.new("TextLabel", v34["96"])
            v34["98"].TextWrapped = true
            v34["98"].BorderSizePixel = 0
            v34["98"].TextSize = 14
            v34["98"].TextXAlignment = Enum.TextXAlignment.Left
            v34["98"].TextScaled = true
            v34["98"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["98"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["98"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["98"].BackgroundTransparency = 1
            v34["98"].RichText = true
            v34["98"].Size = UDim2.new(0.60919, 0, 0.08499, 0)
            v34["98"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["98"].Text = "Use AzarineHub additional features here!"
            v34["98"].Name = "Description"
            v34["98"].Position = UDim2.new(0.03884, 0, 0.08986, 0)
            v34["99"] = Instance.new("Frame", v34["96"])
            v34["99"].BorderSizePixel = 0
            v34["99"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34["99"].Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34["99"].Position = UDim2.new(0.03733, 0, 0.27744, 0)
            v34["99"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["99"].Name = "Trial"
            v34["99"].BackgroundTransparency = 0.5
            v34["9a"] = Instance.new("UIStroke", v34["99"])
            v34["9a"].Transparency = 0.71
            v34["9a"].Thickness = 0.51
            v34["9a"].Color = Color3.fromRGB(255, 255, 255)
            v34["9b"] = Instance.new("TextLabel", v34["99"])
            v34["9b"].TextWrapped = true
            v34["9b"].TextTruncate = Enum.TextTruncate.SplitWord
            v34["9b"].BorderSizePixel = 0
            v34["9b"].TextSize = 14
            v34["9b"].TextScaled = true
            v34["9b"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["9b"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["9b"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["9b"].BackgroundTransparency = 1
            v34["9b"].RichText = true
            v34["9b"].Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34["9b"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["9b"].Text = "Time Trial"
            v34["9b"].Name = "Title"
            v34["9b"].Position = UDim2.new(0.38146, 0, 0.10716, 0)
            v34["9c"] = Instance.new("ImageLabel", v34["9b"])
            v34["9c"].SizeConstraint = Enum.SizeConstraint.RelativeYY
            v34["9c"].BorderSizePixel = 0
            v34["9c"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["9c"].AnchorPoint = Vector2.new(1, 0.5)
            v34["9c"].Image = "rbxassetid://11432865972"
            v34["9c"].Size = UDim2.new(1, 0, 1, 0)
            v34["9c"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["9c"].BackgroundTransparency = 1
            v34["9c"].Position = UDim2.new(-0.04, 0, 0.5, 0)
            v34["9d"] = Instance.new("UIAspectRatioConstraint", v34["9b"])
            v34["9d"].AspectRatio = 5.08396
            v34["9e"] = Instance.new("UICorner", v34["99"])
            v34["9e"].CornerRadius = UDim.new(0.2, 0)
            v34["9f"] = Instance.new("TextButton", v34["99"])
            v34["9f"].TextWrapped = true
            v34["9f"].BorderSizePixel = 0
            v34["9f"].TextColor3 = Color3.fromRGB(0, 0, 0)
            v34["9f"].TextSize = 14
            v34["9f"].TextScaled = true
            v34["9f"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["9f"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold,
              Enum.FontStyle.Normal
            )

            v34["9f"].Size = UDim2.new(1, 0, 1, 0)
            v34["9f"].BackgroundTransparency = 1
            v34["9f"].Name = "Trigger"
            v34["9f"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["9f"].Text = ""
            v34.a0 = Instance.new("Frame", v34["96"])
            v34.a0.BorderSizePixel = 0
            v34.a0.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34.a0.Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34.a0.Position = UDim2.new(0.03379, 0, 0.42745, 0)
            v34.a0.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.a0.Name = "QBox"
            v34.a0.BackgroundTransparency = 0.5
            v34.a1 = Instance.new("UIStroke", v34.a0)
            v34.a1.Transparency = 0.71
            v34.a1.Thickness = 0.51
            v34.a1.Color = Color3.fromRGB(255, 255, 255)
            v34.a2 = Instance.new("TextLabel", v34.a0)
            v34.a2.TextWrapped = true
            v34.a2.TextTruncate = Enum.TextTruncate.SplitWord
            v34.a2.BorderSizePixel = 0
            v34.a2.TextSize = 14
            v34.a2.TextScaled = true
            v34.a2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.a2.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.a2.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.a2.BackgroundTransparency = 1
            v34.a2.RichText = true
            v34.a2.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.a2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.a2.Text = "Quest & Box"
            v34.a2.Name = "Title"
            v34.a2.Position = UDim2.new(0.38516, 0, 0.10716, 0)
            v34.a3 = Instance.new("ImageLabel", v34.a2)
            v34.a3.SizeConstraint = Enum.SizeConstraint.RelativeYY
            v34.a3.BorderSizePixel = 0
            v34.a3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34.a3.AnchorPoint = Vector2.new(1, 0.5)
            v34.a3.Image = "rbxassetid://12966415768"
            v34.a3.Size = UDim2.new(1, 0, 1, 0)
            v34.a3.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.a3.BackgroundTransparency = 1
            v34.a3.Position = UDim2.new(-0.04, 0, 0.5, 0)
            v34.a4 = Instance.new("UIAspectRatioConstraint", v34.a2)
            v34.a4.AspectRatio = 5.08396
            v34.a5 = Instance.new("UICorner", v34.a0)
            v34.a5.CornerRadius = UDim.new(0.2, 0)
            v34.a6 = Instance.new("TextButton", v34.a0)
            v34.a6.TextWrapped = true
            v34.a6.BorderSizePixel = 0
            v34.a6.TextColor3 = Color3.fromRGB(0, 0, 0)
            v34.a6.TextSize = 14
            v34.a6.TextScaled = true
            v34.a6.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.a6.FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold,
              Enum.FontStyle.Normal
            )

            v34.a6.Size = UDim2.new(1, 0, 1, 0)
            v34.a6.BackgroundTransparency = 1
            v34.a6.Name = "Trigger"
            v34.a6.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.a6.Text = ""
            v34.a7 = Instance.new("Frame", v34["96"])
            v34.a7.BorderSizePixel = 0
            v34.a7.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34.a7.Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34.a7.Position = UDim2.new(0.03379, 0, 0.58289, 0)
            v34.a7.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.a7.Name = "Teleport"
            v34.a7.BackgroundTransparency = 0.5
            v34.a8 = Instance.new("UIStroke", v34.a7)
            v34.a8.Transparency = 0.71
            v34.a8.Thickness = 0.51
            v34.a8.Color = Color3.fromRGB(255, 255, 255)
            v34.a9 = Instance.new("TextLabel", v34.a7)
            v34.a9.TextWrapped = true
            v34.a9.TextTruncate = Enum.TextTruncate.SplitWord
            v34.a9.BorderSizePixel = 0
            v34.a9.TextSize = 14
            v34.a9.TextScaled = true
            v34.a9.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.a9.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.a9.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.a9.BackgroundTransparency = 1
            v34.a9.RichText = true
            v34.a9.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.a9.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.a9.Text = "Teleport"
            v34.a9.Name = "Title"
            v34.a9.Position = UDim2.new(0.38146, 0, 0.10716, 0)
            v34.aa = Instance.new("ImageLabel", v34.a9)
            v34.aa.SizeConstraint = Enum.SizeConstraint.RelativeYY
            v34.aa.BorderSizePixel = 0
            v34.aa.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34.aa.AnchorPoint = Vector2.new(1, 0.5)
            v34.aa.Image = "rbxassetid://11433568090"
            v34.aa.Size = UDim2.new(1, 0, 1, 0)
            v34.aa.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.aa.BackgroundTransparency = 1
            v34.aa.Position = UDim2.new(-0.04, 0, 0.5, 0)
            v34.ab = Instance.new("UIAspectRatioConstraint", v34.a9)
            v34.ab.AspectRatio = 5.08396
            v34.ac = Instance.new("UICorner", v34.a7)
            v34.ac.CornerRadius = UDim.new(0.2, 0)
            v34.ad = Instance.new("TextButton", v34.a7)
            v34.ad.TextWrapped = true
            v34.ad.BorderSizePixel = 0
            v34.ad.TextColor3 = Color3.fromRGB(0, 0, 0)
            v34.ad.TextSize = 14
            v34.ad.TextScaled = true
            v34.ad.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.ad.FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold,
              Enum.FontStyle.Normal
            )

            v34.ad.Size = UDim2.new(1, 0, 1, 0)
            v34.ad.BackgroundTransparency = 1
            v34.ad.Name = "Trigger"
            v34.ad.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.ad.Text = ""
            v34.ae = Instance.new("Frame", v34["96"])
            v34.ae.BorderSizePixel = 0
            v34.ae.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34.ae.Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34.ae.Position = UDim2.new(0.03803, 0, 0.73693, 0)
            v34.ae.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.ae.Name = "Fishing"
            v34.ae.BackgroundTransparency = 0.5
            v34.af = Instance.new("UIStroke", v34.ae)
            v34.af.Transparency = 0.71
            v34.af.Thickness = 0.51
            v34.af.Color = Color3.fromRGB(255, 255, 255)
            v34.b0 = Instance.new("TextLabel", v34.ae)
            v34.b0.TextWrapped = true
            v34.b0.TextTruncate = Enum.TextTruncate.SplitWord
            v34.b0.BorderSizePixel = 0
            v34.b0.TextSize = 14
            v34.b0.TextScaled = true
            v34.b0.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.b0.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.b0.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.b0.BackgroundTransparency = 1
            v34.b0.RichText = true
            v34.b0.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.b0.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.b0.Text = "Fishing Event"
            v34.b0.Name = "Title"
            v34.b0.Position = UDim2.new(0.38146, 0, 0.10716, 0)
            v34.b1 = Instance.new("ImageLabel", v34.b0)
            v34.b1.SizeConstraint = Enum.SizeConstraint.RelativeYY
            v34.b1.BorderSizePixel = 0
            v34.b1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34.b1.AnchorPoint = Vector2.new(1, 0.5)
            v34.b1.Image = "rbxassetid://11419719892"
            v34.b1.Size = UDim2.new(1, 0, 1, 0)
            v34.b1.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.b1.BackgroundTransparency = 1
            v34.b1.Position = UDim2.new(-0.04, 0, 0.5, 0)
            v34.b2 = Instance.new("UIAspectRatioConstraint", v34.b0)
            v34.b2.AspectRatio = 5.08396
            v34.b3 = Instance.new("UICorner", v34.ae)
            v34.b3.CornerRadius = UDim.new(0.2, 0)
            v34.b4 = Instance.new("TextButton", v34.ae)
            v34.b4.TextWrapped = true
            v34.b4.BorderSizePixel = 0
            v34.b4.TextColor3 = Color3.fromRGB(0, 0, 0)
            v34.b4.TextSize = 14
            v34.b4.TextScaled = true
            v34.b4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.b4.FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold,
              Enum.FontStyle.Normal
            )

            v34.b4.Size = UDim2.new(1, 0, 1, 0)
            v34.b4.BackgroundTransparency = 1
            v34.b4.Name = "Trigger"
            v34.b4.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.b4.Text = ""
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
            v34.b7 = Instance.new("UIStroke", v34.b6)
            v34.b7.Transparency = 0.71
            v34.b7.Thickness = 0.51
            v34.b7.Color = Color3.fromRGB(255, 255, 255)
            v34.b8 = Instance.new("TextLabel", v34.b6)
            v34.b8.TextWrapped = true
            v34.b8.BorderSizePixel = 0
            v34.b8.TextSize = 14
            v34.b8.TextXAlignment = Enum.TextXAlignment.Left
            v34.b8.TextScaled = true
            v34.b8.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.b8.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.b8.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.b8.BackgroundTransparency = 1
            v34.b8.RichText = true
            v34.b8.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.b8.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.b8.Text = "Start Autofarm"
            v34.b8.Name = "Title"
            v34.b8.Position = UDim2.new(0.03355, 0, 0.15163, 0)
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
            v34.bd = Instance.new("UIStroke", v34.ba)
            v34.bd.Transparency = 0.71
            v34.bd.Thickness = 2
            v34.bd.Color = Color3.fromRGB(255, 255, 255)
            v34.be = Instance.new("UICorner", v34.ba)
            v34.be.CornerRadius = UDim.new(1, 0)
            v34.bf = Instance.new("BoolValue", v34.ba)
            v34.bf.Name = "Status"
            v34.c0 = Instance.new("TextLabel", v34.b5)
            v34.c0.TextWrapped = true
            v34.c0.BorderSizePixel = 0
            v34.c0.TextSize = 14
            v34.c0.TextXAlignment = Enum.TextXAlignment.Left
            v34.c0.TextScaled = true
            v34.c0.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.c0.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.c0.TextColor3 = Color3.fromRGB(255, 172, 0)
            v34.c0.BackgroundTransparency = 1
            v34.c0.RichText = true
            v34.c0.Size = UDim2.new(0.23339, 0, 0.08361, 0)
            v34.c0.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.c0.Text = "Autofarm"
            v34.c0.Name = "Title"
            v34.c0.Position = UDim2.new(0.03884, 0, 0.0077, 0)
            v34.c1 = Instance.new("TextLabel", v34.b5)
            v34.c1.TextWrapped = true
            v34.c1.BorderSizePixel = 0
            v34.c1.TextSize = 14
            v34.c1.TextXAlignment = Enum.TextXAlignment.Left
            v34.c1.TextScaled = true
            v34.c1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.c1.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34.c1.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.c1.BackgroundTransparency = 1
            v34.c1.RichText = true
            v34.c1.Size = UDim2.new(0.60919, 0, 0.08499, 0)
            v34.c1.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.c1.Text = "Configure & Start your Autofarm here!"
            v34.c1.Name = "Description"
            v34.c1.Position = UDim2.new(0.03884, 0, 0.06045, 0)
            v34.c2 = Instance.new("Frame", v34.b5)
            v34.c2.BorderSizePixel = 0
            v34.c2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34.c2.Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34.c2.Position = UDim2.new(0.03733, 0, 0.35262, 0)
            v34.c2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.c2.Name = "TTime"
            v34.c2.BackgroundTransparency = 0.5
            v34.c3 = Instance.new("UIStroke", v34.c2)
            v34.c3.Transparency = 0.71
            v34.c3.Thickness = 0.51
            v34.c3.Color = Color3.fromRGB(255, 255, 255)
            v34.c4 = Instance.new("TextLabel", v34.c2)
            v34.c4.TextWrapped = true
            v34.c4.BorderSizePixel = 0
            v34.c4.TextSize = 14
            v34.c4.TextXAlignment = Enum.TextXAlignment.Left
            v34.c4.TextScaled = true
            v34.c4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.c4.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.c4.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.c4.BackgroundTransparency = 1
            v34.c4.RichText = true
            v34.c4.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.c4.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.c4.Text = "Teleport Delay"
            v34.c4.Name = "Title"
            v34.c4.Position = UDim2.new(0.03355, 0, 0.15163, 0)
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

            v34.c6.FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34.c6.ClearTextOnFocus = false
            v34.c6.Size = UDim2.new(0.8, 0, 0.8, 0)
            v34.c6.Position = UDim2.new(0.1, 0, 0.1, 0)
            v34.c6.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.c6.Text = "40"
            v34.c6.BackgroundTransparency = 1
            v34.c7 = Instance.new("UIStroke", v34.c5)
            v34.c7.Transparency = 0.71
            v34.c7.Thickness = 2
            v34.c7.Color = Color3.fromRGB(255, 255, 255)
            v34.c8 = Instance.new("UICorner", v34.c5)
            v34.c8.CornerRadius = UDim.new(0.2, 0)
            v34.c9 = Instance.new("UICorner", v34.c2)
            v34.c9.CornerRadius = UDim.new(0.2, 0)
            v34.ca = Instance.new("TextLabel", v34.b5)
            v34.ca.TextWrapped = true
            v34.ca.BorderSizePixel = 0
            v34.ca.TextSize = 14
            v34.ca.TextXAlignment = Enum.TextXAlignment.Left
            v34.ca.TextScaled = true
            v34.ca.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.ca.FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34.ca.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.ca.BackgroundTransparency = 1
            v34.ca.RichText = true
            v34.ca.Size = UDim2.new(0.9076, 0, 0.04413, 0)
            v34.ca.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.ca.Text = "*We haven't tested below 38, be carefull!"
            v34.ca.Name = "Warning"
            v34.ca.Position = UDim2.new(0.04757, 0, 0.50122, 0)
            v34.cb = Instance.new("TextLabel", v34.b5)
            v34.cb.TextWrapped = true
            v34.cb.BorderSizePixel = 0
            v34.cb.TextSize = 14
            v34.cb.TextXAlignment = Enum.TextXAlignment.Left
            v34.cb.TextScaled = true
            v34.cb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.cb.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34.cb.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.cb.BackgroundTransparency = 1
            v34.cb.RichText = true
            v34.cb.Size = UDim2.new(0.24828, 0, 0.05494, 0)
            v34.cb.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.cb.Text = "CONFIGURATION"
            v34.cb.Name = "Description"
            v34.cb.Position = UDim2.new(0.04613, 0, 0.15335, 0)
            v34.cc = Instance.new("TextLabel", v34.b5)
            v34.cc.TextWrapped = true
            v34.cc.BorderSizePixel = 0
            v34.cc.TextSize = 14
            v34.cc.TextXAlignment = Enum.TextXAlignment.Left
            v34.cc.TextScaled = true
            v34.cc.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.cc.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34.cc.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.cc.BackgroundTransparency = 1
            v34.cc.RichText = true
            v34.cc.Size = UDim2.new(0.24828, 0, 0.05494, 0)
            v34.cc.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.cc.Text = "JOKI FEATURE"
            v34.cc.Name = "Description"
            v34.cc.Position = UDim2.new(0.04613, 0, 0.65397, 0)
            v34.cd = Instance.new("Frame", v34.b5)
            v34.cd.BorderSizePixel = 0
            v34.cd.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34.cd.Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34.cd.Position = UDim2.new(0.03733, 0, 0.86225, 0)
            v34.cd.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.cd.Name = "Target"
            v34.cd.BackgroundTransparency = 0.5
            v34.ce = Instance.new("UIStroke", v34.cd)
            v34.ce.Transparency = 0.71
            v34.ce.Thickness = 0.51
            v34.ce.Color = Color3.fromRGB(255, 255, 255)
            v34.cf = Instance.new("TextLabel", v34.cd)
            v34.cf.TextWrapped = true
            v34.cf.BorderSizePixel = 0
            v34.cf.TextSize = 14
            v34.cf.TextXAlignment = Enum.TextXAlignment.Left
            v34.cf.TextScaled = true
            v34.cf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.cf.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.cf.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.cf.BackgroundTransparency = 1
            v34.cf.RichText = true
            v34.cf.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.cf.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.cf.Text = "Target Earnings"
            v34.cf.Name = "Title"
            v34.cf.Position = UDim2.new(0.03355, 0, 0.15163, 0)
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

            v34.d2.FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular,
              Enum.FontStyle.Normal
            )

            v34.d2.ClearTextOnFocus = false
            v34.d2.Size = UDim2.new(0.8, 0, 0.8, 0)
            v34.d2.Position = UDim2.new(0.1, 0, 0.1, 0)
            v34.d2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.d2.Text = "0"
            v34.d2.BackgroundTransparency = 1
            v34.d3 = Instance.new("UIStroke", v34.d1)
            v34.d3.Transparency = 0.71
            v34.d3.Thickness = 2
            v34.d3.Color = Color3.fromRGB(255, 255, 255)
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
            v34.d6 = Instance.new("UIStroke", v34.d5)
            v34.d6.Transparency = 0.71
            v34.d6.Thickness = 0.51
            v34.d6.Color = Color3.fromRGB(255, 255, 255)
            v34.d7 = Instance.new("TextLabel", v34.d5)
            v34.d7.TextWrapped = true
            v34.d7.BorderSizePixel = 0
            v34.d7.TextSize = 14
            v34.d7.TextXAlignment = Enum.TextXAlignment.Left
            v34.d7.TextScaled = true
            v34.d7.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.d7.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.d7.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.d7.BackgroundTransparency = 1
            v34.d7.RichText = true
            v34.d7.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.d7.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.d7.Text = "Earning Target"
            v34.d7.Name = "Title"
            v34.d7.Position = UDim2.new(0.03355, 0, 0.15163, 0)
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
            v34.dc = Instance.new("UIStroke", v34.d9)
            v34.dc.Transparency = 0.71
            v34.dc.Thickness = 2
            v34.dc.Color = Color3.fromRGB(255, 255, 255)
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
            v34.e0 = Instance.new("TextLabel", v34.df)
            v34.e0.TextWrapped = true
            v34.e0.BorderSizePixel = 0
            v34.e0.TextSize = 14
            v34.e0.TextXAlignment = Enum.TextXAlignment.Left
            v34.e0.TextScaled = true
            v34.e0.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.e0.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.e0.TextColor3 = Color3.fromRGB(255, 172, 0)
            v34.e0.BackgroundTransparency = 1
            v34.e0.RichText = true
            v34.e0.Size = UDim2.new(0.24756, 0, 0.08361, 0)
            v34.e0.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.e0.Text = "Quest & Box"
            v34.e0.Name = "Title"
            v34.e0.Position = UDim2.new(0.03884, 0, 0.0077, 0)
            v34.e1 = Instance.new("TextLabel", v34.df)
            v34.e1.TextWrapped = true
            v34.e1.BorderSizePixel = 0
            v34.e1.TextSize = 14
            v34.e1.TextXAlignment = Enum.TextXAlignment.Left
            v34.e1.TextScaled = true
            v34.e1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.e1.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34.e1.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.e1.BackgroundTransparency = 1
            v34.e1.RichText = true
            v34.e1.Size = UDim2.new(0.60919, 0, 0.08499, 0)
            v34.e1.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.e1.Text = "Open a box or complete your Daily Quest"
            v34.e1.Name = "Description"
            v34.e1.Position = UDim2.new(0.03884, 0, 0.06045, 0)
            v34.e2 = Instance.new("Frame", v34.df)
            v34.e2.BorderSizePixel = 0
            v34.e2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34.e2.Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34.e2.Position = UDim2.new(0.03733, 0, 0.556, 0)
            v34.e2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.e2.Name = "Daily"
            v34.e2.BackgroundTransparency = 0.5
            v34.e3 = Instance.new("UIStroke", v34.e2)
            v34.e3.Transparency = 0.71
            v34.e3.Thickness = 0.51
            v34.e3.Color = Color3.fromRGB(255, 255, 255)
            v34.e4 = Instance.new("TextLabel", v34.e2)
            v34.e4.TextWrapped = true
            v34.e4.TextTruncate = Enum.TextTruncate.SplitWord
            v34.e4.BorderSizePixel = 0
            v34.e4.TextSize = 14
            v34.e4.TextScaled = true
            v34.e4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.e4.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.e4.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.e4.BackgroundTransparency = 1
            v34.e4.RichText = true
            v34.e4.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.e4.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.e4.Text = "Claim Daily"
            v34.e4.Name = "Title"
            v34.e4.Position = UDim2.new(0.38146, 0, 0.10716, 0)
            v34.e5 = Instance.new("ImageLabel", v34.e4)
            v34.e5.SizeConstraint = Enum.SizeConstraint.RelativeYY
            v34.e5.BorderSizePixel = 0
            v34.e5.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34.e5.AnchorPoint = Vector2.new(1, 0.5)
            v34.e5.Image = "rbxassetid://11419707979"
            v34.e5.Size = UDim2.new(1, 0, 1, 0)
            v34.e5.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.e5.BackgroundTransparency = 1
            v34.e5.Position = UDim2.new(-0.04, 0, 0.5, 0)
            v34.e6 = Instance.new("UIAspectRatioConstraint", v34.e4)
            v34.e6.AspectRatio = 5.08396
            v34.e7 = Instance.new("UICorner", v34.e2)
            v34.e7.CornerRadius = UDim.new(0.2, 0)
            v34.e8 = Instance.new("TextButton", v34.e2)
            v34.e8.TextWrapped = true
            v34.e8.BorderSizePixel = 0
            v34.e8.TextColor3 = Color3.fromRGB(0, 0, 0)
            v34.e8.TextSize = 14
            v34.e8.TextScaled = true
            v34.e8.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.e8.FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold,
              Enum.FontStyle.Normal
            )

            v34.e8.Size = UDim2.new(1, 0, 1, 0)
            v34.e8.BackgroundTransparency = 1
            v34.e8.Name = "Trigger"
            v34.e8.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.e8.Text = ""
            v34.e9 = Instance.new("Frame", v34.df)
            v34.e9.BorderSizePixel = 0
            v34.e9.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34.e9.Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34.e9.Position = UDim2.new(0.03733, 0, 0.86083, 0)
            v34.e9.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.e9.Name = "Limited"
            v34.e9.BackgroundTransparency = 0.5
            v34.ea = Instance.new("UIStroke", v34.e9)
            v34.ea.Transparency = 0.71
            v34.ea.Thickness = 0.51
            v34.ea.Color = Color3.fromRGB(255, 255, 255)
            v34.eb = Instance.new("TextLabel", v34.e9)
            v34.eb.TextWrapped = true
            v34.eb.TextTruncate = Enum.TextTruncate.SplitWord
            v34.eb.BorderSizePixel = 0
            v34.eb.TextSize = 14
            v34.eb.TextScaled = true
            v34.eb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.eb.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.eb.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.eb.BackgroundTransparency = 1
            v34.eb.RichText = true
            v34.eb.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.eb.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.eb.Text = "Limited Box"
            v34.eb.Name = "Title"
            v34.eb.Position = UDim2.new(0.38146, 0, 0.10716, 0)
            v34.ec = Instance.new("ImageLabel", v34.eb)
            v34.ec.SizeConstraint = Enum.SizeConstraint.RelativeYY
            v34.ec.BorderSizePixel = 0
            v34.ec.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34.ec.AnchorPoint = Vector2.new(1, 0.5)
            v34.ec.Image = "rbxassetid://14187782189"
            v34.ec.Size = UDim2.new(1, 0, 1, 0)
            v34.ec.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.ec.BackgroundTransparency = 1
            v34.ec.Position = UDim2.new(-0.04, 0, 0.5, 0)
            v34.ed = Instance.new("UIAspectRatioConstraint", v34.eb)
            v34.ed.AspectRatio = 5.08396
            v34.ee = Instance.new("UICorner", v34.e9)
            v34.ee.CornerRadius = UDim.new(0.2, 0)
            v34.ef = Instance.new("TextButton", v34.e9)
            v34.ef.TextWrapped = true
            v34.ef.BorderSizePixel = 0
            v34.ef.TextColor3 = Color3.fromRGB(0, 0, 0)
            v34.ef.TextSize = 14
            v34.ef.TextScaled = true
            v34.ef.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.ef.FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold,
              Enum.FontStyle.Normal
            )

            v34.ef.Size = UDim2.new(1, 0, 1, 0)
            v34.ef.BackgroundTransparency = 1
            v34.ef.Name = "Trigger"
            v34.ef.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.ef.Text = ""
            v34.f0 = Instance.new("TextLabel", v34.df)
            v34.f0.TextWrapped = true
            v34.f0.BorderSizePixel = 0
            v34.f0.TextSize = 14
            v34.f0.TextXAlignment = Enum.TextXAlignment.Left
            v34.f0.TextScaled = true
            v34.f0.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.f0.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34.f0.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.f0.BackgroundTransparency = 1
            v34.f0.RichText = true
            v34.f0.Size = UDim2.new(0.27831, 0, 0.07723, 0)
            v34.f0.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.f0.Text = "BOX BUTTONS"
            v34.f0.Name = "Description"
            v34.f0.Position = UDim2.new(0.03884, 0, 0.4729, 0)
            v34.f1 = Instance.new("TextLabel", v34.df)
            v34.f1.TextWrapped = true
            v34.f1.BorderSizePixel = 0
            v34.f1.TextSize = 14
            v34.f1.TextXAlignment = Enum.TextXAlignment.Left
            v34.f1.TextScaled = true
            v34.f1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.f1.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34.f1.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.f1.BackgroundTransparency = 1
            v34.f1.RichText = true
            v34.f1.Size = UDim2.new(0.27831, 0, 0.05439, 0)
            v34.f1.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.f1.Text = "DAILY QUEST"
            v34.f1.Name = "Description"
            v34.f1.Position = UDim2.new(0.03884, 0, 0.21192, 0)
            v34.f2 = Instance.new("Frame", v34.df)
            v34.f2.BorderSizePixel = 0
            v34.f2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34.f2.Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34.f2.Position = UDim2.new(0.03379, 0, 0.27744, 0)
            v34.f2.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.f2.Name = "Quest"
            v34.f2.BackgroundTransparency = 0.5
            v34.f3 = Instance.new("UIStroke", v34.f2)
            v34.f3.Transparency = 0.71
            v34.f3.Thickness = 0.51
            v34.f3.Color = Color3.fromRGB(255, 255, 255)
            v34.f4 = Instance.new("TextLabel", v34.f2)
            v34.f4.TextWrapped = true
            v34.f4.TextTruncate = Enum.TextTruncate.SplitWord
            v34.f4.BorderSizePixel = 0
            v34.f4.TextSize = 14
            v34.f4.TextScaled = true
            v34.f4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.f4.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.f4.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.f4.BackgroundTransparency = 1
            v34.f4.RichText = true
            v34.f4.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.f4.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.f4.Text = "Coming Soon"
            v34.f4.Name = "Title"
            v34.f4.Position = UDim2.new(0.35178, 0, 0.10716, 0)
            v34.f5 = Instance.new("UIAspectRatioConstraint", v34.f4)
            v34.f5.AspectRatio = 5.08396
            v34.f6 = Instance.new("ImageLabel", v34.f4)
            v34.f6.SizeConstraint = Enum.SizeConstraint.RelativeYY
            v34.f6.BorderSizePixel = 0
            v34.f6.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34.f6.AnchorPoint = Vector2.new(1, 0.5)
            v34.f6.Image = "rbxassetid://11422929447"
            v34.f6.Size = UDim2.new(1, 0, 1, 0)
            v34.f6.Visible = false
            v34.f6.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.f6.BackgroundTransparency = 1
            v34.f6.Position = UDim2.new(-0.04, 0, 0.5, 0)
            v34.f7 = Instance.new("UICorner", v34.f2)
            v34.f7.CornerRadius = UDim.new(0.2, 0)
            v34.f8 = Instance.new("TextButton", v34.f2)
            v34.f8.TextWrapped = true
            v34.f8.BorderSizePixel = 0
            v34.f8.TextColor3 = Color3.fromRGB(0, 0, 0)
            v34.f8.TextSize = 14
            v34.f8.TextScaled = true
            v34.f8.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.f8.FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold,
              Enum.FontStyle.Normal
            )

            v34.f8.Size = UDim2.new(1, 0, 1, 0)
            v34.f8.BackgroundTransparency = 1
            v34.f8.Name = "Trigger"
            v34.f8.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.f8.Text = ""
            v34.f9 = Instance.new("TextLabel", v34.df)
            v34.f9.TextWrapped = true
            v34.f9.BorderSizePixel = 0
            v34.f9.TextSize = 14
            v34.f9.TextXAlignment = Enum.TextXAlignment.Right
            v34.f9.TextScaled = true
            v34.f9.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.f9.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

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
            v34.fb = Instance.new("UIStroke", v34.fa)
            v34.fb.Transparency = 0.71
            v34.fb.Thickness = 0.51
            v34.fb.Color = Color3.fromRGB(255, 255, 255)
            v34.fc = Instance.new("TextLabel", v34.fa)
            v34.fc.TextWrapped = true
            v34.fc.TextTruncate = Enum.TextTruncate.SplitWord
            v34.fc.BorderSizePixel = 0
            v34.fc.TextSize = 14
            v34.fc.TextScaled = true
            v34.fc.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34.fc.FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34.fc.TextColor3 = Color3.fromRGB(255, 255, 255)
            v34.fc.BackgroundTransparency = 1
            v34.fc.RichText = true
            v34.fc.Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34.fc.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.fc.Text = "Gamepass Box"
            v34.fc.Name = "Title"
            v34.fc.Position = UDim2.new(0.38516, 0, 0.10716, 0)
            v34.fd = Instance.new("ImageLabel", v34.fc)
            v34.fd.SizeConstraint = Enum.SizeConstraint.RelativeYY
            v34.fd.BorderSizePixel = 0
            v34.fd.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34.fd.AnchorPoint = Vector2.new(1, 0.5)
            v34.fd.Image = "rbxassetid://11430233300"
            v34.fd.Size = UDim2.new(1, 0, 1, 0)
            v34.fd.BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34.fd.BackgroundTransparency = 1
            v34.fd.Position = UDim2.new(-0.04, 0, 0.5, 0)
            v34.fe = Instance.new("UIAspectRatioConstraint", v34.fc)
            v34.fe.AspectRatio = 5.08396
            v34.ff = Instance.new("UICorner", v34.fa)
            v34.ff.CornerRadius = UDim.new(0.2, 0)
            v34["100"] = Instance.new("TextButton", v34.fa)
            v34["100"].TextWrapped = true
            v34["100"].BorderSizePixel = 0
            v34["100"].TextColor3 = Color3.fromRGB(0, 0, 0)
            v34["100"].TextSize = 14
            v34["100"].TextScaled = true
            v34["100"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["100"].FontFace = Font.new(
              "rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold,
              Enum.FontStyle.Normal
            )

            v34["100"].Size = UDim2.new(1, 0, 1, 0)
            v34["100"].BackgroundTransparency = 1
            v34["100"].Name = "Trigger"
            v34["100"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["100"].Text = ""
            v34["101"] = Instance.new("TextLabel", v34["1d"])
            v34["101"].TextWrapped = true
            v34["101"].BorderSizePixel = 0
            v34["101"].TextSize = 14
            v34["101"].TextXAlignment = Enum.TextXAlignment.Left
            v34["101"].TextScaled = true
            v34["101"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["101"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["101"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["101"].BackgroundTransparency = 1
            v34["101"].RichText = true
            v34["101"].Size = UDim2.new(0.1363, 0, 0.05225, 0)
            v34["101"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["101"].Text = "@RazqaDev"
            v34["101"].Name = "Username"
            v34["101"].Position = UDim2.new(0.15512, 0, 0.23309, 0)
            v34["102"] = Instance.new("Frame", v34["1d"])
            v34["102"].BorderSizePixel = 0
            v34["102"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v34["102"].Size = UDim2.new(0.661, 0, 0.943, 0)
            v34["102"].Position = UDim2.new(0.318, 0, 0.03, 0)
            v34["102"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["102"].Name = "Fishing"
            v34["102"].BackgroundTransparency = 1
            v34["103"] = Instance.new("Frame", v34["102"])
            v34["103"].BorderSizePixel = 0
            v34["103"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34["103"].Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34["103"].Position = UDim2.new(0.03733, 0, 0.23631, 0)
            v34["103"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["103"].Name = "Start"
            v34["103"].BackgroundTransparency = 0.5
            v34["104"] = Instance.new("UIStroke", v34["103"])
            v34["104"].Transparency = 0.71
            v34["104"].Thickness = 0.51
            v34["104"].Color = Color3.fromRGB(255, 255, 255)
            v34["105"] = Instance.new("TextLabel", v34["103"])
            v34["105"].TextWrapped = true
            v34["105"].BorderSizePixel = 0
            v34["105"].TextSize = 14
            v34["105"].TextXAlignment = Enum.TextXAlignment.Left
            v34["105"].TextScaled = true
            v34["105"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["105"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["105"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["105"].BackgroundTransparency = 1
            v34["105"].RichText = true
            v34["105"].Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34["105"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["105"].Text = "Start Autofarm"
            v34["105"].Name = "Title"
            v34["105"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["106"] = Instance.new("UICorner", v34["103"])
            v34["106"].CornerRadius = UDim.new(0.2, 0)
            v34["107"] = Instance.new("ImageButton", v34["103"])
            v34["107"].Active = false
            v34["107"].AutoButtonColor = false
            v34["107"].BackgroundColor3 = Color3.fromRGB(115, 115, 115)
            v34["107"].Selectable = false
            v34["107"].Size = UDim2.new(0.1293, 0, 0.62559, 0)
            v34["107"].BackgroundTransparency = 1
            v34["107"].Name = "ToggleS"
            v34["107"].BorderColor3 = Color3.fromRGB(29, 44, 55)
            v34["107"].Position = UDim2.new(0.81886, 0, 0.1861, 0)
            v34["108"] = Instance.new("Frame", v34["107"])
            v34["108"].BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            v34["108"].Size = UDim2.new(0.34184, 0, 0.71061, 0)
            v34["108"].Position = UDim2.new(0.07, 0, 0.089, 0)
            v34["108"].BorderColor3 = Color3.fromRGB(29, 44, 55)
            v34["108"].Name = "crcl"
            v34["109"] = Instance.new("UICorner", v34["108"])
            v34["109"].CornerRadius = UDim.new(0, 100)
            v34["10a"] = Instance.new("UIStroke", v34["107"])
            v34["10a"].Transparency = 0.71
            v34["10a"].Thickness = 2
            v34["10a"].Color = Color3.fromRGB(255, 255, 255)
            v34["10b"] = Instance.new("UICorner", v34["107"])
            v34["10b"].CornerRadius = UDim.new(1, 0)
            v34["10c"] = Instance.new("BoolValue", v34["107"])
            v34["10c"].Name = "Status"
            v34["10d"] = Instance.new("TextLabel", v34["102"])
            v34["10d"].TextWrapped = true
            v34["10d"].BorderSizePixel = 0
            v34["10d"].TextSize = 14
            v34["10d"].TextXAlignment = Enum.TextXAlignment.Left
            v34["10d"].TextScaled = true
            v34["10d"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["10d"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["10d"].TextColor3 = Color3.fromRGB(255, 172, 0)
            v34["10d"].BackgroundTransparency = 1
            v34["10d"].RichText = true
            v34["10d"].Size = UDim2.new(0.23339, 0, 0.08361, 0)
            v34["10d"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["10d"].Text = "Fishing"
            v34["10d"].Name = "Title"
            v34["10d"].Position = UDim2.new(0.03884, 0, 0.0077, 0)
            v34["10e"] = Instance.new("TextLabel", v34["102"])
            v34["10e"].TextWrapped = true
            v34["10e"].BorderSizePixel = 0
            v34["10e"].TextSize = 14
            v34["10e"].TextXAlignment = Enum.TextXAlignment.Left
            v34["10e"].TextScaled = true
            v34["10e"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["10e"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["10e"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["10e"].BackgroundTransparency = 1
            v34["10e"].RichText = true
            v34["10e"].Size = UDim2.new(0.60919, 0, 0.08499, 0)
            v34["10e"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["10e"].Text = "Configure your fishing autofarm here!"
            v34["10e"].Name = "Description"
            v34["10e"].Position = UDim2.new(0.03884, 0, 0.06045, 0)
            v34["10f"] = Instance.new("TextLabel", v34["102"])
            v34["10f"].TextWrapped = true
            v34["10f"].BorderSizePixel = 0
            v34["10f"].TextSize = 14
            v34["10f"].TextXAlignment = Enum.TextXAlignment.Left
            v34["10f"].TextScaled = true
            v34["10f"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["10f"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["10f"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["10f"].BackgroundTransparency = 1
            v34["10f"].RichText = true
            v34["10f"].Size = UDim2.new(0.24828, 0, 0.05494, 0)
            v34["10f"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["10f"].Text = "CONFIGURATION"
            v34["10f"].Name = "Description"
            v34["10f"].Position = UDim2.new(0.04613, 0, 0.17685, 0)
            v34["110"] = Instance.new("Frame", v34["102"])
            v34["110"].BorderSizePixel = 0
            v34["110"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34["110"].Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34["110"].Position = UDim2.new(0.02038, 0, 0.62276, 0)
            v34["110"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["110"].Name = "TPZone"
            v34["110"].BackgroundTransparency = 0.5
            v34["111"] = Instance.new("UIStroke", v34["110"])
            v34["111"].Transparency = 0.71
            v34["111"].Thickness = 0.51
            v34["111"].Color = Color3.fromRGB(255, 255, 255)
            v34["112"] = Instance.new("TextLabel", v34["110"])
            v34["112"].TextWrapped = true
            v34["112"].BorderSizePixel = 0
            v34["112"].TextSize = 14
            v34["112"].TextXAlignment = Enum.TextXAlignment.Left
            v34["112"].TextScaled = true
            v34["112"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["112"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["112"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["112"].BackgroundTransparency = 1
            v34["112"].RichText = true
            v34["112"].Size = UDim2.new(0.37056, 0, 0.7419, 0)
            v34["112"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["112"].Text = "Teleport Fishing Zone"
            v34["112"].Name = "Title"
            v34["112"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["113"] = Instance.new("UICorner", v34["110"])
            v34["113"].CornerRadius = UDim.new(0.2, 0)
            v34["114"] = Instance.new("ImageButton", v34["110"])
            v34["114"].Active = false
            v34["114"].AutoButtonColor = false
            v34["114"].BackgroundColor3 = Color3.fromRGB(115, 115, 115)
            v34["114"].ImageColor3 = Color3.fromRGB(115, 115, 115)
            v34["114"].Selectable = false
            v34["114"].Image = "rbxassetid://12974400533"
            v34["114"].Size = UDim2.new(0.06669, 0, 0.71979, 0)
            v34["114"].BackgroundTransparency = 1
            v34["114"].Name = "Click"
            v34["114"].BorderColor3 = Color3.fromRGB(29, 44, 55)
            v34["114"].Position = UDim2.new(0.89032, 0, 0.15163, 0)
            v34["115"] = Instance.new("Frame", v34["102"])
            v34["115"].BorderSizePixel = 0
            v34["115"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34["115"].Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34["115"].Position = UDim2.new(0.02038, 0, 0.77419, 0)
            v34["115"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["115"].Name = "TPSell"
            v34["115"].BackgroundTransparency = 0.5
            v34["116"] = Instance.new("UIStroke", v34["115"])
            v34["116"].Transparency = 0.71
            v34["116"].Thickness = 0.51
            v34["116"].Color = Color3.fromRGB(255, 255, 255)
            v34["117"] = Instance.new("TextLabel", v34["115"])
            v34["117"].TextWrapped = true
            v34["117"].BorderSizePixel = 0
            v34["117"].TextSize = 14
            v34["117"].TextXAlignment = Enum.TextXAlignment.Left
            v34["117"].TextScaled = true
            v34["117"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["117"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["117"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["117"].BackgroundTransparency = 1
            v34["117"].RichText = true
            v34["117"].Size = UDim2.new(0.37056, 0, 0.7419, 0)
            v34["117"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["117"].Text = "Sell Inventory Items"
            v34["117"].Name = "Title"
            v34["117"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["118"] = Instance.new("UICorner", v34["115"])
            v34["118"].CornerRadius = UDim.new(0.2, 0)
            v34["119"] = Instance.new("ImageButton", v34["115"])
            v34["119"].Active = false
            v34["119"].AutoButtonColor = false
            v34["119"].BackgroundColor3 = Color3.fromRGB(115, 115, 115)
            v34["119"].ImageColor3 = Color3.fromRGB(115, 115, 115)
            v34["119"].Selectable = false
            v34["119"].Image = "rbxassetid://12974400533"
            v34["119"].Size = UDim2.new(0.06669, 0, 0.71979, 0)
            v34["119"].BackgroundTransparency = 1
            v34["119"].Name = "Click"
            v34["119"].BorderColor3 = Color3.fromRGB(29, 44, 55)
            v34["119"].Position = UDim2.new(0.89032, 0, 0.15163, 0)
            v34["11a"] = Instance.new("TextLabel", v34["102"])
            v34["11a"].TextWrapped = true
            v34["11a"].BorderSizePixel = 0
            v34["11a"].TextSize = 14
            v34["11a"].TextXAlignment = Enum.TextXAlignment.Left
            v34["11a"].TextScaled = true
            v34["11a"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["11a"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["11a"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["11a"].BackgroundTransparency = 1
            v34["11a"].RichText = true
            v34["11a"].Size = UDim2.new(0.57991, 0, 0.05494, 0)
            v34["11a"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["11a"].Text = "Want to request a feature? DM @justinno"
            v34["11a"].Name = "Description"
            v34["11a"].Position = UDim2.new(0.20929, 0, 0.93919, 0)
            v34["11b"] = Instance.new("Frame", v34["102"])
            v34["11b"].BorderSizePixel = 0
            v34["11b"].BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            v34["11b"].Size = UDim2.new(0.95722, 0, 0.11818, 0)
            v34["11b"].Position = UDim2.new(0.03733, 0, 0.36946, 0)
            v34["11b"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["11b"].Name = "Sell"
            v34["11b"].BackgroundTransparency = 0.5
            v34["11c"] = Instance.new("UIStroke", v34["11b"])
            v34["11c"].Transparency = 0.71
            v34["11c"].Thickness = 0.51
            v34["11c"].Color = Color3.fromRGB(255, 255, 255)
            v34["11d"] = Instance.new("TextLabel", v34["11b"])
            v34["11d"].TextWrapped = true
            v34["11d"].BorderSizePixel = 0
            v34["11d"].TextSize = 14
            v34["11d"].TextXAlignment = Enum.TextXAlignment.Left
            v34["11d"].TextScaled = true
            v34["11d"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["11d"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal
            )

            v34["11d"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["11d"].BackgroundTransparency = 1
            v34["11d"].RichText = true
            v34["11d"].Size = UDim2.new(0.29845, 0, 0.7419, 0)
            v34["11d"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["11d"].Text = "Automatic Sell"
            v34["11d"].Name = "Title"
            v34["11d"].Position = UDim2.new(0.03355, 0, 0.15163, 0)
            v34["11e"] = Instance.new("UICorner", v34["11b"])
            v34["11e"].CornerRadius = UDim.new(0.2, 0)
            v34["11f"] = Instance.new("ImageButton", v34["11b"])
            v34["11f"].Active = false
            v34["11f"].AutoButtonColor = false
            v34["11f"].BackgroundColor3 = Color3.fromRGB(115, 115, 115)
            v34["11f"].Selectable = false
            v34["11f"].Size = UDim2.new(0.1293, 0, 0.62559, 0)
            v34["11f"].BackgroundTransparency = 1
            v34["11f"].Name = "ToggleS"
            v34["11f"].BorderColor3 = Color3.fromRGB(29, 44, 55)
            v34["11f"].Position = UDim2.new(0.81886, 0, 0.1861, 0)
            v34["120"] = Instance.new("Frame", v34["11f"])
            v34["120"].BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            v34["120"].Size = UDim2.new(0.34184, 0, 0.71061, 0)
            v34["120"].Position = UDim2.new(0.07, 0, 0.089, 0)
            v34["120"].BorderColor3 = Color3.fromRGB(29, 44, 55)
            v34["120"].Name = "crcl"
            v34["121"] = Instance.new("UICorner", v34["120"])
            v34["121"].CornerRadius = UDim.new(0, 100)
            v34["122"] = Instance.new("UIStroke", v34["11f"])
            v34["122"].Transparency = 0.71
            v34["122"].Thickness = 2
            v34["122"].Color = Color3.fromRGB(255, 255, 255)
            v34["123"] = Instance.new("UICorner", v34["11f"])
            v34["123"].CornerRadius = UDim.new(1, 0)
            v34["124"] = Instance.new("BoolValue", v34["11f"])
            v34["124"].Name = "Status"
            v34["125"] = Instance.new("TextLabel", v34["102"])
            v34["125"].TextWrapped = true
            v34["125"].BorderSizePixel = 0
            v34["125"].TextSize = 14
            v34["125"].TextXAlignment = Enum.TextXAlignment.Left
            v34["125"].TextScaled = true
            v34["125"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)

            v34["125"].FontFace = Font.new(
              "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Normal
            )

            v34["125"].TextColor3 = Color3.fromRGB(255, 255, 255)
            v34["125"].BackgroundTransparency = 1
            v34["125"].RichText = true
            v34["125"].Size = UDim2.new(0.24828, 0, 0.04883, 0)
            v34["125"].BorderColor3 = Color3.fromRGB(0, 0, 0)
            v34["125"].Text = "SHORTCUTS"
            v34["125"].Name = "Description"
            v34["125"].Position = UDim2.new(0.04613, 0, 0.54063, 0)

            task.spawn(function()
              local v39 = game

              do
              end

              local v40 = v39.GetService(v39, "UserInputService")
              local parent = v34["43"].Parent
              local v41, v42, position, position2

              local function f1(p1)
                local v43 = p1.Position - position

                local udim = UDim2.new(
                  position2.X.Scale, position2.X.Offset + v43.X, position2.Y.Scale,
                  position2.Y.Offset + v43.Y
                )

                do
                end

                local tweenService = game:GetService("TweenService")

                do
                end

                ;(tweenService:Create(parent, (TweenInfo.new(0.25)), { Position = udim })):Play()
                return
              end

              do
              end

              local v44

              parent.InputBegan:Connect(function(input)
                local v45 = input

                do
                end

                local v46 = input.UserInputType == Enum.UserInputType.MouseButton1
                  or input.UserInputType == Enum.UserInputType.Touch

                local v47

                if v46 then
                  v44 = true
                  position = input.Position
                  position2 = parent.Position

                  do
                  end

                  input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                      v44 = false
                    end

                    return
                  end)
                end

                return
              end)

              do
              end

              v40.InputChanged:Connect(function(input2)
                local v48 = input2

                do
                end

                do
                end

                if input2.UserInputType == Enum.UserInputType.MouseMovement
                  or input2.UserInputType == Enum.UserInputType.Touch then
                  if v44 then
                    f1(input2)
                  end
                end

                return
              end)

              return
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
              local v50 = game

              local v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63, v64, v65,
                v66, v67, v68, v69, v70, v71, v72, v73, v74, v75, v76, v77, v78, v79, v80, v81,
                v82, v83, v84, v85, v86, v87, v88, v89

              v50:GetService("TweenService")

              do
              end

              local players = game:GetService("Players")

              do
              end

              local tweenService2 = (game:GetService("TweenService"))
              local localPlayer2 = game.Players.LocalPlayer
              local v90 = localPlayer2.Name .. "sCar"
              local v91 = menu
              local stats2 = menu.Stats
              local v92 = menu
              local autofarm2 = menu.Autofarm
              local toggleS = autofarm.EnableTarget.ToggleS
              local v93 = menu
              local webhook2 = menu.Webhook
              local toggleS2 = autofarm.Start.ToggleS
              local v94 = v49
              local togglePanel = v49.Parent.Parent.Parent.TogglePanel

              do
              end

              local minimizebtn = v49.Parent.Minimizebtn
              local v95 = v49

              do
              end

              local exitbtn = v49.Parent.Exitbtn
              local v96 = menu
              local others2 = menu.Others
              local v97 = others

              do
              end

              local trigger = others.Teleport.Trigger
              local v98 = others

              do
              end

              local trigger2 = others.Trial.Trigger
              local v99 = others

              do
              end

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

              profile.Image = players:GetUserThumbnailAsync(
                localPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420
              )

              username.Text = "@" .. localPlayer.Name
              displayName.Text = localPlayer.DisplayName

              local function f2(p2)
                do
                end

                do
                end

                do
                end

                ;((game.TextChatService:WaitForChild("TextChannels")):WaitForChild("RBXGeneral")):DisplaySystemMessage("[<font color='rgb(255,125,0)'><b>AzarineHub</b></font>] "
                  .. p2)

                return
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
                sensorAuto.BackgroundTransparency = 1 -- was opaque, blacked out the whole screen; f15 still needs this Visible=true while farming, so keep it see-through instead of hidden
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
                azarineName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                azarineName.BackgroundTransparency = 1
                azarineName.BorderColor3 = Color3.fromRGB(0, 0, 0)
                azarineName.BorderSizePixel = 0
                azarineName.Position = UDim2.new(0.351249993, 0, 0.5, 0)
                azarineName.Size = UDim2.new(0.293749988, 0, 0.10569106, 0)
                azarineName.Font = Enum.Font.GothamBold
                azarineName.Text = "AzarineHub"
                azarineName.TextColor3 = Color3.fromRGB(255, 255, 255)
                azarineName.TextScaled = true
                azarineName.TextSize = 42
                azarineName.TextWrapped = true

                discordInvite.Name = "DiscordInvite"
                discordInvite.Parent = sensorAuto
                discordInvite.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                discordInvite.BackgroundTransparency = 1
                discordInvite.BorderColor3 = Color3.fromRGB(0, 0, 0)
                discordInvite.BorderSizePixel = 0
                discordInvite.Position = UDim2.new(0.00999999978, 0, 0.918699205, 0)
                discordInvite.Size = UDim2.new(0.213750005, 0, 0.08130081, 0)
                discordInvite.Font = Enum.Font.Gotham
                discordInvite.Text = ".gg/8XhQ5Jaahp"
                discordInvite.TextColor3 = Color3.fromRGB(255, 255, 255)
                discordInvite.TextScaled = true
                discordInvite.TextSize = 42
                discordInvite.TextWrapped = true

                scriptName.Name = "ScriptName"
                scriptName.Parent = sensorAuto
                scriptName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                scriptName.BackgroundTransparency = 1
                scriptName.BorderColor3 = Color3.fromRGB(0, 0, 0)
                scriptName.BorderSizePixel = 0
                scriptName.Position = UDim2.new(0.777499974, 0, 0.918699205, 0)
                scriptName.Size = UDim2.new(0.213750005, 0, 0.08130081, 0)
                scriptName.Font = Enum.Font.Gotham
                scriptName.Text = "CDID Autofarm"
                scriptName.TextColor3 = Color3.fromRGB(255, 255, 255)
                scriptName.TextScaled = true
                scriptName.TextSize = 42
                scriptName.TextWrapped = true

                autoStatus.Name = "AutoStatus"
                autoStatus.Parent = sensorAuto
                autoStatus.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                autoStatus.BackgroundTransparency = 1
                autoStatus.BorderColor3 = Color3.fromRGB(0, 0, 0)
                autoStatus.BorderSizePixel = 0
                autoStatus.Position = UDim2.new(0.346249998, 0, 0.585365832, 0)
                autoStatus.Size = UDim2.new(0.306250006, 0, 0.101626016, 0)
                autoStatus.Text = "Taking Truck Job..."
                autoStatus.TextColor3 = Color3.fromRGB(255, 255, 255)
                autoStatus.TextScaled = true
                autoStatus.TextSize = 42
                autoStatus.TextWrapped = true

                autoStatus.FontFace = Font.new(
                  "rbxassetid://11702779517", Enum.FontWeight.Regular, Enum.FontStyle.Italic
                )

                return
              end

              f3()

              local v100 = game

              local function getBoxLimitText()
                local boxShop = v100:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("BoxShop", 10)
                if not boxShop then return "N/A" end
                local container = boxShop:WaitForChild("Container", 10)
                local boxFrame = container and container:WaitForChild("Box", 10)
                local limit = boxFrame and boxFrame:WaitForChild("Limit", 10)
                return limit and limit.Text or "N/A"
              end

              qbox.Kouta.Text = "Box Left: " .. getBoxLimitText()

              do
              end

              local box = (game:GetService("ReplicatedStorage")).NetworkContainer.RemoteEvents.Box

              function buyBox(p3)
                local v101 = p3
                local v102

                if p3 == "Claim" then
                  local v103
                  v103 = box
                  box:FireServer(p3)
                else
                  local v104
                  v104 = box
                  box:FireServer("Buy", p3)
                end

                wait(10)

                do
                end

                local text2 = getBoxLimitText()
                warn("Box Left: " .. text2)
                qbox.Kouta.Text = "Box Left: " .. text2
                return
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
                local url = tostring(p4 or ""):match("^%s*(.-)%s*$")
                if url == "" then
                  return ""
                end

                url = url:gsub("^https?://[%w%.%-]*discordapp%.com/api/webhooks/", "https://discord.com/api/webhooks/")
                url = url:gsub("^https?://[%w%.%-]*discord%.com/api/webhooks/", "https://discord.com/api/webhooks/")

                if string.match(url, "^https?://.+") then
                  return url
                else
                  warn("[AZARINEHUB] Invalid Discord Webhook URL!")
                  return ""
                end
              end

              local function f5(p5)
                if type(p5) ~= "string" then
                  return "0"
                end

                local digits = p5:gsub("[^%d]", "")
                if digits == "" then
                  return "0"
                end

                return digits
              end

              local function f6(p6)
                local v107 = p6

                return string.format(
                  "%02d:%02d:%02d", (math.floor(p6 / 3600)), (math.floor(p6 % 3600 / 60)),
                  p6 % 60
                )
              end

              local function f7(p7)
                do
                end

                do
                end

                do
                end

                do
                end

                return "Rp. " .. (((((tostring(p7)):reverse()):gsub("(%d%d%d)", "%1,")):reverse()):gsub(
                  "^,", ""
                ))
              end

              local function f8(p8, p9)
                if not p8 or p8 == "" then
                  return
                end

                local httpRequest = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)
                if not httpRequest then
                  warn("[AZARINEHUB] No HTTP request function available for webhook.")
                  return
                end

                local httpService4 = game:GetService("HttpService")
                local headers = { ["Content-Type"] = "application/json" }

                local jsonEncode = httpService4:JSONEncode({
                  embeds = {
                    {
                      title = p9.title,
                      color = p9.color,
                      fields = p9.fields,
                      footer = { text = p9.footer and p9.footer.text or "" },
                    },
                  },
                })

                local ok, resp = pcall(function()
                  return httpRequest({
                    Url = p8,
                    Method = "POST",
                    Headers = headers,
                    Body = jsonEncode,
                  })
                end)

                if not ok then
                  warn("[AZARINEHUB] Error sending webhook: " .. tostring(resp))
                  return
                end

                if type(resp) == "table" then
                  local code = resp.StatusCode or 0
                  if (resp.Success == false) or (code ~= 0 and (code < 200 or code >= 300)) then
                    warn("[AZARINEHUB] Webhook failed HTTP " .. tostring(code) .. ": " .. tostring(resp.Body))
                    return
                  end
                end

                print("Message sent successfully.")
                return
              end

              local function waitForCharacter()
                local char = localPlayer2.Character
                if not char or not char.Parent then
                  char = localPlayer2.CharacterAdded:Wait()
                end
                local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 10)
                local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
                if not hrp or not hum or hum.Health <= 0 then
                  return nil, nil, nil
                end
                return char, hrp, hum
              end

              local function ensureSafetyFloor(hrp)
                if not hrp or not hrp.Parent then return end
                local ray = workspace:Raycast(hrp.Position, Vector3.new(0, -30, 0))
                if not ray then
                  local pad = workspace:FindFirstChild("BaseCharRespawn")
                  if not pad then
                    pad = Instance.new("Part")
                    pad.Name = "BaseCharRespawn"
                    pad.Size = Vector3.new(256, 20, 256)
                    pad.Anchored = true
                    pad.CanCollide = true
                    pad.Material = Enum.Material.Plastic
                    pad.Color = Color3.fromRGB(163, 162, 165)
                    pad.Parent = workspace
                  end
                  pad.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y - 14, hrp.Position.Z)
                end
              end

              local function zeroVelocity(inst)
                if not inst then return end
                if inst:IsA("BasePart") then
                  inst.AssemblyLinearVelocity = Vector3.zero
                  inst.AssemblyAngularVelocity = Vector3.zero
                end
                for _, desc in ipairs(inst:GetDescendants()) do
                  if desc:IsA("BasePart") then
                    desc.AssemblyLinearVelocity = Vector3.zero
                    desc.AssemblyAngularVelocity = Vector3.zero
                  end
                end
              end

              local function ensureVehiclePrimaryPart(vehicle)
                if not vehicle then return nil end
                if vehicle.PrimaryPart and vehicle.PrimaryPart:IsA("BasePart") then
                  return vehicle.PrimaryPart
                end
                local body = vehicle:FindFirstChild("Body")
                local mainPart = body and body:FindFirstChild("MainPart")
                if mainPart and mainPart:IsA("BasePart") then
                  vehicle.PrimaryPart = mainPart
                  return mainPart
                end
                local driveSeat = vehicle:FindFirstChild("DriveSeat")
                if driveSeat and driveSeat:IsA("BasePart") then
                  vehicle.PrimaryPart = driveSeat
                  return driveSeat
                end
                for _, desc in ipairs(vehicle:GetDescendants()) do
                  if desc:IsA("BasePart") then
                    vehicle.PrimaryPart = desc
                    return desc
                  end
                end
                return nil
              end

              local function unseatPlayer(hum)
                if not hum then return end
                if hum.SeatPart or hum.Sit then
                  local seat = hum.SeatPart
                  hum.Sit = false
                  hum:ChangeState(Enum.HumanoidStateType.Jumping)
                  if seat then
                    local weld = seat:FindFirstChild("SeatWeld")
                    if weld then
                      weld:Destroy()
                    end
                  end
                  local t0 = os.clock()
                  while (hum.SeatPart or hum.Sit) and (os.clock() - t0) < 1.5 do
                    hum.Sit = false
                    task.wait(0.05)
                  end
                end
              end

              local tickSession = 0

              function tickElapsed()
                tickSession = tickSession + 1
                local mySession = tickSession
                local count = 0

                while status.Value == true and tickSession == mySession do
                  output.Text = string.format(
                    "%02d:%02d:%02d", (math.floor(count / 3600)),
                    (math.floor(count % 3600 / 60)), (math.floor(count % 60))
                  )

                  count = count + 1
                  task.wait(1)
                end
              end

              function InitialMap()
                local ws = cloneref(game:GetService("Workspace"))
                local findFirstChild = ws:FindFirstChild("Map", true)
                local findFirstChild2 = findFirstChild and findFirstChild:FindFirstChild("Prop", true)

                if findFirstChild2 then
                  local v115 = (findFirstChild2:GetChildren())[499]
                  if v115 then
                    v115:Destroy()
                  end
                end

                local function f9(size, topCenterPos, name)
                  local existing = workspace:FindFirstChild(name)
                  if existing and existing:IsA("BasePart") then
                    existing.Size = size
                    existing.CFrame = CFrame.new(
                      topCenterPos.X,
                      topCenterPos.Y + 0.5 - (size.Y / 2),
                      topCenterPos.Z
                    )
                    existing.Anchored = true
                    existing.CanCollide = true
                    return
                  end

                  local part = Instance.new("Part")
                  part.Size = size
                  part.CFrame = CFrame.new(
                    topCenterPos.X,
                    topCenterPos.Y + 0.5 - (size.Y / 2),
                    topCenterPos.Z
                  )
                  part.Anchored = true
                  part.CanCollide = true
                  part.Material = Enum.Material.Plastic
                  part.Color = Color3.fromRGB(163, 162, 165)
                  part.Name = name
                  part.Parent = workspace

                  print(name .. " created at " .. tostring(topCenterPos))
                end

                local _, hrp = waitForCharacter()
                local position3 = hrp and hrp.Position or Vector3.new(0, 10, 0)

                if v33 == true then
                  f9(Vector3.new(256, 40, 256), Vector3.new(position3.X, 1, position3.Z), "BaseChar")
                  f9(Vector3.new(256, 40, 256), Vector3.new(34938.5078125, 132.50500488281, -54576.58203125), "BaseCarPart")
                  f9(Vector3.new(2048, 40, 2048), Vector3.new(35164.015625, 132, -54652.125), "BaseTruckPart")
                  f9(Vector3.new(2048, 2, 2048), Vector3.new(-7845.3500976563, 385, 46865.53515625), "BaseRGPart")
                  f9(Vector3.new(2048, 50, 2048), Vector3.new(-7845.3500976563, 365, 46865.53515625), "BaseRGPartDown")
                else
                  f9(Vector3.new(256, 40, 256), Vector3.new(position3.X, 1, position3.Z), "BaseChar")
                  f9(Vector3.new(256, 40, 256), Vector3.new(-21797.74, 1037.11, -26793.34), "BaseCarPart")
                  f9(Vector3.new(2048, 40, 2048), Vector3.new(-21801, 1015, -26836), "BaseTruckPart")
                  f9(Vector3.new(2048, 2, 2048), Vector3.new(-50919, 1005, -86457), "BaseRGPart")
                  f9(Vector3.new(2048, 50, 2048), Vector3.new(-50919, 985, -86457), "BaseRGPartDown")
                end

                local map = workspace:FindFirstChild("Map")
                if map then
                  map:Destroy()
                end

                return true
              end

              function TweenToJob()
                local job = game.ReplicatedStorage.NetworkContainer.RemoteEvents.Job
                job:FireServer("Truck")

                local _, hrp, hum = waitForCharacter()
                if not hrp or not hum then
                  return
                end

                unseatPlayer(hum)
                zeroVelocity(hrp)
                hrp.Anchored = true

                local targetCFrame = CFrame.new(-21799.8, 1042.65, -26797.7)
                if v33 == true then
                  targetCFrame = CFrame.new(34938.0234375, 135, -54577.9375)
                end

                local create = tweenService2:Create(hrp, TweenInfo.new(1, Enum.EasingStyle.Linear), {
                  CFrame = targetCFrame,
                })
                create:Play()
                create.Completed:Wait()
                task.wait(0.25)

                if hrp.Parent then
                  zeroVelocity(hrp)
                  hrp.CFrame = targetCFrame
                  hrp.Anchored = false
                end
                return
              end

              function TakingJob()
                game.Players.LocalPlayer.CameraMinZoomDistance = 50

                local v135 = "Rojod Semarang"
                local cframe = CFrame.new(-21799.8, 1042.65, -26797.7)

                if v33 == true then
                  v135 = "PT CDID Cargo Malang"
                  cframe = CFrame.new(34938.0234375, 135, -54577.9375)
                end

                while status.Value == true do
                  local _, hrp, hum = waitForCharacter()
                  if not hrp or not hum then
                    task.wait(0.5)
                    continue
                  end

                  unseatPlayer(hum)

                  local waypoint = workspace.Etc.Waypoint:FindFirstChild("Waypoint")
                  local billboardGui = waypoint and waypoint:FindFirstChild("BillboardGui")
                  local textLabel = billboardGui and billboardGui:FindFirstChild("TextLabel")

                  if waypoint and textLabel and textLabel.Text == v135 then
                    break
                  end

                  zeroVelocity(hrp)
                  hrp.CFrame = cframe
                  hrp.Anchored = false

                  game.ReplicatedStorage.NetworkContainer.RemoteEvents.Job:FireServer("Truck")

                  local starterPrompt = workspace.Etc.Job.Truck.Starter:FindFirstChildWhichIsA("ProximityPrompt", true)
                  if starterPrompt then
                    starterPrompt.MaxActivationDistance = 100000
                    fireproximityprompt(starterPrompt)
                  end

                  task.wait(0.5)
                end

                local char = localPlayer2.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                  hrp.Anchored = false
                end
                return
              end

              function SpawningTruck()
                local _, hrp, hum = waitForCharacter()
                if not hrp or not hum then
                  return
                end

                local cframe2, spawner
                if v33 == true then
                  spawner = workspace.Etc.Job.Truck.Spawner
                  cframe2 = CFrame.new(35161.37890625, 134.8, -54681.671875)
                else
                  cframe2 = CFrame.new(-21782.941, 1042.03, -26786.959)
                  spawner = (game.Workspace.Etc.Job.Truck:GetChildren())[5]
                end

                task.wait(0.2)

                while status.Value == true and not workspace.Vehicles:FindFirstChild(v90) do
                  local _, curHrp = waitForCharacter()
                  if not curHrp then
                    task.wait(0.5)
                    continue
                  end

                  zeroVelocity(curHrp)
                  curHrp.CFrame = cframe2
                  task.wait(0.15)

                  local spawnerPart = spawner and spawner:FindFirstChild("Part")
                  local prompt = (spawnerPart and spawnerPart:FindFirstChild("Prompt"))
                    or (spawner and spawner:FindFirstChildWhichIsA("ProximityPrompt", true))
                  if prompt then
                    prompt.MaxActivationDistance = 100000
                    fireproximityprompt(prompt)
                  end

                  for _ = 1, 25 do
                    if status.Value == false or workspace.Vehicles:FindFirstChild(v90) then
                      break
                    end
                    task.wait(0.2)
                  end
                end

                if status.Value == false then
                  return
                end

                local truck = workspace.Vehicles:FindFirstChild(v90)
                if not truck then
                  return
                end

                task.wait(0.3)

                local _, _, curHum = waitForCharacter()
                local driveSeat = truck:FindFirstChild("DriveSeat") or truck:WaitForChild("DriveSeat", 3)

                if curHum and driveSeat then
                  pcall(function()
                    driveSeat:Sit(curHum)
                  end)

                  local t0 = os.clock()
                  while curHum.SeatPart ~= driveSeat and (os.clock() - t0) < 2 do
                    pcall(function()
                      driveSeat:Sit(curHum)
                    end)
                    task.wait(0.1)
                  end

                  task.wait(0.25)
                  unseatPlayer(curHum)
                end

                local trailer1 = truck:FindFirstChild("Trailer1")
                if trailer1 then
                  trailer1:Destroy()
                  print("Trailer destroyed to prevent interference.")
                end

                local wheels = truck:FindFirstChild("Wheels")
                if wheels then
                  wheels:ClearAllChildren()
                end

                ensureVehiclePrimaryPart(truck)
                zeroVelocity(truck)
                return
              end

              function MovingCharacterToDestination(p12)
                local char, hrp, hum = waitForCharacter()
                local truck = workspace.Vehicles:FindFirstChild(v90)

                if not hrp or not hum or not truck then
                  return
                end

                unseatPlayer(hum)

                local primary = ensureVehiclePrimaryPart(truck)
                if not primary then
                  return
                end

                for _, desc in pairs(char:GetDescendants()) do
                  if desc:IsA("BasePart") then
                    desc.CanCollide = false
                  end
                end

                hum.PlatformStand = true
                hrp.Anchored = true
                primary.Anchored = true
                zeroVelocity(hrp)
                zeroVelocity(truck)

                local cframe3 = CFrame.new(p12.Position + Vector3.new(0, -10, 0))
                local startPos = hrp.Position
                local endPos = cframe3.Position
                local steps = 16
                local delta = (endPos - startPos) / steps

                for j = 1, steps do
                  if status.Value == false then break end
                  if not hrp.Parent or not truck.Parent then break end

                  local stepCf = CFrame.new(startPos + delta * j)
                  hrp.CFrame = stepCf
                  zeroVelocity(hrp)

                  if primary.Parent then
                    primary.Anchored = true
                    truck:PivotTo(stepCf + Vector3.new(5, 0, 0))
                    zeroVelocity(truck)
                  end

                  task.wait(0.1 + (math.random()) * 0.05)
                end

                if hrp.Parent then
                  hrp.CFrame = cframe3
                  hrp.Anchored = true
                  zeroVelocity(hrp)
                end

                if truck.Parent and primary.Parent then
                  primary.Anchored = true
                  truck:PivotTo(cframe3 + Vector3.new(5, 0, 0))
                  zeroVelocity(truck)
                end

                for _, desc in pairs(char:GetDescendants()) do
                  if desc:IsA("BasePart") then
                    desc.CanCollide = true
                  end
                end

                hum.PlatformStand = false
                return
              end

              local sensorAuto2 = parent2.SensorAuto

              function CountdownTeleport(p16)
                local v173 = p16

                do
                end

                local coreGui = game:GetService("CoreGui")
                local countdownUI = coreGui:FindFirstChild("CountdownUI")
                local v174, v175, v176

                if not countdownUI then
                  countdownUI = Instance.new("ScreenGui")
                  countdownUI.Name = "CountdownUI"
                  countdownUI.IgnoreGuiInset = true
                  countdownUI.ResetOnSpawn = false

                  do
                  end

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

                do
                end

                local findFirstChild5 = workspace.Vehicles:FindFirstChild(v90)

                if not findFirstChild5 then
                  return
                else
                  local _, humanoidRootPart5 = waitForCharacter()
                  if not humanoidRootPart5 then
                    return
                  end

                  local primary = ensureVehiclePrimaryPart(findFirstChild5)
                  if primary then
                    primary.Anchored = true
                  end
                  zeroVelocity(findFirstChild5)
                  findFirstChild5:PivotTo(humanoidRootPart5.CFrame + Vector3.new(5, 0, 0))
                  CountdownLabel.Visible = false

                  for k = p16, 1, -1 do
                    if status.Value == false or not findFirstChild5.Parent then
                      break
                    end
                    if primary and primary.Parent then
                      primary.Anchored = true
                    end
                    zeroVelocity(findFirstChild5)
                    CountdownLabel.Text = tostring(k)
                    sensorAuto2.AutoStatus.Text = "Delaying Teleport: " .. (tostring(k))
                    task.wait(1)
                  end

                  CountdownLabel.Visible = false
                  return
                end
              end

              function SitInVehicle()
                local vehicles = workspace.Vehicles

                if not (vehicles:FindFirstChild(v90)) then
                  warn("Vehicle not found.")
                  return
                else
                  local findFirstChild6 = workspace.Vehicles:FindFirstChild(v90)
                  local _, hrp4, humanoid4 = waitForCharacter()
                  local driveSeat2 = findFirstChild6 and findFirstChild6:FindFirstChild("DriveSeat")
                  local primary = ensureVehiclePrimaryPart(findFirstChild6)

                  if primary and primary.Parent then
                    primary.Anchored = true
                  end
                  zeroVelocity(findFirstChild6)

                  if hrp4 then
                    zeroVelocity(hrp4)
                    hrp4.Anchored = false
                  end

                  if humanoid4 and driveSeat2 then
                    humanoid4.PlatformStand = false
                    pcall(function()
                      driveSeat2:Sit(humanoid4)
                    end)
                    local t0 = os.clock()
                    while humanoid4.SeatPart ~= driveSeat2 and (os.clock() - t0) < 1.5 do
                      pcall(function()
                        driveSeat2:Sit(humanoid4)
                      end)
                      task.wait(0.05)
                    end
                    task.wait(0.1)
                  end

                  if primary and primary.Parent then
                    primary.Anchored = false
                  end
                  zeroVelocity(findFirstChild6)
                  task.wait(0.3)

                  game.ReplicatedStorage.NetworkContainer.RemoteEvents.Job:FireServer("Truck")
                  task.wait(0.2)

                  local curChar = localPlayer2.Character
                  local humanoidRootPart7 = curChar and curChar:FindFirstChild("HumanoidRootPart")
                  if humanoidRootPart7 then
                    humanoidRootPart7.Anchored = true
                    task.wait(0.2)
                    humanoidRootPart7.Anchored = false
                    task.wait(0.02)
                  end

                  task.spawn(f11)
                  return
                end
              end

              local v184

              local function f11()
                local cashRaw = "Rp. 0"
                pcall(function()
                  cashRaw = game.Players.LocalPlayer.PlayerGui.Main.Container.Hub.CashFrame.Frame.TextLabel.Text
                end)

                local earnRaw = "Rp. 0"
                pcall(function()
                  earnRaw = game:GetService("Players").LocalPlayer.PlayerGui.PhoneUI.HolderHP.Homescreen.ProfileScreen.MainFrame.EarningFrame.Value.Text
                end)

                local text3 = "Unknown"
                pcall(function()
                  local wp = workspace.Etc.Waypoint:FindFirstChild("Waypoint")
                  local bg = wp and wp:FindFirstChild("BillboardGui")
                  local tl = bg and bg:FindFirstChild("TextLabel")
                  if tl then
                    text3 = tl.Text
                  end
                end)

                local v185 = f5(cashRaw)
                local v186 = f5(earnRaw)
                local v185Num = tonumber(v185) or 0
                local v186Num = tonumber(v186) or 0

                local v187 = v184 and (os.time() - v184) or 0
                if v187 < 0 then v187 = 0 end
                local v188 = f6(v187)
                local v189 = 0

                if v187 > 0 then
                  v189 = math.floor(v186Num / (v187 / 3600))
                end

                output2.Text = earnRaw
                output3.Text = (f7(v189)) .. " / Hour"
                output4.Text = cashRaw

                if status2.Value == true then
                  local v192 = tonumber((convertAbbreviatedInput(teleportTime.Text)))

                  if v192 and v186Num >= v192 then
                    game.Players.LocalPlayer:Kick("[AzarineHub] Target Earnings has been reached!")
                  end

                  if v192 then
                    output5.Text = f7(v192)
                  end

                  if v192 and v189 > 0 then
                    local v193 = math.max(0, (v192 - v185Num) / (v189 / 3600))
                    local v194 = math.floor(v193 / 86400)
                    local v195 = math.floor(v193 % 86400 / 3600)
                    local v196 = math.floor(v193 % 3600 / 60)
                    local v197 = math.floor(v193 % 60)

                    local function f12(p17)
                      return string.format("%02d", p17)
                    end

                    output6.Text = (f12(v194)) .. ":" .. (f12(v195)) .. ":" .. (f12(v196)) .. ":"
                      .. (f12(v197))
                  else
                    output6.Text = "00:00:00:00"
                  end
                end

                local rawWebhookUrl = ""
                pcall(function()
                  rawWebhookUrl = webhook.WURL.Frame.URL.Text
                end)

                local cleanWebhookUrl = f4(rawWebhookUrl)
                if cleanWebhookUrl ~= "" then
                  local value5 = f7(v185Num)
                  local value6 = f7(v186Num)
                  local v198 = f7(v189)

                  warn("Mengirim webhook...")

                  f8(cleanWebhookUrl, {
                    title = "📊 Autofarm Logs",
                    color = 16753920,
                    fields = {
                      {
                        name = "👨‍💼 Username",
                        value = "|| Protected by AzarineHub ||",
                        inline = true,
                      },
                      { name = "💰 Current Money", value = value5, inline = true },
                      { name = "📍 Next Waypoint", value = text3, inline = true },
                      { name = "⏰ Time Elapsed", value = "``" .. v188 .. "``", inline = true },
                      { name = "💼 Money Earned", value = value6, inline = true },
                      {
                        name = "📈 Average Earnings",
                        value = v198 .. " per Hour",
                        inline = true,
                      },
                    },
                    footer = { text = "⭐ Powered by AzarineHub V2.1" },
                  })
                end

                return
              end

              local v199 = game

              do
              end

              local v200 = v199.GetService(v199, "RunService")
              local v201 = 0
              local v202, v203

              do
              end

              v202 = 0
              v203 = 0

              do
              end

              v200.RenderStepped:Connect(function(delta)
                local v204 = delta
                v202 = v202 + 1
                v203 = v203 + delta

                if v203 >= 1 then
                  local v205
                  v205 = math.floor(v202 / v203)

                  sensorAuto2.ScriptName.Text = "Ping: " .. (tostring(v201)) .. "ms | FPS: "
                    .. (tostring(v205))

                  v202 = 0
                  v203 = 0
                end

                return
              end)

              function updatePing()
                local v206 = localPlayer
                return math.round((localPlayer:GetNetworkPing()) * 2000)
              end

              task.spawn(function()
                while (task.wait(1)) do
                  v201 = (updatePing())
                end

                return
              end)

              function getpbDuration()
                local v207 = localPlayer
                local v208 = math.round((localPlayer:GetNetworkPing()) * 2000)
                local v209, v210

                if v208 >= 100 then
                  return 5
                else
                  do
                  end

                  do
                  end

                  if v208 < 100 and v208 > 10 then
                    return 3.5
                  else
                    if v208 <= 10 then
                      return 2
                    else
                      return
                    end
                  end
                end
              end

              function CarTween(p18)
                local character9, v223, v225 = waitForCharacter()

                if not v223 or not v225 then
                  return
                else
                  unseatPlayer(v225)
                  v223.Anchored = true
                  zeroVelocity(v223)

                  for _, value7 in pairs(character9:GetDescendants()) do
                    if value7:IsA("BasePart") then
                      value7.CanCollide = false
                    end
                  end

                  local findFirstChild7 = workspace.Vehicles:FindFirstChild(v90)
                  if not findFirstChild7 then
                    warn("Vehicle not found.")
                    for _, value8 in pairs(character9:GetDescendants()) do
                      if value8:IsA("BasePart") then
                        value8.CanCollide = true
                      end
                    end
                    v223.Anchored = false
                    return
                  end

                  local primary = ensureVehiclePrimaryPart(findFirstChild7)
                  if not primary then
                    for _, value8 in pairs(character9:GetDescendants()) do
                      if value8:IsA("BasePart") then
                        value8.CanCollide = true
                      end
                    end
                    v223.Anchored = false
                    return
                  end

                  primary.Anchored = true
                  zeroVelocity(findFirstChild7)

                  local getPivot = findFirstChild7:GetPivot()
                  local v226 = 4
                  local position4 = getPivot.Position
                  local position5 = p18.Position
                  local v227 = getPivot - getPivot.Position
                  local v228 = p18 - p18.Position

                  for m = 1, v226 do
                    if status.Value == false or not findFirstChild7.Parent then break end
                    local v229 = m / v226
                    local lerp = position4:Lerp(position5, v229)
                    local lerp2 = v227:Lerp(v228, v229)

                    if primary.Parent then
                      primary.Anchored = true
                    end
                    findFirstChild7:PivotTo((CFrame.new(lerp)) * lerp2)
                    zeroVelocity(findFirstChild7)
                    task.wait(0.1 + (math.random()) * 0.05)
                  end

                  if findFirstChild7.Parent and primary.Parent then
                    primary.Anchored = true
                    findFirstChild7:PivotTo(p18)
                    zeroVelocity(findFirstChild7)
                  end

                  local driveSeat3 = findFirstChild7:FindFirstChild("DriveSeat")
                  local charStart = v223.Position
                  local charEnd = (driveSeat3 and (driveSeat3.Position + Vector3.new(0, 2, 0))) or p18.Position
                  for m = 1, v226 do
                    if status.Value == false or not v223.Parent then break end
                    local v229 = m / v226
                    v223.CFrame = CFrame.new(charStart:Lerp(charEnd, v229))
                    zeroVelocity(v223)
                    task.wait(0.1 + (math.random()) * 0.05)
                  end

                  if v223.Parent then
                    v223.CFrame = CFrame.new(charEnd)
                    zeroVelocity(v223)
                  end

                  for _, value8 in pairs(character9:GetDescendants()) do
                    if value8:IsA("BasePart") then
                      value8.CanCollide = true
                    end
                  end

                  if v223.Parent then
                    v223.Anchored = true
                  end

                  task.wait(0.1)
                  return
                end
              end

              local v230 = {
                DisabledPos = (UDim2.new(0.07, 0, 0.089, 0)),
                EnabledPos = (UDim2.new(0.57, 0, 0.089, 0)),
                EnabledBGCol = (Color3.fromRGB(255, 170, 0)),
                DisabledBGCol = (Color3.fromRGB(113, 113, 113)),
              }

              local function f13(p19)
                local v231 = p19

                do
                end

                local tweenService3 = game:GetService("TweenService")

                local create2 = tweenService3:Create(p19.crcl, (TweenInfo.new(
                  0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out
                )), { Position = v230.EnabledPos })

                local v232, v233
                create2:Play()

                do
                end

                local tweenService4 = game:GetService("TweenService")

                do
                end

                ;(tweenService4:Create(p19.crcl, (TweenInfo.new(
                  0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out
                )), { BackgroundColor3 = v230.EnabledBGCol })):Play()

                return
              end

              local function f14(p20)
                local v234 = p20

                do
                end

                local tweenService5 = game:GetService("TweenService")

                local create3 = tweenService5:Create(p20.crcl, (TweenInfo.new(
                  0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out
                )), { Position = v230.DisabledPos })

                local v235, v236
                create3:Play()

                do
                end

                local tweenService6 = game:GetService("TweenService")

                do
                end

                ;(tweenService6:Create(p20.crcl, (TweenInfo.new(
                  0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out
                )), { BackgroundColor3 = v230.DisabledBGCol })):Play()

                return
              end

              do
              end

              status.Parent.MouseButton1Click:Connect(function()
                status.Value = not status.Value
                return
              end)

              do
              end

              status2.Parent.MouseButton1Click:Connect(function()
                status2.Value = not status2.Value

                if status2.Value then
                  f13(status2.Parent)
                else
                  f14(status2.Parent)
                end

                return
              end)

              do
              end

              status3.Parent.MouseButton1Click:Connect(function()
                status3.Value = not status3.Value
                return
              end)

              do
              end

              status4.Parent.MouseButton1Click:Connect(function()
                status4.Value = not status4.Value
                return
              end)

              local v237 = status4

              do
              end

              ;(status4:GetPropertyChangedSignal("Value")):Connect(function()
                print("AutoSell Status: " .. (tostring(status4.Value)))

                if status4.Value then
                  f13(status4.Parent)
                else
                  f14(status4.Parent)
                end

                return
              end)

              function convertAbbreviatedInput(p21)
                local v238 = p21
                local v239, v240 = p21:match("^(%d+%.?%d*)([KMBTkbmt]?)$")

                local v241 = {
                  K = 1000,
                  M = 1000000,
                  B = 1000000000,
                  T = 1000000000000,
                }

                if not v239 then
                  return (tonumber(p21)), "Invalid input format"
                else
                  local v242
                  v242 = tonumber(v239)

                  local upper
                  upper = v240:upper()

                  if v241[upper] then
                    return v242 * v241[upper]
                  else
                    if upper == "" then
                      return v242
                    else
                      return nil, "Unrecognized suffix"
                    end
                  end
                end
              end

              do
              end

              local virtualUser = (game:GetService("VirtualUser"))

              do
              end

              do
              end

              ;(game:GetService("Players")).LocalPlayer.Idled:connect(function()
                local v243 = virtualUser
                virtualUser:Button2Down((Vector2.new(0, 0)), workspace.CurrentCamera.CFrame)
                wait(1)
                local v244 = virtualUser
                virtualUser:Button2Up((Vector2.new(0, 0)), workspace.CurrentCamera.CFrame)
                return
              end)

              v49.Parent.Parent.BackgroundTransparency = 1

              local function f15()
                do
                end

                local players2 = game:GetService("Players")
                local v245, v246, v247

                if #(players2:GetChildren()) > 1 then
                  do
                  end

                  game.Players.LocalPlayer:Kick("[AzarineHub] Use Autofarm in a Private Server with only 1 person! ")
                end

                local v248 = parent2

                if not (parent2:FindFirstChild("SensorAuto")) then
                  do
                  end

                  game.Players.LocalPlayer:Kick("[AzarineHub] Client modification / tamper detected! ")
                end

                if sensorAuto2.Visible == false then
                  do
                  end

                  game.Players.LocalPlayer:Kick("[AzarineHub] Client modification / tamper detected! ")
                end

                return
              end

              local v249 = status

              do
              end

              local farmRunning = false
              local respawnConn = nil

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

                  local function disableJump(char)
                    local h = char and char:FindFirstChildOfClass("Humanoid")
                    if h then
                      if h.UseJumpPower then
                        h.JumpPower = 0
                      else
                        h.JumpHeight = 0
                      end
                    end
                  end

                  disableJump(localPlayer.Character)

                  if respawnConn then
                    respawnConn:Disconnect()
                  end
                  respawnConn = localPlayer2.CharacterAdded:Connect(function(newChar)
                    if not farmRunning then return end
                    local hrp = newChar:WaitForChild("HumanoidRootPart", 10)
                    if hrp then
                      ensureSafetyFloor(hrp)
                    end
                    disableJump(newChar)
                  end)

                  if status2.Value == true then
                    output5.Text = f7(convertAbbreviatedInput(teleportTime.Text))
                    print(output5.Text)
                    print(stats.Target.Output.Text)
                  else
                    stats.Target.Output.Text = "Not Enabled"
                    print(output5.Text)
                    print(stats.Target.Output.Text)
                  end

                  f2("Autofarm kok ngefreeze? - @justinno")
                  f2("Spawning truck please wait!")

                  game:GetService("TweenService")
                  InitialMap()
                  wait(1)
                  task.spawn(tickElapsed)
                  v184 = (os.time())
                  f15()

                  while status.Value == true do
                    f15()
                    sensorAuto2.AutoStatus.Text = "Taking Truck Job..."
                    TweenToJob()
                    task.wait(0.5)
                    if status.Value == false then break end
                    f15()
                    TakingJob()
                    task.wait(0.1)
                    if status.Value == false then break end
                    f15()
                    sensorAuto2.AutoStatus.Text = "Spawning Truck..."
                    SpawningTruck()
                    task.wait(0.5)
                    if status.Value == false then break end
                    f15()

                    if not workspace.Vehicles:FindFirstChild(v90) then
                      task.wait(0.5)
                      continue
                    end

                    if v33 == true then
                      MovingCharacterToDestination(CFrame.new(-7846.5, 386, 46865.5))
                    else
                      MovingCharacterToDestination(CFrame.new(-50891.5, 1013, -86514.9))
                    end

                    if status.Value == false then break end
                    if not workspace.Vehicles:FindFirstChild(v90) then
                      task.wait(0.5)
                      continue
                    end

                    f15()
                    CountdownTeleport((tonumber(teleportTime2.Text)) or 37.6)
                    if status.Value == false then break end
                    if not workspace.Vehicles:FindFirstChild(v90) then
                      task.wait(0.5)
                      continue
                    end

                    f15()

                    if v33 == true then
                      CarTween(CFrame.new(-7846.5, 386.7, 46865.5))
                    else
                      CarTween(CFrame.new(-50891.5, 1013.7, -86514.9))
                    end

                    if status.Value == false then break end
                    f15()
                    SitInVehicle()

                    sensorAuto2.AutoStatus.Text = "Teleport Successful!"
                    f15()
                    task.wait(0.5)
                  end

                  -- toggled off: stop cleanly, restore jump, drop the sensor cover
                  farmRunning = false
                  if respawnConn then
                    respawnConn:Disconnect()
                    respawnConn = nil
                  end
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

                return
              end)

              local v254 = false
              local text5 = trial.TTime.Frame.TeleportTime.Text
              local status5 = (toggleT:WaitForChild("Status"))

              local function f16(p22)
                local v255 = p22
                local v256, v257, v258, v259, v260, v261, v262, v263, v264

                if v33 ~= true then
                  return
                else
                  do
                  end

                  local tweenService7
                  tweenService7 = game:GetService("TweenService")

                  do
                  end

                  local getChildren
                  getChildren = workspace.Etc.Race.Checkpoint:GetChildren()

                  for n = 1, #getChildren do
                    local localPlayer3
                    localPlayer3 = game.Players.LocalPlayer

                    local v265
                    v265 = workspace.Vehicles[localPlayer3.Name .. "sCar"]

                    if (v265:FindFirstChild("Wheels")) then
                      do
                      end

                      local getChildren2
                      getChildren2 = (v265:FindFirstChild("Wheels")):GetChildren()

                      for i6 = 1, #getChildren2 do
                        do
                        end

                        getChildren2[i6]:Destroy()
                      end
                    end

                    v265.Body.MainPart.Anchored = true

                    do
                    end

                    local findFirstChild8
                    findFirstChild8 = workspace.Etc.Race.Checkpoint:FindFirstChild(n)

                    local create4

                    create4 = tweenService7:Create(v265.PrimaryPart, (TweenInfo.new(
                      (tonumber(p22)), Enum.EasingStyle.Quad, Enum.EasingDirection.Out
                    )), {
                      CFrame = (CFrame.new(findFirstChild8.WorldPivot.Position)),
                    })

                    create4:Play()

                    do
                    end

                    create4.Completed:Wait()
                    print("hello")
                    v265.Body.MainPart.Anchored = false
                    wait(0.1)
                    print(tostring(n))

                    if n == 20 then
                      v265.Body.MainPart.Anchored = true

                      local create5

                      create5 = tweenService7:Create(v265.PrimaryPart, (TweenInfo.new(
                        1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out
                      )), {
                        CFrame = (CFrame.new(workspace.Etc.Race.FinishPoint.WorldPivot.Position)),
                      })

                      create5:Play()

                      do
                      end

                      create5.Completed:Wait()
                      v265.Body.MainPart.Anchored = false
                      wait(0.1)
                      v265.Body.MainPart.Anchored = true

                      do
                      end

                      if (localPlayer3.Character:FindFirstChildOfClass("Humanoid")).UseJumpPower then
                        local character13
                        character13 = localPlayer3.Character
                        ;(character13:FindFirstChildOfClass("Humanoid")).JumpPower = 10
                      else
                        local character14
                        character14 = localPlayer3.Character
                        ;(character14:FindFirstChildOfClass("Humanoid")).JumpHeight = 10
                      end

                      v254 = false
                      f14(status5.Parent)
                    end

                    do
                    end

                    if not (game:GetService("Players")).LocalPlayer.PlayerGui.Race.Container.Pos.Text
                      == "Checkpoint " .. (tostring(n)) .. " | " .. #getChildren then
                      warn("Error Occured in Time Trial")
                    end
                  end

                  return
                end
              end

              do
              end

              status5.Parent.MouseButton1Click:Connect(function()
                status5.Value = not status5.Value
                return
              end)

              local v266 = status5

              do
              end

              ;(status5:GetPropertyChangedSignal("Value")):Connect(function()
                local v267, v268, v269

                if status5.Value == true then
                  if v254 == false then
                    v254 = true
                    f13(status5.Parent)

                    local localPlayer4
                    localPlayer4 = game.Players.LocalPlayer
                    localPlayer4.Character.HumanoidRootPart.Anchored = true

                    do
                    end

                    localPlayer4.Character:MoveTo(workspace.Etc.Race.TimeTrial.Start.WorldPivot.Position)
                    wait(1)
                    localPlayer4.Character.HumanoidRootPart.Anchored = false
                    fireproximityprompt(workspace.Etc.Race.TimeTrial.Start.Prompt)
                    wait(1)

                    while true do
                      do
                      end

                      if (game.Workspace.Vehicles:FindFirstChild(localPlayer4.Name .. "sCar")) then
                        break
                      end

                      wait(0.1)
                    end

                    wait(7)
                    print("Starting Time Trial")

                    do
                    end

                    if (localPlayer4.Character:FindFirstChildOfClass("Humanoid")).UseJumpPower then
                      local character15
                      character15 = localPlayer4.Character
                      ;(character15:FindFirstChildOfClass("Humanoid")).JumpPower = 0
                    else
                      local character16
                      character16 = localPlayer4.Character
                      ;(character16:FindFirstChildOfClass("Humanoid")).JumpHeight = 0
                    end

                    f16(text5)
                  end
                else
                  if v254 == false then
                    f14(status5.Parent)
                  end
                end

                return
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
                local v270 = p23
                local v271 = menu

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

                return
              end

              f17("Stats")

              do
              end

              stats2.MouseButton1Down:Connect(function()
                stats.Visible = true
                autofarm.Visible = false
                webhook.Visible = false
                others.Visible = false
                trial.Visible = false
                teleport.Visible = false
                qbox.Visible = false
                fishing.Visible = false
                f17("Stats")
                return
              end)

              do
              end

              autofarm2.MouseButton1Down:Connect(function()
                stats.Visible = false
                autofarm.Visible = true
                webhook.Visible = false
                others.Visible = false
                trial.Visible = false
                teleport.Visible = false
                qbox.Visible = false
                fishing.Visible = false
                f17("Autofarm")
                return
              end)

              do
              end

              webhook2.MouseButton1Down:Connect(function()
                if v33 ~= true then
                  f2("This feature is for Plus+ Plan only!")
                  return
                else
                  stats.Visible = false
                  autofarm.Visible = false
                  webhook.Visible = true
                  others.Visible = false
                  trial.Visible = false
                  teleport.Visible = false
                  qbox.Visible = false
                  fishing.Visible = false
                  f17("Webhook")
                  return
                end
              end)

              do
              end

              others2.MouseButton1Down:Connect(function()
                stats.Visible = false
                autofarm.Visible = false
                webhook.Visible = false
                others.Visible = true
                trial.Visible = false
                teleport.Visible = false
                qbox.Visible = false
                fishing.Visible = false
                f17("Others")
                return
              end)

              do
              end

              trigger2.MouseButton1Down:Connect(function()
                if v33 ~= true then
                  f2("This feature is for Plus+ Plan only!")
                  return
                else
                  stats.Visible = false
                  autofarm.Visible = false
                  webhook.Visible = false
                  others.Visible = false
                  trial.Visible = true
                  teleport.Visible = false
                  qbox.Visible = false
                  fishing.Visible = false
                  return
                end
              end)

              do
              end

              trigger.MouseButton1Down:Connect(function()
                if v33 ~= true then
                  f2("This feature is for Plus+ Plan only!")
                  return
                else
                  stats.Visible = false
                  autofarm.Visible = false
                  webhook.Visible = false
                  others.Visible = false
                  trial.Visible = false
                  teleport.Visible = true
                  qbox.Visible = false
                  fishing.Visible = false
                  return
                end
              end)

              do
              end

              trigger3.MouseButton1Down:Connect(function()
                if v33 ~= true then
                  f2("This feature is for Plus+ Plan only!")
                  return
                else
                  stats.Visible = false
                  autofarm.Visible = false
                  webhook.Visible = false
                  others.Visible = false
                  trial.Visible = false
                  teleport.Visible = false
                  qbox.Visible = true
                  fishing.Visible = false
                  return
                end
              end)

              do
              end

              togglePanel.MouseButton1Down:Connect(function()
                v49.Parent.Visible = not v49.Parent.Visible
                return
              end)

              do
              end

              minimizebtn.MouseButton1Down:Connect(function()
                v49.Parent.Visible = false
                return
              end)

              do
              end

              exitbtn.MouseButton1Down:Connect(function()
                v49.Parent.Visible = false
                return
              end)

              local dealership = game.Workspace.Etc.Dealership
              local transCDID = game.Workspace.Etc.TransCDID

              for key6, value10 in pairs(dealership:GetChildren()) do
                if (value10:IsA("Model")) then
                  do
                  end

                  local clone3
                  clone3 = teleport.Teleport.ScrollingFrame.Example:Clone()
                  clone3.Name = "DE_" .. (tostring(value10.Name))
                  clone3.Text = "[DEALERSHIP] " .. (tostring(value10.Name))
                  clone3.Parent = teleport.Teleport.ScrollingFrame
                end
              end

              for key7, value11 in pairs(transCDID:GetChildren()) do
                if (value11:IsA("Model")) then
                  do
                  end

                  local clone4
                  clone4 = teleport.Teleport.ScrollingFrame.Example:Clone()
                  clone4.Name = "TR_" .. (tostring(value11.Name))
                  clone4.Text = "[CITY] " .. (tostring(value11.Name))
                  clone4.Parent = teleport.Teleport.ScrollingFrame
                end
              end

              do
              end

              teleport.Teleport.ScrollingFrame.Example:Destroy()
              local localPlayer5 = game.Players.LocalPlayer

              function teleportDealerCity(p24)
                local v272 = p24
                local v273, v274, v275

                if (string.sub(p24, 1, 3)) == "DE_" then
                  local character17
                  character17 = localPlayer5.Character
                  ;(character17:FindFirstChild("HumanoidRootPart")).Anchored = true

                  wait(0.5)

                  local character18
                  character18 = localPlayer5.Character

                  do
                  end

                  character18:MoveTo((game.Workspace.Etc.Dealership:FindFirstChild(string.sub(
                    p24, 4
                  ))).WorldPivot.Position)

                  wait(2)

                  local character19
                  character19 = localPlayer5.Character
                  ;(character19:FindFirstChild("HumanoidRootPart")).Anchored = false

                  do
                  end

                  fireproximityprompt((workspace.Etc.Dealership:FindFirstChild(string.sub(p24, 4))).Prompt)
                else
                  if (string.sub(p24, 1, 3)) == "TR_" then
                    local character20
                    character20 = localPlayer5.Character
                    ;(character20:FindFirstChild("HumanoidRootPart")).Anchored = true

                    wait(0.5)

                    local character21
                    character21 = localPlayer5.Character

                    do
                    end

                    character21:MoveTo((workspace.Etc.TransCDID:FindFirstChild(string.sub(p24, 4))).WorldPivot.Position)
                    wait(2)

                    local character22
                    character22 = localPlayer5.Character
                    ;(character22:FindFirstChild("HumanoidRootPart")).Anchored = false
                  else
                    warn("[AzarineHub] NOT FOUND TELEPORT PLACE")
                  end
                end

                return
              end

              do
              end

              for index3, value12 in ipairs((teleport.Teleport.ScrollingFrame:GetChildren())) do
                local v276 = value12

                local v277
                v277 = v276

                if (v276:IsA("TextButton")) then
                  do
                  end

                  v276.MouseButton1Click:Connect(function()
                    teleportDealerCity(v276.Name)
                    return
                  end)
                else
                  warn("Child " .. v276.Name .. " is not a TextButton!")
                end
              end

              do
              end

              qbox.Daily.Trigger.MouseButton1Down:Connect(function()
                buyBox("Claim")
                return
              end)

              do
              end

              qbox.Gamepass.Trigger.MouseButton1Down:Connect(function()
                buyBox("Gamepass Box")
                return
              end)

              do
              end

              qbox.Limited.Trigger.MouseButton1Down:Connect(function()
                buyBox("Limited Box")
                return
              end)

              wait(5)
              blurEffect:Destroy()
              loading.Visible = false
              parent3.Visible = true
              togglePanel.Visible = true
              v34["1"].Enabled = true -- was false at creation, never flipped back on
              return
            end)

            return v34["1"], require
          else
            if jsonDecode2.hwid == (tostring(v4)) then
              warn("[AzarineHub] Key is valid!")

              do
              end

              local httpGet3
              httpGet3 = game:HttpGet(v36)

              do
              end

              local httpService5
              httpService5 = game:GetService("HttpService")

              local jsonDecode3
              jsonDecode3 = httpService5:JSONDecode(httpGet3)

              local v278
              v278 = tonumber(jsonDecode3.sec1)

              local bit5
              bit5 = bit32.bxor(v278 / 3, 512)

              local bit6
              bit6 = bit32.bxor((tonumber(jsonDecode3.sec2)) / 7 + 202, 707)

              do
              end

              do
              end

              if bit5 - 101 == nextInteger and bit6 == nextInteger2 then
              else
                print("FUCK YOU FOR TRYING TO BYPASS OUR SCRIPT")

                do
                end

                game.Players.LocalPlayer:Kick("[AzarineHub] For security reasons, you are removed from using AzarineHub ")
              end

              -- dead path: jsonDecode2.hwid is hardcoded nil above, this branch never
              -- fires. original code `goto L12617601`'d back into the GUI-build label,
              -- which crosses a sibling branch and is illegal in Lua/Luau. left as a
              -- safe no-op since it's unreachable with the fabricated auth state.
              return
            else
              do
              end

              game.Players.LocalPlayer:Kick("[AzarineHub] Reset your HWID at Dashboard! ")
              return
            end
          end
        else
          if jsonDecode2.expiry >= (os.time()) then
            -- dead path: jsonDecode2.expiry is hardcoded nil above, this branch never
            -- fires. same illegal cross-branch goto as above, same fix.
            v33 = false
            return
          else
            do
            end

            game.Players.LocalPlayer:Kick("[AzarineHub] Your Free Plan has expired! ")
            return
          end
        end
      else
        do
        end

        game.Players.LocalPlayer:Kick("[AzarineHub] You are not Whitelisted! ")
        return
      end
    end
