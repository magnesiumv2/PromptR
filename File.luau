print("Welcome to the Panel")

wait(5)

print(" ")
warn("oficial version is in https://raw.githubusercontent.com/magnesiumv2/PromptR/refs/heads/main/PromptR.txt")

wait(1)

warn("this is a secure and different script to Brookhaven RP")
local User = game:GetService("Players").LocalPlayer
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/magnesiumv2/PromptR/refs/heads/main/main.lua.txt"))()

local Window = WindUI:CreateWindow({
    Title = "PromptR (Re-Continued): (User$"..User.DisplayName..")-[~]",
    Author = "TEEA - (Táticas Especiais e Estratégias Avançadas). Developed by PersistanceExploiter (Magnesium)",
    Icon = "terminal",
    Size = UDim2.fromOffset(550, 380),
    Theme = "Dark"
})

local MainTab = Window:Tab({
    Title = "Principal",
})

local InputAlvos = MainTab:Input({
    Title = "Select a Player to Administrate",
    Desc = "the Player will be punished from yours commands",
    Callback = function(OpcaoSelecionada)
        if OpcaoSelecionada == "" then 
            AlvoSelecionado = ""
            return 
        end
        
        local argumento = string.lower(OpcaoSelecionada)
        local Players = game:GetService("Players")
        local LocalPlayer = Players.LocalPlayer

        local jogadorEncontrado = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                -- Usando string.find para localizar o alvo por qualquer parte do Nome ou DisplayName
                if string.find(string.lower(p.Name), argumento) or string.find(string.lower(p.DisplayName), argumento) then
                    jogadorEncontrado = p.Name
                    break
                end
            end
        end

        if jogadorEncontrado then
            AlvoSelecionado = jogadorEncontrado
        else
            AlvoSelecionado = OpcaoSelecionada -- Mantém o texto bruto para o caso de strings globais ou carregamentos tardios
        end
    end
})

local ListaBanidos = {}

local BanParagraph = MainTab:Paragraph({
    Title = "Banneds",
    Desc = "404"
})

local function AtualizarTextoBanidos()
    local nomes = {}
    for _, nome in pairs(ListaBanidos) do
        table.insert(nomes, nome)
    end
    if #nomes > 0 then
        BanParagraph:SetDesc(" " .. table.concat(nomes, ", ") .. " ")
    else
        BanParagraph:SetDesc("Nenhum")
    end
end

MainTab:Button({
    Title = ":ban",
    Desc = "não deixa o infrator jogar neste servidor",
    Callback = function()
        if not AlvoSelecionado or AlvoSelecionado == "" then return end
        
        local Players = game:GetService("Players")
        local WorkspaceCom = workspace:FindFirstChild("WorkspaceCom")
        local target = nil
        
        for _, player in pairs(Players:GetPlayers()) do
            if string.find(string.lower(player.Name), string.lower(AlvoSelecionado)) == 1 or string.find(string.lower(player.DisplayName), string.lower(AlvoSelecionado)) == 1 then
                target = player
                break
            end
        end
        
        if target then
            local trafficCones = WorkspaceCom and WorkspaceCom:FindFirstChild("001_TrafficCones")
            if not trafficCones then return end
            
            local targetUserId = target.UserId
            if ListaBanidos[targetUserId] then return end
            
            ListaBanidos[targetUserId] = target.Name
            AtualizarTextoBanidos()
            
            task.spawn(function()
                while ListaBanidos[targetUserId] do
                    local currentTarget = Players:GetPlayerByUserId(targetUserId)
                    if currentTarget and currentTarget.Character and currentTarget.Character:FindFirstChild("HumanoidRootPart") then
                        local character = currentTarget.Character
                        local targetHRP = character.HumanoidRootPart
                        local humanoid = character:FindFirstChildOfClass("Humanoid")
                        
                        if humanoid and humanoid.Health > 0 then
                            local velocidade = targetHRP.AssemblyLinearVelocity
                            local destinoPunishCFrame = targetHRP.CFrame
                            
                            if humanoid.Sit or character:FindFirstChild("Seat") or character:FindFirstChild("VehicleSeat") or humanoid.SeatPart then
                                destinoPunishCFrame = CFrame.new(99999999999999, -501, -9999999999999999)
                                local cadeiraFisica = humanoid.SeatPart or character:FindFirstChild("Seat") or character:FindFirstChild("VehicleSeat")
                                if cadeiraFisica and cadeiraFisica:IsA("BasePart") then
                                    pcall(function()
                                        if cadeiraFisica.Anchored then
                                            cadeiraFisica.Anchored = false
                                        end
                                    end)
                                end
                            else
                                local baseCFrame = targetHRP.CFrame
                                local pernaDireita = character:FindFirstChild("RightLeg") or character:FindFirstChild("RightLowerLeg") or character:FindFirstChild("Right Leg")
                                if pernaDireita and pernaDireita:IsA("BasePart") then
                                    baseCFrame = pernaDireita.CFrame
                                end
                                
                                if velocidade.Magnitude > 1 then
                                    destinoPunishCFrame = baseCFrame + (velocidade * 0.15)
                                else
                                    destinoPunishCFrame = baseCFrame
                                end
                            end
                            
                            local props = trafficCones:GetChildren()
                            if #props > 0 then
                                for _, prop in pairs(props) do
                                    if not ListaBanidos[targetUserId] then break end
                                    local setCFrameRemote = prop:FindFirstChild("SetCurrentCFrame")
                                    if setCFrameRemote and setCFrameRemote:IsA("RemoteFunction") then
                                        task.spawn(function()
                                            pcall(function()
                                                setCFrameRemote:InvokeServer(destinoPunishCFrame)
                                            end)
                                        end)
                                    end
                                end
                            end
                        end
                    end
                    task.wait(0.1)
                end
            end)
        end
    end
})

MainTab:Button({
    Title = ":unban",
    Desc = "permite o infrator jogar neste servidor",
    Callback = function()
        ListaBanidos = {}
        AtualizarTextoBanidos()
    end
})

MainTab:Button({
    Title = ":punish",
    Desc = "Teleporta os cones para o alvo; se ele sentar, a cadeira vai para o limbo",
    Callback = function()
        if AlvoSelecionado ~= "" then
            local Players = game:GetService("Players")
            local WorkspaceCom = workspace:FindFirstChild("WorkspaceCom")
            
            local targetPlayer = nil
            for _, player in pairs(Players:GetPlayers()) do
                if string.find(string.lower(player.Name), string.lower(AlvoSelecionado)) or string.find(string.lower(player.DisplayName), string.lower(AlvoSelecionado)) then
                    targetPlayer = player
                    break
                end
            end
            
            if targetPlayer then
                local trafficCones = WorkspaceCom and WorkspaceCom:FindFirstChild("001_TrafficCones")
                
                if trafficCones then
                    WindUI:Notify({
                        Title = "Acionado: :punish", 
                        Content = "Teleportando props. Se o alvo " .. targetPlayer.Name .. " sentar, a cadeira irá para o limbo.", 
                        Duration = 3
                    })

                    if _G.PunishAtivo then 
                        _G.PunishAtivo = false 
                        task.wait(0.1) 
                    end
                    _G.PunishAtivo = true

                    task.spawn(function()
                        while _G.PunishAtivo and targetPlayer and targetPlayer.Parent == Players and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") do
                            local character = targetPlayer.Character
                            local targetHRP = character.HumanoidRootPart
                            local humanoid = character:FindFirstChildOfClass("Humanoid")
                            
                            if humanoid and humanoid.Health <= 0 then
                                break
                            end
                            
                            -- Padrão caso o alvo não tenha perna (R6/R15 Fallback)
                            local destinoPunishCFrame = targetHRP.CFrame
                            
                            if humanoid and (humanoid.Sit or character:FindFirstChild("Seat") or character:FindFirstChild("VehicleSeat") or humanoid.SeatPart) then
                                destinoPunishCFrame = CFrame.new(99999999999999, -501, -9999999999999999)
                                
                                local cadeiraFisica = humanoid.SeatPart or character:FindFirstChild("Seat") or character:FindFirstChild("VehicleSeat")
                                if cadeiraFisica and cadeiraFisica:IsA("BasePart") then
                                    pcall(function()
                                        if cadeiraFisica.Anchored then
                                            cadeiraFisica.Anchored = false
                                        end
                                    end)
                                end
                            else
                                -- Se NÃO estiver sentado, puxa a perna direita (Compatível com R6 e R15)
                                local pernaDireita = character:FindFirstChild("RightLeg") 
                                    or character:FindFirstChild("RightLowerLeg") 
                                    or character:FindFirstChild("Right Leg")
                                
                                if pernaDireita and pernaDireita:IsA("BasePart") then
                                    destinoPunishCFrame = pernaDireita.CFrame
                                end
                            end
                            
                            local props = trafficCones:GetChildren()
                            
                            if #props > 0 then
                                for _, prop in pairs(props) do
                                    if not _G.PunishAtivo or not (targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")) then break end
                                    
                                    local setCFrameRemote = prop:FindFirstChild("SetCurrentCFrame")
                                    if setCFrameRemote and setCFrameRemote:IsA("RemoteFunction") then
                                        task.spawn(function()
                                            pcall(function()
                                                setCFrameRemote:InvokeServer(destinoPunishCFrame)
                                            end)
                                        end)
                                    end
                                end
                            end
                            task.wait(0.1) 
                        end
                        
                        if _G.PunishAtivo then
                            WindUI:Notify({
                                Title = ":punish status: Concluído", 
                                Content = "o alvo morreu ou saiu; alvo.RightLeg Não existe", 
                                Duration = 5
                            })
                            _G.PunishAtivo = false
                        end
                    end)
                else
                    WindUI:Notify({Title = "❌ Erro", Content = "Pasta 001_TrafficCones não encontrada.", Duration = 3})
                end
            else
                WindUI:Notify({Title = "❌ Erro", Content = "Jogador não encontrado.", Duration = 3})
            end
        else
            WindUI:Notify({Title = "⚠️ Aviso", Content = "Por favor, selecione um alvo válido antes de usar.", Duration = 3})
        end
    end
})

local AlvosPersistentes = {}

-- Botão 1: Acionar
MainTab:Button({
    Title = ":kick",
    Callback = function()
        if not AlvoSelecionado or AlvoSelecionado == "" then return end
        
        local Players = game:GetService("Players")
        local WorkspaceCom = workspace:FindFirstChild("WorkspaceCom")
        local targetPlayer = nil
        
        for _, player in pairs(Players:GetPlayers()) do
            if string.find(string.lower(player.Name), string.lower(AlvoSelecionado)) == 1 or string.find(string.lower(player.DisplayName), string.lower(AlvoSelecionado)) == 1 then
                targetPlayer = player
                break
            end
        end
        
        if targetPlayer then
            local trafficCones = WorkspaceCom and WorkspaceCom:FindFirstChild("001_TrafficCones")
            if not trafficCones then return end
            if AlvosPersistentes[targetPlayer.UserId] then return end
            
            AlvosPersistentes[targetPlayer.UserId] = true
            
            task.spawn(function()
                while targetPlayer and targetPlayer.Parent == Players and AlvosPersistentes[targetPlayer.UserId] do
                    local character = targetPlayer.Character
                    if character and character:FindFirstChild("HumanoidRootPart") then
                        local targetHRP = character.HumanoidRootPart
                        local humanoid = character:FindFirstChildOfClass("Humanoid")
                        if humanoid and humanoid.Health > 0 then
                            local destinoPunishCFrame = targetHRP.CFrame
                            if humanoid.Sit or character:FindFirstChild("Seat") or character:FindFirstChild("VehicleSeat") or humanoid.SeatPart then
                                destinoPunishCFrame = CFrame.new(99999999999999, -501, -9999999999999999)
                                local cadeiraFisica = humanoid.SeatPart or character:FindFirstChild("Seat") or character:FindFirstChild("VehicleSeat")
                                if cadeiraFisica and cadeiraFisica:IsA("BasePart") then
                                    pcall(function()
                                        if cadeiraFisica.Anchored then
                                            cadeiraFisica.Anchored = false
                                        end
                                    end)
                                end
                            else
                                local pernaDireita = character:FindFirstChild("RightLeg") or character:FindFirstChild("RightLowerLeg") or character:FindFirstChild("Right Leg")
                                if pernaDireita and pernaDireita:IsA("BasePart") then
                                    destinoPunishCFrame = pernaDireita.CFrame
                                end
                            end
                            local props = trafficCones:GetChildren()
                            if #props > 0 then
                                for _, prop in pairs(props) do
                                    if not AlvosPersistentes[targetPlayer.UserId] then break end
                                    local setCFrameRemote = prop:FindFirstChild("SetCurrentCFrame")
                                    if setCFrameRemote and setCFrameRemote:IsA("RemoteFunction") then
                                        task.spawn(function()
                                            pcall(function()
                                                setCFrameRemote:InvokeServer(destinoPunishCFrame)
                                            end)
                                        end)
                                    end
                                end
                            end
                        end
                    end
                    task.wait(0.1) 
                end
            end)
        end
    end
})
