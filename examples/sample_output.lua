-- This file was deobfuscated by Proton Services | [v0.1-Beta]

local ReplicatedStorage, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63, v64, v65, v66, v67, v68, v69, v70, v71, v72, v73, v74, v75, v76, v77, v78, v79, v80, v81, v82, v83, v84, v85, v86, v87, v88, v89, v90, v91, v92, v93, v94, v95, v96, v97, v98, v99, v100, v101, v102, v103, v104, v105, v106, v107, v108, v109, t1, v110, v111, v112, v113, v114, v115, v116, v117, v118, v119, v120, v121, t2, v122, v123, v124, v125, v126, v127, v128, v129, v130, Players, v131, v132, v133, t3, v134, v135, v136, v137, v138, v139, v140, v141, v142, v143, v144, v145, v146, v147, v148, v149, v150, v151, v152, v153, t4, v154, t5, v155, v156, v157, v158, t6, v159, v160, v161, v162, v163, v164, v165, v166, v167, v168, v169, v170, v171, v172, v173, v174, v175, t7, t8, t9, t10, t11, t12, t13, t14, v176, v177
local fns = {}
fns.fn1 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8, v9
    v2 = v1
    v52.Brightness = 2
    v52.FogEnd = 100000
    v52.Ambient = Color3.fromRGB(127, 127, 127)
    if v2 == "Mañana" then
        v52.ClockTime = 6
        v52.Brightness = 2
        v52.Ambient = Color3.fromRGB(200, 200, 255)
    elseif v2 == "Mediodía" then
        v52.ClockTime = 12
        v52.Brightness = 3
        v52.Ambient = Color3.fromRGB(255, 255, 255)
    elseif v2 == "Tarde" then
        v52.ClockTime = 16
        v52.Brightness = 2.5
        v52.Ambient = Color3.fromRGB(255, 220, 180)
    elseif v2 == "Atardecer" then
        v52.ClockTime = 18
        v52.Brightness = 2
        v52.Ambient = Color3.fromRGB(255, 150, 100)
        v52.FogEnd = 500
    elseif v2 == "Noche" then
        v52.ClockTime = 20
        v52.Brightness = 1.5
        v52.Ambient = Color3.fromRGB(100, 100, 150)
        v52.FogEnd = 800
    elseif v2 == "Medianoche" then
        v52.ClockTime = 0
        v52.Brightness = 1
        v52.Ambient = Color3.fromRGB(50, 50, 100)
        v52.FogEnd = 400
    elseif v2 == "Amanecer" then
        v52.ClockTime = 4
        v52.Brightness = 1.8
        v52.Ambient = Color3.fromRGB(180, 180, 220)
    elseif v2 == "Madrugada" then
        v52.ClockTime = 2
        v52.Brightness = 1.2
        v52.Ambient = Color3.fromRGB(100, 120, 180)
    end
end

fns.fn2 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(960, 17, -7398)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Brawl Desert", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn3 = function()
    local v1, v3, v4, v5, v11, v14, v20, v21, v22, v23
    v1 = v16()
    v3 = v17()
    v12 = tick()
    v13 = tick()
    while true do
        v5 = getgenv()
        if v5._AutoRepFarmEnabled then
            v11 = v15()
            if v11 > v10 then
                v21 = math.floor(v11)
                v5 = "[Auto Rep Farm] Ping alto (" .. (v21 .. "ms), pausando 5s...")
                v20 = warn("[Auto Rep Farm] Ping alto (" .. (v21 .. "ms), pausando 5s..."))
                v20 = task.wait(5)
            else
                v14 = v2
                v20 = v14:FindFirstChild("muscleEvent")
                if v20 then
                    for i = 1, v7 do
                        v22 = v20:FireServer("rep")
                    end
                end
                v23 = tick()
                v3 = v23 - v12
                if v3 >= v6 then
                    v3 = v18()
                    v12 = tick()
                end
                v20 = tick()
                v23 = v20 - v13
                if v23 >= v9 then
                    v23 = v19()
                    v13 = tick()
                end
                v20 = task.wait(v8)
            end
        else
            v20 = task.wait(1)
        end
    end
end

fns.fn4 = function()
    local v1, v2, v3, v4, v5, v6, v7
    v1 = not v42
    if v1 then
        v42 = workspace:FindFirstChild(v32)
    end
    v4 = v42
    if v4 then
        v4 = v39
        v6 = v42.CFrame
        v7 = CFrame.new(0, 0, -5)
        v4.CFrame = v6 * v7
        v2 = v28.rEvents.hitEvent:FireServer("hit", v42)
    end
end

fns.fn5 = function()
    local v1, v2, v3, v4, v5, v6, v7
    local fns = {}
    fns.fn6 = function()
        local v2
        v2 = v1:Activate()
    end
    v2 = game.Players
    v3 = v2.LocalPlayer
    v4 = v3:WaitForChild("Backpack")
    v5 = v3.Character
    if not v3.Character then
        v5 = v3.CharacterAdded:Wait()
    end
    v6 = v4:FindFirstChild("Protein Egg")
    v1 = v6
    if v1 then
        v1.Parent = v5
        v6 = fns.fn6
        v7 = pcall(v6)
        v2 = print("[AutoEgg] Protein Egg consumido.")
    else
        v7 = warn("[AutoEgg] No se encontró Protein Egg en Backpack.")
    end
end

fns.fn7 = function()
    local v1, v2
    while true do
        if v20 then
            v1 = v21()
            v2 = task.wait(1800)
        else
            v2 = task.wait(1)
        end
    end
end

fns.fn8 = function(v1)
    local v2, v3, v4, v5
    v2 = v1
    v20 = v1
    v3 = print
    v4 = v2
    v5 = v4
    v4 = v3(v5)
end

fns.fn9 = function(v1)
    local v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17
    local fns = {}
    fns.fn10 = function()
        local v1, v2
        while v125 do
            v1 = task.wait(5)
            v2 = v3:FindFirstChild("DarkSky")
            if not v2 then
                v2 = v4:Clone()
                v2.Parent = v3
            end
        end
    end
    v125 = v1
    v5 = game:GetService("Lighting")
    v3 = v5
    if v125 then
        v7 = v2.PlayerGui
        for k, v in pairs(v7:GetChildren()) do
            v8 = v
            v5 = v8:IsA("ScreenGui")
            if v5 then
                v5 = v8:Destroy()
            end
        end
        for k, v in pairs(workspace:GetDescendants()) do
            v9 = v
            v7 = v9:IsA("ParticleEmitter")
            v10 = v7
            if not v7 then
                v7 = v9:IsA("PointLight")
                if not v7 then
                    v7 = v9:IsA("SpotLight")
                    if not v7 then
                        v12 = v9:IsA("SurfaceLight")
                    end
                end
            end
            if v10 then
                v10 = v9:Destroy()
            end
        end
        for k, v in pairs(v3:GetChildren()) do
            v14 = v
            v15 = v14:IsA("Sky")
            if v15 then
                v15 = v14:Destroy()
            end
        end
        v4 = Instance.new("Sky")
        v4.Name = "DarkSky"
        v4.SkyboxBk = "rbxassetid://0"
        v4.SkyboxDn = "rbxassetid://0"
        v4.SkyboxFt = "rbxassetid://0"
        v4.SkyboxLf = "rbxassetid://0"
        v4.SkyboxRt = "rbxassetid://0"
        v4.SkyboxUp = "rbxassetid://0"
        v4.Parent = v3
        v3.Brightness = 0
        v3.ClockTime = 0
        v3.TimeOfDay = "00:00:00"
        v3.OutdoorAmbient = Color3.new(0, 0, 0)
        v3.Ambient = Color3.new(0, 0, 0)
        v3.FogColor = Color3.new(0, 0, 0)
        v3.FogEnd = 100
        v17 = fns.fn10
        v7 = task.spawn(v17)
    end
end

fns.fn11 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35
    local fns = {}
    fns.fn12 = function()
        local v1, v2, v4, v5
        while getgenv().zamanbaslaticisi do
            v16 = v16 + 1
            v1 = wait(1)
            if v16 >= 60 then
                v16 = 0
                v17 = v17 + 1
            end
            if v17 >= 60 then
                v17 = 0
                v18 = v18 + 1
            end
            v2 = v3
            v4 = v18
            v5 = v17
            v2.Text = v4 .. (":" .. (v5 .. (":" .. v16)))
        end
    end
    fns.fn13 = function()
        local v1, v3
        v1 = getgenv()
        v1.AntiAfkExecuted = false
        v3 = wait(0.1)
        v3 = v2:Destroy()
    end
    fns.fn14 = function(v1)
        local v2, v3, v4, v5, v6
        v2 = v1
        v3 = v2.UserInputType
        v4 = Enum.UserInputType
        v5 = v3 == v4.MouseMovement
        v3 = not (v3 == v4.MouseMovement)
        if v5 then
            v9 = v2
        end
    end
    fns.fn15 = function(v1)
        local v2, v3, t1, v4, v5, v8, v9, v12, v13, v14, v15, v16, v17
        v3 = v1.Position - v10
        t1 = {}
        v4 = UDim2.new
        v9 = v11.X.Scale
        v8 = v11.X.Offset
        v5 = v8 + v3.X
        v8 = v11.Y.Scale
        v12 = v11.Y.Offset
        t1.Position = v4(v9, v5, v8, v12 + v3.Y)
        v17 = v7
        v14 = v6
        v8 = TweenInfo.new
        v5 = Enum.EasingStyle.Sine
        v12 = Enum.EasingDirection
        v4 = v8(0.04, v5, v12.InOut)
        v4 = (v17:Create(v14, v4, t1)):Play()
    end
    fns.fn16 = function(v1)
        local v2, v3, v4, v5, v7
        local fns = {}
        fns.fn17 = function()
            local v1, v2
            v2 = v126.UserInputState
            v1 = Enum.UserInputState
            if v2 == v1.End then
                v8 = false
            end
        end
        v126 = v1
        v3 = v126.UserInputType
        v2 = Enum.UserInputType
        v4 = v3 == v2.MouseButton1
        v3 = not (v3 == v2.MouseButton1)
        if v4 then
            v8 = true
            v10 = v126.Position
            v11 = v6.Position
            v2 = v126.Changed
            v7 = fns.fn17
            v5 = v2:Connect(v7)
        end
    end
    fns.fn18 = function(v1)
        local v2, v3, v4
        v2 = v1
        v3 = v1 == v9
        if v3 then
            v4 = v12(v2)
        end
    end
    fns.fn19 = function()
        local v1, v2
        v1 = v13:CaptureController()
        v1 = v13:ClickButton2(Vector2.new())
    end
    fns.fn20 = function()
        local v1, v2, v3, v5, v6, v7, v8, v9, v10
        v1 = tick()
        v2 = -1
        v3 = true
        for i = #v15, 1, -1 do
            v6 = v15
            v7 = i + 1
            v8 = v15[i] >= v1 - 1
            v6[v7] = v8 or nil
        end
        v15[1] = v1
        v3 = math.floor
        v8 = tick()
        v9 = v8 - v14
        v6 = v9 >= 1
        v9 = v9 >= 1
        v2 = v6
        if not v6 then
            v6 = #v15
            v10 = tick()
            v2 = v6 / (v10 - v14)
        end
        v4.Text = v3(v2)
    end
    fns.fn21 = function()
        local v1, v2, Stats, v3, v4, v6, v7
        while true do
            v1 = getgenv()
            if not v1.AntiAfkExecuted then
                break
            end
            v1 = wait(1)
            v2 = math.floor
            v4 = ((game:GetService("Stats")):FindFirstChild("PerformanceStats")).Ping
            v5.Text = v2(tonumber(v4:GetValue()))
        end
    end
    if v1 then
        v19 = getgenv()
        v20 = v19.AntiAfkExecuted
        if v20 then
            v21 = getgenv()
            v21.AntiAfkExecuted = false
            v21 = getgenv()
            v21.zamanbaslaticisi = false
            v20 = game.CoreGui.thisoneissocoldww:Destroy()
        end
        v20 = getgenv()
        v20.AntiAfkExecuted = true
        v2 = Instance.new("ScreenGui")
        v22 = Instance.new("Frame")
        v23 = Instance.new("UICorner")
        v19 = Instance.new("TextButton")
        v20 = Instance.new("TextLabel")
        v3 = Instance.new("TextLabel")
        v21 = Instance.new("TextLabel")
        v4 = Instance.new("TextLabel")
        v26 = Instance.new("TextLabel")
        v5 = Instance.new("TextLabel")
        v25 = Instance.new("Frame")
        v29 = Instance.new("UICorner")
        v28 = Instance.new("TextLabel")
        v2.Name = "thisoneissocoldww"
        v2.Parent = game.CoreGui
        v2.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        v22.Name = "madebybloodofbatus"
        v22.Parent = v2
        v22.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        v22.Position = UDim2.new(0.085, 0, 0.13, 0)
        v22.Size = UDim2.new(0, 225, 0, 96)
        v23.Parent = v22
        v19.Name = "DestroyButton"
        v19.Parent = v22
        v19.BackgroundTransparency = 1
        v19.Position = UDim2.new(0.87, 0, 0.02, 0)
        v19.Size = UDim2.new(0, 27, 0, 15)
        v19.Font = Enum.Font.SourceSans
        v19.Text = "X"
        v19.TextColor3 = Color3.fromRGB(255, 255, 255)
        v19.TextSize = 14
        v33 = fns.fn13
        v24 = v19.MouseButton1Click:Connect(v33)
        v20.Parent = v22
        v20.BackgroundTransparency = 1
        v20.Position = UDim2.new(0.3, 0, 0, 0)
        v20.Size = UDim2.new(0, 95, 0, 24)
        v20.Font = Enum.Font.SourceSans
        v20.Text = "Anti Afk BY XxDEMONxX"
        v20.TextColor3 = Color3.fromRGB(255, 255, 255)
        v20.TextSize = 14
        v3.Parent = v22
        v3.BackgroundTransparency = 1
        v3.Position = UDim2.new(0.65, 0, 0.68, 0)
        v3.Size = UDim2.new(0, 60, 0, 24)
        v3.Font = Enum.Font.SourceSans
        v3.Text = "0:0:0"
        v3.TextColor3 = Color3.fromRGB(255, 255, 255)
        v3.TextSize = 14
        v21.Parent = v22
        v21.BackgroundTransparency = 1
        v21.Position = UDim2.new(0.03, 0, 0.37, 0)
        v21.Size = UDim2.new(0, 29, 0, 24)
        v21.Font = Enum.Font.SourceSans
        v21.Text = "Ping: "
        v21.TextColor3 = Color3.fromRGB(255, 255, 255)
        v21.TextSize = 14
        v4.Parent = v22
        v4.BackgroundTransparency = 1
        v4.Position = UDim2.new(0.72, 0, 0.35, 0)
        v4.Size = UDim2.new(0, 55, 0, 24)
        v4.Font = Enum.Font.SourceSans
        v4.Text = "0"
        v4.TextColor3 = Color3.fromRGB(255, 255, 255)
        v4.TextSize = 14
        v26.Parent = v22
        v26.BackgroundTransparency = 1
        v26.Position = UDim2.new(0.5, 0, 0.35, 0)
        v26.Size = UDim2.new(0, 26, 0, 24)
        v26.Font = Enum.Font.SourceSans
        v26.Text = "Fps: "
        v26.TextColor3 = Color3.fromRGB(255, 255, 255)
        v26.TextSize = 14
        v5.Parent = v22
        v5.BackgroundTransparency = 1
        v5.Position = UDim2.new(0.2, 0, 0.37, 0)
        v5.Size = UDim2.new(0, 55, 0, 24)
        v5.Font = Enum.Font.SourceSans
        v5.Text = "0"
        v5.TextColor3 = Color3.fromRGB(255, 255, 255)
        v5.TextSize = 14
        v5.TextWrapped = true
        v25.Parent = v22
        v25.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        v25.Position = UDim2.new(0.004, 0, 0.24, 0)
        v25.Size = UDim2.new(0, 224, 0, 5)
        v29.CornerRadius = UDim.new(0, 50)
        v29.Parent = v25
        v28.Parent = v22
        v28.BackgroundTransparency = 1
        v28.Position = UDim2.new(0.05, 0, 0.81, 0)
        v28.Size = UDim2.new(0, 95, 0, 12)
        v28.Font = Enum.Font.SourceSans
        v28.Text = "Anti-Afk Auto Enabled"
        v28.TextColor3 = Color3.fromRGB(255, 255, 255)
        v28.TextSize = 14
        v6 = v22
        v7 = game:GetService("TweenService")
        v34 = game:GetService("UserInputService")
        v31 = ({true})[9]
        v30 = ({true})[9]
        v32 = ({false})[2]
        v35 = ({true})[9]
        v8 = v31
        v9 = v30
        v10 = v32
        v11 = v35
        v12 = nil
        v12 = fns.fn15
        v35 = v6.InputBegan
        v32 = fns.fn16
        v31 = v35:Connect(v32)
        v32 = v6.InputChanged
        v35 = fns.fn14
        v33 = v32:Connect(v35)
        v30 = fns.fn18
        v33 = v34.InputChanged:Connect(v30)
        v13 = game:GetService("VirtualUser")
        v35 = game.Players.LocalPlayer.Idled
        v32 = fns.fn19
        v30 = v35:Connect(v32)
        v35 = game:GetService("RunService")
        v14 = tick()
        v15 = {}
        v30 = fns.fn20
        v31 = v35.RenderStepped:Connect(v30)
        v32 = fns.fn21
        v31 = spawn(v32)
        v16 = 0
        v17 = 0
        v18 = 0
        v31 = getgenv()
        v31.zamanbaslaticisi = true
        v31 = fns.fn12
        v27 = spawn(v31)
    else
        v27 = getgenv()
        v27.AntiAfkExecuted = false
        v27 = getgenv()
        v27.zamanbaslaticisi = false
        v30 = game.CoreGui
        v32 = v30:FindFirstChild("thisoneissocoldww")
        if v32 then
            v30 = game.CoreGui.thisoneissocoldww:Destroy()
        end
    end
end

fns.fn22 = function(v1)
    local v2, ReplicatedStorage, v3, v4, v5
    v2 = v1
    ReplicatedStorage = game:GetService("ReplicatedStorage")
    for k, v in pairs(ReplicatedStorage:GetChildren()) do
        v3 = v
        v5 = v3.Name:match("Frame$")
        if v5 then
            v3.Visible = not v2
        end
    end
end

fns.fn23 = function(v1)
    local v2, v3, v4
    local fns = {}
    fns.fn24 = function()
        local v1, v2, v3, ReplicatedStorage
        while true do
            v1 = _G.AutoSpinWheel
            if _G.AutoSpinWheel then
                v1 = task.wait(0.1)
            end
            if not v1 then
                break
            end
            v1 = ((game:GetService("ReplicatedStorage")).rEvents).openFortuneWheelRemote
            v2 = (game:GetService("ReplicatedStorage")).fortuneWheelChances
            v3 = v1:InvokeServer("openFortuneWheel", v2["Fortune Wheel"])
        end
    end
    v2 = v1
    _G.AutoSpinWheel = v2
    if v2 then
        v3 = fns.fn24
        v4 = spawn(v3)
    end
end

fns.fn25 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13
    v1 = print("Botón presionado: equipando 8 Swift Samurai")
    v3 = (game:GetService("Players")).LocalPlayer
    v2 = game:GetService("ReplicatedStorage")
    v4 = v3:FindFirstChild("petsFolder")
    if not v4 then
        return
    else
        for k, v in pairs(v4:GetChildren()) do
            v5 = v
            v6 = v5:IsA("Folder")
            if v6 then
                for k1, v1 in pairs(v5:GetChildren()) do
                    v7 = v1
                    v9 = v2.rEvents.equipPetEvent:FireServer("unequipPet", v7)
                end
            end
        end
        v10 = task.wait(0.1)
        v6 = 0
        v10 = 8
        for k, v in pairs(v4:GetChildren()) do
            v11 = v
            v12 = v11:IsA("Folder")
            if v12 then
                for k1, v1 in pairs(v11:GetChildren()) do
                    v13 = v1
                    if v13.Name == "Swift Samurai" then
                        v2.rEvents.equipPetEvent:FireServer("equipPet", v13)
                        print("Equipado Swift Samurai #" .. 1)
                        if 1 >= v10 then
                            return
                        end
                    end
                end
            end
        end
        print("Se equiparon " .. (v6 .. " Swift Samurai"))
        return
    end
end

fns.fn26 = function()
    local v1, v3, v4, v5, v6, v7, v8
    v1 = v2
    v3 = v1.Character
    v4 = v1.Character
    v1 = v1.Character
    if v1 then
        v4 = v3:FindFirstChild("HumanoidRootPart")
    end
    if v4 then
        v4 = v3:SetPrimaryPartCFrame(CFrame.new(-8374.25586, 34.5933418, 2932.44995))
        v4 = workspace:FindFirstChild("machinesFolder")
        v5 = v4
        if v4 then
            v5 = v4:FindFirstChild("Jungle Squat")
        end
        if v5 then
            v7 = (v4["Jungle Squat"]):FindFirstChild("interactSeat")
            if v7 then
                v1 = ((game:GetService("ReplicatedStorage")).rEvents).machineInteractRemote:InvokeServer("useMachine", v7)
            end
        end
        v8 = print("[Jungle Squat] Acción ejecutada.")
    else
        v6 = warn("[Jungle Squat] Personaje no encontrado o no tiene HumanoidRootPart.")
    end
end

fns.fn27 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8, v9
    while true do
        v1 = task.wait(1)
        if not v1 then
            break
        end
        v2 = tick()
        v1 = v2 - v23
        v3 = math.floor(v1 / 86400)
        v4 = math.floor(v1 % 86400 / 3600)
        v5 = math.floor(v1 % 3600 / 60)
        v6 = math.floor(v1 % 60)
        v25.Text = string.format("%dd %dh %dm %ds", v3, v4, v5, v6)
        v9 = v22.Value - v24
        v2 = v26
        v7 = tostring(v9)
        v2.Text = "Gained Rebirths: " .. v7
    end
end

fns.fn28 = function(v1)
    local v2, v3, v4
    local fns = {}
    fns.fn29 = function()
        local v1, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17
        local fns = {}
        fns.fn30 = function()
            local v1, v2, v4
            v2 = v3:FindFirstChild("ultimatesFolder")
            v4 = v2
            if v2 then
                v4 = v2:FindFirstChild("Golden Rebirth")
            end
            if v4 then
                return (v2["Golden Rebirth"]).Value
            else
                return 0
            end
        end
        fns.fn31 = function()
            local v1, v2, v5, v6, v7
            v6 = v3.leaderstats.Rebirths.Value
            v2 = 10000 + 5000 * v6
            v7 = v4()
            v5 = v7 >= 1
            if v5 then
                v2 = v2 * (1 - v7 * 0.1)
            end
            return math.floor(v2)
        end
        fns.fn32 = function(v2)
            local v4, v5, v6, v7, v8, v9, v10, v11
            v4 = v2
            v6 = v3:FindFirstChild("petsFolder")
            if not v6 then
                return
            else
                for k, v in pairs(v6:GetChildren()) do
                    v7 = v
                    v8 = v7:IsA("Folder")
                    if v8 then
                        for k1, v1 in pairs(v7:GetChildren()) do
                            v9 = v1
                            if v9.Name == v4 then
                                v10 = v1.rEvents.equipPetEvent:FireServer("equipPet", v9)
                            end
                        end
                    end
                end
                return
            end
        end
        fns.fn33 = function()
            local v2, v4, v5, v6, v7, v8, v9, v10
            v4 = v3:FindFirstChild("petsFolder")
            if not v4 then
                return
            else
                for k, v in pairs(v4:GetChildren()) do
                    v5 = v
                    v6 = v5:IsA("Folder")
                    if v6 then
                        for k1, v1 in pairs(v5:GetChildren()) do
                            v7 = v1
                            v8 = v1.rEvents.equipPetEvent:FireServer("unequipPet", v7)
                        end
                    end
                end
                v10 = task.wait(0.1)
                return
            end
        end
        v1 = ReplicatedStorage
        v3 = v2
        v5 = fns.fn32
        v6 = fns.fn33
        v4 = nil
        v4 = fns.fn30
        v7 = fns.fn31
        while true do
            v8 = getgenv()
            if not v8.AutoFarming then
                break
            end
            v9 = v7()
            v10 = v6()
            v11 = v5("Swift Samurai")
            while true do
                v12 = v3
                v14 = v12.leaderstats.Strength
                v8 = v14.Value < v9
                if v14.Value < v9 then
                    v8 = (getgenv()).AutoFarming
                end
                if not v8 then
                    break
                end
                v14 = 1
                for i = 1, 10 do
                    v12 = v3.muscleEvent:FireServer("rep")
                end
                v16 = task.wait()
            end
            v13 = getgenv()
            if v13.AutoFarming then
                v16 = v6()
                v13 = v5("Tribal Overlord")
                v16 = v3.leaderstats
                v13 = v16.Rebirths
                v8 = v13.Value
                while true do
                    v11 = v1.rEvents.rebirthRemote:InvokeServer("rebirthRequest")
                    v16 = task.wait(0.1)
                    v13 = v3.leaderstats.Rebirths
                    v12 = v13.Value > v8
                    v14 = not (v13.Value > v8)
                    if not (v13.Value > v8) then
                        v13 = getgenv()
                    end
                    if v12 then
                        break
                    end
                end
            end
            v17 = task.wait()
        end
    end
    v2 = v1
    v3 = getgenv()
    v3.AutoFarming = v2
    if v2 then
        v4 = fns.fn29
        v3 = task.spawn(v4)
    end
end

fns.fn34 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8
    local fns = {}
    fns.fn35 = function()
        local v1, v3, v4, v5, v6
        v1 = game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if v1 then
            game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = v2
        end
    end
    if v1 then
        v2 = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
        v5 = getgenv()
        v7 = (game:GetService("RunService")).Heartbeat
        v4 = fns.fn35
        v5.posLock = v7:Connect(v4)
    else
        v8 = getgenv()
        if v8.posLock then
            v7 = (getgenv()).posLock:Disconnect()
            v7 = getgenv()
            v7.posLock = nil
        end
    end
end

fns.fn36 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16
    for k, v in pairs(game:GetDescendants()) do
        v1 = v
        v2 = v1:IsA("ParticleEmitter")
        v3 = v2
        if not v2 then
            v2 = v1:IsA("Smoke")
            if not v2 then
                v2 = v1:IsA("Fire")
                if not v2 then
                    v5 = v1:IsA("Sparkles")
                end
            end
        end
        if v3 then
            v1.Enabled = false
        end
    end
    v4 = game:GetService("Lighting")
    v4.GlobalShadows = false
    v4.FogEnd = 9000000000
    v4.Brightness = 0
    v6 = settings()
    v6.Rendering.QualityLevel = 1
    for k, v in pairs(game:GetDescendants()) do
        v7 = v
        v8 = v7:IsA("Decal")
        v6 = v8
        if not v8 then
            v6 = v7:IsA("Texture")
        end
        if v6 then
            v7.Transparency = 1
        else
            v10 = v7:IsA("BasePart")
            v9 = v10
            if v10 then
                v10 = v7:IsA("MeshPart")
            end
            if v9 then
                v9 = Enum.Material
                v7.Material = v9.SmoothPlastic
                v2 = v7.Parent
                if v7.Parent then
                    v6 = v7.Parent:FindFirstChild("Humanoid")
                    if not v6 then
                        v9 = v7.Parent.Parent:FindFirstChild("Humanoid")
                    end
                end
                if not v2 then
                    v7.Reflectance = 0
                end
            end
        end
    end
    for k, v in pairs(v4:GetChildren()) do
        v12 = v
        v11 = v12:IsA("BlurEffect")
        v13 = v11
        if not v11 then
            v11 = v12:IsA("SunRaysEffect")
            if not v11 then
                v11 = v12:IsA("ColorCorrectionEffect")
                if not v11 then
                    v11 = v12:IsA("BloomEffect")
                    if not v11 then
                        v15 = v12:IsA("DepthOfFieldEffect")
                    end
                end
            end
        end
        if v13 then
            v12.Enabled = false
        end
    end
    v6 = game:GetService("StarterGui")
    v14 = {Title = "Anti Lag Activado", Text = "Full optimization applied!", Duration = 5}
    v13 = v6:SetCore("SendNotification", v14)
end

fns.fn37 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8, v9
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(-8652.8672, 29.2667, 2089.2617)
    v5 = task.wait(0.2)
    v5 = game:GetService("VirtualInputManager")
    v6 = Enum.KeyCode.E
    v7 = v5:SendKeyEvent(true, v6, false, game)
    v8 = task.wait(0.05)
    v1 = Enum.KeyCode.E
    v9 = v5:SendKeyEvent(false, v1, false, game)
    v8 = print("[Jungle Lift] Teletransport ejecutado correctamente.")
end

fns.fn38 = function()
    local v1, t1, v2, v3
    local fns = {}
    fns.fn39 = function()
        local v1, v2, v3, v4
        return (v29.Network.ServerStatsItem["Data Ping"]):GetValue()
    end
    v1 = fns.fn39
    t1 = {pcall(v1)}
    v3 = t1[1]
    t1 = t1[1]
    return v3 or 999
end

fns.fn40 = function()
    local v1, v2, v3, v4, v5
    v1 = v30
    v2 = v1.Character
    if not v1.Character then
        v2 = v30.CharacterAdded:Wait()
    end
    v39 = v2:WaitForChild("HumanoidRootPart", 5)
end

fns.fn41 = function()
    local v1, v2, v3, v4, v5, v6
    v2 = v30:FindFirstChild("petsFolder")
    v3 = v2
    if v2 then
        v3 = v2:FindFirstChild("Unique")
    end
    if v3 then
        for k, v in pairs(v2.Unique:GetChildren()) do
            v4 = v
            if v4.Name == v31 then
                v5 = v28.rEvents.equipPetEvent:FireServer("equipPet", v4)
                break
            end
        end
    end
end

fns.fn42 = function()
    local v1, v2, v3, v4, v5, v6
    v2 = v30:FindFirstChild("Backpack")
    if v2 then
        v4 = v30.Backpack
        for k, v in pairs(v4:GetChildren()) do
            v5 = v
            if v5.Name == v33 then
                v6 = v28.rEvents.eatEvent:FireServer("eat", v5)
                break
            end
        end
    end
end

fns.fn43 = function(v1)
    local v2, v3, v4
    v2 = v82:FindFirstChild(v1)
    if v2 then
        v3 = v75
        v4 = v2.Name
        v3[v4] = true
    end
end

fns.fn44 = function()
    local v1, v2, Players, v3, v4, v5
    v2 = (game:GetService("ReplicatedStorage")).gamepassIds
    v3 = (game:GetService("Players")).LocalPlayer
    for k, v in pairs(v2:GetChildren()) do
        v4 = v
        v5 = Instance.new("IntValue")
        v5.Name = v4.Name
        v5.Value = v4.Value
        v5.Parent = v3.ownedGamepasses
    end
end

fns.fn45 = function(v1, v2)
    local v3, v4, v5
    local fns = {}
    fns.fn46 = function(v1)
        local v2, v3, v4, v5, v6, v7
        local fns = {}
        fns.fn47 = function()
            local v1, v2, v3
            while _G[v128] do
                if not _G[v128] then
                    break
                end
                v3 = v30.muscleEvent:FireServer("rep")
                v2 = task.wait(0.1)
            end
        end
        v2 = v1
        v3 = v128
        _G[v3] = v1
        if v2 then
            v5 = v30.Backpack:FindFirstChild(v127)
            if v5 then
                v6 = v30.Character.Humanoid:EquipTool(v5)
            end
        else
            v7 = v30.Character:FindFirstChild(v127)
            if v7 then
                v7.Parent = v30.Backpack
            end
        end
        v6 = fns.fn47
        v3 = task.spawn(v6)
    end
    v127 = v1
    v128 = v2
    v3 = v27
    v4 = fns.fn46
    v5 = v3:AddSwitch("Auto " .. v127, v4)
end

fns.fn48 = function(v1)
    local v2, v3, v4, v5, v6, v7
    local fns = {}
    fns.fn49 = function()
        local v1, v2, v3, v4
        while _G.fastHitActive do
            if not _G.fastHitActive then
                break
            end
            v2 = v30.Backpack
            v3 = v2:FindFirstChild("Punch")
            if v3 then
                v3.Parent = v30.Character
                v2 = v3:FindFirstChild("attackTime")
                if v2 then
                    v3.attackTime.Value = 0
                end
            end
            v2 = task.wait(0.1)
        end
    end
    fns.fn50 = function()
        local v1, v2, v3, v4, v5, v6
        while _G.fastHitActive do
            if not _G.fastHitActive then
                break
            end
            v3 = v30.muscleEvent:FireServer("punch", "rightHand")
            v3 = v30.muscleEvent:FireServer("punch", "leftHand")
            v5 = v30
            v4 = v5.Character
            if v5.Character then
                v3 = v4:FindFirstChild("Punch")
                if v3 then
                    v6 = v3:Activate()
                end
            end
            v2 = task.wait()
        end
    end
    v2 = v1
    _G.fastHitActive = v2
    if v2 then
        v3 = fns.fn49
        v4 = task.spawn(v3)
        v5 = fns.fn50
        v4 = task.spawn(v5)
    else
        v6 = v30.Character:FindFirstChild("Punch")
        if v6 then
            v6.Parent = v30.Backpack
        end
    end
end

fns.fn51 = function(v1)
    local v2, t1, t2, t3, t4, t5, t6, t7, t8, v3, v4, v5, v6, v7, v8
    v2 = v1
    _G.FastTools = v2
    t1 = {"Punch", "attackTime", v2 and 0 or 0.01}
    t2 = {"Ground Slam", "attackTime", v2 and 0 or 6}
    t3 = {"Stomp", "attackTime", v2 and 0 or 7}
    t4 = {"Handstands", "repTime", v2 and 0 or 1}
    t5 = {"Pushups", "repTime", v2 and 0 or 1}
    t6 = {"Weight", "repTime", v2 and 0 or 1}
    t7 = {"Situps", "repTime", v2 and 0 or 1}
    t8 = {t1, t2, t3, t4, t5, t6, t7}
    t6 = v30:WaitForChild("Backpack")
    for i, v in ipairs(t8) do
        v3 = v
        t2 = t6:FindFirstChild(v[1])
        t1 = t2
        if t2 then
            t1 = t2:FindFirstChild(v3[2])
        end
        if t1 then
            t1 = t2[v3[2]]
            t1.Value = v3[3]
        end
        v5 = v30
        v6 = v5.Character
        if v5.Character then
            v6 = v30.Character:FindFirstChild(v3[1])
        end
        v8 = v6
        if v6 then
            v8 = v6:FindFirstChild(v3[2])
        end
        if v8 then
            v8 = v6[v3[2]]
            v8.Value = v3[3]
        end
    end
end

fns.fn52 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8
    v2 = game.Players.LocalPlayer
    v3 = v2.Backpack
    for k, v in pairs(v3:GetChildren()) do
        v4 = v
        v2 = v4.Name
        v5 = v2 == "Punch"
        v2 = v2 == "Punch"
        if v2 then
            v5 = game.Players.LocalPlayer.Character:FindFirstChild("Humanoid")
        end
        if v5 then
            v7 = game.Players.LocalPlayer
            v7 = v7.Character.Humanoid:EquipTool(v4)
        end
    end
    v6 = ((game:GetService("Players")).LocalPlayer).muscleEvent:FireServer("punch", "leftHand")
    v6 = ((game:GetService("Players")).LocalPlayer).muscleEvent:FireServer("punch", "rightHand")
end

fns.fn53 = function(v1)
    local v2, v3, v4, v5
    local fns = {}
    fns.fn54 = function()
        local v1, v2, Players, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12
        while true do
            v1 = getgenv()
            if not v1.autoFarm then
                break
            end
            v2 = task.wait()
            Players = game:GetService("Players")
            v4 = Players.LocalPlayer.Durability
            if v4.Value >= 0 then
                v1 = game:GetService("Workspace")
                v5 = v1.machinesFolder
                for k, v in pairs(v5:GetDescendants()) do
                    v6 = v
                    v1 = v6.Name
                    v2 = v1 == "neededDurability"
                    v1 = v1 == "neededDurability"
                    if v1 then
                        if v6.Value == 0 then
                            v7 = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")
                            if v7 then
                                v9 = game.Players.LocalPlayer.Character:FindFirstChild("RightHand")
                            end
                        end
                    end
                    if v2 then
                        v1 = v6.Parent.Rock
                        v9 = ((game:GetService("Players")).LocalPlayer).Character
                        v9 = firetouchinterest(v1, v9.RightHand, 0)
                        v10 = v6.Parent.Rock
                        v1 = ((game:GetService("Players")).LocalPlayer).Character
                        v1 = firetouchinterest(v10, v1.RightHand, 0.01)
                        v8 = v6.Parent.Rock
                        v10 = ((game:GetService("Players")).LocalPlayer).Character
                        v10 = firetouchinterest(v8, v10.LeftHand, 0)
                        v7 = v6.Parent.Rock
                        v8 = ((game:GetService("Players")).LocalPlayer).Character
                        v8 = firetouchinterest(v7, v8.LeftHand, 0.01)
                        v12 = v48()
                    end
                end
            end
        end
    end
    v2 = v1
    v3 = "selectrock"
    _G[v3] = "Tiny Island Rock"
    v4 = getgenv()
    v4.autoFarm = v2
    if v2 then
        v4 = fns.fn54
        v5 = spawn(v4)
    end
end

fns.fn55 = function(v1)
    local v2, v3, v4, v5
    local fns = {}
    fns.fn56 = function()
        local v1, v2, Players, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12
        while true do
            v1 = getgenv()
            if not v1.autoFarm then
                break
            end
            v2 = task.wait()
            Players = game:GetService("Players")
            v4 = Players.LocalPlayer.Durability
            if v4.Value >= 100 then
                v1 = game:GetService("Workspace")
                v5 = v1.machinesFolder
                for k, v in pairs(v5:GetDescendants()) do
                    v6 = v
                    v1 = v6.Name
                    v2 = v1 == "neededDurability"
                    v1 = v1 == "neededDurability"
                    if v1 then
                        if v6.Value == 100 then
                            v7 = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")
                            if v7 then
                                v9 = game.Players.LocalPlayer.Character:FindFirstChild("RightHand")
                            end
                        end
                    end
                    if v2 then
                        v1 = v6.Parent.Rock
                        v9 = ((game:GetService("Players")).LocalPlayer).Character
                        v9 = firetouchinterest(v1, v9.RightHand, 0)
                        v10 = v6.Parent.Rock
                        v1 = ((game:GetService("Players")).LocalPlayer).Character
                        v1 = firetouchinterest(v10, v1.RightHand, 1)
                        v8 = v6.Parent.Rock
                        v10 = ((game:GetService("Players")).LocalPlayer).Character
                        v10 = firetouchinterest(v8, v10.LeftHand, 0)
                        v7 = v6.Parent.Rock
                        v8 = ((game:GetService("Players")).LocalPlayer).Character
                        v8 = firetouchinterest(v7, v8.LeftHand, 1)
                        v12 = v48()
                    end
                end
            end
        end
    end
    v2 = v1
    v3 = "selectrock"
    _G[v3] = "Starter Island Rock"
    v4 = getgenv()
    v4.autoFarm = v2
    if v2 then
        v4 = fns.fn56
        v5 = spawn(v4)
    end
end

fns.fn57 = function(v1)
    local v2, v3, v4, v5
    local fns = {}
    fns.fn58 = function()
        local v1, v2, Players, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12
        while true do
            v1 = getgenv()
            if not v1.autoFarm then
                break
            end
            v2 = task.wait()
            Players = game:GetService("Players")
            v4 = Players.LocalPlayer.Durability
            if v4.Value >= 5000 then
                v1 = game:GetService("Workspace")
                v5 = v1.machinesFolder
                for k, v in pairs(v5:GetDescendants()) do
                    v6 = v
                    v1 = v6.Name
                    v2 = v1 == "neededDurability"
                    v1 = v1 == "neededDurability"
                    if v1 then
                        if v6.Value == 5000 then
                            v7 = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")
                            if v7 then
                                v9 = game.Players.LocalPlayer.Character:FindFirstChild("RightHand")
                            end
                        end
                    end
                    if v2 then
                        v1 = v6.Parent.Rock
                        v9 = ((game:GetService("Players")).LocalPlayer).Character
                        v9 = firetouchinterest(v1, v9.RightHand, 0)
                        v10 = v6.Parent.Rock
                        v1 = ((game:GetService("Players")).LocalPlayer).Character
                        v1 = firetouchinterest(v10, v1.RightHand, 1)
                        v8 = v6.Parent.Rock
                        v10 = ((game:GetService("Players")).LocalPlayer).Character
                        v10 = firetouchinterest(v8, v10.LeftHand, 0)
                        v7 = v6.Parent.Rock
                        v8 = ((game:GetService("Players")).LocalPlayer).Character
                        v8 = firetouchinterest(v7, v8.LeftHand, 1)
                        v12 = v48()
                    end
                end
            end
        end
    end
    v2 = v1
    v3 = "selectrock"
    _G[v3] = "Legend Beach Rock"
    v4 = getgenv()
    v4.autoFarm = v2
    if v2 then
        v4 = fns.fn58
        v5 = spawn(v4)
    end
end

fns.fn59 = function(v1)
    local v2, v3, v4, v5
    local fns = {}
    fns.fn60 = function()
        local v1, v2, Players, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12
        while true do
            v1 = getgenv()
            if not v1.autoFarm then
                break
            end
            v2 = task.wait()
            Players = game:GetService("Players")
            v4 = Players.LocalPlayer.Durability
            if v4.Value >= 150000 then
                v1 = game:GetService("Workspace")
                v5 = v1.machinesFolder
                for k, v in pairs(v5:GetDescendants()) do
                    v6 = v
                    v1 = v6.Name
                    v2 = v1 == "neededDurability"
                    v1 = v1 == "neededDurability"
                    if v1 then
                        if v6.Value == 150000 then
                            v7 = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")
                            if v7 then
                                v9 = game.Players.LocalPlayer.Character:FindFirstChild("RightHand")
                            end
                        end
                    end
                    if v2 then
                        v1 = v6.Parent.Rock
                        v9 = ((game:GetService("Players")).LocalPlayer).Character
                        v9 = firetouchinterest(v1, v9.RightHand, 0)
                        v10 = v6.Parent.Rock
                        v1 = ((game:GetService("Players")).LocalPlayer).Character
                        v1 = firetouchinterest(v10, v1.RightHand, 1)
                        v8 = v6.Parent.Rock
                        v10 = ((game:GetService("Players")).LocalPlayer).Character
                        v10 = firetouchinterest(v8, v10.LeftHand, 0)
                        v7 = v6.Parent.Rock
                        v8 = ((game:GetService("Players")).LocalPlayer).Character
                        v8 = firetouchinterest(v7, v8.LeftHand, 1)
                        v12 = v48()
                    end
                end
            end
        end
    end
    v2 = v1
    v3 = "selectrock"
    _G[v3] = "Frost Gym Rock"
    v4 = getgenv()
    v4.autoFarm = v2
    if v2 then
        v4 = fns.fn60
        v5 = spawn(v4)
    end
end

fns.fn61 = function(v1)
    local v2, v3, v4, v5
    local fns = {}
    fns.fn62 = function()
        local v1, v2, Players, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12
        while true do
            v1 = getgenv()
            if not v1.autoFarm then
                break
            end
            v2 = task.wait()
            Players = game:GetService("Players")
            v4 = Players.LocalPlayer.Durability
            if v4.Value >= 400000 then
                v1 = game:GetService("Workspace")
                v5 = v1.machinesFolder
                for k, v in pairs(v5:GetDescendants()) do
                    v6 = v
                    v1 = v6.Name
                    v2 = v1 == "neededDurability"
                    v1 = v1 == "neededDurability"
                    if v1 then
                        if v6.Value == 400000 then
                            v7 = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")
                            if v7 then
                                v9 = game.Players.LocalPlayer.Character:FindFirstChild("RightHand")
                            end
                        end
                    end
                    if v2 then
                        v1 = v6.Parent.Rock
                        v9 = ((game:GetService("Players")).LocalPlayer).Character
                        v9 = firetouchinterest(v1, v9.RightHand, 0)
                        v10 = v6.Parent.Rock
                        v1 = ((game:GetService("Players")).LocalPlayer).Character
                        v1 = firetouchinterest(v10, v1.RightHand, 1)
                        v8 = v6.Parent.Rock
                        v10 = ((game:GetService("Players")).LocalPlayer).Character
                        v10 = firetouchinterest(v8, v10.LeftHand, 0)
                        v7 = v6.Parent.Rock
                        v8 = ((game:GetService("Players")).LocalPlayer).Character
                        v8 = firetouchinterest(v7, v8.LeftHand, 1)
                        v12 = v48()
                    end
                end
            end
        end
    end
    v2 = v1
    v3 = "selectrock"
    _G[v3] = "Mythical Gym Rock"
    v4 = getgenv()
    v4.autoFarm = v2
    if v2 then
        v4 = fns.fn62
        v5 = spawn(v4)
    end
end

fns.fn63 = function(v1)
    local v2, v3, v4, v5
    local fns = {}
    fns.fn64 = function()
        local v1, v2, Players, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12
        while true do
            v1 = getgenv()
            if not v1.autoFarm then
                break
            end
            v2 = task.wait()
            Players = game:GetService("Players")
            v4 = Players.LocalPlayer.Durability
            if v4.Value >= 750000 then
                v1 = game:GetService("Workspace")
                v5 = v1.machinesFolder
                for k, v in pairs(v5:GetDescendants()) do
                    v6 = v
                    v1 = v6.Name
                    v2 = v1 == "neededDurability"
                    v1 = v1 == "neededDurability"
                    if v1 then
                        if v6.Value == 750000 then
                            v7 = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")
                            if v7 then
                                v9 = game.Players.LocalPlayer.Character:FindFirstChild("RightHand")
                            end
                        end
                    end
                    if v2 then
                        v1 = v6.Parent.Rock
                        v9 = ((game:GetService("Players")).LocalPlayer).Character
                        v9 = firetouchinterest(v1, v9.RightHand, 0)
                        v10 = v6.Parent.Rock
                        v1 = ((game:GetService("Players")).LocalPlayer).Character
                        v1 = firetouchinterest(v10, v1.RightHand, 1)
                        v8 = v6.Parent.Rock
                        v10 = ((game:GetService("Players")).LocalPlayer).Character
                        v10 = firetouchinterest(v8, v10.LeftHand, 0)
                        v7 = v6.Parent.Rock
                        v8 = ((game:GetService("Players")).LocalPlayer).Character
                        v8 = firetouchinterest(v7, v8.LeftHand, 1)
                        v12 = v48()
                    end
                end
            end
        end
    end
    v2 = v1
    v3 = "selectrock"
    _G[v3] = "Eternal Gym Rock"
    v4 = getgenv()
    v4.autoFarm = v2
    if v2 then
        v4 = fns.fn64
        v5 = spawn(v4)
    end
end

fns.fn65 = function(v1)
    local v2, v3, v4, v5
    local fns = {}
    fns.fn66 = function()
        local v1, v2, Players, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12
        while true do
            v1 = getgenv()
            if not v1.autoFarm then
                break
            end
            v2 = task.wait()
            Players = game:GetService("Players")
            v4 = Players.LocalPlayer.Durability
            if v4.Value >= 1000000 then
                v1 = game:GetService("Workspace")
                v5 = v1.machinesFolder
                for k, v in pairs(v5:GetDescendants()) do
                    v6 = v
                    v1 = v6.Name
                    v2 = v1 == "neededDurability"
                    v1 = v1 == "neededDurability"
                    if v1 then
                        if v6.Value == 1000000 then
                            v7 = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")
                            if v7 then
                                v9 = game.Players.LocalPlayer.Character:FindFirstChild("RightHand")
                            end
                        end
                    end
                    if v2 then
                        v1 = v6.Parent.Rock
                        v9 = ((game:GetService("Players")).LocalPlayer).Character
                        v9 = firetouchinterest(v1, v9.RightHand, 0)
                        v10 = v6.Parent.Rock
                        v1 = ((game:GetService("Players")).LocalPlayer).Character
                        v1 = firetouchinterest(v10, v1.RightHand, 1)
                        v8 = v6.Parent.Rock
                        v10 = ((game:GetService("Players")).LocalPlayer).Character
                        v10 = firetouchinterest(v8, v10.LeftHand, 0)
                        v7 = v6.Parent.Rock
                        v8 = ((game:GetService("Players")).LocalPlayer).Character
                        v8 = firetouchinterest(v7, v8.LeftHand, 1)
                        v12 = v48()
                    end
                end
            end
        end
    end
    v2 = v1
    v3 = "selectrock"
    _G[v3] = "Legend Gym Rock"
    v4 = getgenv()
    v4.autoFarm = v2
    if v2 then
        v4 = fns.fn66
        v5 = spawn(v4)
    end
end

fns.fn67 = function(v1)
    local v2, v3, v4, v5
    local fns = {}
    fns.fn68 = function()
        local v1, v2, Players, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12
        while true do
            v1 = getgenv()
            if not v1.autoFarm then
                break
            end
            v2 = task.wait()
            Players = game:GetService("Players")
            v4 = Players.LocalPlayer.Durability
            if v4.Value >= 5000000 then
                v1 = game:GetService("Workspace")
                v5 = v1.machinesFolder
                for k, v in pairs(v5:GetDescendants()) do
                    v6 = v
                    v1 = v6.Name
                    v2 = v1 == "neededDurability"
                    v1 = v1 == "neededDurability"
                    if v1 then
                        if v6.Value == 5000000 then
                            v7 = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")
                            if v7 then
                                v9 = game.Players.LocalPlayer.Character:FindFirstChild("RightHand")
                            end
                        end
                    end
                    if v2 then
                        v1 = v6.Parent.Rock
                        v9 = ((game:GetService("Players")).LocalPlayer).Character
                        v9 = firetouchinterest(v1, v9.RightHand, 0)
                        v10 = v6.Parent.Rock
                        v1 = ((game:GetService("Players")).LocalPlayer).Character
                        v1 = firetouchinterest(v10, v1.RightHand, 1)
                        v8 = v6.Parent.Rock
                        v10 = ((game:GetService("Players")).LocalPlayer).Character
                        v10 = firetouchinterest(v8, v10.LeftHand, 0)
                        v7 = v6.Parent.Rock
                        v8 = ((game:GetService("Players")).LocalPlayer).Character
                        v8 = firetouchinterest(v7, v8.LeftHand, 1)
                        v12 = v48()
                    end
                end
            end
        end
    end
    v2 = v1
    v3 = "selectrock"
    _G[v3] = "Muscle King Gym Rock"
    v4 = getgenv()
    v4.autoFarm = v2
    if v2 then
        v4 = fns.fn68
        v5 = spawn(v4)
    end
end

fns.fn69 = function(v1)
    local v2, v3, v4, v5
    local fns = {}
    fns.fn70 = function()
        local v1, v2, Players, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12
        while true do
            v1 = getgenv()
            if not v1.autoFarm then
                break
            end
            v2 = task.wait()
            Players = game:GetService("Players")
            v4 = Players.LocalPlayer.Durability
            if v4.Value >= 10000000 then
                v1 = game:GetService("Workspace")
                v5 = v1.machinesFolder
                for k, v in pairs(v5:GetDescendants()) do
                    v6 = v
                    v1 = v6.Name
                    v2 = v1 == "neededDurability"
                    v1 = v1 == "neededDurability"
                    if v1 then
                        if v6.Value == 10000000 then
                            v7 = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")
                            if v7 then
                                v9 = game.Players.LocalPlayer.Character:FindFirstChild("RightHand")
                            end
                        end
                    end
                    if v2 then
                        v1 = v6.Parent.Rock
                        v9 = ((game:GetService("Players")).LocalPlayer).Character
                        v9 = firetouchinterest(v1, v9.RightHand, 0)
                        v10 = v6.Parent.Rock
                        v1 = ((game:GetService("Players")).LocalPlayer).Character
                        v1 = firetouchinterest(v10, v1.RightHand, 1)
                        v8 = v6.Parent.Rock
                        v10 = ((game:GetService("Players")).LocalPlayer).Character
                        v10 = firetouchinterest(v8, v10.LeftHand, 0)
                        v7 = v6.Parent.Rock
                        v8 = ((game:GetService("Players")).LocalPlayer).Character
                        v8 = firetouchinterest(v7, v8.LeftHand, 1)
                        v12 = v48()
                    end
                end
            end
        end
    end
    v2 = v1
    v3 = "selectrock"
    _G[v3] = "Ancient Jungle Rock"
    v4 = getgenv()
    v4.autoFarm = v2
    if v2 then
        v4 = fns.fn70
        v5 = spawn(v4)
    end
end

fns.fn71 = function(v1)
    local v2, v3
    local fns = {}
    fns.fn72 = function()
        local v1, t1, v2, v3, v4, v5, v6, v7, v8, v9
        while true do
            v1 = getgenv()
            if not v1[v129] then
                break
            end
            t1 = {}
            for k, v in pairs(v49) do
                v2 = k
                for k1, v1 in pairs(v3[2]) do
                    v4 = v1
                    if v129 == v2 .. k1 then
                        v5 = table.insert(t1, v4)
                    end
                end
            end
            v3 = #t1 > 0
            if #t1 > 0 then
                v7 = game.Players.LocalPlayer
                if v7.Character then
                    v5 = game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                end
            end
            if v3 then
                game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = t1[1]
            end
            v3 = task.wait(0.1)
        end
    end
    v129 = v1
    v2 = fns.fn72
    v3 = task.spawn(v2)
end

fns.fn73 = function(v1)
    local v2, v3, v4, v5, v6, v7, t1, v8, StarterGui
    v2 = tonumber(v1)
    v3 = v2
    if v3 then
        v4 = "targetRebirthValue"
        _G[v4] = v2
        v5 = updateStats()
        v4 = game:GetService("StarterGui")
        v6 = tostring(targetRebirthValue)
        v7 = "Nuevo objetivo: " .. (v6 .. " renacimientos")
        t1 = {Title = "Objetivo Actualizado", Text = v7, Duration = 0}
        v8 = v4:SetCore("SendNotification", t1)
    else
        StarterGui = game:GetService("StarterGui")
        v4 = {Title = "Entrada Inválida", Text = "Por favor ingresa un número válido mayor que 0", Duration = 0}
        v8 = StarterGui:SetCore("SendNotification", v4)
    end
end

fns.fn74 = function(v1)
    local v2, v3, v4, v5, v6
    local fns = {}
    fns.fn75 = function()
        local v1, v2, v3, v4, v5, StarterGui, v6, v7
        while true do
            v1 = _G.targetRebirthActive
            if _G.targetRebirthActive then
                v1 = wait(0.1)
            end
            if not v1 then
                break
            end
            v4 = game.Players.LocalPlayer
            v5 = v4.leaderstats
            v2 = v5.Rebirths
            v1 = v2.Value
            if v1 >= targetRebirthValue then
                v2 = targetSwitch:Set(false)
                _G.targetRebirthActive = false
                StarterGui = game:GetService("StarterGui")
                v6 = tostring(targetRebirthValue)
                v7 = "Has alcanzado " .. (v6 .. " renacimientos")
                v4 = {Title = "¡Objetivo Alcanzado!", Text = v7, Duration = 5}
                v5 = StarterGui:SetCore("SendNotification", v4)
            else
                v5 = ((game:GetService("ReplicatedStorage")).rEvents).rebirthRemote:InvokeServer("rebirthRequest")
                continue
            end
            break
        end
    end
    v2 = v1
    _G.targetRebirthActive = v2
    if v2 then
        v3 = _G.infiniteRebirthActive
        if v3 then
            v4 = v50:Set(false)
            _G.infiniteRebirthActive = false
        end
        v5 = fns.fn75
        v6 = spawn(v5)
    end
end

fns.fn76 = function(v1)
    local v2, v3, v4, v5, v6
    local fns = {}
    fns.fn77 = function()
        local v1, v2, v3
        while true do
            v1 = _G.infiniteRebirthActive
            if _G.infiniteRebirthActive then
                v1 = wait(0.1)
            end
            if not v1 then
                break
            end
            v3 = ((game:GetService("ReplicatedStorage")).rEvents).rebirthRemote:InvokeServer("rebirthRequest")
        end
    end
    v2 = v1
    _G.infiniteRebirthActive = v2
    if v2 then
        v3 = _G.targetRebirthActive
        if v3 then
            v4 = v51:Set(false)
            _G.targetRebirthActive = false
        end
        v5 = fns.fn77
        v6 = spawn(v5)
    end
end

fns.fn78 = function(v1)
    local v2, v3, v4
    local fns = {}
    fns.fn79 = function()
        local v1, v2, v3
        while true do
            v1 = _G.autoSizeActive
            if _G.autoSizeActive then
                v1 = wait()
            end
            if not v1 then
                break
            end
            v3 = ((game:GetService("ReplicatedStorage")).rEvents).changeSpeedSizeRemote:InvokeServer("changeSize", 1)
        end
    end
    v2 = v1
    _G.autoSizeActive = v2
    if v2 then
        v3 = fns.fn79
        v4 = spawn(v3)
    end
end

fns.fn80 = function(v1)
    local v2, v3, v4
    local fns = {}
    fns.fn81 = function()
        local v1, v2, v3
        while true do
            v1 = _G.teleportActive
            if _G.teleportActive then
                v1 = wait()
            end
            if not v1 then
                break
            end
            v2 = game.Players.LocalPlayer
            if v2.Character then
                v2 = game.Players.LocalPlayer.Character:MoveTo(Vector3.new(-8646, 17, -5738))
            end
        end
    end
    v2 = v1
    _G.teleportActive = v2
    if v2 then
        v3 = fns.fn81
        v4 = spawn(v3)
    end
end

fns.fn82 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8, v9, v10, v11
    v2 = v1
    v3 = v1 < 0
    v4 = math.abs(v2)
    v2 = v4
    if v4 >= 1000000000000000 then
        v5 = v3
        v6 = v5
        v7 = string.format("%.2fQa", v2 / 1000000000000000)
        return v6 .. v7
    elseif v2 >= 1000000000000 then
        v7 = v3
        v8 = v7
        v9 = string.format("%.2fT", v2 / 1000000000000)
        return v8 .. v9
    elseif v2 >= 1000000000 then
        v9 = v3
        v6 = v9
        v10 = string.format("%.2fB", v2 / 1000000000)
        return v6 .. v10
    elseif v2 >= 1000000 then
        v10 = v3
        v8 = v10
        v11 = string.format("%.2fM", v2 / 1000000)
        return v8 .. v11
    elseif v2 >= 1000 then
        v11 = v3
        v6 = v11
        v5 = string.format("%.2fK", v2 / 1000)
        return v6 .. v5
    else
        v5 = v3
        v8 = v5
        v7 = string.format("%.2f", v2)
        return v8 .. v7
    end
end

fns.fn83 = function()
    local v1, v2, v3, v4, v5, v6, t1, t2, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29
    v1 = tick()
    while true do
        v2 = tick()
        v4 = v54.Value
        v5 = v55.Value
        v6 = not v65
        if v6 then
            v65 = true
            v62 = tick()
            v66 = {}
            v67 = {}
        end
        if v65 then
            v7 = v2 - v62
            v8 = math.floor(v7 / 86400)
            v9 = math.floor(v7 % 86400 / 3600)
            v10 = math.floor(v7 % 3600 / 60)
            v11 = math.floor(v7 % 60)
            v57.Text = string.format("Fast Rep Time: %dd %dh %dm %ds", v8, v9, v10, v11)
            v15 = v4 - v63
            v12 = v5 - v64
            v14 = v60
            v16 = v56(v4)
            v17 = v56(v15)
            v14.Text = "Strength: " .. (v16 .. (" | Gained: " .. v17))
            v13 = v61
            v18 = v56(v5)
            v19 = v56(v12)
            v13.Text = "Durability: " .. (v18 .. (" | Gained: " .. v19))
            v20 = table.insert
            v21 = v66
            v13 = {time = v2, value = v4}
            v16 = v20(v21, v13)
            v13 = table.insert
            v20 = v67
            v21 = {time = v2, value = v5}
            v22 = v13(v20, v21)
            while true do
                v21 = #v66 > 0
                if not v21 then
                    break
                end
                v18 = table.remove(v66, 1)
            end
            while true do
                v22 = #v67 > 0
                if not v22 then
                    break
                end
                v16 = table.remove(v67, 1)
            end
            if v2 - v1 >= v68 then
                if #v66 >= 2 then
                    v16 = (v66[#v66]).value
                    v22 = v66[1]
                    v16 = (v16 - v22.value) / v68
                    v17 = math.floor(v16 * 3600)
                    v22 = math.floor(v16 * 86400)
                    v20 = math.floor(v16 * 604800)
                    v19 = math.floor(v16 * 2592000)
                    v13 = v58
                    v23 = v56(v17)
                    local v30 = v56(v22)
                    v24 = v56(v20)
                    v25 = v56(v19)
                    v13.Text = "Strength Rate: " .. (v23 .. ("/Hour | " .. (v30 .. ("/Day | " .. (v24 .. ("/Week | " .. (v25 .. "/Month")))))))
                end
                if #v67 >= 2 then
                    v13 = (v67[#v67]).value
                    v26 = v67[1]
                    v13 = (v13 - v26.value) / v68
                    v14 = math.floor(v13 * 3600)
                    v26 = math.floor(v13 * 86400)
                    v27 = math.floor(v13 * 604800)
                    local v31 = math.floor(v13 * 2592000)
                    v28 = v56(v14)
                    local v32 = v56(v26)
                    local v33 = v56(v27)
                    v29 = v56(v31)
                    v59.Text = "Durability Rate: " .. (v28 .. ("/Hour | " .. (v32 .. ("/Day | " .. (v33 .. ("/Week | " .. (v29 .. "/Month")))))))
                end
            end
        end
        task.wait(0.05)
    end
end

fns.fn84 = function(v1)
    local v2, t1, v3, v4, v5, v6, v7
    v2 = v1
    t1 = {T = 1000000000000, Q = 1000000000000000, B = 1000000000}
    v2 = v2:upper()
    for k, v in pairs(t1) do
        v4 = v
        v5 = v2:find(k)
        if v5 then
            v6 = tonumber(v2:match("(%d+%.?%d*)"))
            if v6 then
                v69 = v6 * v4
                return
            end
        end
    end
    v7 = tonumber(v2:match("(%d+%.?%d*)"))
    v69 = v7 or 0
end

fns.fn85 = function(v1)
    local v2, v3, v4
    local fns = {}
    fns.fn86 = function()
        local v1, v2, v3, v4
        while v88 do
            v1 = ((game:GetService("ReplicatedStorage")).rEvents).brawlEvent:FireServer("joinBrawl")
            v4 = task.wait()
        end
    end
    v2 = v1
    v88 = v1
    if v2 then
        v3 = fns.fn86
        v4 = task.spawn(v3)
    end
end

fns.fn87 = function(v1)
    local v2, v3, v4, v5, v6, v7
    local fns = {}
    fns.fn88 = function()
        local v1, v2, v3, v4
        while _G.autoPunchActive do
            v2 = v83.Backpack
            v3 = v2:FindFirstChild("Punch")
            if v3 then
                v3.Parent = v83.Character
                v2 = v3:FindFirstChild("attackTime")
                if v2 then
                    v3.attackTime.Value = 0
                end
            end
            v4 = task.wait()
        end
    end
    fns.fn89 = function()
        local v1, v2, v3, v4, v5
        while _G.autoPunchActive do
            v1 = v83
            v2 = v1.Character
            if v1.Character then
                v2 = v83.Character:FindFirstChild("Punch")
            end
            if v2 then
                v5 = v2:Activate()
            end
            v1 = task.wait()
        end
    end
    v2 = v1
    _G.autoPunchActive = v2
    if v2 then
        v3 = fns.fn88
        v4 = task.spawn(v3)
        v5 = fns.fn89
        v4 = task.spawn(v5)
    else
        v3 = v83
        v5 = v3.Character
        if v3.Character then
            v5 = v83.Character:FindFirstChild("Punch")
        end
        if v5 then
            v5.Parent = v83.Backpack
        end
    end
end

fns.fn90 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18
    if v69 <= 0 then
        v71.Text = "Enter a valid value."
        for i = 1, 8 do
            v3 = v70[i]
            v4 = string.format
            v3.Text = v4("%d pack(s): -", i)
        end
        return
    else
        v71.Text = ""
        v1 = v69 * 0.1
        v2 = 0.335
        for i = 1, 8 do
            v8 = i
            v6 = v1 * (1 + i * v2)
            if v1 * (1 + i * v2) >= 1000000000000000 then
                v4 = string.format("%.3f Qa", v6 / 1000000000000000)
            elseif v6 >= 1000000000000 then
                v4 = string.format("%.2f T", v6 / 1000000000000)
            elseif v6 >= 1000000000 then
                v4 = string.format("%.2f B", v6 / 1000000000)
            else
                v4 = tostring(math.floor(v6))
            end
            v14 = v70[v8]
            v15 = string.format
            v14.Text = v15("%d pack(s): %s", v8, v4)
        end
        return
    end
end

fns.fn91 = function(v1)
    local v2, t1, v3, v4, v5, v6, v7
    v2 = v1
    t1 = {T = 1000000000000, Q = 1000000000000000, B = 1000000000}
    v2 = v2:upper()
    for k, v in pairs(t1) do
        v4 = v
        v5 = v2:find(k)
        if v5 then
            v6 = tonumber(v2:match("(%d+%.?%d*)"))
            if v6 then
                v72 = v6 * v4
                return
            end
        end
    end
    v7 = tonumber(v2:match("(%d+%.?%d*)"))
    v72 = v7 or 0
end

fns.fn92 = function()
    local v1
    v89 = false
    v90 = nil
    v1 = print("Stopped following")
end

fns.fn93 = function()
    local v1, v3, v4, v5, v6
    v1 = v2
    v3 = v1.Character
    if not v1.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v11 = v3:WaitForChild("HumanoidRootPart", 5)
end

fns.fn94 = function(v1)
    local v2, v3
    v2 = v1
    v124 = v1
    if v2 then
        v3 = v123(4)
    end
end

fns.fn95 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(1947, 2, 6191)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Secret Area", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn96 = function(v1)
    local v2, v3, v4, v5, v6, v7
    v2 = v1
    v111 = v1
    v3 = v110(v2)
    v4 = print
    v5 = "Pet selected: "
    v6 = " (Found in: "
    v7 = v3
    v5 = v4(v5 .. (v2 .. (v6 .. (v7 .. ")"))))
end

fns.fn97 = function(v1)
    local v2, v3
    local fns = {}
    fns.fn98 = function()
        local v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12
        local fns = {}
        fns.fn99 = function()
            local v4, v5, v6
            v4 = firetouchinterest(v1, v3, 1)
            v5 = firetouchinterest(v2, v3, 1)
            v6 = firetouchinterest(v1, v3, 0)
            v4 = firetouchinterest(v2, v3, 0)
        end
        while v78 do
            v4 = v83
            v5 = v4.Character
            if not v4.Character then
                v5 = v83.CharacterAdded:Wait()
            end
            v7 = v83
            v9 = v7.Backpack:FindFirstChild("Punch")
            v4 = v9
            if v9 then
                v6 = v5:FindFirstChild("Punch")
            end
            if v4 then
                v9.Parent = v5
            end
            v1 = v5:WaitForChild("RightHand", 5)
            v2 = v5:WaitForChild("LeftHand", 5)
            v8 = v1
            if v8 then
                for i, v in ipairs(v76) do
                    v7 = v82:FindFirstChild(v)
                    v8 = v7
                    if v8 then
                        v8 = v7.Character
                        if v7.Character then
                            v8 = v7.Character:FindFirstChild("HumanoidRootPart")
                        end
                        v3 = v8
                        if v3 then
                            v11 = fns.fn99
                            v12 = pcall(v11)
                        end
                    end
                end
            end
            v11 = task.wait(0.05)
        end
    end
    v78 = v1
    v2 = fns.fn98
    v3 = task.spawn(v2)
end

fns.fn100 = function(v1)
    local v2, v3, v4
    v3 = (tostring(v1)):reverse()
    return ((v3:gsub("(%d%d%d)", "%1,")):reverse()):gsub("^,", "")
end

fns.fn101 = function(v1)
    local v2, v3, v4
    v2 = v1
    v3 = v94(v1)
    v4 = v95(v2)
    return "[ " .. (v3 .. (" | " .. (v4 .. " ]")))
end

fns.fn102 = function(v1)
    local v2, t1, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13
    v2 = v1
    t1 = {}
    for i, v in ipairs(t2) do
        v3 = v
        v4 = table.insert(t1, v3)
    end
    v4 = 2
    v5 = -1
    for i = #t1, 2, -1 do
        v7 = math.random(i)
        v8 = t1[i]
        t1[i] = t1[v7]
        t1[v7] = v8
    end
    v6 = math.min(v2, #t1)
    v8 = false
    for i = 1, math.min(v2, #t1) do
        v10 = i
        v4 = v53.Character
        v12 = v4:FindFirstChild(t1[i])
        v5 = v12
        if not v12 then
            v5 = v53.Backpack:FindFirstChild(t1[v10])
        end
        if v5 then
            v12 = v122(t1[v10])
            v4 = v53.muscleEvent:FireServer(v12, v5)
        end
    end
end

fns.fn103 = function()
    local v1, v2, v3, v4, v5, v6
    v1 = v114
    if v1 then
        for i = 1, v115 do
            v2 = v82.LocalPlayer.consumablesFolder:FindFirstChild("Protein Egg")
            if v2 then
                v4 = v109.rEvents.giftRemote:InvokeServer("giftRequest", v114, v2)
                v6 = task.wait(0.1)
            end
        end
    end
end

fns.fn104 = function(v1)
    local v2, v3, t1, v4
    v93 = v1:match("| (.+)")
    t1 = {}
    v4 = "previousValues"
    _G[v4] = t1
end

fns.fn105 = function(v1)
    local v2, t1, v3, v4, v5, v6, v7
    v2 = v1
    t1 = {}
    for v in v2:gmatch("%S+") do
        v4 = table.insert(t1, v:lower())
    end
    for i = 2, #t1 do
        v6 = (t1[i]:sub(1, 1)):upper()
        v7 = t1[i]:sub(2)
        t1[i] = v6 .. v7
    end
    return table.concat(t1)
end

fns.fn106 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8, v9, v10
    v2 = v1
    v3 = v83
    v4 = v3.Character
    v5 = v2.Character
    v6 = v4
    if not v6 then
        return
    else
        v7 = v4:FindFirstChild("HumanoidRootPart")
        v3 = v5:FindFirstChild("HumanoidRootPart")
        v6 = v7
        if v6 then
            v8 = v3.Position
            v9 = v3.CFrame
            v6 = v8 - v9.LookVector * 3
            v7.CFrame = CFrame.new(v6, v3.Position)
        end
        return
    end
end

fns.fn107 = function(v1)
    local v2, v3, v4, v5, v6, v7
    v2 = v1
    v112 = v1
    v3 = v110(v2)
    v4 = print
    v5 = "Aura selected: "
    v6 = " (Found in: "
    v7 = v3
    v5 = v4(v5 .. (v2 .. (v6 .. (v7 .. ")"))))
end

fns.fn108 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8
    v2 = v1
    v3 = v81
    if v3[v2.Name] then
        v4 = v81
        v5 = v2.Name
        v4[v5] = nil
        v4 = v86:Clear()
        for k in pairs(v81) do
            v6 = v86:Add(k)
        end
    end
    v5 = 1
    for i = #v76, 1, -1 do
        v7 = i
        v8 = v76[i]
        if v8 == v2.Name then
            v8 = table.remove(v76, v7)
        end
    end
end

fns.fn109 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8, v9, v10
    local fns = {}
    fns.fn110 = function()
        local v1, v3, v4, v5, v6, v7
        while true do
            v1 = _G.AutoBuyAura
            if not v1 then
                break
            end
            v5 = v109.cPetShopFolder:FindFirstChild(v2)
            if v5 then
                v3 = v109.cPetShopRemote:InvokeServer(v5)
                v6 = print("Bought aura: " .. v2)
            else
                v7 = print("Aura not found: " .. v2)
            end
            v7 = task.wait(0.1)
        end
    end
    v3 = v1
    _G.AutoBuyAura = v3
    if v3 then
        v4 = v112
        if v4 == "" then
            v5 = print("Please select an aura first!")
            return
        else
            v2 = v112:match("^(.-)%s*%(")
            if not v2 then
                v2 = v112
            end
            v6 = v110(v2)
            if not v6 then
                v7 = print("Could not find crystal for aura: " .. v2)
                return
            else
                v8 = v2
                v9 = print("Auto buy aura started for: " .. (v8 .. (" from " .. v6)))
                v9 = fns.fn110
                v4 = spawn(v9)
                return
            end
        end
    else
        v10 = print("Auto buy aura stopped")
        return
    end
end

fns.fn111 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8, v9, v10
    v1 = v44()
    v2 = v45()
    v40 = tick()
    v41 = tick()
    while true do
        v4 = getgenv()
        if v4._AutoRepFarmEnabled then
            v5 = v43()
            if v5 > v38 then
                v8 = math.floor(v5)
                v4 = "[Auto Rep Farm] Ping alto (" .. (v8 .. "ms), pausando 5s...")
                v7 = warn("[Auto Rep Farm] Ping alto (" .. (v8 .. "ms), pausando 5s..."))
                v7 = task.wait(5)
            else
                v6 = v30
                v7 = v6:FindFirstChild("muscleEvent")
                if v7 then
                    for i = 1, v35 do
                        v9 = v30.muscleEvent:FireServer("rep")
                    end
                end
                v10 = tick()
                v2 = v10 - v40
                if v2 >= v34 then
                    v2 = v46()
                    v40 = tick()
                end
                v7 = tick()
                v10 = v7 - v41
                if v10 >= v37 then
                    v10 = v47()
                    v41 = tick()
                end
                v7 = task.wait(v36)
            end
        else
            v7 = task.wait(1)
        end
    end
end

fns.fn112 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(-1849, 20, -6335)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Brawl Regular", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn113 = function(v1)
    local v2
    v2 = "targetPlayerName"
    _G[v2] = v1
end

fns.fn114 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(-6768, 7, -1287)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to ***** Island", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn115 = function(v1)
    local v2, t1, v3, v4, v5
    v2 = v1
    t1 = {"", "K", "M", "B", "T", "Qa", "Qi"}
    v3 = 1
    while v2 >= 1000 do
        v2 = v2 / 1000
        v3 = v3 + 1
    end
    v5 = string.format("%.2f", v2)
    return v5 .. t1[v3]
end

fns.fn116 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13
    while true do
        v1 = task.wait(0)
        if not v1 then
            break
        end
        v2 = v93
        if v2 ~= "" then
            v3 = game.Players:FindFirstChild(v93)
            if v3 then
                v2 = v3:FindFirstChild("Gems")
                if v2 then
                    v2 = v98
                    v4 = v96
                    v5 = v3.Gems
                    v6 = v4(v5.Value)
                    v2.Text = "Gems: " .. v6
                end
                v7 = v3:FindFirstChild("Agility")
                if v7 then
                    v7 = v100
                    v8 = v96
                    v9 = v3.Agility
                    v1 = v8(v9.Value)
                    v7.Text = "Agility: " .. v1
                end
                v10 = v3:FindFirstChild("Durability")
                if v10 then
                    v10 = v101
                    v4 = v96
                    v11 = v3.Durability
                    v2 = v4(v11.Value)
                    v10.Text = "Durability: " .. v2
                end
                v6 = v3:FindFirstChild("muscleKingTime")
                if v6 then
                    v6 = v103
                    v8 = v96
                    v12 = v3.muscleKingTime
                    v7 = v8(v12.Value)
                    v6.Text = "Muscle King Time: " .. v7
                end
                v1 = v3:FindFirstChild("customSize")
                if v1 then
                    v1 = v105
                    v4 = v96
                    v5 = v3.customSize
                    v10 = v4(v5.Value)
                    v1.Text = "Custom Size: " .. v10
                end
                v2 = v3:FindFirstChild("customSpeed")
                if v2 then
                    v2 = v106
                    v8 = v96
                    v9 = v3.customSpeed
                    v6 = v8(v9.Value)
                    v2.Text = "Custom Speed: " .. v6
                end
                v7 = v3:FindFirstChild("evilKarma")
                if v7 then
                    v7 = v107
                    v4 = v96
                    v11 = v3.evilKarma
                    v1 = v4(v11.Value)
                    v7.Text = "Evil Karma: " .. v1
                end
                v10 = v3:FindFirstChild("goodKarma")
                if v10 then
                    v10 = v108
                    v8 = v96
                    v12 = v3.goodKarma
                    v2 = v8(v12.Value)
                    v10.Text = "Good Karma: " .. v2
                end
                v6 = v3:FindFirstChild("leaderstats")
                if v6 then
                    v7 = v6:FindFirstChild("Strength")
                    if v7 then
                        v7 = v97
                        v8 = v96
                        v12 = v6.Strength
                        v10 = v8(v12.Value)
                        v7.Text = "Strength: " .. v10
                    end
                    v2 = v6:FindFirstChild("Rebirths")
                    if v2 then
                        v2 = v99
                        v5 = v96
                        v13 = v6.Rebirths
                        v1 = v5(v13.Value)
                        v2.Text = "Rebirth: " .. v1
                    end
                    v4 = v6:FindFirstChild("Kills")
                    if v4 then
                        v4 = v102
                        v8 = v96
                        v9 = v6.Kills
                        v7 = v8(v9.Value)
                        v4.Text = "Kills: " .. v7
                    end
                end
                v10 = v3:FindFirstChild("currentMap")
                if v10 then
                    v10 = v104
                    v11 = v3.currentMap
                    v2 = tostring(v11.Value)
                    v10.Text = "Current Map: " .. v2
                else
                    v104.Text = "Current Map: Aucune donn��� ��� ��� ���� ���e"
                end
            end
        end
    end
end

fns.fn117 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(2, 8, 115)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Spawn", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn118 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(-34, 7, 1903)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Tiny Island", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn119 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(-2600.00244, 3.67686558, -403.884369, 0.0873617008, 1.0482899e-09, 0.99617666, 3.07204253e-08, 1, -3.7464023e-09, -0.99617666, 3.09302628e-08, 0.0873617008)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Frozen Island", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn120 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(2255, 7, 1071)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Mythical Island", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn121 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(4604, 991, -3887)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Legend Island", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn122 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(-8646, 17, -5738)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Muscle King", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn123 = function()
    local v1, v2, v3, v4, v5, v6, v7, t1, v8
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = (v130[v7])(-8659, 6, 2384)
    v7 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Jungle Island", Duration = 0}
    v8 = v7:SetCore("SendNotification", t1)
end

fns.fn124 = function()
    local v1, v2, v3, v4, v5, t1, v6
    v2 = game.Players.LocalPlayer
    v3 = v2.Character
    if not v2.Character then
        v3 = v2.CharacterAdded:Wait()
    end
    v4 = v3:WaitForChild("HumanoidRootPart")
    v4.CFrame = CFrame.new(4471, 119, -8836)
    v5 = game:GetService("StarterGui")
    t1 = {Title = "Teletransporte", Text = "Teleported to Brawl Lava", Duration = 0}
    v6 = v5:SetCore("SendNotification", t1)
end

fns.fn125 = function()
    local t2, t3, v1, v2, v3, v4, v5, v6, v7, v8, v9, t4
    t2 = {}
    t3 = {}
    for k, v in pairs(t1) do
        v1 = k
        for i, v1 in ipairs(v2[2]) do
            v3 = v1
            v4 = string.find
            v5 = v3.name
            v6 = v4(v5, "Aura")
            if v6 then
                if not t3[v3.name] then
                    v6 = v3.name
                    v7 = v3.name
                    v8 = v3.rarity
                    t3[v6] = {name = v7, rarity = v8, crystal = v1}
                end
            elseif not t2[v3.name] then
                v6 = v3.name
                v9 = v3.name
                v8 = v3.rarity
                t2[v6] = {name = v9, rarity = v8, crystal = v1}
            end
        end
    end
    return t2, t3
end

fns.fn126 = function(v1)
    local v2, v3, v4, v5
    v2 = v1
    for k, v in pairs(t1) do
        v3 = k
        for i, v1 in ipairs(v4[2]) do
            v5 = v1
            if v5.name == v2 then
                return v3
            end
        end
    end
    return nil
end

fns.fn127 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8, v9, v10
    local fns = {}
    fns.fn128 = function()
        local v1, v3, v4, v5, v6, v7
        while true do
            v1 = _G.AutoBuyPet
            if not v1 then
                break
            end
            v5 = v109.cPetShopFolder:FindFirstChild(v2)
            if v5 then
                v3 = v109.cPetShopRemote:InvokeServer(v5)
                v6 = print("Bought pet: " .. v2)
            else
                v7 = print("Pet not found: " .. v2)
            end
            v7 = task.wait(0.1)
        end
    end
    v3 = v1
    _G.AutoBuyPet = v3
    if v3 then
        v4 = v111
        if v4 == "" then
            v5 = print("Please select a pet first!")
            return
        else
            v2 = v111:match("^(.-)%s*%(")
            if not v2 then
                v2 = v111
            end
            v6 = v110(v2)
            if not v6 then
                v7 = print("Could not find crystal for pet: " .. v2)
                return
            else
                v8 = v2
                v9 = print("Auto buy pet started for: " .. (v8 .. (" from " .. v6)))
                v9 = fns.fn128
                v4 = spawn(v9)
                return
            end
        end
    else
        v10 = print("Auto buy pet stopped")
        return
    end
end

fns.fn129 = function(v1)
    local v2, v3
    v2 = v1
    for i, v in ipairs(v82:GetPlayers()) do
        v3 = v
        if v3.DisplayName == v2 then
            v114 = v3
            break
        end
    end
end

fns.fn130 = function(v1)
    local v2, v3, v4, v5
    if v1 ~= v83 then
        v2 = v87:Clear()
        for i, v in ipairs(v82:GetPlayers()) do
            v3 = v
            if v ~= v83 then
                v5 = v87:Add(v3.Name)
            end
        end
    end
end

fns.fn131 = function(v1)
    local v2, v3, v4
    v2 = v1
    if v1 ~= v83 then
        v4 = v91:Add(v2.Name)
    end
end

fns.fn132 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18
    if v72 <= 0 then
        v74.Text = "Enter a valid value."
        for i = 1, 8 do
            v3 = v73[i]
            v4 = string.format
            v3.Text = v4("%d pack(s): -", i)
        end
        return
    else
        v74.Text = ""
        v1 = 0.335
        v2 = 1.5
        for i = 1, 8 do
            v8 = i
            v6 = v72 * (1 + i * v1) * v2
            if v72 * (1 + i * v1) * v2 >= 1000000000000000 then
                v4 = string.format("%.3f Qa", v6 / 1000000000000000)
            elseif v6 >= 1000000000000 then
                v4 = string.format("%.2f T", v6 / 1000000000000)
            elseif v6 >= 1000000000 then
                v4 = string.format("%.2f B", v6 / 1000000000)
            else
                v4 = tostring(math.floor(v6))
            end
            v14 = v73[v8]
            v15 = string.format
            v14.Text = v15("%d pack(s): %s", v8, v4)
        end
        return
    end
end

fns.fn133 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17
    v2 = v1
    v3 = game.Players
    v5 = v3.LocalPlayer.petsFolder
    for k, v in pairs(v5:GetChildren()) do
        v6 = v
        v3 = v6:IsA("Folder")
        if v3 then
            for k1, v1 in pairs(v6:GetChildren()) do
                v7 = v1
                v8 = ((game:GetService("ReplicatedStorage")).rEvents).equipPetEvent:FireServer("unequipPet", v7)
            end
        end
    end
    v10 = task.wait(0.2)
    v11 = v2
    v3 = {}
    v12 = game.Players
    v14 = v12.LocalPlayer.petsFolder.Unique
    for k, v in pairs(v14:GetChildren()) do
        v15 = v
        if v15.Name == v11 then
            v12 = table.insert(v3, v15)
        end
    end
    v12 = math.min(#v3, 8)
    v14 = false
    for i = 1, math.min(#v3, 8) do
        v16 = ((game:GetService("ReplicatedStorage")).rEvents).equipPetEvent:FireServer("equipPet", v3[i])
        task.wait(0.1)
    end
end

fns.fn134 = function()
    local ReplicatedStorage, v1, v2, v3
    v1 = (game:GetService("ReplicatedStorage")):WaitForChild("rEvents")
    v3 = (v1:WaitForChild("changeSpeedSizeRemote")):InvokeServer("changeSize", 0 / 0)
end

fns.fn135 = function(v1)
    local v2, v3
    local fns = {}
    fns.fn136 = function()
        local v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13
        local fns = {}
        fns.fn137 = function()
            local v4, v5, v6
            v4 = firetouchinterest(v1, v3, 1)
            v5 = firetouchinterest(v2, v3, 1)
            v6 = firetouchinterest(v1, v3, 0)
            v4 = firetouchinterest(v2, v3, 0)
        end
        while v77 do
            v4 = v83
            v5 = v4.Character
            if not v4.Character then
                v5 = v83.CharacterAdded:Wait()
            end
            v1 = v5:FindFirstChild("RightHand")
            v2 = v5:FindFirstChild("LeftHand")
            v6 = v83.Backpack:FindFirstChild("Punch")
            v4 = v6
            if v6 then
                v7 = v5:FindFirstChild("Punch")
            end
            if v4 then
                v6.Parent = v5
            end
            v8 = v1
            if v8 then
                for i, v in ipairs(v82:GetPlayers()) do
                    v10 = v
                    v8 = v ~= v83
                    if v8 then
                        v8 = v10.Character
                        v12 = v10.Character
                        if v10.Character then
                            v12 = v8:FindFirstChild("HumanoidRootPart")
                        end
                        v3 = v12
                        if v3 then
                            v13 = fns.fn137
                            v11 = pcall(v13)
                        end
                    end
                end
            end
            v13 = task.wait(0.05)
        end
    end
    v77 = v1
    v2 = fns.fn136
    v3 = task.spawn(v2)
end

fns.fn138 = function(v1)
    local v2, v3, v4
    v2 = v82:FindFirstChild(v1)
    if v2 then
        v3 = v75
        v4 = v2.Name
        v3[v4] = nil
    end
end

fns.fn139 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8, v9, v10, v11
    local fns = {}
    fns.fn140 = function(v1)
        local v2, v3, v4, v5, v6
        v2 = v1
        v3 = v84
        if v84 then
            if v2 ~= v83 then
                v4 = v83:IsFriendsWith(v2.UserId)
            end
        end
        if v3 then
            v3 = v75
            v4 = v2.Name
            v3[v4] = true
        end
    end
    v2 = v1
    v84 = v1
    if v2 then
        for i, v in ipairs(v82:GetPlayers()) do
            v3 = v
            v4 = v ~= v83
            if v ~= v83 then
                v4 = v83:IsFriendsWith(v3.UserId)
            end
            if v4 then
                v4 = v75
                v6 = v3.Name
                v4[v6] = true
            end
        end
        v7 = v82.PlayerAdded
        v6 = fns.fn140
        v5 = v7:Connect(v6)
    else
        for k in pairs(v75) do
            v8 = k
            v9 = v82:FindFirstChild(k)
            v6 = v9
            if v9 then
                v6 = v83:IsFriendsWith(v9.UserId)
            end
            if v6 then
                v75[v8] = nil
            end
        end
    end
end

fns.fn141 = function(v1)
    local v2, v3, v4, v5
    v2 = v1
    v3 = v1
    if v1 then
        v4 = table.find(v76, v2)
    end
    if v3 then
        v5 = table.insert(v76, v2)
    end
end

fns.fn142 = function(v1)
    local v2, v3, v4
    v2 = v1
    for i, v in ipairs(v76) do
        v3 = i
        if v == v2 then
            v4 = table.remove(v76, v3)
            break
        end
    end
end

fns.fn143 = function(v1)
    local v2, v3, v4, v5
    v2 = v1
    v3 = v82
    if v2 ~= v3.LocalPlayer then
        v5 = v120:Add(v2.DisplayName)
    end
end

fns.fn144 = function(v1)
    local v2
    v2 = tonumber(v1)
    v119 = v2 or 0
end

fns.fn145 = function()
    local v1, v2, v3, v4, v5, v6
    v1 = v118
    if v1 then
        for i = 1, v119 do
            v2 = v82.LocalPlayer.consumablesFolder:FindFirstChild("Tropical Shake")
            if v2 then
                v4 = v109.rEvents.giftRemote:InvokeServer("giftRequest", v118, v2)
                v6 = task.wait(0.1)
            end
        end
    end
end

fns.fn146 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8, v9, v10
    v1 = 0
    v2 = 0
    v5 = v82.LocalPlayer:WaitForChild("Backpack")
    if v5 then
        for i, v in ipairs(v5:GetChildren()) do
            v6 = v
            v7 = v6.Name
            if v7 == "Protein Egg" then
                v1 = v1 + 1
            else
                v8 = v6.Name
                v7 = v8 == "Tropical Shake"
                v8 = not (v8 == "Tropical Shake")
                if v7 then
                    v2 = v2 + 1
                end
            end
        end
    end
    v113.Text = "Protein Eggs: " .. v1
    v117.Text = "Tropical Shakes: " .. v2
end

fns.fn147 = function()
    local v1, v2
    while true do
        v1 = v121()
        v2 = task.wait(0.25)
    end
end

fns.fn148 = function()
    local v1
    while true do
        if v124 then
            v1 = v123(4)
            v1 = task.wait(0.5)
        else
            v1 = task.wait(0.5)
        end
    end
end

fns.fn149 = function(v1)
    local v2, v3, v4, v5, v6, v7, v8, v9
    local fns = {}
    fns.fn150 = function()
        local v1, v2, v3, v4
        while v79 do
            v1 = v82:FindFirstChild(targetPlayerName)
            v2 = v1
            if v2 then
                v2 = v1.Character
                if v1.Character then
                    v2 = v1.Character:FindFirstChild("Humanoid")
                end
                if v2 then
                    workspace.CurrentCamera.CameraSubject = v2
                end
            end
            v4 = task.wait(0.1)
        end
    end
    v79 = v1
    if not v79 then
        v2 = workspace.CurrentCamera
        v3 = "CameraSubject"
        v4 = v83
        v5 = v4.Character
        if v4.Character then
            v5 = v83.Character:FindFirstChild("Humanoid")
        end
        v9 = v5
        v2[v3] = v9
        return
    else
        v5 = fns.fn150
        v9 = task.spawn(v5)
        return
    end
end

fns.fn151 = function()
    local v1, t1, v2, v3
    local fns = {}
    fns.fn152 = function()
        local v2, v3, v4, v5
        return (v1.Network.ServerStatsItem["Data Ping"]):GetValue()
    end
    v1 = fns.fn152
    t1 = {pcall(v1)}
    v3 = t1[1]
    t1 = t1[1]
    return v3 or 999
end

fns.fn153 = function(v1)
    local v2, v3, v4, v5, v6
    v2 = v1
    v3 = getgenv()
    v3._AutoRepFarmEnabled = v2
    v4 = warn
    v5 = "[Auto Rep Farm] Estado cambiado a:"
    v3 = v2
    v6 = v3
    v3 = v4(v5, v6)
end

fns.fn154 = function()
    local v1, v4, v5, v6, v7, v8
    v4 = v2:FindFirstChild("petsFolder")
    v5 = v4
    if v4 then
        v5 = v4:FindFirstChild("Unique")
    end
    if v5 then
        for k, v in pairs(v4.Unique:GetChildren()) do
            v6 = v
            if v6.Name == v3 then
                v7 = ReplicatedStorage.rEvents.equipPetEvent:FireServer("equipPet", v6)
                break
            end
        end
    end
end

fns.fn155 = function()
    local v1, v3, v4, v6, v7, v8
    v3 = v2:FindFirstChild("Backpack")
    if v3 then
        v6 = v2.Backpack
        for k, v in pairs(v6:GetChildren()) do
            v7 = v
            if v7.Name == v5 then
                v8 = ReplicatedStorage.rEvents.eatEvent:FireServer("eat", v7)
                break
            end
        end
    end
end

fns.fn156 = function()
    local v1, v2, v3, v5, v6, v7, v8
    v1 = not v14
    if v1 then
        v14 = workspace:FindFirstChild(v4)
    end
    v5 = v14
    if v5 then
        v5 = v11
        v7 = v14.CFrame
        v8 = CFrame.new(0, 0, -5)
        v5.CFrame = v7 * v8
        v2 = ReplicatedStorage.rEvents.hitEvent:FireServer("hit", v14)
    end
end

fns.fn157 = function(v1)
    local v2, v3
    v2 = v1
    for i, v in ipairs(v82:GetPlayers()) do
        v3 = v
        if v3.DisplayName == v2 then
            v118 = v3
            break
        end
    end
end

fns.fn158 = function()
    local v1, v2, v3
    local fns = {}
    fns.fn159 = function()
        local v2, v3, t1, v4, v5, t2, v6
        local fns = {}
        fns.fn160 = function()
            local v1, v3
            v3 = (loadstring(v2))()
        end
        fns.fn161 = function()
            return game:HttpGet(v1)
        end
        v3 = fns.fn161
        t1 = {pcall(v3)}
        v4 = t1[1]
        v2 = t1[2]
        v5 = v4
        if v5 then
            t1 = fns.fn160
            t2 = {pcall(t1)}
            v6 = t2[2]
            if not t2[1] then
                v5 = warn("[Pegar Muerto] Error ejecutando raw:", v1, v6)
            end
        else
            t2 = warn("[Pegar Muerto] No se pudo cargar:", v1)
        end
    end
    for i, v in ipairs(v85) do
        v1 = v
        v2 = fns.fn159
        v3 = spawn(v2)
    end
end

fns.fn162 = function()
    local v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63, v64, v65, v66, v67, v68, v69, v70, v71, v72, v73, v74, v75, v76, v77, v78, v79, v80, v81, v82
    v2 = Instance.new("Part")
    v2.Parent = Game.Workspace
    v2.Anchored = true
    v2.Position = Vector3.new(11, -9, 78)
    v2.Size = Vector3.new(10000, 0, 10000)
    v1 = Instance.new("Part")
    v1.Parent = Game.Workspace
    v1.Anchored = true
    v1.Position = Vector3.new(-110, -9, -999)
    v1.Size = Vector3.new(10000, 0, 10000)
    v3 = Instance.new("Part")
    v3.Parent = Game.Workspace
    v3.Anchored = true
    v3.Position = Vector3.new(-110, -9, 1999)
    v3.Size = Vector3.new(10000, 0, 10000)
    v5 = Instance.new("Part")
    v5.Parent = Game.Workspace
    v5.Anchored = true
    v5.Position = Vector3.new(-110, -9, -1999)
    v5.Size = Vector3.new(10000, 0, 10000)
    v7 = Instance.new("Part")
    v7.Parent = Game.Workspace
    v7.Anchored = true
    v7.Position = Vector3.new(-110, -9, 2999)
    v7.Size = Vector3.new(10000, 0, 10000)
    v8 = Instance.new("Part")
    v8.Parent = Game.Workspace
    v8.Anchored = true
    v8.Position = Vector3.new(-110, -9, -3999)
    v8.Size = Vector3.new(10000, 0, 10000)
    v9 = Instance.new("Part")
    v9.Parent = Game.Workspace
    v9.Anchored = true
    v9.Position = Vector3.new(-110, -9, 4999)
    v9.Size = Vector3.new(10000, 0, 10000)
    v10 = Instance.new("Part")
    v10.Parent = Game.Workspace
    v10.Anchored = true
    v10.Position = Vector3.new(-110, -9, -5999)
    v10.Size = Vector3.new(10000, 0, 10000)
    v11 = Instance.new("Part")
    v11.Parent = Game.Workspace
    v11.Anchored = true
    v11.Position = Vector3.new(-110, -9, -6999)
    v11.Size = Vector3.new(10000, 0, 10000)
    v12 = Instance.new("Part")
    v12.Parent = Game.Workspace
    v12.Anchored = true
    v12.Position = Vector3.new(-110, -9, -7999)
    v12.Size = Vector3.new(10000, 0, 10000)
    v13 = Instance.new("Part")
    v13.Parent = Game.Workspace
    v13.Anchored = true
    v13.Position = Vector3.new(-110, -9, -8999)
    v13.Size = Vector3.new(10000, 0, 10000)
    v14 = Instance.new("Part")
    v14.Parent = Game.Workspace
    v14.Anchored = true
    v14.Position = Vector3.new(-110, -9, -9999)
    v14.Size = Vector3.new(10000, 0, 10000)
    v15 = Instance.new("Part")
    v15.Parent = Game.Workspace
    v15.Anchored = true
    v15.Position = Vector3.new(-110, -9, -10999)
    v15.Size = Vector3.new(10000, 0, 10000)
    v16 = Instance.new("Part")
    v16.Parent = Game.Workspace
    v16.Anchored = true
    v16.Position = Vector3.new(-110, -9, -11999)
    v16.Size = Vector3.new(10000, 0, 10000)
    v17 = Instance.new("Part")
    v17.Parent = Game.Workspace
    v17.Anchored = true
    v17.Position = Vector3.new(-110, -9, -12999)
    v17.Size = Vector3.new(10000, 0, 10000)
    v18 = Instance.new("Part")
    v18.Parent = Game.Workspace
    v18.Anchored = true
    v18.Position = Vector3.new(-110, -9, -13999)
    v18.Size = Vector3.new(10000, 0, 10000)
    v19 = Instance.new("Part")
    v19.Parent = Game.Workspace
    v19.Anchored = true
    v19.Position = Vector3.new(-110, -9, -14999)
    v19.Size = Vector3.new(10000, 0, 10000)
    v20 = Instance.new("Part")
    v20.Parent = Game.Workspace
    v20.Anchored = true
    v20.Position = Vector3.new(-110, -9, -15999)
    v20.Size = Vector3.new(10000, 0, 10000)
    v21 = Instance.new("Part")
    v21.Parent = Game.Workspace
    v21.Anchored = true
    v21.Position = Vector3.new(-110, -9, -16999)
    v21.Size = Vector3.new(10000, 0, 10000)
    v22 = Instance.new("Part")
    v22.Parent = Game.Workspace
    v22.Anchored = true
    v22.Position = Vector3.new(-110, -9, -17999)
    v22.Size = Vector3.new(10000, 0, 10000)
    v23 = Instance.new("Part")
    v23.Parent = Game.Workspace
    v23.Anchored = true
    v23.Position = Vector3.new(-110, -9, -18999)
    v23.Size = Vector3.new(10000, 0, 10000)
    v24 = Instance.new("Part")
    v24.Parent = Game.Workspace
    v24.Anchored = true
    v24.Position = Vector3.new(-110, -9, -19999)
    v24.Size = Vector3.new(10000, 0, 10000)
    local v83 = Instance.new("Part")
    v83.Parent = Game.Workspace
    v83.Anchored = true
    v83.Position = Vector3.new(-110, -9, -20999)
    v83.Size = Vector3.new(10000, 0, 10000)
    v25 = Instance.new("Part")
    v25.Parent = Game.Workspace
    v25.Anchored = true
    v25.Position = Vector3.new(-110, -9, -21999)
    v25.Size = Vector3.new(10000, 0, 10000)
    v26 = Instance.new("Part")
    v26.Parent = Game.Workspace
    v26.Anchored = true
    v26.Position = Vector3.new(-110, -9, -22999)
    v26.Size = Vector3.new(10000, 0, 10000)
    v27 = Instance.new("Part")
    v27.Parent = Game.Workspace
    v27.Anchored = true
    v27.Position = Vector3.new(-110, -9, -23999)
    v27.Size = Vector3.new(10000, 0, 10000)
    local v84 = Instance.new("Part")
    v84.Parent = Game.Workspace
    v84.Anchored = true
    v84.Position = Vector3.new(-8922.482421875, -9.8486604690552, -6233.6538085938)
    v84.Size = Vector3.new(20000, 0, 20000)
    v28 = Instance.new("Part")
    v28.Parent = Game.Workspace
    v28.Anchored = true
    v28.Position = Vector3.new(-1107.2977294922, -9.7848615646362, -4127.0336914063)
    v28.Size = Vector3.new(20000, 0, 20000)
    local v85 = Instance.new("Part")
    v85.Parent = Game.Workspace
    v85.Anchored = true
    v85.Position = Vector3.new(-2054.9936523438, -9.4302792847157, -5135.0620117188)
    v85.Size = Vector3.new(20000, 0, 20000)
    v29 = Instance.new("Part")
    v29.Parent = Game.Workspace
    v29.Anchored = true
    v29.Position = Vector3.new(-3072.0180664063, -9.6454186439514, -6136.0239257813)
    v29.Size = Vector3.new(20000, 0, 20000)
    v30 = Instance.new("Part")
    v30.Parent = Game.Workspace
    v30.Anchored = true
    v30.Position = Vector3.new(-4088.7111816406, -9.4302792549133, -5125.2807617188)
    v30.Size = Vector3.new(20000, 0, 20000)
    v31 = Instance.new("Part")
    v31.Parent = Game.Workspace
    v31.Anchored = true
    v31.Position = Vector3.new(-5100.0576171875, -9.2151412963867, -5128.0336914063)
    v31.Size = Vector3.new(20000, 0, 20000)
    v32 = Instance.new("Part")
    v32.Parent = Game.Workspace
    v32.Anchored = true
    v32.Position = Vector3.new(-6103.4262695313, -9.0000009536743, -5590.5859375)
    v32.Size = Vector3.new(20000, 0, 20000)
    local v86 = Instance.new("Part")
    v86.Parent = Game.Workspace
    v86.Anchored = true
    v86.Position = Vector3.new(-7096.3935546875, -9.7848596572876, -6403.66015625)
    v86.Size = Vector3.new(20000, 0, 20000)
    v33 = Instance.new("Part")
    v33.Parent = Game.Workspace
    v33.Anchored = true
    v33.Position = Vector3.new(-9882.7021484375, -9.6335201263428, -5228.537109375)
    v33.Size = Vector3.new(20000, 0, 20000)
    local v87 = Instance.new("Part")
    v87.Parent = Game.Workspace
    v87.Anchored = true
    v87.Position = Vector3.new(-8889.23046875, -9.418381690979, -4767.0668945313)
    v87.Size = Vector3.new(20000, 0, 20000)
    v34 = Instance.new("Part")
    v34.Parent = Game.Workspace
    v34.Anchored = true
    v34.Position = Vector3.new(-7888.4443359375, -9.2032403945923, -4648.048828125)
    v34.Size = Vector3.new(20000, 0, 20000)
    v35 = Instance.new("Part")
    v35.Parent = Game.Workspace
    v35.Anchored = true
    v35.Position = Vector3.new(-6868.951171875, -9.9881010055542, -4124.4384765625)
    v35.Size = Vector3.new(20000, 0, 20000)
    v36 = Instance.new("Part")
    v36.Parent = Game.Workspace
    v36.Anchored = true
    v36.Position = Vector3.new(-5883.841796875, -9.7729620933533, -4073.5473632813)
    v36.Size = Vector3.new(20000, 0, 20000)
    v37 = Instance.new("Part")
    v37.Parent = Game.Workspace
    v37.Anchored = true
    v37.Position = Vector3.new(-9873.0966796875, -9.2678718566894, -6775.55859375)
    v37.Size = Vector3.new(20000, 0, 20000)
    local v88 = Instance.new("Part")
    v88.Parent = Game.Workspace
    v88.Anchored = true
    v88.Position = Vector3.new(-8453.767578125, -9.2678680419922, -7212.8901367188)
    v88.Size = Vector3.new(20000, 0, 20000)
    v38 = Instance.new("Part")
    v38.Parent = Game.Workspace
    v38.Anchored = true
    v38.Position = Vector3.new(-7482.234375, -9.8486671447754, -8082.7202148438)
    v38.Size = Vector3.new(20000, 0, 20000)
    v39 = Instance.new("Part")
    v39.Parent = Game.Workspace
    v39.Anchored = true
    v39.Position = Vector3.new(-6483.5791015625, -9.2678642272949, -9055.9033203125)
    v39.Size = Vector3.new(20000, 0, 20000)
    v40 = Instance.new("Part")
    v40.Parent = Game.Workspace
    v40.Anchored = true
    v40.Position = Vector3.new(-6561.2578125, -9.8486785888672, -10038.514648438)
    v40.Size = Vector3.new(20000, 0, 20000)
    local v89 = Instance.new("Part")
    v89.Parent = Game.Workspace
    v89.Anchored = true
    v89.Position = Vector3.new(1009.6909179688, -9.1165351867676, 1046.9631347656)
    v89.Size = Vector3.new(20000, 0, 20000)
    v41 = Instance.new("Part")
    v41.Parent = Game.Workspace
    v41.Anchored = true
    v41.Position = Vector3.new(2178.0236816406, -9.0915603637695, 287.15994262695)
    v41.Size = Vector3.new(20000, 0, 20000)
    local v90 = Instance.new("Part")
    v90.Parent = Game.Workspace
    v90.Anchored = true
    v90.Position = Vector3.new(1023.4569091797, -9.7848601341248, -478.55465698242)
    v90.Size = Vector3.new(20000, 0, 20000)
    v42 = Instance.new("Part")
    v42.Parent = Game.Workspace
    v42.Anchored = true
    v42.Position = Vector3.new(1416.9653320313, -9.9013955593109, 2066.5065917969)
    v42.Size = Vector3.new(20000, 0, 20000)
    v43 = Instance.new("Part")
    v43.Parent = Game.Workspace
    v43.Anchored = true
    v43.Position = Vector3.new(1514.3587646484, -9.6862564086914, 3077.9357910156)
    v43.Size = Vector3.new(20000, 0, 20000)
    local v91 = Instance.new("Part")
    v91.Parent = Game.Workspace
    v91.Anchored = true
    v91.Position = Vector3.new(1624.8602294922, -9.4711170196533, 4074.0258789063)
    v91.Size = Vector3.new(20000, 0, 20000)
    v44 = Instance.new("Part")
    v44.Parent = Game.Workspace
    v44.Anchored = true
    v44.Position = Vector3.new(1687.2307128906, -9.2559766769409, 5069.81640625)
    v44.Size = Vector3.new(20000, 0, 20000)
    v45 = Instance.new("Part")
    v45.Parent = Game.Workspace
    v45.Anchored = true
    v45.Position = Vector3.new(1655.4146728516, -9.0408382415771, 6056.3745117188)
    v45.Size = Vector3.new(20000, 0, 20000)
    v46 = Instance.new("Part")
    v46.Parent = Game.Workspace
    v46.Anchored = true
    v46.Position = Vector3.new(650.44268798828, -9.8256990909576, 6532.1982421875)
    v46.Size = Vector3.new(20000, 0, 20000)
    local v92 = Instance.new("Part")
    v92.Parent = Game.Workspace
    v92.Anchored = true
    v92.Position = Vector3.new(-347.35028076172, -9.6105585098267, 6912.1591796875)
    v92.Size = Vector3.new(20000, 0, 20000)
    local v93 = Instance.new("Part")
    v93.Parent = Game.Workspace
    v93.Anchored = true
    v93.Position = Vector3.new(218.79769897461, -9.3954200744629, 7934.6801757813)
    v93.Size = Vector3.new(20000, 0, 20000)
    local v94 = Instance.new("Part")
    v94.Parent = Game.Workspace
    v94.Anchored = true
    v94.Position = Vector3.new(251.17402648926, -9.1802825927734, 8951.5595703125)
    v94.Size = Vector3.new(20000, 0, 20000)
    v47 = Instance.new("Part")
    v47.Parent = Game.Workspace
    v47.Anchored = true
    v47.Position = Vector3.new(360.15783691406, -9.9651424884796, 9967.0107421875)
    v47.Size = Vector3.new(20000, 0, 20000)
    local v95 = Instance.new("Part")
    v95.Parent = Game.Workspace
    v95.Anchored = true
    v95.Position = Vector3.new(488.19320678711, -9.7500019073486, 10972.189453125)
    v95.Size = Vector3.new(20000, 0, 20000)
    local v96 = Instance.new("Part")
    v96.Parent = Game.Workspace
    v96.Anchored = true
    v96.Position = Vector3.new(569.88757324219, -9.5348615646362, 11982.735351563)
    v96.Size = Vector3.new(20000, 0, 20000)
    local v97 = Instance.new("Part")
    v97.Parent = Game.Workspace
    v97.Anchored = true
    v97.Position = Vector3.new(629.53747558594, -9.3197231292725, 12985.849609375)
    v97.Size = Vector3.new(20000, 0, 20000)
    v48 = Instance.new("Part")
    v48.Parent = Game.Workspace
    v48.Anchored = true
    v48.Position = Vector3.new(1664.9771728516, -9.6105589866638, 7491.6118164063)
    v48.Size = Vector3.new(20000, 0, 20000)
    v49 = Instance.new("Part")
    v49.Parent = Game.Workspace
    v49.Anchored = true
    v49.Position = Vector3.new(1945.2432861328, -9.3954205513, 8507.6533203125)
    v49.Size = Vector3.new(20000, 0, 20000)
    v50 = Instance.new("Part")
    v50.Parent = Game.Workspace
    v50.Anchored = true
    v50.Position = Vector3.new(904.49029541016, -9.7848610877991, -2151.7834472656)
    v50.Size = Vector3.new(20000, 0, 20000)
    local v98 = Instance.new("Part")
    v98.Parent = Game.Workspace
    v98.Anchored = true
    v98.Position = Vector3.new(1890.2633056641, -9.5697202682495, -2413.07421875)
    v98.Size = Vector3.new(20000, 0, 20000)
    v51 = Instance.new("Part")
    v51.Parent = Game.Workspace
    v51.Anchored = true
    v51.Position = Vector3.new(2895.5603027344, -9.3545813560486, -2546.12109375)
    v51.Size = Vector3.new(20000, 0, 20000)
    v52 = Instance.new("Part")
    v52.Parent = Game.Workspace
    v52.Anchored = true
    v52.Position = Vector3.new(3881.8586425781, -9.1394429206848, -2962.3859863281)
    v52.Size = Vector3.new(20000, 0, 20000)
    v53 = Instance.new("Part")
    v53.Parent = Game.Workspace
    v53.Anchored = true
    v53.Position = Vector3.new(4874.5483398438, -9.9243016242981, -3218.8798828125)
    v53.Size = Vector3.new(20000, 0, 20000)
    local v99 = Instance.new("Part")
    v99.Parent = Game.Workspace
    v99.Anchored = true
    v99.Position = Vector3.new(5892.513671875, -9.7091617584229, -3338.171875)
    v99.Size = Vector3.new(20000, 0, 20000)
    v54 = Instance.new("Part")
    v54.Parent = Game.Workspace
    v54.Anchored = true
    v54.Position = Vector3.new(6886.3999023438, -9.5059790611267, -3488.1533203125)
    v54.Size = Vector3.new(20000, 0, 20000)
    local v100 = Instance.new("Part")
    v100.Parent = Game.Workspace
    v100.Anchored = true
    v100.Position = Vector3.new(7863.3305664063, -9.2908401489258, -3597.6127929688)
    v100.Size = Vector3.new(20000, 0, 20000)
    v55 = Instance.new("Part")
    v55.Parent = Game.Workspace
    v55.Anchored = true
    v55.Position = Vector3.new(8840.2548828125, -9.0757007598877, -3711.2087402344)
    v55.Size = Vector3.new(20000, 0, 20000)
    local v101 = Instance.new("Part")
    v101.Parent = Game.Workspace
    v101.Anchored = true
    v101.Position = Vector3.new(9838.98046875, -9.8605616092682, -3811.1064453125)
    v101.Size = Vector3.new(20000, 0, 20000)
    v56 = Instance.new("Part")
    v56.Parent = Game.Workspace
    v56.Anchored = true
    v56.Position = Vector3.new(10812.928710938, -9.645423412323, -3987.9377441406)
    v56.Size = Vector3.new(20000, 0, 20000)
    v57 = Instance.new("Part")
    v57.Parent = Game.Workspace
    v57.Anchored = true
    v57.Position = Vector3.new(11798.421875, -9.4302849769592, -4059.9064941406)
    v57.Size = Vector3.new(20000, 0, 20000)
    local v102 = Instance.new("Part")
    v102.Parent = Game.Workspace
    v102.Anchored = true
    v102.Position = Vector3.new(12794.840820313, -9.2151455879211, -4103.353515625)
    v102.Size = Vector3.new(20000, 0, 20000)
    v58 = Instance.new("Part")
    v58.Parent = Game.Workspace
    v58.Anchored = true
    v58.Position = Vector3.new(13782.353515625, -9.0000057220459, -4253.642578125)
    v58.Size = Vector3.new(20000, 0, 20000)
    v59 = Instance.new("Part")
    v59.Parent = Game.Workspace
    v59.Anchored = true
    v59.Position = Vector3.new(14800.766601563, -9.7848663330078, -4368.7177734375)
    v59.Size = Vector3.new(20000, 0, 20000)
    v60 = Instance.new("Part")
    v60.Parent = Game.Workspace
    v60.Anchored = true
    v60.Position = Vector3.new(15813.6171875, -9.5697264671326, -4453.3159179688)
    v60.Size = Vector3.new(20000, 0, 20000)
    v61 = Instance.new("Part")
    v61.Parent = Game.Workspace
    v61.Anchored = true
    v61.Position = Vector3.new(16818.390625, -9.3545870780945, -4569.8139648438)
    v61.Size = Vector3.new(20000, 0, 20000)
    local v103 = Instance.new("Part")
    v103.Parent = Game.Workspace
    v103.Anchored = true
    v103.Position = Vector3.new(17821.248046875, -9.1394486427307, -4737.9750976563)
    v103.Size = Vector3.new(20000, 0, 20000)
    v62 = Instance.new("Part")
    v62.Parent = Game.Workspace
    v62.Anchored = true
    v62.Position = Vector3.new(18001.896484375, -9.9243087768555, -3764.74609375)
    v62.Size = Vector3.new(20000, 0, 20000)
    local v104 = Instance.new("Part")
    v104.Parent = Game.Workspace
    v104.Anchored = true
    v104.Position = Vector3.new(17008.357421875, -9.7091703414917, -2794.7075195313)
    v104.Size = Vector3.new(20000, 0, 20000)
    v63 = Instance.new("Part")
    v63.Parent = Game.Workspace
    v63.Anchored = true
    v63.Position = Vector3.new(16014.57421875, -9.4940319061279, -2500.1083984375)
    v63.Size = Vector3.new(20000, 0, 20000)
    v64 = Instance.new("Part")
    v64.Parent = Game.Workspace
    v64.Anchored = true
    v64.Position = Vector3.new(18766.751953125, -9.7091693878174, -2759.8818359375)
    v64.Size = Vector3.new(20000, 0, 20000)
    local v105 = Instance.new("Part")
    v105.Parent = Game.Workspace
    v105.Anchored = true
    v105.Position = Vector3.new(19039.708984375, -9.4940304756165, -3743.810546875)
    v105.Size = Vector3.new(20000, 0, 20000)
    local v106 = Instance.new("Part")
    v106.Parent = Game.Workspace
    v106.Anchored = true
    v106.Position = Vector3.new(18948.62890625, -9.4940304756165, -1756.0278320313)
    v106.Size = Vector3.new(20000, 0, 20000)
    v65 = Instance.new("Part")
    v65.Parent = Game.Workspace
    v65.Anchored = true
    v65.Position = Vector3.new(17940.4921875, -9.2788920402527, -755.47821044922)
    v65.Size = Vector3.new(20000, 0, 20000)
    v66 = Instance.new("Part")
    v66.Parent = Game.Workspace
    v66.Anchored = true
    v66.Position = Vector3.new(18944.34375, -9.0637536048889, -543.27886962891)
    v66.Size = Vector3.new(20000, 0, 20000)
    v67 = Instance.new("Part")
    v67.Parent = Game.Workspace
    v67.Anchored = true
    v67.Position = Vector3.new(16963.00390625, -9.0637521743774, -293.40744018555)
    v67.Size = Vector3.new(20000, 0, 20000)
    v68 = Instance.new("Part")
    v68.Parent = Game.Workspace
    v68.Anchored = true
    v68.Position = Vector3.new(15998.735351563, -9.8486130237579, -1311.0158691406)
    v68.Size = Vector3.new(20000, 0, 20000)
    local v107 = Instance.new("Part")
    v107.Parent = Game.Workspace
    v107.Anchored = true
    v107.Position = Vector3.new(15591.837890625, -9.6334738731384, -296.08660888672)
    v107.Size = Vector3.new(20000, 0, 20000)
    v69 = Instance.new("Part")
    v69.Parent = Game.Workspace
    v69.Anchored = true
    v69.Position = Vector3.new(14579.58203125, -9.4183349609375, -991.35339355469)
    v69.Size = Vector3.new(20000, 0, 20000)
    local v108 = Instance.new("Part")
    v108.Parent = Game.Workspace
    v108.Anchored = true
    v108.Position = Vector3.new(14294.275390625, -9.2031960487366, -221.87915039063)
    v108.Size = Vector3.new(20000, 0, 20000)
    v70 = Instance.new("Part")
    v70.Parent = Game.Workspace
    v70.Anchored = true
    v70.Position = Vector3.new(13372.723632813, -9.9880566596985, 73.62410736084)
    v70.Size = Vector3.new(20000, 0, 20000)
    v71 = Instance.new("Part")
    v71.Parent = Game.Workspace
    v71.Anchored = true
    v71.Position = Vector3.new(12783.056640625, -9.0935173034668, -952.54412841797)
    v71.Size = Vector3.new(20000, 0, 20000)
    local v109 = Instance.new("Part")
    v109.Parent = Game.Workspace
    v109.Anchored = true
    v109.Position = Vector3.new(2003.5675048828, -9.5697212219238, -1103.4514160156)
    v109.Size = Vector3.new(20000, 0, 20000)
    local v110 = Instance.new("Part")
    v110.Parent = Game.Workspace
    v110.Anchored = true
    v110.Position = Vector3.new(2978.8249511719, -9.3545832633972, -1012.9195556641)
    v110.Size = Vector3.new(20000, 0, 20000)
    v72 = Instance.new("Part")
    v72.Parent = Game.Workspace
    v72.Anchored = true
    v72.Position = Vector3.new(3944.8859863281, -9.1394443511963, -958.97839355469)
    v72.Size = Vector3.new(20000, 0, 20000)
    local v111 = Instance.new("Part")
    v111.Parent = Game.Workspace
    v111.Anchored = true
    v111.Position = Vector3.new(4917.9321289063, -9.9243054389954, -1106.5883789063)
    v111.Size = Vector3.new(20000, 0, 20000)
    local v112 = Instance.new("Part")
    v112.Parent = Game.Workspace
    v112.Anchored = true
    v112.Position = Vector3.new(5321.544921875, -9.7091665267944, -1851.9411621094)
    v112.Size = Vector3.new(20000, 0, 20000)
    local v113 = Instance.new("Part")
    v113.Parent = Game.Workspace
    v113.Anchored = true
    v113.Position = Vector3.new(2894.7297363281, -9.9243032932281, -3897.8872070313)
    v113.Size = Vector3.new(20000, 0, 20000)
    local v114 = Instance.new("Part")
    v114.Parent = Game.Workspace
    v114.Anchored = true
    v114.Position = Vector3.new(1880.724609375, -9.7091641426086, -4258.2509765625)
    v114.Size = Vector3.new(20000, 0, 20000)
    local v115 = Instance.new("Part")
    v115.Parent = Game.Workspace
    v115.Anchored = true
    v115.Position = Vector3.new(-1643.2155761719, -9.5697226524353, -3132.3657226563)
    v115.Size = Vector3.new(20000, 0, 20000)
    local v116 = Instance.new("Part")
    v116.Parent = Game.Workspace
    v116.Anchored = true
    v116.Position = Vector3.new(-1772.5018310547, -9.3545842170715, -2139.4597167969)
    v116.Size = Vector3.new(20000, 0, 20000)
    local v117 = Instance.new("Part")
    v117.Parent = Game.Workspace
    v117.Anchored = true
    v117.Position = Vector3.new(-1665.8314208984, -9.1394448280334, -1128.0208740234)
    v117.Size = Vector3.new(20000, 0, 20000)
    local v118 = Instance.new("Part")
    v118.Parent = Game.Workspace
    v118.Anchored = true
    v118.Position = Vector3.new(-1673.6647949219, -9.9243054389954, -176.67430114746)
    v118.Size = Vector3.new(20000, 0, 20000)
    v73 = Instance.new("Part")
    v73.Parent = Game.Workspace
    v73.Anchored = true
    v73.Position = Vector3.new(-1895.2357177734, -9.7091665267944, 789.93969726563)
    v73.Size = Vector3.new(20000, 0, 20000)
    local v119 = Instance.new("Part")
    v119.Parent = Game.Workspace
    v119.Anchored = true
    v119.Position = Vector3.new(-1991.6993408203, -9.4940276145935, 1789.4617919922)
    v119.Size = Vector3.new(20000, 0, 20000)
    local v120 = Instance.new("Part")
    v120.Parent = Game.Workspace
    v120.Anchored = true
    v120.Position = Vector3.new(-2148.3869628906, -9.2788891792297, 2777.5014648438)
    v120.Size = Vector3.new(20000, 0, 20000)
    local v121 = Instance.new("Part")
    v121.Parent = Game.Workspace
    v121.Anchored = true
    v121.Position = Vector3.new(-2334.7185058594, -9.0637497901917, 3752.3305664063)
    v121.Size = Vector3.new(20000, 0, 20000)
    local v122 = Instance.new("Part")
    v122.Parent = Game.Workspace
    v122.Anchored = true
    v122.Position = Vector3.new(-2430.8857421875, -9.8486104011536, 4750.8920898438)
    v122.Size = Vector3.new(20000, 0, 20000)
    local v123 = Instance.new("Part")
    v123.Parent = Game.Workspace
    v123.Anchored = true
    v123.Position = Vector3.new(-2477.3842773438, -9.6334714889526, 5754.65625)
    v123.Size = Vector3.new(20000, 0, 20000)
    v74 = Instance.new("Part")
    v74.Parent = Game.Workspace
    v74.Anchored = true
    v74.Position = Vector3.new(-1474.8240966797, -9.4183325767517, 4993.744140625)
    v74.Size = Vector3.new(20000, 0, 20000)
    v75 = Instance.new("Part")
    v75.Parent = Game.Workspace
    v75.Anchored = true
    v75.Position = Vector3.new(-1239.1274414063, -9.2031936645508, 4206.3100585938)
    v75.Size = Vector3.new(20000, 0, 20000)
    local v124 = Instance.new("Part")
    v124.Parent = Game.Workspace
    v124.Anchored = true
    v124.Position = Vector3.new(-1682.2164306641, -9.4183316230774, 6633.03125)
    v124.Size = Vector3.new(20000, 0, 20000)
    local v125 = Instance.new("Part")
    v125.Parent = Game.Workspace
    v125.Anchored = true
    v125.Position = Vector3.new(-1427.5582275391, -9.2031931877136, 7548.8022460938)
    v125.Size = Vector3.new(20000, 0, 20000)
    v76 = Instance.new("Part")
    v76.Parent = Game.Workspace
    v76.Anchored = true
    v76.Position = Vector3.new(-3823.2924804688, -9.0637502670288, 1757.0218505859)
    v76.Size = Vector3.new(20000, 0, 20000)
    v77 = Instance.new("Part")
    v77.Parent = Game.Workspace
    v77.Anchored = true
    v77.Position = Vector3.new(-4112.26171875, -9.8486113548279, 2757.71484375)
    v77.Size = Vector3.new(20000, 0, 20000)
    local v126 = Instance.new("Part")
    v126.Parent = Game.Workspace
    v126.Anchored = true
    v126.Position = Vector3.new(-4299.3833007813, -9.6334729194641, 3713.5805664063)
    v126.Size = Vector3.new(20000, 0, 20000)
    v78 = Instance.new("Part")
    v78.Parent = Game.Workspace
    v78.Anchored = true
    v78.Position = Vector3.new(-4433.6865234375, -9.4183349609375, 4715.2236328125)
    v78.Size = Vector3.new(20000, 0, 20000)
    local v127 = Instance.new("Part")
    v127.Parent = Game.Workspace
    v127.Anchored = true
    v127.Position = Vector3.new(-4646.7172851563, -9.2031955718994, 5683.84765625)
    v127.Size = Vector3.new(20000, 0, 20000)
    v79 = Instance.new("Part")
    v79.Parent = Game.Workspace
    v79.Anchored = true
    v79.Position = Vector3.new(-3911.3735351563, -9.9880561828613, 6502.482421875)
    v79.Size = Vector3.new(20000, 0, 20000)
    local v128 = Instance.new("Part")
    v128.Parent = Game.Workspace
    v128.Anchored = true
    v128.Position = Vector3.new(-3161.6174316406, -9.7729182243347, 6943.8598632813)
    v128.Size = Vector3.new(20000, 0, 20000)
    local v129 = Instance.new("Part")
    v129.Parent = Game.Workspace
    v129.Anchored = true
    v129.Position = Vector3.new(-2052.1459960938, -9.9880542755127, 8546.2861328125)
    v129.Size = Vector3.new(20000, 0, 20000)
    v80 = Instance.new("Part")
    v80.Parent = Game.Workspace
    v80.Anchored = true
    v80.Position = Vector3.new(-1400.4658203125, -9.7729153633118, 9297.806640625)
    v80.Size = Vector3.new(20000, 0, 20000)
    local v130 = Instance.new("Part")
    v130.Parent = Game.Workspace
    v130.Anchored = true
    v130.Position = Vector3.new(-1190.1282958984, -9.4422254264355, 10259.5078125)
    v130.Size = Vector3.new(20000, 0, 20000)
    local v131 = Instance.new("Part")
    v131.Parent = Game.Workspace
    v131.Anchored = true
    v131.Position = Vector3.new(2187.5356445313, -9.1802806854248, 9414.32421875)
    v131.Size = Vector3.new(20000, 0, 20000)
    local v132 = Instance.new("Part")
    v132.Parent = Game.Workspace
    v132.Anchored = true
    v132.Position = Vector3.new(2896.7841796875, -9.1802816390991, 7566.1171875)
    v132.Size = Vector3.new(20000, 0, 20000)
    local v133 = Instance.new("Part")
    v133.Parent = Game.Workspace
    v133.Anchored = true
    v133.Position = Vector3.new(3187.3293457031, -9.9651424884796, 6555.640625)
    v133.Size = Vector3.new(20000, 0, 20000)
    local v134 = Instance.new("Part")
    v134.Parent = Game.Workspace
    v134.Anchored = true
    v134.Position = Vector3.new(3379.8806152344, -9.7500057220459, 5558.4887695313)
    v134.Size = Vector3.new(20000, 0, 20000)
    local v135 = Instance.new("Part")
    v135.Parent = Game.Workspace
    v135.Anchored = true
    v135.Position = Vector3.new(3961.2180175781, -9.7540254592896, 6907.6040039063)
    v135.Size = Vector3.new(20000, 0, 20000)
    local v136 = Instance.new("Part")
    v136.Parent = Game.Workspace
    v136.Anchored = true
    v136.Position = Vector3.new(3976.1428222656, -9.5388865470886, 7871.6318359375)
    v136.Size = Vector3.new(20000, 0, 20000)
    local v137 = Instance.new("Part")
    v137.Parent = Game.Workspace
    v137.Anchored = true
    v137.Position = Vector3.new(-3126.8354492188, -9.8486726284027, 802.16680908203)
    v137.Size = Vector3.new(20000, 0, 20000)
    local v138 = Instance.new("Part")
    v138.Parent = Game.Workspace
    v138.Anchored = true
    v138.Position = Vector3.new(-3662.20703125, -9.6335334777832, -80.666580200195)
    v138.Size = Vector3.new(20000, 0, 20000)
    local v139 = Instance.new("Part")
    v139.Parent = Game.Workspace
    v139.Anchored = true
    v139.Position = Vector3.new(-3609.4841308594, -9.4183955192566, -1017.3029174805)
    v139.Size = Vector3.new(20000, 0, 20000)
    local v140 = Instance.new("Part")
    v140.Parent = Game.Workspace
    v140.Anchored = true
    v140.Position = Vector3.new(-3753.3005371094, -9.2032551765442, -1995.7613525391)
    v140.Size = Vector3.new(20000, 0, 20000)
    local v141 = Instance.new("Part")
    v141.Parent = Game.Workspace
    v141.Anchored = true
    v141.Position = Vector3.new(-4743.466796875, -9.9881160259247, -2393.3125)
    v141.Size = Vector3.new(20000, 0, 20000)
    v81 = Instance.new("Part")
    v81.Parent = Game.Workspace
    v81.Anchored = true
    v81.Position = Vector3.new(-5736.8989257813, -9.7729778289795, -2010.5301513672)
    v81.Size = Vector3.new(20000, 0, 20000)
    local v142 = Instance.new("Part")
    v142.Parent = Game.Workspace
    v142.Anchored = true
    v142.Position = Vector3.new(-4006.7829589844, -9.7729773521423, -3332.6442871094)
    v142.Size = Vector3.new(20000, 0, 20000)
    v82 = Instance.new("Part")
    v82.Parent = Game.Workspace
    v82.Anchored = true
    v82.Position = Vector3.new(-3065.0014648438, -9.5578379631042, -3415.2639160156)
    v82.Size = Vector3.new(20000, 0, 20000)
    local v143 = Instance.new("Part")
    v143.Parent = Game.Workspace
    v143.Anchored = true
    v143.Position = Vector3.new(-4635.9243164063, -9.4183955192566, -103.13423919678)
    v143.Size = Vector3.new(20000, 0, 20000)
    local v144 = Instance.new("Part")
    v144.Parent = Game.Workspace
    v144.Anchored = true
    v144.Position = Vector3.new(-5439.66796875, -9.2032566070557, 866.92272949219)
    v144.Size = Vector3.new(20000, 0, 20000)
    local v145 = Instance.new("Part")
    v145.Parent = Game.Workspace
    v145.Anchored = true
    v145.Position = Vector3.new(-5770.4946289063, -9.9881179332733, 1845.7347412109)
    v145.Size = Vector3.new(20000, 0, 20000)
    local v146 = Instance.new("Part")
    v146.Parent = Game.Workspace
    v146.Anchored = true
    v146.Position = Vector3.new(-5798.58203125, -9.7729787826538, 2813.7863769531)
    v146.Size = Vector3.new(20000, 0, 20000)
    local v147 = Instance.new("Part")
    v147.Parent = Game.Workspace
    v147.Anchored = true
    v147.Position = Vector3.new(-6413.759765625, -9.9881181716919, 45.978721618652)
    v147.Size = Vector3.new(20000, 0, 20000)
    local v148 = Instance.new("Part")
    v148.Parent = Game.Workspace
    v148.Anchored = true
    v148.Position = Vector3.new(-7281.0883789063, -9.3427000045776, -2053.2817382813)
    v148.Size = Vector3.new(20000, 0, 20000)
    local v149 = Instance.new("Part")
    v149.Parent = Game.Workspace
    v149.Anchored = true
    v149.Position = Vector3.new(-5939.8500976563, -9.5578384399414, -2980.478515625)
    v149.Size = Vector3.new(20000, 0, 20000)
    local v150 = Instance.new("Part")
    v150.Parent = Game.Workspace
    v150.Anchored = true
    v150.Position = Vector3.new(3151.1403808594, -9.8764214515686, 645.57568359375)
    v150.Size = Vector3.new(20000, 0, 20000)
    local v151 = Instance.new("Part")
    v151.Parent = Game.Workspace
    v151.Anchored = true
    v151.Position = Vector3.new(4175.984375, -9.6612820625305, 688.40069580078)
    v151.Size = Vector3.new(20000, 0, 20000)
    local v152 = Instance.new("Part")
    v152.Parent = Game.Workspace
    v152.Anchored = true
    v152.Position = Vector3.new(3677.6882324219, -9.4461431503296, 1697.6726074219)
    v152.Size = Vector3.new(20000, 0, 20000)
    local v153 = Instance.new("Part")
    v153.Parent = Game.Workspace
    v153.Anchored = true
    v153.Position = Vector3.new(2702.431640625, -9.2310037612915, 2118.501953125)
    v153.Size = Vector3.new(20000, 0, 20000)
    local v154 = Instance.new("Part")
    v154.Parent = Game.Workspace
    v154.Anchored = true
    v154.Position = Vector3.new(3402.7438964844, -9.0158648490906, 3122.6206054688)
    v154.Size = Vector3.new(20000, 0, 20000)
    local v155 = Instance.new("Part")
    v155.Parent = Game.Workspace
    v155.Anchored = true
    v155.Position = Vector3.new(3311.6452636719, -9.8007273674011, 4067.2041015625)
    v155.Size = Vector3.new(20000, 0, 20000)
    local v156 = Instance.new("Part")
    v156.Parent = Game.Workspace
    v156.Anchored = true
    v156.Position = Vector3.new(4368.765625, -9.8007271289825, 3317.6000976563)
    v156.Size = Vector3.new(20000, 0, 20000)
    local v157 = Instance.new("Part")
    v157.Parent = Game.Workspace
    v157.Anchored = true
    v157.Position = Vector3.new(4876.0600585938, -9.585587978363, 4320.9013671875)
    v157.Size = Vector3.new(20000, 0, 20000)
    local v158 = Instance.new("Part")
    v158.Parent = Game.Workspace
    v158.Anchored = true
    v158.Position = Vector3.new(5258.1577148438, -9.3704495429993, 5299.3999023438)
    v158.Size = Vector3.new(20000, 0, 20000)
    local v159 = Instance.new("Part")
    v159.Parent = Game.Workspace
    v159.Anchored = true
    v159.Position = Vector3.new(5620.7192382813, -9.1553115844727, 6254.3618164063)
    v159.Size = Vector3.new(20000, 0, 20000)
    local v160 = Instance.new("Part")
    v160.Parent = Game.Workspace
    v160.Anchored = true
    v160.Position = Vector3.new(5176.5659179688, -9.585587978363, 2400.6984863281)
    v160.Size = Vector3.new(20000, 0, 20000)
    local v161 = Instance.new("Part")
    v161.Parent = Game.Workspace
    v161.Anchored = true
    v161.Position = Vector3.new(6081.796875, -9.3704500198364, 3295.412109375)
    v161.Size = Vector3.new(20000, 0, 20000)
    local v162 = Instance.new("Part")
    v162.Parent = Game.Workspace
    v162.Anchored = true
    v162.Position = Vector3.new(5741.1318359375, -9.3704490661621, 1432.1351318359)
    v162.Size = Vector3.new(20000, 0, 20000)
    local v163 = Instance.new("Part")
    v163.Parent = Game.Workspace
    v163.Anchored = true
    v163.Position = Vector3.new(5813.7768554688, -9.1553101539612, 415.47988891602)
    v163.Size = Vector3.new(20000, 0, 20000)
    local v164 = Instance.new("Part")
    v164.Parent = Game.Workspace
    v164.Anchored = true
    v164.Position = Vector3.new(6412.279296875, -9.9401707649231, -563.80194091797)
    v164.Size = Vector3.new(20000, 0, 20000)
    local v165 = Instance.new("Part")
    v165.Parent = Game.Workspace
    v165.Anchored = true
    v165.Position = Vector3.new(6898.7290039063, -9.7250304222107, -1527.509765625)
    v165.Size = Vector3.new(20000, 0, 20000)
    local v166 = Instance.new("Part")
    v166.Parent = Game.Workspace
    v166.Anchored = true
    v166.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v166.Size = Vector3.new(20000, 0, 20000)
    local v167 = Instance.new("Part")
    v167.Parent = Game.Workspace
    v167.Anchored = true
    v167.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v167.Size = Vector3.new(20000, 0, 20000)
    local v168 = Instance.new("Part")
    v168.Parent = Game.Workspace
    v168.Anchored = true
    v168.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v168.Size = Vector3.new(20000, 0, 20000)
    local v169 = Instance.new("Part")
    v169.Parent = Game.Workspace
    v169.Anchored = true
    v169.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v169.Size = Vector3.new(20000, 0, 20000)
    local v170 = Instance.new("Part")
    v170.Parent = Game.Workspace
    v170.Anchored = true
    v170.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v170.Size = Vector3.new(20000, 0, 20000)
    local v171 = Instance.new("Part")
    v171.Parent = Game.Workspace
    v171.Anchored = true
    v171.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v171.Size = Vector3.new(20000, 0, 20000)
    local v172 = Instance.new("Part")
    v172.Parent = Game.Workspace
    v172.Anchored = true
    v172.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v172.Size = Vector3.new(20000, 0, 20000)
    local v173 = Instance.new("Part")
    v173.Parent = Game.Workspace
    v173.Anchored = true
    v173.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v173.Size = Vector3.new(20000, 0, 20000)
    local v174 = Instance.new("Part")
    v174.Parent = Game.Workspace
    v174.Anchored = true
    v174.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v174.Size = Vector3.new(20000, 0, 20000)
    local v175 = Instance.new("Part")
    v175.Parent = Game.Workspace
    v175.Anchored = true
    v175.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v175.Size = Vector3.new(20000, 0, 20000)
    local v176 = Instance.new("Part")
    v176.Parent = Game.Workspace
    v176.Anchored = true
    v176.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v176.Size = Vector3.new(20000, 0, 20000)
    local v177 = Instance.new("Part")
    v177.Parent = Game.Workspace
    v177.Anchored = true
    v177.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v177.Size = Vector3.new(20000, 0, 20000)
    local v178 = Instance.new("Part")
    v178.Parent = Game.Workspace
    v178.Anchored = true
    v178.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v178.Size = Vector3.new(20000, 0, 20000)
    local v179 = Instance.new("Part")
    v179.Parent = Game.Workspace
    v179.Anchored = true
    v179.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v179.Size = Vector3.new(20000, 0, 20000)
    local v180 = Instance.new("Part")
    v180.Parent = Game.Workspace
    v180.Anchored = true
    v180.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v180.Size = Vector3.new(20000, 0, 20000)
    local v181 = Instance.new("Part")
    v181.Parent = Game.Workspace
    v181.Anchored = true
    v181.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v181.Size = Vector3.new(20000, 0, 20000)
    local v182 = Instance.new("Part")
    v182.Parent = Game.Workspace
    v182.Anchored = true
    v182.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v182.Size = Vector3.new(20000, 0, 20000)
    local v183 = Instance.new("Part")
    v183.Parent = Game.Workspace
    v183.Anchored = true
    v183.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v183.Size = Vector3.new(20000, 0, 20000)
    local v184 = Instance.new("Part")
    v184.Parent = Game.Workspace
    v184.Anchored = true
    v184.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v184.Size = Vector3.new(20000, 0, 20000)
    local v185 = Instance.new("Part")
    v185.Parent = Game.Workspace
    v185.Anchored = true
    v185.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v185.Size = Vector3.new(20000, 0, 20000)
    local v186 = Instance.new("Part")
    v186.Parent = Game.Workspace
    v186.Anchored = true
    v186.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v186.Size = Vector3.new(20000, 0, 20000)
    local v187 = Instance.new("Part")
    v187.Parent = Game.Workspace
    v187.Anchored = true
    v187.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v187.Size = Vector3.new(20000, 0, 20000)
    local v188 = Instance.new("Part")
    v188.Parent = Game.Workspace
    v188.Anchored = true
    v188.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v188.Size = Vector3.new(20000, 0, 20000)
    local v189 = Instance.new("Part")
    v189.Parent = Game.Workspace
    v189.Anchored = true
    v189.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v189.Size = Vector3.new(20000, 0, 20000)
    local v190 = Instance.new("Part")
    v190.Parent = Game.Workspace
    v190.Anchored = true
    v190.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v190.Size = Vector3.new(20000, 0, 20000)
    local v191 = Instance.new("Part")
    v191.Parent = Game.Workspace
    v191.Anchored = true
    v191.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v191.Size = Vector3.new(20000, 0, 20000)
    local v192 = Instance.new("Part")
    v192.Parent = Game.Workspace
    v192.Anchored = true
    v192.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v192.Size = Vector3.new(20000, 0, 20000)
    local v193 = Instance.new("Part")
    v193.Parent = Game.Workspace
    v193.Anchored = true
    v193.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v193.Size = Vector3.new(20000, 0, 20000)
    local v194 = Instance.new("Part")
    v194.Parent = Game.Workspace
    v194.Anchored = true
    v194.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v194.Size = Vector3.new(20000, 0, 20000)
    local v195 = Instance.new("Part")
    v195.Parent = Game.Workspace
    v195.Anchored = true
    v195.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v195.Size = Vector3.new(20000, 0, 20000)
    local v196 = Instance.new("Part")
    v196.Parent = Game.Workspace
    v196.Anchored = true
    v196.Position = Vector3.new(-6474.0131835938, -9.5578384399414, -1076.6319580078)
    v196.Size = Vector3.new(20000, 0, 20000)
end

fns.fn163 = function(v1)
    local v2, v3, v4, v5, v6, v7
    v2 = v1
    v3 = v91:Clear()
    for i, v in ipairs(v82:GetPlayers()) do
        v4 = v
        if v ~= v83 then
            v6 = v91:Add(v4.Name)
        end
    end
    v7 = v90
    if v7 == v2.Name then
        v90 = nil
        v89 = false
    end
end

fns.fn164 = function(v1)
    local v2, v3, v4
    v2 = v1
    if v1 ~= v83 then
        v4 = v87:Add(v2.Name)
    end
end

fns.fn165 = function(v1)
    local v2, v3
    local fns = {}
    fns.fn166 = function()
        local v1, v2, v3, v4, v5, v6, v7
        while v80 do
            v2 = v83.Backpack
            v3 = v2:FindFirstChild("Punch")
            v4 = v3
            if not v3 then
                v2 = v83
                if v2.Character then
                    v5 = v83.Character:FindFirstChild("Punch")
                end
            end
            if v4 then
                v6 = v4.Parent
                v2 = v83
                if v6 ~= v2.Character then
                    v4.Parent = v83.Character
                end
                v5 = v83.muscleEvent:FireServer("punch", "rightHand")
                v5 = v83.muscleEvent:FireServer("punch", "leftHand")
            else
                v80 = false
            end
            v1 = task.wait(0.01)
        end
    end
    v80 = v1
    v2 = fns.fn166
    v3 = task.spawn(v2)
end

fns.fn167 = function(v1)
    local v2, v3, v4, v5, v6
    v2 = v1
    v3 = v1
    if v3 then
        v4 = v82:FindFirstChild(v2)
        if v4 then
            v90 = v4.Name
            v89 = true
            v5 = print("Started following:", v4.Name)
            v6 = followPlayer(v4)
        end
    end
end

fns.fn168 = function(v1)
    local v2, v3, v4
    local fns = {}
    fns.fn169 = function()
        local v1, v2, v3, v4, v5, v6, v7
        while v92 do
            v2 = game.Players.LocalPlayer
            v3 = v2.Backpack:FindFirstChild("Ground Slam")
            v4 = v3
            if not v3 then
                if v2.Character then
                    v5 = v2.Character:FindFirstChild("Ground Slam")
                end
            end
            if v4 then
                v7 = v4.Parent
                if v7 == v2.Backpack then
                    v4.Parent = v2.Character
                end
                v7 = v4:FindFirstChild("attackTime")
                if v7 then
                    v4.attackTime.Value = 0
                end
                v3 = v2.muscleEvent:FireServer("slam")
                v7 = v4:Activate()
            end
            v6 = task.wait(0.1)
        end
    end
    v2 = v1
    v92 = v1
    if v2 then
        v3 = fns.fn169
        v4 = task.spawn(v3)
    end
end

fns.fn170 = function(v1)
    local v2, v3, v4, v5
    v2 = v1
    v3 = v82
    if v2 ~= v3.LocalPlayer then
        v5 = v116:Add(v2.DisplayName)
    end
end

fns.fn171 = function(v1)
    local v2
    v2 = tonumber(v1)
    v115 = v2 or 0
end

fns.fn172 = function()
    local v1, v2, v3
    while true do
        v1 = task.wait(0.2)
        v2 = v89
        if v2 then
            v3 = v82:FindFirstChild(v90)
            if v3 then
                v2 = followPlayer(v3)
            else
                v89 = false
                v90 = nil
            end
        end
    end
end

fns.fn173 = function(v1)
    local v2, v3, v4, v5
    v2 = v1
    if v1 ~= v83 then
        v4 = v86:Add(v2.Name)
        v5 = v81
        v3 = v2.Name
        v5[v3] = true
    end
end

Players = game:GetService("Players")
v132 = (loadstring(game:HttpGet("https://raw.githubusercontent.com/memejames/elerium-v2-ui-library/main/Library", true)))()
v133 = Color3.fromRGB(0, 0, 0)
t3 = {main_color = v133, min_size = Vector2.new(610, 830), can_resize = false}
v131 = v132:AddWindow("Vanish Hub || Muscle Legends", t3)
t3 = v131:AddTab("Farm OP")
v134 = t3:Show()
v135 = fns.fn153
v134 = t3:AddSwitch("OP STRENGTH", v135)
ReplicatedStorage = game:GetService("ReplicatedStorage")
v1 = game:GetService("Stats")
v2 = Players.LocalPlayer
v3 = "Swift Samurai"
v4 = "Rock5M"
v5 = "ProteinEgg"
v6 = 1800
v7 = 200
v8 = 0
v9 = 1
v10 = 1101
local t15 = {}
v11 = t15[16]
v12 = 0
v13 = 0
v14 = workspace:FindFirstChild(v4)
v15 = nil
v15 = fns.fn151
v16 = nil
v16 = fns.fn93
v17 = nil
v17 = fns.fn154
v18 = nil
v18 = fns.fn155
v19 = nil
v134 = fns.fn156
v19 = v134
if not getgenv()._AutoRepFarmLoop then
    getgenv()._AutoRepFarmLoop = true
    v134 = fns.fn3
    task.spawn(v134)
end
v20 = false
v21 = nil
v21 = fns.fn5
v137 = fns.fn7
task.spawn(v137)
v134 = "Eat Egg (30 Min)"
v137 = t3:AddSwitch("Eat Egg (30 Min)", fns.fn8)
t3:AddSwitch("Anti Lag", fns.fn9)
v134 = fns.fn11
t3:AddSwitch("Anti AFK", v134)
v137 = fns.fn22
v134 = t3:AddSwitch("Hide All Frames", v137)
v137 = t3:AddButton("Auto Spin", fns.fn23)
t3:AddButton("Equip Swift Samurai", fns.fn25)
v134 = fns.fn26
t3:AddButton("Jungle Squat", v134)
v134 = t3:AddFolder("OP Rebirth")
v22 = game.Players.LocalPlayer:WaitForChild("leaderstats"):WaitForChild("Rebirths")
v23 = tick()
v24 = v22.Value
v137 = v134:AddLabel("Time")
v137.TextSize = 24
v137.Font = Enum.Font.PatrickHand
v25 = v134:AddLabel("0d 0h 0m 0s")
v25.TextSize = 20
v25.Font = Enum.Font.PatrickHand
v133 = v134:AddLabel("")
v133.TextSize = 10
v26 = v134:AddLabel("Gained Rebirths: 0")
v26.TextSize = 16
v26.Font = Enum.Font.PatrickHand
v136 = fns.fn27
v135 = task.spawn(v136)
v139 = fns.fn28
v136 = v134:AddSwitch("Fast Rebirths", v139)
v135 = fns.fn34
v139 = v134:AddSwitch("Lock Position", v135)
v133 = fns.fn36
v135 = v134:AddButton("Anti Lag", v133)
v136 = fns.fn37
v133 = v134:AddButton("Jungle Lift", v136)
v136 = t3:AddLabel("Farm Whiteout Packs")
v27 = t3:AddFolder("Auto Tools")
v28 = game:GetService("ReplicatedStorage")
v136 = game:GetService("Players")
v29 = game:GetService("Stats")
v30 = v136.LocalPlayer
v31 = "Swift Samurai"
v32 = "Rock5M"
v33 = "ProteinEgg"
v34 = 1800
v35 = 160
v36 = 0.01
v37 = 5
v38 = 700
v138 = {}
v39 = v138[0]
v40 = 0
v41 = 0
v42 = workspace:FindFirstChild(v32)
v43 = nil
v43 = fns.fn38
v44 = nil
v44 = fns.fn40
v45 = nil
v45 = fns.fn41
v46 = nil
v46 = fns.fn42
v47 = nil
v47 = fns.fn4
v133 = getgenv()
if not v133._AutoRepFarmLoop then
    v138 = getgenv()
    v138._AutoRepFarmLoop = true
    v138 = task.spawn(fns.fn111)
end
v133 = fns.fn44
v138 = v27:AddButton("Gamepass AutoLift", v133)
v133 = fns.fn45
v135 = v133("Weight", "AutoWeight")
v138 = v133("Pushups", "AutoPushups")
v135 = v133("Handstands", "AutoHandstands")
v138 = v133("Situps", "AutoSitups")
v140 = v27
v139 = fns.fn48
v140:AddSwitch("Auto Punch", v139)
v139 = v27
v138 = fns.fn51
v135 = v139:AddSwitch("Fast Tools", v138)
v138 = t3:AddFolder("Rock Farming")
v48 = nil
v48 = fns.fn52
v140 = fns.fn53
v139 = v138:AddSwitch("Farm Tiny Island Rock", v140)
v141 = fns.fn55
v140 = v138:AddSwitch("Farm Starter Island Rock", v141)
v142 = fns.fn57
v141 = v138:AddSwitch("Farm Legend Beach Rock", v142)
v143 = fns.fn59
v142 = v138:AddSwitch("Farm Frost Gym Rock", v143)
v143 = v138:AddSwitch("Farm Mythical Gym Rock", fns.fn61)
v144 = fns.fn63
v138:AddSwitch("Farm Eternal Gym Rock", v144)
v144 = v138:AddSwitch("Farm Legend Gym Rock", fns.fn65)
v145 = fns.fn67
v138:AddSwitch("Farm Muscle King Gym Rock", v145)
v146 = fns.fn69
v145 = v138:AddSwitch("Farm Ancient Jungle Rock", v146)
getgenv().StarterIslandBenchPress = false
getgenv().StarterIslandSquat = false
getgenv().StarterIslandDeadlift = false
getgenv().StarterIslandPullUp = false
getgenv().StarterIslandBoulder = false
getgenv().LegendBeachBenchPress = false
getgenv().LegendBeachSquat = false
getgenv().LegendBeachDeadlift = false
getgenv().LegendBeachPullUp = false
getgenv().LegendBeachBoulder = false
getgenv().FrostGymBenchPress = false
getgenv().FrostGymSquat = false
getgenv().FrostGymDeadlift = false
getgenv().FrostGymPullUp = false
getgenv().FrostGymBoulder = false
getgenv().MythicalGymBenchPress = false
getgenv().MythicalGymSquat = false
getgenv().MythicalGymDeadlift = false
getgenv().MythicalGymPullUp = false
getgenv().MythicalGymBoulder = false
getgenv().EternalGymBenchPress = false
getgenv().EternalGymSquat = false
getgenv().EternalGymDeadlift = false
getgenv().EternalGymPullUp = false
getgenv().EternalGymBoulder = false
getgenv().LegendGymBenchPress = false
getgenv().LegendGymSquat = false
getgenv().LegendGymDeadlift = false
getgenv().LegendGymPullUp = false
getgenv().LegendGymBoulder = false
getgenv().MuscleKingGymBenchPress = false
getgenv().MuscleKingGymSquat = false
getgenv().MuscleKingGymDeadlift = false
getgenv().MuscleKingGymPullUp = false
getgenv().MuscleKingGymBoulder = false
getgenv().JungleGymBenchPress = false
getgenv().JungleGymSquat = false
getgenv().JungleGymDeadlift = false
getgenv().JungleGymPullUp = false
getgenv().JungleGymBoulder = false
v147 = CFrame.new(-17.0609932, 3.31417918, -2.48164988)
local v178 = CFrame.new(-48.8711243, 3.31417918, -11.8831778)
local v179 = CFrame.new(-48.8711243, 3.31417918, -11.8831778)
v148 = CFrame.new(-33.3047485, 3.31417918, -11.8831778)
v149 = CFrame.new(-33.3047485, 3.31417918, -11.8831778)
v146 = {BenchPress = v147, Squat = v178, Deadlift = v179, PullUp = v148, ["Boulder"] = v149}
v150 = CFrame.new(470.334656, 3.31417966, -321.053925)
v151 = CFrame.new(470.334656, 3.31417966, -321.053925)
local v180 = CFrame.new(470.334656, 3.31417966, -321.053925)
v152 = CFrame.new(470.334656, 3.31417966, -321.053925)
v153 = CFrame.new(470.334656, 3.31417966, -321.053925)
t4 = {BenchPress = v150, ["Squat"] = v151, Deadlift = v180, PullUp = v152, ["Boulder"] = v153}
local v181 = CFrame.new(-3013.24194, 39.2158546, -335.036926)
v148 = CFrame.new(-2933.47998, 29.6399612, -579.946045)
v154 = CFrame.new(-2933.47998, 29.6399612, -579.946045)
t5 = {BenchPress = v181, Squat = v148, Deadlift = v154, ["PullUp"] = CFrame.new(-2933.47998, 29.6399612, -579.946045), ["Boulder"] = CFrame.new(-2933.47998, 29.6399612, -579.946045)}
v151 = CFrame.new(2371.7356, 39.2158546, 1246.31555)
v152 = CFrame.new(2489.21484, 3.67686629, 849.051025)
v147 = CFrame.new(2489.21484, 3.67686629, 849.051025)
local v182 = CFrame.new(2489.21484, 3.67686629, 849.051025)
v155 = CFrame.new(2489.21484, 3.67686629, 849.051025)
local t16 = {["BenchPress"] = v151, Squat = v152, ["Deadlift"] = v147, ["PullUp"] = v182, ["Boulder"] = v155}
v148 = CFrame.new(-7176.19141, 45.394104, -1106.31421)
local v183 = CFrame.new(-7176.19141, 45.394104, -1106.31421)
v150 = CFrame.new(-7176.19141, 45.394104, -1106.31421)
v154 = CFrame.new(-7176.19141, 45.394104, -1106.31421)
local t17 = {["BenchPress"] = v148, Squat = v183, Deadlift = v150, ["PullUp"] = v154, ["Boulder"] = CFrame.new(-7176.19141, 45.394104, -1106.31421)}
v152 = CFrame.new(4111.91748, 1020.46674, -3799.97217)
local v184 = CFrame.new(4304.99023, 987.829956, -4124.2334)
local v185 = CFrame.new(4304.99023, 987.829956, -4124.2334)
v147 = CFrame.new(4304.99023, 987.829956, -4124.2334)
v156 = CFrame.new(4304.99023, 987.829956, -4124.2334)
local t18 = {BenchPress = v152, ["Squat"] = v184, Deadlift = v185, ["PullUp"] = v147, ["Boulder"] = v156}
local v186 = CFrame.new(-8590.06152, 46.0167427, -6043.34717)
v154 = CFrame.new(-8940.12402, 13.1642084, -5699.13477)
v151 = CFrame.new(-8940.12402, 13.1642084, -5699.13477)
v150 = CFrame.new(-8940.12402, 13.1642084, -5699.13477)
v157 = CFrame.new(-8940.12402, 13.1642084, -5699.13477)
local t19 = {BenchPress = v186, ["Squat"] = v154, Deadlift = v151, PullUp = v150, ["Boulder"] = v157}
local v187 = CFrame.new(-8173, 64, 1898)
v147 = CFrame.new(-8352, 34, 2878)
v148 = CFrame.new(-8352, 34, 2878)
local v188 = CFrame.new(-8666, 34, 2070)
v158 = CFrame.new(-8621, 34, 2684)
t6 = {BenchPress = v187, Squat = v147, ["Deadlift"] = v148, ["PullUp"] = v188, ["Boulder"] = v158}
v49 = {StarterIsland = v146, LegendBeach = t4, FrostGym = t5, ["MythicalGym"] = t16, EternalGym = t17, ["LegendGym"] = t18, MuscleKingGym = t19, JungleGym = t6}
v135 = fns.fn71
v157 = "teleportLoop"
_G[v157] = v135
v135 = t3:AddFolder("Rebirths")
t6 = v135:AddTextBox("Rebirth Target", fns.fn73)
v50 = ({})[20]
v156 = fns.fn74
v51 = v135:AddSwitch("Auto Rebirth Target", v156, "Renacimiento automático hasta alcanzar el objetivo")
v157 = "Auto Rebirth (Infinite)"
v156 = "Auto Rebirth (Infinite)"
v157 = fns.fn76
v50 = v135:AddSwitch("Auto Rebirth (Infinite)", v157, "Renacimiento continuo sin parar")
t6 = fns.fn78
v135:AddSwitch("Auto Size 1", t6, "Establece el tamaño del personaje a 1 continuamente")
v155 = fns.fn80
v135:AddSwitch("Auto Teleport to Muscle King", v155, "Teletransporte continuo al Rey Músculo")
v52 = game:GetService("Lighting")
v156 = "Late"
v155 = {"Tomorrow", "Noon", "Late", v156, "Evening", "Midnight", "SunRise", "EarlyMorning"}
t5 = t3:AddDropdown("Change Time", fns.fn1)
local v189 = v131:AddTab("Stats Farm")
v53 = game.Players.LocalPlayer
v54 = v53:WaitForChild("leaderstats"):WaitForChild("Strength")
v55 = v53:WaitForChild("Durability")
v56 = nil
v56 = fns.fn82
v57 = v189:AddLabel("Fast Rep Time: 0d 0h 0m 0s")
v57.TextSize = 20
v58 = v189:AddLabel("Strength Rate: 0 /Hour | 0 /Day | 0 /Week | 0 /Month")
v58.TextSize = 20
v59 = v189:AddLabel("Durability Rate: 0 /Hour | 0 /Day | 0 /Week | 0 /Month")
v59.TextSize = 20
v153 = v189:AddLabel("")
v153.TextSize = 10
v189:AddLabel("Stats:").TextSize = 24
v60 = v189:AddLabel("Strength: 0 | Gained: 0")
v60.TextSize = 20
v61 = v189:AddLabel("Durability: 0 | Gained: 0")
v61.TextSize = 20
v62 = tick()
v63 = v54.Value
v64 = v55.Value
v65 = false
v66 = {}
v67 = {}
v68 = 10
t6 = fns.fn83
t4 = task.spawn(t6)
t6 = v131:AddTab("Calculator", Color3.fromRGB(200, 100, 100))
v69 = 0
v70 = {}
v149 = t6:AddFolder("Pack Damage Calculator")
t4 = fns.fn84
v153 = v149:AddTextBox("Pack Damage)", t4)
t4 = v149:AddLabel("")
v71 = t4
v153 = 8
v156 = false
for i = 1, 8 do
    t4 = v70
    v146 = string.format
    t4[i] = v149:AddLabel(v146("%d pack(s): -", i))
end
t4 = fns.fn90
v159 = v149:AddButton("Calculate Damage", t4)
v72 = 0
v73 = {}
t4 = t6:AddFolder("Pack Durability Calculator")
v157 = fns.fn91
v159 = t4:AddTextBox("durability", v157)
v157 = t4:AddLabel("")
v74 = v157
v156 = 1
v153 = false
for i = 1, 8 do
    v157 = v73
    v157[i] = t4:AddLabel(string.format("%d pack(s): -", i))
end
v157 = fns.fn132
v156 = t4:AddButton("Calculate Durability", v157)
v157 = v131:AddTab("Kills")
v153 = game:GetService("Players")
local t20 = {}
v75 = t20
local t21 = {}
v76 = t21
v77 = false
v78 = false
v79 = false
v80 = false
local t22 = {}
v81 = t22
local v190 = v157:AddLabel("Equip Packs")
v190.TextSize = 14
v190.Font = Enum.Font.Merriweather
v190.TextColor3 = Color3.fromRGB(255, 255, 255)
v150 = fns.fn133
v146 = v157:AddDropdown("Select Pet", v150)
v150 = v146:Add("Wild Wizard")
v146:Add("Mighty Monster")
v82 = game:GetService("Players")
v147 = v82
v83 = v147.LocalPlayer
v84 = false
v158 = fns.fn43
v154 = v157:AddTextBox("Whitelist", v158)
v152 = fns.fn134
v158 = v157:AddButton("NaN Size", v152)
v85 = {"https://raw.githubusercontent.com/SadOz8/Stuffs/refs/heads/main/Crack", "https://raw.githubusercontent.com/SadOz8/Stuffs/refs/heads/main/Crack2", "https://raw.githubusercontent.com/SadOz8/Stuffs/refs/heads/main/Crack3", "https://raw.githubusercontent.com/SadOz8/Stuffs/refs/heads/main/Crack4", "https://raw.githubusercontent.com/SadOz8/Stuffs/refs/heads/main/Crack5", "https://raw.githubusercontent.com/SadOz8/Stuffs/refs/heads/main/Crack6"}
v148 = fns.fn135
v152 = v157:AddSwitch("Auto Kill", v148)
v151 = fns.fn138
v148 = v157:AddTextBox("UnWhitelist", v151)
v160 = fns.fn139
v151 = v157:AddSwitch("Auto Whitelist Friends", v160)
v152 = fns.fn141
v86 = v157:AddDropdown("Select Target", v152)
v148 = fns.fn142
v160 = v157:AddTextBox("Remove Target", v148)
for i, v in ipairs(v82:GetPlayers()) do
    v161 = v
    if v ~= v83 then
        v147 = v86:Add(v161.Name)
        v158 = v81
        v148 = v161.Name
        v158[v148] = true
    end
end
v154 = v82.PlayerAdded
v148 = fns.fn173
v154:Connect(v148)
v148 = v82.PlayerRemoving
v154 = fns.fn108
v162 = v148:Connect(v154)
v158 = fns.fn97
v154 = v157:AddSwitch("Start Kill Target", v158)
v148 = fns.fn113
v87 = v157:AddDropdown("Select View Target", v148)
for i, v in ipairs(v82:GetPlayers()) do
    v163 = v
    if v ~= v83 then
        v87:Add(v163.Name)
    end
end
v147 = v82.PlayerAdded
v164 = fns.fn164
v147:Connect(v164)
v164 = v82.PlayerRemoving
v147 = fns.fn130
v165 = v164:Connect(v147)
v158 = fns.fn149
v147 = v157:AddSwitch("View Player", v158)
v164 = fns.fn165
v158 = v157:AddSwitch("AutoHitNoAnim]", v164)
v165 = fns.fn87
v164 = v157:AddSwitch("Quick Hit", v165)
v88 = false
v147 = fns.fn85
v165 = v157:AddSwitch("God Mode", v147)
v89 = false
v90 = nil
v147 = fns.fn106
v164 = "followPlayer"
_G[v164] = v147
v158 = "Follow Player(TP)"
v165 = "Follow Player(TP)"
v158 = fns.fn167
v91 = v157:AddDropdown("Follow Player(TP)", v158)
for i, v in ipairs(v82:GetPlayers()) do
    v166 = v
    if v ~= v83 then
        v91:Add(v166.Name)
    end
end
v168 = v82.PlayerAdded
v167 = fns.fn131
v168:Connect(v167)
v167 = v82.PlayerRemoving
v168 = fns.fn163
v169 = v167:Connect(v168)
v147 = fns.fn92
v168 = v157:AddButton("Unfollow", v147)
v167 = fns.fn172
v169 = task.spawn(v167)
v92 = false
v167 = v157:AddSwitch("Damage With Godmode", fns.fn168)
v169 = fns.fn162
v157:AddButton("freeze Water", v169)
v168 = fns.fn158
v169 = v157:AddButton("Stick Dead", v168)
for i, v in ipairs(v155) do
    v170 = t5:Add(v)
end
v168 = v131:AddTab("Stats Players")
v93 = ""
v171 = fns.fn104
v172 = v168:AddDropdown("Select Player", v171)
v171 = {}
v173 = game:GetService("Players")
for k, v in pairs(v173:GetPlayers()) do
    local v191 = v
    v173 = v191.DisplayName
    v174 = table.insert(v171, (v173 .. (" | " .. v191.Name)))
end
for i, v in ipairs(v171) do
    v172:Add(v)
end
v94 = nil
v94 = fns.fn100
v95 = nil
v95 = fns.fn115
v96 = nil
v96 = fns.fn101
v97 = v168:AddLabel("")
v98 = v168:AddLabel("")
v99 = v168:AddLabel("")
v100 = v168:AddLabel("")
v101 = v168:AddLabel("")
v102 = v168:AddLabel("")
v103 = v168:AddLabel("")
v104 = v168:AddLabel("")
v105 = v168:AddLabel("")
v106 = v168:AddLabel("")
v107 = v168:AddLabel("")
v108 = v168:AddLabel("")
task.spawn(fns.fn116)
local v192 = v131:AddTab("Teleport")
v192:AddButton("Spawn", fns.fn117)
v192:AddButton("Secret Area", fns.fn95)
v192:AddButton("Tiny Island", fns.fn118)
v192:AddButton("Frozen Island", fns.fn119)
v192:AddButton("Mythical Island", fns.fn120)
v192:AddButton("***** Island", fns.fn114)
v192:AddButton("Legend Island", fns.fn121)
v192:AddButton("Muscle King Island", fns.fn122)
v192:AddButton("Jungle Island", fns.fn123)
v192:AddButton("Brawl Lava", fns.fn124)
v192:AddButton("Brawl Desert", fns.fn2)
v192:AddButton("Brawl Regular", fns.fn112)
local v193 = v131:AddTab("Crystals")
v109 = game:GetService("ReplicatedStorage")
local t23 = {["name"] = "Blue Birdie", rarity = "Basic"}
t7 = {["name"] = "Orange Hedgehog", ["rarity"] = "Basic"}
local t24 = {["name"] = "Blue Aura", ["rarity"] = "Basic"}
local t25 = {["name"] = "Red Kitty", ["rarity"] = "Basic"}
local t26 = {["name"] = "Dark Vampy", ["rarity"] = "Advanced"}
local t27 = {["name"] = "Blue Bunny", ["rarity"] = "Basic"}
local t28 = {["name"] = "Red Aura", rarity = "Basic"}
t8 = {["name"] = "Blue Aura", rarity = "Basic"}
t9 = {["name"] = "Green Aura", ["rarity"] = "Basic"}
local t29 = {["name"] = "Purple Aura", ["rarity"] = "Basic"}
local t30 = {["name"] = "Red Aura", rarity = "Basic"}
t10 = {["name"] = "Yellow Aura", rarity = "Basic"}
local t31 = {t23, t7, t24, t25, t26, t27, t28, t8, t9, t29, t30, t10}
t10 = {name = "Silver Dog", ["rarity"] = "Basic"}
local t32 = {name = "Green Aura", rarity = "Advanced"}
t9 = {name = "Dark Golem", ["rarity"] = "Advanced"}
local t33 = {name = "Green Butterfly", ["rarity"] = "Advanced"}
local t34 = {name = "Crimson Falcon", ["rarity"] = "Rare"}
local t35 = {name = "Red Aura", rarity = "Basic"}
t7 = {name = "Blue Aura", ["rarity"] = "Basic"}
local t36 = {name = "Green Aura", rarity = "Basic"}
t11 = {name = "Purple Aura", rarity = "Basic"}
t12 = {name = "Red Aura", ["rarity"] = "Basic"}
local t37 = {t10, t32, t9, t33, t34, t35, t7, t36, t11, t12, {name = "Yellow Aura", ["rarity"] = "Basic"}}
local t38 = {name = "Yellow Butterfly", ["rarity"] = "Advanced"}
local t39 = {name = "Purple Dragon", ["rarity"] = "Rare"}
local t40 = {name = "Blue Pheonix", ["rarity"] = "Epic"}
local t41 = {name = "Orange Pegasus", rarity = "Rare"}
t9 = {name = "Lightning", ["rarity"] = "Rare"}
t11 = {t38, t39, t40, t41, t9, {name = "Electro", rarity = "Advanced"}}
local t42 = {["name"] = "Purple Falcon", ["rarity"] = "Rare"}
local t43 = {["name"] = "Red Dragon", ["rarity"] = "Rare"}
local t44 = {["name"] = "Blue Firecaster", rarity = "Epic"}
t10 = {["name"] = "Golden Pheonix", rarity = "Epic"}
t7 = {["name"] = "Power Lightning", ["rarity"] = "Rare"}
local t45 = {t42, t43, t44, t10, t7, {["name"] = "Dark Lightning", rarity = "Epic"}}
local t46 = {["name"] = "Red Firecaster", ["rarity"] = "Epic"}
local t47 = {["name"] = "Infernal Dragon", ["rarity"] = "Unique"}
local t48 = {["name"] = "White Pegasus", rarity = "Rare"}
t8 = {["name"] = "Golden Pheonix", ["rarity"] = "Epic"}
t10 = {t46, t47, t48, t8, {["name"] = "Inferno", ["rarity"] = "Epic"}, {["name"] = "Dark Storm", rarity = "Unique"}}
local t49 = {["name"] = "Ultra Birdie", ["rarity"] = "Unique"}
local t50 = {["name"] = "Magic Butterfly", ["rarity"] = "Unique"}
local t51 = {["name"] = "Green Firecaster", rarity = "Epic"}
t13 = {["name"] = "White Pheonix", ["rarity"] = "Epic"}
t8 = {t49, t50, t51, t13, {["name"] = "Supernova", ["rarity"] = "Epic"}, {["name"] = "Purple Nova", ["rarity"] = "Unique"}}
t13 = {{["name"] = "Frostwave Legends Penguin", ["rarity"] = "Rare"}, {["name"] = "Phantom Genesis Dragon", ["rarity"] = "Rare"}, {["name"] = "Dark Legends Manticore", ["rarity"] = "Epic"}, {["name"] = "Ultimate Supernova Pegasus", ["rarity"] = "Epic"}, {["name"] = "Aether Spirit Bunny", ["rarity"] = "Unique"}, {["name"] = "Cybernetic Showdown Dragon", rarity = "Unique"}}
local t52 = {["name"] = "Eternal Strike Leviathan", ["rarity"] = "Rare"}
local t53 = {["name"] = "Lightning Strike Phantom", ["rarity"] = "Epic"}
local t54 = {["name"] = "Darkstar Hunter", rarity = "Unique"}
t14 = {["name"] = "Muscle King", ["rarity"] = "Unique"}
local t55 = {t52, t53, t54, t14, {["name"] = "Azure Tundra", ["rarity"] = "Epic"}, {["name"] = "Ultra Inferno", ["rarity"] = "Rare"}}
t14 = {{["name"] = "Entropic Blast", ["rarity"] = "Unique"}, {["name"] = "Muscle Sensei", ["rarity"] = "Unique"}, {["name"] = "Grand Supernova", ["rarity"] = "Epic"}, {["name"] = "Neon Guardian", ["rarity"] = "Unique"}, {["name"] = "Eternal Megastrike", ["rarity"] = "Unique"}, {["name"] = "Golden Viking", ["rarity"] = "Epic"}, {["name"] = "Astral Electro", ["rarity"] = "Epic"}, {["name"] = "Dark Electro", ["rarity"] = "Epic"}, {["name"] = "Enchanted Mirage", ["rarity"] = "Epic"}, {["name"] = "Ultra Mirage", ["rarity"] = "Unique"}, {["name"] = "Unstable Mirage", ["rarity"] = "Unique"}}
t1 = {["Blue Crystal"] = t31, ["Green Crystal"] = t37, ["Frost Crystal"] = t11, ["Mythical Crystal"] = t45, ["Inferno Crystal"] = t10, ["Legends Crystal"] = t8, ["Muscle Elite Crystal"] = t13, ["Galaxy Oracle Crystal"] = t55, ["Jungle Crystal"] = t14}
v110 = nil
v110 = fns.fn126
v111 = ""
v112 = ""
t14 = {fns.fn125()}
t14 = v193:AddLabel("=== Buy pets and auras ===")
local v194 = v193:AddDropdown("Select pet", fns.fn96)
v194:Add("Blue Birdie (Basic)")
t13 = "Orange Hedgehog (Basic)"
t14 = v194:Add("Orange Hedgehog (Basic)")
v194:Add("Red Kitty (Basic)")
t14 = "Blue Bunny (Basic)"
t13 = v194:Add("Blue Bunny (Basic)")
v194:Add("Silver Dog (Basic)")
t13 = "Dark Vampy (Advanced)"
t14 = v194:Add("Dark Vampy (Advanced)")
v194:Add("Dark Golem (Advanced)")
t14 = "Green Butterfly (Advanced)"
t13 = v194:Add("Green Butterfly (Advanced)")
v194:Add("Yellow Butterfly (Advanced)")
t13 = "Crimson Falcon (Rare)"
t14 = v194:Add("Crimson Falcon (Rare)")
v194:Add("Purple Dragon (Rare)")
t14 = "Orange Pegasus (Rare)"
t13 = v194:Add("Orange Pegasus (Rare)")
v194:Add("Purple Falcon (Rare)")
t13 = "Red Dragon (Rare)"
t14 = v194:Add("Red Dragon (Rare)")
v194:Add("White Pegasus (Rare)")
t14 = "Frostwave Legends Penguin (Rare)"
t13 = v194:Add("Frostwave Legends Penguin (Rare)")
v194:Add("Phantom Genesis Dragon (Rare)")
t13 = "Eternal Strike Leviathan (Rare)"
t14 = v194:Add("Eternal Strike Leviathan (Rare)")
v194:Add("Blue Pheonix (Epic)")
t14 = "Blue Firecaster (Epic)"
t13 = v194:Add("Blue Firecaster (Epic)")
v194:Add("Golden Pheonix (Epic)")
t13 = "Red Firecaster (Epic)"
t14 = v194:Add("Red Firecaster (Epic)")
v194:Add("Green Firecaster (Epic)")
t14 = "White Pheonix (Epic)"
t13 = v194:Add("White Pheonix (Epic)")
v194:Add("Dark Legends Manticore (Epic)")
t13 = "Ultimate Supernova Pegasus (Epic)"
t14 = v194:Add("Ultimate Supernova Pegasus (Epic)")
v194:Add("Lightning Strike Phantom (Epic)")
t14 = "Golden Viking (Epic)"
t13 = v194:Add("Golden Viking (Epic)")
v194:Add("Infernal Dragon (Unique)")
t13 = "Ultra Birdie (Unique)"
t14 = v194:Add("Ultra Birdie (Unique)")
v194:Add("Magic Butterfly (Unique)")
t14 = "Aether Spirit Bunny (Unique)"
t13 = v194:Add("Aether Spirit Bunny (Unique)")
v194:Add("Cybernetic Showdown Dragon (Unique)")
t13 = "Darkstar Hunter (Unique)"
t14 = v194:Add("Darkstar Hunter (Unique)")
v194:Add("Muscle Sensei (Unique)")
t14 = "Neon Guardian (Unique)"
t13 = v194:Add("Neon Guardian (Unique)")
local v195 = v193:AddDropdown("Select Aura", fns.fn107)
t8 = "Blue Aura (Basic)"
v195:Add("Blue Aura (Basic)")
t14 = "Green Aura (Basic)"
t13 = v195:Add("Green Aura (Basic)")
t8 = v195:Add("Purple Aura (Basic)")
t13 = "Red Aura (Basic)"
t14 = v195:Add("Red Aura (Basic)")
t8 = "Yellow Aura (Basic)"
v195:Add("Yellow Aura (Basic)")
t14 = "Ultra Inferno  (Rare)"
t13 = v195:Add("Ultra Inferno  (Rare)")
t8 = v195:Add("Azure Tundra (Epic)")
t13 = "Grand Supernova (Epic)"
t14 = v195:Add("Grand Supernova (Epic)")
t8 = "Muscle King (Unique)"
v195:Add("Muscle King (Unique)")
t14 = "Entropic Blast (Unique)"
t13 = v195:Add("Entropic Blast (Unique)")
t8 = v195:Add("Eternal Megastrike (Unique)")
t14 = v193:AddLabel("=== System to buys===")
t8 = fns.fn127
v193:AddSwitch("Auto Buy Pet", t8)
t14 = fns.fn109
t8 = v193:AddSwitch("Auto buy Aura", t14)
t14 = v131:AddTab("Gift")
t8 = t14:AddLabel("Gifting Protein egg:")
t8.TextSize = 22
v113 = t14:AddLabel("Protein Eggs: 0")
v113.TextSize = 20
v114 = nil
v115 = 0
t13 = fns.fn129
v116 = t14:AddDropdown("Player to Gift Eggs", t13)
for i, v in ipairs(v82:GetPlayers()) do
    v176 = v
    if v176 ~= v82.LocalPlayer then
        t10 = v116:Add(v176.DisplayName)
    end
end
t9 = v82.PlayerAdded
t11 = fns.fn170
t10 = t9:Connect(t11)
t11 = t14:AddTextBox("Amount of Eggs", fns.fn171)
t9 = fns.fn103
t14:AddButton("Gift Eggs", t9)
t9 = t14:AddLabel("Gifting Tropical Shakes:")
t9.TextSize = 22
v117 = t14:AddLabel("Tropical Shakes: 0")
v117.TextSize = 18
v118 = nil
v119 = 0
t11 = fns.fn157
v120 = t14:AddDropdown("Player to Gift Tropical Shakes", t11)
for i, v in ipairs(v82:GetPlayers()) do
    v177 = v
    if v177 ~= v82.LocalPlayer then
        v120:Add(v177.DisplayName)
    end
end
v82.PlayerAdded:Connect(fns.fn143)
t14:AddTextBox("Tropical Shakes gift", fns.fn144)
t12 = fns.fn145
t14:AddButton("Gift Tropical Shakes", t12)
v121 = nil
v121 = fns.fn146
task.spawn(fns.fn147)
t2 = {"Tropical Shake", "Energy Shake", "Protein Bar", "TOUGH Bar", "Protein Shake", "ULTRA Shake", "Energy Bar"}
v122 = nil
v122 = fns.fn105
v123 = nil
v123 = fns.fn102
v124 = false
task.spawn(fns.fn148)
t14:AddButton("Eat Everything", fns.fn94)
local v196 = v131:AddTab("Credits")
v196:AddLabel("Made by XxDEMONxX")
v196:AddLabel("Made by XxDEMONxX")
