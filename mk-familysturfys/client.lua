ESX = exports["es_extended"]:getSharedObject()

local turfBlip = nil
local turfNPCs = {}

function CreateTurfNPCs()
    local npc1 = exports['rep-talkNPC']:CreateNPC({
        npc = 's_m_y_dealer_01',
        coords = vector4(976.1030, -2423.1233, 28.1883, 265.67),
        heading = 265.67,
        name = 'Turf Guard',
        animScenario = 'WORLD_HUMAN_GUARD_STAND',
        position = "Downtown 1st Turf",
        color = "#FF3B3B",
        startMSG = 'This is Downtown 1st Turf. What do you need?'
    }, {
        [1] = {
            label = "Check Turf Status",
            shouldClose = true,
            action = function()
                TriggerServerEvent('turf:getTurfInfo', 1)
            end
        },
        [2] = {
            label = "Leave",
            shouldClose = true,
            action = function()
            end
        }
    })
    
    local npc2 = exports['rep-talkNPC']:CreateNPC({
        npc = 's_m_y_dealer_01',
        coords = vector4(822.7175, -2338.5471, 29.4662, 177.50),
        heading = 177.50,
        name = 'Turf Guard',
        animScenario = 'WORLD_HUMAN_GUARD_STAND',
        position = "Downtown 2nd Turf",
        color = "#FF3B3B",
        startMSG = 'This is Downtown 2nd Turf. What do you need?'
    }, {
        [1] = {
            label = "Check Turf Status",
            shouldClose = true,
            action = function()
                TriggerServerEvent('turf:getTurfInfo', 2)
            end
        },
        [2] = {
            label = "Leave",
            shouldClose = true,
            action = function()
            end
        }
    })
    
    local npc3 = exports['rep-talkNPC']:CreateNPC({
        npc = 's_m_y_dealer_01',
        coords = vector4(719.1017, -2102.7800, 28.6457, 265.06),
        heading = 265.06,
        name = 'Turf Guard',
        animScenario = 'WORLD_HUMAN_GUARD_STAND',
        position = "Downtown 3rd Turf",
        color = "#FF3B3B",
        startMSG = 'This is Downtown 3rd Turf. What do you need?'
    }, {
        [1] = {
            label = "Check Turf Status",
            shouldClose = true,
            action = function()
                TriggerServerEvent('turf:getTurfInfo', 3)
            end
        },
        [2] = {
            label = "Leave",
            shouldClose = true,
            action = function()
            end
        }
    })
    
    local npc4 = exports['rep-talkNPC']:CreateNPC({
        npc = 's_m_y_dealer_01',
        coords = vector4(1133.4321, -2193.3899, 29.6976, 269.85),
        heading = 269.85,
        name = 'Turf Guard',
        animScenario = 'WORLD_HUMAN_GUARD_STAND',
        position = "Downtown 4th Turf",
        color = "#FF3B3B",
        startMSG = 'This is Downtown 4th Turf. What do you need?'
    }, {
        [1] = {
            label = "Check Turf Status",
            shouldClose = true,
            action = function()
                TriggerServerEvent('turf:getTurfInfo', 4)
            end
        },
        [2] = {
            label = "Leave",
            shouldClose = true,
            action = function()
            end
        }
    })
    
    local npc5 = exports['rep-talkNPC']:CreateNPC({
        npc = 's_m_y_dealer_01',
        coords = vector4(1030.2572, -1981.5038, 30.0146, 274.13),
        heading = 274.13,
        name = 'Turf Guard',
        animScenario = 'WORLD_HUMAN_GUARD_STAND',
        position = "Downtown 5th Turf",
        color = "#FF3B3B",
        startMSG = 'This is Downtown 5th Turf. What do you need?'
    }, {
        [1] = {
            label = "Check Turf Status",
            shouldClose = true,
            action = function()
                TriggerServerEvent('turf:getTurfInfo', 5)
            end
        },
        [2] = {
            label = "Leave",
            shouldClose = true,
            action = function()
            end
        }
    })
    
    local npc6 = exports['rep-talkNPC']:CreateNPC({
        npc = 's_m_y_dealer_01',
        coords = vector4(872.8285, -1959.6469, 29.2774, 264.89),
        heading = 264.89,
        name = 'Turf Guard',
        animScenario = 'WORLD_HUMAN_GUARD_STAND',
        position = "Downtown 6th Turf",
        color = "#FF3B3B",
        startMSG = 'This is Downtown 6th Turf. What do you need?'
    }, {
        [1] = {
            label = "Check Turf Status",
            shouldClose = true,
            action = function()
                TriggerServerEvent('turf:getTurfInfo', 6)
            end
        },
        [2] = {
            label = "Leave",
            shouldClose = true,
            action = function()
            end
        }
    })
    
    local npc7 = exports['rep-talkNPC']:CreateNPC({
        npc = 's_m_y_dealer_01',
        coords = vector4(913.7640, -2153.8064, 29.4946, 265.41),
        heading = 265.41,
        name = 'Turf Manager',
        animScenario = 'WORLD_HUMAN_GUARD_STAND',
        position = "Downtown Main Turf",
        color = "#00736F",
        startMSG = 'Welcome to the Downtown Main Turf. What would you like to do?'
    }, {
        [1] = {
            label = "Check Turf Status",
            shouldClose = true,
            action = function()
                TriggerServerEvent('turf:getTurfInfo', 7)
            end
        },
        [2] = {
            label = "Open Juice Shop",
            shouldClose = true,
            action = function()
                TriggerServerEvent('turf:openJuiceShop')
            end
        },
        [3] = {
            label = "Leave",
            shouldClose = true,
            action = function()
            end
        }
    })
    
    table.insert(turfNPCs, npc1)
    table.insert(turfNPCs, npc2)
    table.insert(turfNPCs, npc3)
    table.insert(turfNPCs, npc4)
    table.insert(turfNPCs, npc5)
    table.insert(turfNPCs, npc6)
    table.insert(turfNPCs, npc7)
end

Citizen.CreateThread(function()
    while not ESX.IsPlayerLoaded() do
        Citizen.Wait(100)
    end
    
    Citizen.Wait(2000)
    TriggerServerEvent('turf:checkFamilyMember')
    CreateTurfNPCs()
    TriggerServerEvent('turf:checkJuiceShopOwner')
end)

function DrawText3D(x, y, z, text, distance)
    SetDrawOrigin(x, y, z, 0)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 255)
    SetTextDropshadow(1, 0, 0, 0, 255)
    SetTextEdge(2, 0, 0, 0, 150)
    SetTextDropShadow()
    SetTextOutline()
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end

AddEventHandler('esx:onPlayerDeath', function(data)
    TriggerServerEvent('turf:checkPlayerBucket')
end)

AddEventHandler('esx:playerLoaded', function(xPlayer)
    Citizen.Wait(3000)
    TriggerServerEvent('turf:checkFamilyMember')
end)

local radiusBlips = {}
local activeSpheres = {}
local showSpheres = false
local showUI = false
local uiTimer = 0
local playersInTurf = {}
local currentTurf = nil
local leftTurfWarning = false
local originalBucket = 0
local contestBlips = {}

RegisterNetEvent('turf:showBlip')
AddEventHandler('turf:showBlip', function(turfData, familyId)
    for i, blipData in ipairs(radiusBlips) do
        if DoesBlipExist(blipData.blip) then
            RemoveBlip(blipData.blip)
        end
    end
    radiusBlips = {}
    
    for i, turf in ipairs(turfData) do
        local width = 130.0
        local height = 200.0
        local rotation = 45
        
        if i == 1 then
            width = 130.0
            height = 200.0
            rotation = 45
        elseif i == 2 then
            width = 130.0
            height = 200.0
            rotation = 135
        elseif i == 3 then
            width = 120.0
            height = 150.0
            rotation = 225
        elseif i == 4 then
            width = 120.0
            height = 150.0
            rotation = 315
        elseif i == 5 then
            width = 120.0
            height = 200.0
            rotation = 60
        elseif i == 6 then
            width = 120.0
            height = 200.0
            rotation = 120
        elseif i == 7 then
            width = 300.0
            height = 200.0
            rotation = 45
        end
        
        local radiusBlip = AddBlipForArea(turf.coords.x, turf.coords.y, turf.coords.z, width, height)
        SetBlipColour(radiusBlip, turf.ownerColor)
        SetBlipAlpha(radiusBlip, 128)
        SetBlipRotation(radiusBlip, rotation)
        SetBlipAsShortRange(radiusBlip, true)
        SetBlipHiddenOnLegend(radiusBlip, true)
        SetBlipDisplay(radiusBlip, 3)
        table.insert(radiusBlips, {blip = radiusBlip, coords = turf.coords, width = width, height = height})
        
        if i == 7 then
            local centerBlip = AddBlipForCoord(turf.coords.x, turf.coords.y, turf.coords.z)
            SetBlipSprite(centerBlip, 269)
            SetBlipColour(centerBlip, 1)
            SetBlipScale(centerBlip, 0.5)
            SetBlipAsShortRange(centerBlip, true)
            SetBlipDisplay(centerBlip, 6)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Downtown Juice Shop")
            EndTextCommandSetBlipName(centerBlip)
            table.insert(radiusBlips, {blip = centerBlip, coords = turf.coords, width = 0, height = 0})
        end
    end
end)

RegisterNetEvent('turf:receiveData')
AddEventHandler('turf:receiveData', function(data)
end)

function CreateTurfSphere(x, y, z, radius)
    local sphere = {
        x = x,
        y = y,
        z = z,
        radius = radius
    }
    table.insert(activeSpheres, sphere)
    showSpheres = true
    SetTimeout(60000, function()
        showSpheres = false
        activeSpheres = {}
    end)
end

RegisterNetEvent('turf:startContest')
AddEventHandler('turf:startContest', function(turfId, coords, families, familyColors, weapons, attackerFamilyId, defenderFamilyId)
    local radius = 130.0
    if turfId == 3 or turfId == 4 then
        radius = 120.0
    elseif turfId == 5 or turfId == 6 then
        radius = 120.0
    elseif turfId == 7 then
        radius = 300.0
    end
    CreateTurfSphere(coords.x, coords.y, coords.z, radius)
    
    currentTurf = {
        id = turfId,
        coords = coords,
        radius = radius,
        name = families.attacker.name .. " vs " .. families.defender.name,
        attackerName = families.attacker.name,
        attackerLogo = families.attacker.logo,
        defenderName = families.defender.name,
        defenderLogo = families.defender.logo,
        attackerColor = families.attacker.color,
        defenderColor = families.defender.color,
        weapons = weapons,
        attackerFamily = attackerFamilyId,
        defenderFamily = defenderFamilyId
    }
    
    local contestTimer = 60
    local timerThread = Citizen.CreateThread(function()
        local colorIndex = 1
        local colors = {familyColors.attacker or 1, familyColors.defender or 3}
        
        while contestTimer > 0 do
            local minutes = math.floor(contestTimer / 60)
            local seconds = math.floor(contestTimer % 60)
            local timeString = string.format("%02d:%02d", minutes, seconds)
            
            TriggerServerEvent('turf:requestBlipUpdate', turfId, 1)
            
            if currentTurf and currentTurf.entered then
                SendNUIMessage({
                    type = 'updateScoreboard',
                    timer = timeString,
                    attackerCount = playersInTurf.attacker or 0,
                    defenderCount = playersInTurf.defender or 0
                })
            end
            
            Citizen.Wait(1000)
            contestTimer = contestTimer - 1
        end
    end)
    
    end)

local playerFamilyId = nil

RegisterNetEvent('turf:setPlayerFamily')
AddEventHandler('turf:setPlayerFamily', function(familyId)
    playerFamilyId = familyId
end)

Citizen.CreateThread(function()
    while true do
        if currentTurf and not leftTurfWarning then
            local playerCoords = GetEntityCoords(PlayerPedId())
            local distance = #(playerCoords - vector3(currentTurf.coords.x, currentTurf.coords.y, currentTurf.coords.z))
            
            if distance <= currentTurf.radius and not currentTurf.entered then
                if playerFamilyId == currentTurf.attackerFamily or playerFamilyId == currentTurf.defenderFamily then
                    local alert = exports.ox_lib:alertDialog({
                    header = 'Active Turf Zone',
                    content = 'Are you sure you want to enter ' .. currentTurf.name .. '?',
                    centered = true,
                    cancel = true
                    })
                    
                    if alert == 'confirm' then
                        currentTurf.entered = true
                        TriggerServerEvent('turf:setBucket', 2332 + currentTurf.id)
                        TriggerServerEvent('turf:playerEntered', currentTurf.id)
                        TriggerServerEvent('turf:setWeaponRestriction', currentTurf.weapons)
                        
                        SendNUIMessage({
                            type = 'showScoreboard',
                            timer = '01:00',
                            attackerName = currentTurf.attackerName,
                            attackerLogo = currentTurf.attackerLogo,
                            defenderName = currentTurf.defenderName,
                            defenderLogo = currentTurf.defenderLogo,
                            attackerColor = currentTurf.attackerColor,
                            defenderColor = currentTurf.defenderColor
                        })
                        
                        SendNUIMessage({
                            type = 'showKillFeed'
                        })
                    else
                        currentTurf.declined = true
                    end
                else
                    currentTurf.declined = true
                end
            elseif distance > currentTurf.radius and currentTurf.declined then
                currentTurf.declined = false
            elseif distance > currentTurf.radius and currentTurf.entered and not leftTurfWarning then
                leftTurfWarning = true
                exports.ox_lib:notify({
                    title = 'Turf Warning',
                    description = 'You will be removed from the zone in 5 seconds',
                    type = 'warning',
                    duration = 5000
                })
                
                SetTimeout(5000, function()
                    if currentTurf and currentTurf.entered then
                        currentTurf.entered = false
                        showSpheres = false
                        activeSpheres = {}
                        TriggerServerEvent('turf:setBucket', 0)
                        TriggerServerEvent('turf:removeWeaponRestriction')
                        TriggerServerEvent('turf:playerLeft', currentTurf.id)
                        SendNUIMessage({
                            type = 'hideScoreboard'
                        })
                        currentTurf = nil
                        leftTurfWarning = false
                    end
                end)
            end
        end
        Citizen.Wait(1000)
    end
end)

RegisterNetEvent('turf:updatePlayerCount')
AddEventHandler('turf:updatePlayerCount', function(counts)
    playersInTurf = counts
end)

RegisterNetEvent('turf:contestEnd')
AddEventHandler('turf:contestEnd', function(turfId, success, winnerName)
    SendNUIMessage({
        type = 'hideScoreboard'
    })
    SendNUIMessage({
        type = 'hideKillFeed'
    })
    currentTurf = nil
    showSpheres = false
    activeSpheres = {}
end)

RegisterNetEvent('turf:playerKilled')
AddEventHandler('turf:playerKilled', function(killerName, victimName, weapon, killerTeam, victimTeam)
    if currentTurf and currentTurf.entered then
        SendNUIMessage({
            type = 'addKillFeed',
            killerName = killerName or "Unknown",
            victimName = victimName or "Unknown", 
            weapon = weapon or "Fists",
            killerTeam = killerTeam or "neutral",
            victimTeam = victimTeam or "neutral"
        })
    end
end)

RegisterNetEvent('turf:updateBlipColors')
AddEventHandler('turf:updateBlipColors', function(turfId, color1, color2)
    if radiusBlips[turfId] and radiusBlips[turfId].blip then
        SetBlipColour(radiusBlips[turfId].blip, color1)
    end
end)

RegisterNetEvent('turf:showTurfUI')
AddEventHandler('turf:showTurfUI', function(turfData)
    if not currentTurf or not currentTurf.contested then
        SetNuiFocus(true, true)
        SendNUIMessage({
            type = 'showTurfUI',
            id = turfData.id,
            owner = turfData.owner,
            defendsLeft = turfData.defendsLeft,
            attacksLeft = turfData.attacksLeft,
            timeLeft = turfData.timeLeft
        })
    else
        exports.ox_lib:notify({
            title = 'Turf Busy',
            description = 'Cannot open menu during active contest!',
            type = 'error',
            duration = 3000
        })
    end
end)

RegisterNUICallback('closeTurfUI', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('startAttack', function(data, cb)
    SetNuiFocus(false, false)
    TriggerServerEvent('turf:startAttack', data.turfId, data.weapons, data.teamSize)
    cb('ok')
end)

RegisterNUICallback('updateTimer', function(data, cb)
    TriggerServerEvent('turf:getTimeLeft')
    cb('ok')
end)

RegisterCommand('checkturfs', function()
    TriggerServerEvent('turf:getTurfData')
end)

RegisterCommand('familyrankings', function()
    TriggerServerEvent('turf:getFamilyRankings')
end)

RegisterCommand('testfamilyrankings', function()
    local testData = {
        families = {
            {name = "Test Family 1", ownerName = "John Doe", members = 5, zones = 3},
            {name = "Test Family 2", ownerName = "Jane Smith", members = 8, zones = 2},
            {name = "Test Family 3", ownerName = "Bob Johnson", members = 3, zones = 1}
        },
        canClaim = true
    }
    
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'showFamilyRankings',
        families = testData.families,
        canClaim = testData.canClaim
    })
end)

RegisterNetEvent('turf:showTurfTablet')
AddEventHandler('turf:showTurfTablet', function(turfData)
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'showTurfTablet',
        turfs = turfData.turfs,
        familyAttacksLeft = turfData.familyAttacksLeft
    })
end)

RegisterNetEvent('turf:showFamilyRankings')
AddEventHandler('turf:showFamilyRankings', function(familyData)
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'showFamilyRankings',
        families = familyData.families,
        canClaim = familyData.canClaim
    })
end)

RegisterNUICallback('closeFamilyRankings', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('claimAward', function(data, cb)
    TriggerServerEvent('turf:claimAward')
    cb('ok')
end)

RegisterNUICallback('closeTurfTablet', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNetEvent('turf:addJuiceShopTarget')
AddEventHandler('turf:addJuiceShopTarget', function()
end)

RegisterNetEvent('turf:showJuiceShop')
AddEventHandler('turf:showJuiceShop', function()
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'showJuiceShop'
    })
end)

RegisterNUICallback('closeJuiceShop', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('buyItem', function(data, cb)
    TriggerServerEvent('turf:buyItem', data.item, data.price)
    cb('ok')
end)

RegisterNUICallback('setWaypoint', function(data, cb)
    local npcCoords = {
        [1] = vector3(976.1030, -2423.1233, 28.1883),
        [2] = vector3(822.7175, -2338.5471, 29.4662),
        [3] = vector3(719.1017, -2102.7800, 28.6457),
        [4] = vector3(1133.4321, -2193.3899, 29.6976),
        [5] = vector3(1030.2572, -1981.5038, 30.0146),
        [6] = vector3(872.8285, -1959.6469, 29.2774),
        [7] = vector3(913.7640, -2153.8064, 29.4946)
    }
    
    local coords = npcCoords[data.turfId]
    if coords then
        SetNewWaypoint(coords.x, coords.y)
        exports.ox_lib:notify({
            title = 'Waypoint Set',
            description = 'Waypoint set to turf NPC location',
            type = 'success',
            duration = 3000
        })
    end
    cb('ok')
end)

local allowedWeapons = nil

RegisterNetEvent('turf:weaponRestricted')
AddEventHandler('turf:weaponRestricted', function(weapons)
    allowedWeapons = weapons
end)

RegisterNetEvent('turf:weaponUnrestricted')
AddEventHandler('turf:weaponUnrestricted', function()
    allowedWeapons = nil
end)

Citizen.CreateThread(function()
    while true do
        if allowedWeapons then
            local playerPed = PlayerPedId()
            local currentWeapon = GetSelectedPedWeapon(playerPed)
            local isAllowed = false
            
            for _, weapon in ipairs(allowedWeapons) do
                if currentWeapon == GetHashKey(weapon) or currentWeapon == GetHashKey("WEAPON_UNARMED") then
                    isAllowed = true
                    break
                end
            end
            
            if not isAllowed then
                SetCurrentPedWeapon(playerPed, GetHashKey("WEAPON_UNARMED"), true)
            end
        end
        Citizen.Wait(500)
    end
end)

RegisterNetEvent('turf:showUI')
AddEventHandler('turf:showUI', function()
    showUI = true
    uiTimer = GetGameTimer() + 10000
end)

Citizen.CreateThread(function()
    while true do
        if #radiusBlips > 0 then
            local playerCoords = GetEntityCoords(PlayerPedId())
            
            for i, blipData in ipairs(radiusBlips) do
                if blipData.coords and blipData.width > 0 then
                    local distance = #(playerCoords - vector3(blipData.coords.x, blipData.coords.y, blipData.coords.z))
                    local maxDistance = math.max(blipData.width, blipData.height) * 1.5
                    
                    if distance <= maxDistance then
                        SetBlipDisplay(blipData.blip, 6)
                    else
                        SetBlipDisplay(blipData.blip, 3)
                    end
                end
            end
        end
        
        if showSpheres and #activeSpheres > 0 then
            for _, sphere in ipairs(activeSpheres) do
                local playerCoords = GetEntityCoords(PlayerPedId())
                local distance = #(playerCoords - vector3(sphere.x, sphere.y, sphere.z))
                
                if distance < 500.0 then
                    DrawMarker(28, sphere.x, sphere.y, sphere.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, sphere.radius, sphere.radius, sphere.radius, 0, 100, 255, 100, false, true, 2, false, nil, nil, false)
                end
            end
        end
        
        if showUI and GetGameTimer() < uiTimer then
            local screenW, screenH = GetActiveScreenResolution()
            local centerX = screenW / 2
            local centerY = screenH * 0.1
            
            DrawRect(centerX / screenW, centerY / screenH, 0.4, 0.08, 28, 28, 28, 200)
            DrawRect(centerX / screenW, centerY / screenH, 0.398, 0.078, 58, 58, 58, 255)
            
            SetTextFont(4)
            SetTextProportional(1)
            SetTextScale(0.0, 0.6)
            SetTextColour(255, 255, 255, 255)
            SetTextDropshadow(0, 0, 0, 0, 255)
            SetTextEdge(1, 0, 0, 0, 255)
            SetTextCentre(true)
            BeginTextCommandDisplayText("STRING")
            AddTextComponentString("06:30")
            EndTextCommandDisplayText(centerX / screenW, (centerY - 20) / screenH)
            
            SetTextFont(4)
            SetTextProportional(1)
            SetTextScale(0.0, 1.2)
            SetTextColour(255, 59, 59, 255)
            SetTextDropshadow(0, 0, 0, 0, 255)
            SetTextEdge(1, 0, 0, 0, 255)
            SetTextCentre(true)
            BeginTextCommandDisplayText("STRING")
            AddTextComponentString("5")
            EndTextCommandDisplayText((centerX - 50) / screenW, centerY / screenH)
            
            SetTextFont(4)
            SetTextProportional(1)
            SetTextScale(0.0, 1.2)
            SetTextColour(157, 78, 221, 255)
            SetTextDropshadow(0, 0, 0, 0, 255)
            SetTextEdge(1, 0, 0, 0, 255)
            SetTextCentre(true)
            BeginTextCommandDisplayText("STRING")
            AddTextComponentString("3")
            EndTextCommandDisplayText((centerX + 50) / screenW, centerY / screenH)
            
            SetTextFont(4)
            SetTextProportional(1)
            SetTextScale(0.0, 0.5)
            SetTextColour(255, 59, 59, 255)
            SetTextDropshadow(0, 0, 0, 0, 255)
            SetTextEdge(1, 0, 0, 0, 255)
            SetTextCentre(true)
            BeginTextCommandDisplayText("STRING")
            AddTextComponentString("BENZO")
            EndTextCommandDisplayText((centerX - 100) / screenW, (centerY + 15) / screenH)
            
            SetTextFont(4)
            SetTextProportional(1)
            SetTextScale(0.0, 0.5)
            SetTextColour(157, 78, 221, 255)
            SetTextDropshadow(0, 0, 0, 0, 255)
            SetTextEdge(1, 0, 0, 0, 255)
            SetTextCentre(true)
            BeginTextCommandDisplayText("STRING")
            AddTextComponentString("CRZ")
            EndTextCommandDisplayText((centerX + 100) / screenW, (centerY + 15) / screenH)
            
            DrawRect(centerX / screenW, (centerY + 40) / screenH, 0.4, 0.02, 20, 20, 20, 255)
            
            SetTextFont(4)
            SetTextProportional(1)
            SetTextScale(0.0, 0.4)
            SetTextColour(234, 234, 234, 255)
            SetTextDropshadow(0, 0, 0, 0, 255)
            SetTextEdge(1, 0, 0, 0, 255)
            SetTextCentre(true)
            BeginTextCommandDisplayText("STRING")
            AddTextComponentString("Turf Claimed")
            EndTextCommandDisplayText(centerX / screenW, (centerY + 35) / screenH)
        elseif showUI and GetGameTimer() >= uiTimer then
            showUI = false
        end
        
        Citizen.Wait(0)
    end
end)