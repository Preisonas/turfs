ESX = exports["es_extended"]:getSharedObject()

local turfData = {
    {
        coords = {x = 984.5867, y = -2358.7566, z = 30.3765, h = 354.8729},
        owner = nil,
        contested = false,
        name = "Downtown 1st Turf",
        bucket = 2333
    },
    {
        coords = {x = 835.7743, y = -2350.4475, z = 30.3345, h = 352.6604},
        owner = nil,
        contested = false,
        name = "Downtown 2nd Turf",
        bucket = 2334
    },
    {
        coords = {x = 718.9988, y = -2128.9146, z = 29.2118, h = 354.3274},
        owner = nil,
        contested = false,
        name = "Downtown 3rd Turf",
        bucket = 2335
    },
    {
        coords = {x = 1140.3439, y = -2192.3088, z = 30.7326, h = 355.8185},
        owner = nil,
        contested = false,
        name = "Downtown 4th Turf",
        bucket = 2336
    },
    {
        coords = {x = 1032.4905, y = -1980.8447, z = 31.0850, h = 355.7136},
        owner = nil,
        contested = false,
        name = "Downtown 5th Turf",
        bucket = 2337
    },
    {
        coords = {x = 876.8897, y = -1964.4679, z = 30.3322, h = 355.5555},
        owner = nil,
        contested = false,
        name = "Downtown 6th Turf",
        bucket = 2338
    },
    {
        coords = {x = 922.6273, y = -2154.9155, z = 30.3357, h = 84.7759},
        owner = nil,
        contested = false,
        name = "Downtown Main Turf",
        bucket = 2339
    }
}

local function columnExists(tableName, columnName)
    local count = MySQL.scalar.await([[
        SELECT COUNT(*)
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = ?
          AND COLUMN_NAME = ?
    ]], { tableName, columnName })

    return (count or 0) > 0
end

local function indexExists(tableName, indexName)
    local count = MySQL.scalar.await([[
        SELECT COUNT(*)
        FROM information_schema.STATISTICS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = ?
          AND INDEX_NAME = ?
    ]], { tableName, indexName })

    return (count or 0) > 0
end

function IsPlayerFamilyMember(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then 
        return false 
    end
    
    local identifier = xPlayer.identifier
    
    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {
        identifier
    })
    
    local familyId = nil
    
    if result and #result > 0 then
        familyId = result[1].family_id or result[1].familyid or result[1].familyId
    else
        local ownerResult = MySQL.query.await('SELECT * FROM mk_families WHERE owner = ?', {
            identifier
        })
        if ownerResult and #ownerResult > 0 then
            familyId = ownerResult[1].id
        end
    end
    
    if familyId then
        local turfDataWithOwners = {}
        for i, turf in ipairs(turfData) do
            local turfInfo = MySQL.query.await('SELECT owner_family FROM turf_data WHERE turf_id = ?', {i})
            local owner = nil
            local ownerColor = 62
            if turfInfo and #turfInfo > 0 and turfInfo[1].owner_family then
                owner = turfInfo[1].owner_family
                ownerColor = 29
            end
            if turf.contested then
                ownerColor = 66
            end
            table.insert(turfDataWithOwners, {
                coords = turf.coords,
                owner = owner,
                ownerColor = ownerColor,
                contested = turf.contested,
                name = turf.name
            })
        end
        TriggerClientEvent('turf:showBlip', playerId, turfDataWithOwners, familyId)
    end
end

RegisterServerEvent('turf:checkFamilyMember')
AddEventHandler('turf:checkFamilyMember', function()
    local src = source
    IsPlayerFamilyMember(src)
end)

Citizen.CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS mk_families (
            id INT NOT NULL AUTO_INCREMENT,
            name VARCHAR(50) NOT NULL,
            owner VARCHAR(50) NOT NULL,
            logo TEXT DEFAULT NULL,
            color VARCHAR(7) DEFAULT '#FF3B3B',
            balance INT DEFAULT 0,
            PRIMARY KEY (id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS mk_families_members (
            id INT NOT NULL AUTO_INCREMENT,
            family_id INT NOT NULL,
            identifier VARCHAR(50) NOT NULL,
            `rank` VARCHAR(50) DEFAULT 'member',
            PRIMARY KEY (id),
            KEY idx_mk_families_members_identifier (identifier),
            KEY idx_mk_families_members_family_id (family_id),
            CONSTRAINT fk_mk_families_members_family
                FOREIGN KEY (family_id) REFERENCES mk_families (id)
                ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])

    if not columnExists('mk_families_members', 'family_id') then
        MySQL.query.await('ALTER TABLE mk_families_members ADD COLUMN family_id INT NULL AFTER id')
    end

    if columnExists('mk_families_members', 'familyid') then
        MySQL.query.await([[
            UPDATE mk_families_members
            SET family_id = familyid
            WHERE family_id IS NULL AND familyid IS NOT NULL
        ]])
    end

    if columnExists('mk_families_members', 'familyId') then
        MySQL.query.await([[
            UPDATE mk_families_members
            SET family_id = familyId
            WHERE family_id IS NULL AND familyId IS NOT NULL
        ]])
    end

    if not indexExists('mk_families_members', 'idx_mk_families_members_identifier') then
        MySQL.query.await('ALTER TABLE mk_families_members ADD INDEX idx_mk_families_members_identifier (identifier)')
    end

    if not indexExists('mk_families_members', 'idx_mk_families_members_family_id') then
        MySQL.query.await('ALTER TABLE mk_families_members ADD INDEX idx_mk_families_members_family_id (family_id)')
    end

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS turf_data (
            turf_id INT PRIMARY KEY,
            owner_family INT DEFAULT NULL,
            defends_left INT DEFAULT 15,
            last_reset TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS family_turf_stats (
            family_id INT PRIMARY KEY,
            attacks_left INT DEFAULT 10,
            last_reset TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS turf_settings (
            id INT PRIMARY KEY DEFAULT 1,
            last_reset TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
    
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS family_awards (
            family_id INT PRIMARY KEY,
            last_claim INT DEFAULT 0
        )
    ]])
    
    MySQL.query.await('INSERT IGNORE INTO turf_settings (id, last_reset) VALUES (1, CURRENT_TIMESTAMP)')
end)

RegisterServerEvent('turf:checkTurf')
AddEventHandler('turf:checkTurf', function(turfId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    local identifier = xPlayer.identifier
    
    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {
        identifier
    })
    
    local familyId = nil
    
    if result and #result > 0 then
        familyId = result[1].family_id or result[1].familyid or result[1].familyId
    else
        local ownerResult = MySQL.query.await('SELECT * FROM mk_families WHERE owner = ?', {
            identifier
        })
        
        if ownerResult and #ownerResult > 0 then
            familyId = ownerResult[1].id
        else
            TriggerClientEvent('esx:showNotification', src, 'You are not in a family!')
            return
        end
    end
    
    MySQL.execute('INSERT IGNORE INTO turf_data (turf_id, defends_left) VALUES (?, ?)', {
        turfId, 15
    })
    
    MySQL.execute('INSERT IGNORE INTO family_turf_stats (family_id, attacks_left) VALUES (?, ?)', {
        familyId, 10
    })
    
    local turfInfo = MySQL.query.await('SELECT * FROM turf_data WHERE turf_id = ?', {turfId})
    local ownerName = "Uncontrolled"
    local defendsLeft = 15
    local attacksLeft = 10
    local canAttack = true
    
    if turfInfo and #turfInfo > 0 then
        if turfInfo[1].owner_family then
            local ownerFamily = MySQL.query.await('SELECT name FROM mk_families WHERE id = ?', {turfInfo[1].owner_family})
            ownerName = ownerFamily[1] and ownerFamily[1].name or "Unknown"
            
            if turfInfo[1].owner_family == familyId then
                canAttack = false
            end
        end
        defendsLeft = turfInfo[1].defends_left or 15
    end
    
    local familyStats = MySQL.query.await('SELECT attacks_left FROM family_turf_stats WHERE family_id = ?', {familyId})
    if familyStats and #familyStats > 0 then
        attacksLeft = familyStats[1].attacks_left or 10
    end
    
    local timeLeft = GetTimeUntilReset()
    
    exports.esx_textui:ShowTurfData({
        id = turfId,
        owner = ownerName,
        defendsLeft = defendsLeft,
        attacksLeft = attacksLeft,
        timeLeft = timeLeft,
        canAttack = canAttack
    })
end)

local activeTurfContests = {}
local familyInContest = {}
local playerWeaponRestrictions = {}
local turfPlayers = {}

RegisterServerEvent('turf:startAttack')
AddEventHandler('turf:startAttack', function(turfId, weapons, teamSize)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    local identifier = xPlayer.identifier
    
    local result = MySQL.query.await('SELECT * FROM mk_family_members WHERE identifier = ?', {
        identifier
    })
    
    local familyId = nil
    local playerGrade = nil
    
    if result and #result > 0 then
        familyId = result[1].family_id or result[1].familyid or result[1].familyId
        playerGrade = result[1].grade or result[1].rank or 4
    else
        local ownerResult = MySQL.query.await('SELECT * FROM mk_families WHERE owner = ?', {
            identifier
        })
        
        if ownerResult and #ownerResult > 0 then
            familyId = ownerResult[1].id
            playerGrade = 1
        else
            TriggerClientEvent('esx:showNotification', src, 'You are not in a family!')
            return
        end
    end
    
    if playerGrade ~= 1 and playerGrade ~= 2 and playerGrade ~= 3 then
        TriggerClientEvent('esx:showNotification', src, 'Only family ranks 1, 2, or 3 can start turf attacks!')
        return
    end
    
    if activeTurfContests[turfId] then
        TriggerClientEvent('esx:showNotification', src, 'This turf is already being contested!')
        return
    end
    
        
    if turfId == 7 then
        local ownedTurfs = 0
        for i = 1, 6 do
            local turfCheck = MySQL.query.await('SELECT owner_family FROM turf_data WHERE turf_id = ?', {i})
            if turfCheck and #turfCheck > 0 and turfCheck[1].owner_family == familyId then
                ownedTurfs = ownedTurfs + 1
            end
        end
        if ownedTurfs < 6 then
            TriggerClientEvent('esx:showNotification', src, 'You must own all 6 downtown turfs to attack the main turf!')
            return
        end
    end
    
    if familyInContest[familyId] then
        TriggerClientEvent('esx:showNotification', src, 'Your family is already in a turf war! Wait for it to finish.')
        return
    end
    
    local familyStats = MySQL.query.await('SELECT * FROM family_turf_stats WHERE family_id = ?', {familyId})
    local attacksLeft = 10
    
    if familyStats and #familyStats > 0 then
        attacksLeft = familyStats[1].attacks_left or 10
    end
    
    if attacksLeft <= 0 then
        TriggerClientEvent('esx:showNotification', src, 'No attacks left! Wait for reset.')
        return
    end
    
    local onlineMembers = GetOnlineFamilyMembers(familyId)
    if #onlineMembers < teamSize then
        TriggerClientEvent('esx:showNotification', src, 'Not enough family members online!')
        return
    end
    
    local turfInfo = MySQL.query.await('SELECT * FROM turf_data WHERE turf_id = ?', {turfId})
    local defenderFamilyId = nil
    
    if turfInfo and #turfInfo > 0 and turfInfo[1].owner_family then
        defenderFamilyId = turfInfo[1].owner_family
        
        if defenderFamilyId == familyId then
            TriggerClientEvent('esx:showNotification', src, 'Cannot attack your own turf!')
            return
        end
        
        if familyInContest[defenderFamilyId] then
            TriggerClientEvent('esx:showNotification', src, 'The defending family is already in a turf war! Wait for it to finish.')
            return
        end
        
        local onlineDefenders = GetOnlineFamilyMembers(defenderFamilyId)
        if #onlineDefenders < teamSize then
            TriggerClientEvent('esx:showNotification', src, 'Not enough defenders online!')
            return
        end
        
        local attackerFamilyData = MySQL.query.await('SELECT name FROM mk_families WHERE id = ?', {familyId})
        local attackerFamilyName = attackerFamilyData[1] and attackerFamilyData[1].name or "Unknown"
        local turfName = turfData[turfId].name
        local weaponNames = {}
        for _, weapon in ipairs(weapons) do
            if weapon == "weapon_revolver" then
                table.insert(weaponNames, "Revolveris")
            elseif weapon == "weapon_carbinerifle" then
                table.insert(weaponNames, "Carbinas")
            elseif weapon == "weapon_assaultrifle" then
                table.insert(weaponNames, "Assault Rifle")
            elseif weapon == "weapon_pistol" then
                table.insert(weaponNames, "Pistol")
            end
        end
        local weaponText = table.concat(weaponNames, " & ")
        local teamSizeText = teamSize .. "v" .. teamSize
        
        for _, defenderId in ipairs(onlineDefenders) do
            TriggerClientEvent('esx:showNotification', defenderId, attackerFamilyName .. ' is attacking your ' .. turfName .. ' (' .. teamSizeText .. ' with ' .. weaponText .. ')')
        end
        
        familyInContest[defenderFamilyId] = true
    end
    
    activeTurfContests[turfId] = true
    familyInContest[familyId] = true
    
    MySQL.execute('UPDATE family_turf_stats SET attacks_left = attacks_left - 1 WHERE family_id = ?', {familyId})
    
    local attackerFamily = MySQL.query.await('SELECT name, logo, color FROM mk_families WHERE id = ?', {familyId})
    local defenderFamily = nil
    
    if defenderFamilyId then
        defenderFamily = MySQL.query.await('SELECT name, logo, color FROM mk_families WHERE id = ?', {defenderFamilyId})
        MySQL.execute('UPDATE turf_data SET defends_left = defends_left - 1 WHERE turf_id = ?', {turfId})
    else
        MySQL.execute('UPDATE turf_data SET defends_left = defends_left - 1 WHERE turf_id = ?', {turfId})
    end
    
    local attackerName = attackerFamily[1] and attackerFamily[1].name or "Unknown"
    local attackerLogo = attackerFamily[1] and attackerFamily[1].logo or ""
    local defenderName = defenderFamily and defenderFamily[1] and defenderFamily[1].name or "Neutral"
    local defenderLogo = defenderFamily and defenderFamily[1] and defenderFamily[1].logo or ""
    
    turfData[turfId].contested = true
    turfData[turfId].contestStartTime = os.time()
    turfData[turfId].attacker = familyId
    turfData[turfId].weapons = weapons
    turfData[turfId].teamSize = teamSize
    if defenderFamilyId then
        turfData[turfId].owner = defenderFamilyId
    end
    
    local attackerColor = attackerFamily[1] and attackerFamily[1].color or 1
    local defenderColor = defenderFamily and defenderFamily[1] and defenderFamily[1].color or 3
    
    local attackerMembers = GetOnlineFamilyMembers(familyId)
    local defenderMembers = {}
    if defenderFamilyId then
        defenderMembers = GetOnlineFamilyMembers(defenderFamilyId)
    end
    
    local allowedPlayers = {}
    for _, playerId in ipairs(attackerMembers) do
        table.insert(allowedPlayers, playerId)
    end
    for _, playerId in ipairs(defenderMembers) do
        table.insert(allowedPlayers, playerId)
    end
    
    for _, playerId in ipairs(allowedPlayers) do
        local playerFamilyId = GetPlayerFamilyId(playerId)
        TriggerClientEvent('turf:setPlayerFamily', playerId, playerFamilyId)
        TriggerClientEvent('turf:startContest', playerId, turfId, turfData[turfId].coords, {
            attacker = {name = attackerName, logo = attackerLogo, color = attackerColor},
            defender = {name = defenderName, logo = defenderLogo, color = defenderColor}
        }, {
            attacker = attackerColor,
            defender = defenderColor
        }, weapons, familyId, defenderFamilyId)
    end
    
    TriggerClientEvent('turf:updateBlipColors', -1, turfId, 1, nil)
    
    local turfCheckThread = Citizen.CreateThread(function()
        while turfData[turfId].contested do
            for _, playerId in ipairs(allowedPlayers) do
                local xPlayer = ESX.GetPlayerFromId(playerId)
                if xPlayer then
                    local playerBucket = GetPlayerRoutingBucket(playerId)
                    if playerBucket >= 2333 and playerBucket <= 2339 then
                        local playerPed = GetPlayerPed(playerId)
                        if playerPed and playerPed ~= 0 then
                            local health = GetEntityHealth(playerPed)
                            if health <= 0 then
                                SetEntityCoords(playerPed, -822.3962, -1229.3822, 7.3374)
                                SetEntityHeading(playerPed, 146.4412)
                                Citizen.Wait(100)
                                SetPlayerRoutingBucket(playerId, 0)
                                Citizen.Wait(500)
                                TriggerClientEvent('esx_ambulancejob:revive', playerId)
                                if turfPlayers[turfId] then
                                    turfPlayers[turfId][playerId] = nil
                                end
                            end
                        end
                    end
                end
            end
            Citizen.Wait(1000)
        end
    end)
    
    SetTimeout(60000, function()
        if turfData[turfId].contested then
            local finalCounts = {attacker = 0, defender = 0}
            for playerId, _ in pairs(turfPlayers[turfId] or {}) do
                local xPlayer = ESX.GetPlayerFromId(playerId)
                if xPlayer then
                    local identifier = xPlayer.identifier
                    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
                    local playerFamilyId = result[1] and (result[1].family_id or result[1].familyid or result[1].familyId) or nil
                    
                    if not playerFamilyId then
                        local ownerResult = MySQL.query.await('SELECT id FROM mk_families WHERE owner = ?', {identifier})
                        playerFamilyId = ownerResult[1] and ownerResult[1].id or nil
                    end
                    
                    if playerFamilyId == turfData[turfId].attacker then
                        finalCounts.attacker = finalCounts.attacker + 1
                    elseif turfData[turfId].owner and playerFamilyId == turfData[turfId].owner then
                        finalCounts.defender = finalCounts.defender + 1
                    end
                end
            end
            
            local winner = nil
            local winnerName = ""
            
            if finalCounts.attacker > finalCounts.defender then
                winner = turfData[turfId].attacker
                winnerName = attackerName
                MySQL.execute('INSERT INTO turf_data (turf_id, owner_family, defends_left) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE owner_family = ?, defends_left = ?', {
                    turfId, familyId, 15, familyId, 15
                })
                turfData[turfId].owner = familyId
            else
                winner = turfData[turfId].owner
                winnerName = defenderName
            end
            
            turfData[turfId].contested = false
            turfData[turfId].attacker = nil
            activeTurfContests[turfId] = nil
            familyInContest[familyId] = nil
            
            local attackerMembers = GetOnlineFamilyMembers(familyId)
            for _, playerId in ipairs(attackerMembers) do
                if winner == familyId then
                    TriggerClientEvent('esx:showNotification', playerId, 'Your family captured ' .. turfData[turfId].name .. '!')
                else
                    TriggerClientEvent('esx:showNotification', playerId, 'Your family failed to capture ' .. turfData[turfId].name .. '!')
                end
                if playerWeaponRestrictions[playerId] then
                    playerWeaponRestrictions[playerId] = nil
                    TriggerClientEvent('turf:weaponUnrestricted', playerId)
                end
            end
            
            if defenderFamilyId then
                familyInContest[defenderFamilyId] = nil
                local defenderMembers = GetOnlineFamilyMembers(defenderFamilyId)
                for _, playerId in ipairs(defenderMembers) do
                    if winner == defenderFamilyId then
                        TriggerClientEvent('esx:showNotification', playerId, 'Your family successfully defended ' .. turfData[turfId].name .. '!')
                    else
                        TriggerClientEvent('esx:showNotification', playerId, 'Your family lost ' .. turfData[turfId].name .. ' to ' .. attackerName .. '!')
                    end
                    if playerWeaponRestrictions[playerId] then
                        playerWeaponRestrictions[playerId] = nil
                        TriggerClientEvent('turf:weaponUnrestricted', playerId)
                    end
                end
            end
            
            TriggerClientEvent('turf:contestEnd', -1, turfId, winner == familyId, winnerName)
            TriggerClientEvent('turf:updateBlipColors', -1, turfId, winner == familyId and 29 or (defenderFamilyId and 29 or 62), nil)
            
            for _, playerId in ipairs(ESX.GetPlayers()) do
                IsPlayerFamilyMember(playerId)
            end
        end
    end)
end)

function GetOnlineFamilyMembers(familyId)
    local members = {}
    local players = ESX.GetPlayers()
    
    for _, playerId in ipairs(players) do
        local xPlayer = ESX.GetPlayerFromId(playerId)
        if xPlayer then
            local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {
                xPlayer.identifier
            })
            
            local playerFamilyId = nil
            
            if result and #result > 0 then
                playerFamilyId = result[1].family_id or result[1].familyid or result[1].familyId
            else
                local ownerResult = MySQL.query.await('SELECT id FROM mk_families WHERE owner = ?', {
                    xPlayer.identifier
                })
                
                if ownerResult and #ownerResult > 0 then
                    playerFamilyId = ownerResult[1].id
                end
            end
            
            if playerFamilyId == familyId then
                table.insert(members, playerId)
            end
        end
    end
    
    return members
end

function GetPlayerFamilyId(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then return nil end
    
    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {
        xPlayer.identifier
    })
    
    if result and #result > 0 then
        return result[1].family_id or result[1].familyid or result[1].familyId
    else
        local ownerResult = MySQL.query.await('SELECT id FROM mk_families WHERE owner = ?', {
            xPlayer.identifier
        })
        
        if ownerResult and #ownerResult > 0 then
            return ownerResult[1].id
        end
    end
    
    return nil
end

function IsTurfTimeActive()
    local currentHour = tonumber(os.date("%H"))
    return currentHour >= 13 or currentHour <= 8
end

function GetTimeUntilReset()
    local settings = MySQL.query.await('SELECT UNIX_TIMESTAMP(last_reset) as last_reset FROM turf_settings WHERE id = 1')
    if not settings or #settings == 0 then
        return "00:00"
    end
    
    local lastReset = settings[1].last_reset
    local currentTime = os.time()
    local resetTime = lastReset + (12 * 3600)
    
    if currentTime >= resetTime then
        resetTime = resetTime + (12 * 3600)
    end
    
    local timeLeft = resetTime - currentTime
    if timeLeft < 0 then
        timeLeft = 0
    end
    
    local hours = math.floor(timeLeft / 3600)
    local minutes = math.floor((timeLeft % 3600) / 60)
    
    return string.format("%02d:%02d", hours, minutes)
end

Citizen.CreateThread(function()
    while true do
        local settings = MySQL.query.await('SELECT UNIX_TIMESTAMP(last_reset) as last_reset FROM turf_settings WHERE id = 1')
        if settings and #settings > 0 then
            local lastReset = settings[1].last_reset
            local currentTime = os.time()
            local resetTime = lastReset + (12 * 3600)
            
            if currentTime >= resetTime then
                MySQL.execute('UPDATE family_turf_stats SET attacks_left = 10')
                MySQL.execute('UPDATE turf_data SET defends_left = 15')
                MySQL.execute('UPDATE turf_settings SET last_reset = CURRENT_TIMESTAMP WHERE id = 1')
            end
        end
        Citizen.Wait(60000)
    end
end)

RegisterServerEvent('turf:playerEntered')
AddEventHandler('turf:playerEntered', function(turfId)
    local src = source
    if not turfPlayers[turfId] then
        turfPlayers[turfId] = {}
    end
    turfPlayers[turfId][src] = true
    
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        local identifier = xPlayer.identifier
        local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
        local playerFamilyId = result[1] and (result[1].family_id or result[1].familyid or result[1].familyId) or nil
        
        if not playerFamilyId then
            local ownerResult = MySQL.query.await('SELECT id FROM mk_families WHERE owner = ?', {identifier})
            playerFamilyId = ownerResult[1] and ownerResult[1].id or nil
        end
    end
    
    local counts = {attacker = 0, defender = 0}
    for playerId, _ in pairs(turfPlayers[turfId]) do
        local xPlayer = ESX.GetPlayerFromId(playerId)
        if xPlayer then
            local identifier = xPlayer.identifier
            local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
            local familyId = result[1] and (result[1].family_id or result[1].familyid or result[1].familyId) or nil
            
            if not familyId then
                local ownerResult = MySQL.query.await('SELECT id FROM mk_families WHERE owner = ?', {identifier})
                familyId = ownerResult[1] and ownerResult[1].id or nil
            end
            
            if familyId == turfData[turfId].attacker then
                counts.attacker = counts.attacker + 1
            elseif turfData[turfId].owner and familyId == turfData[turfId].owner then
                counts.defender = counts.defender + 1
            end
        end
    end
    
    local attackerMembers = GetOnlineFamilyMembers(turfData[turfId].attacker or 0)
    local defenderMembers = {}
    if turfData[turfId].owner then
        defenderMembers = GetOnlineFamilyMembers(turfData[turfId].owner)
    end
    
    local allowedPlayers = {}
    for _, playerId in ipairs(attackerMembers) do
        table.insert(allowedPlayers, playerId)
    end
    for _, playerId in ipairs(defenderMembers) do
        table.insert(allowedPlayers, playerId)
    end
    
    for _, playerId in ipairs(allowedPlayers) do
        TriggerClientEvent('turf:updatePlayerCount', playerId, counts)
    end
    
    if counts.attacker == 0 and counts.defender == 0 then
        SetTimeout(5000, function()
            local newCounts = {attacker = 0, defender = 0}
            for playerId, _ in pairs(turfPlayers[turfId]) do
                local xPlayer = ESX.GetPlayerFromId(playerId)
                if xPlayer then
                    local identifier = xPlayer.identifier
                    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
                    local familyId = result[1] and (result[1].family_id or result[1].familyid or result[1].familyId) or nil
                    
                    if not familyId then
                        local ownerResult = MySQL.query.await('SELECT id FROM mk_families WHERE owner = ?', {identifier})
                        familyId = ownerResult[1] and ownerResult[1].id or nil
                    end
                    
                    if familyId == turfData[turfId].attacker then
                        newCounts.attacker = newCounts.attacker + 1
                    elseif turfData[turfId].owner and familyId == turfData[turfId].owner then
                        newCounts.defender = newCounts.defender + 1
                    end
                end
            end
            
            if newCounts.attacker == 0 and newCounts.defender == 0 and turfData[turfId].contested then
                turfData[turfId].contested = false
                turfData[turfId].attacker = nil
                activeTurfContests[turfId] = nil
                
                if familyInContest[turfData[turfId].attacker] then
                    familyInContest[turfData[turfId].attacker] = nil
                end
                if turfData[turfId].owner and familyInContest[turfData[turfId].owner] then
                    familyInContest[turfData[turfId].owner] = nil
                end
                
                TriggerClientEvent('turf:contestEnd', -1, turfId, false, "Contest Cancelled")
            end
        end)
    end
end)

RegisterServerEvent('turf:setBucket')
AddEventHandler('turf:setBucket', function(bucket)
    local src = source
    SetPlayerRoutingBucket(src, bucket)
end)

RegisterServerEvent('turf:playerLeft')
AddEventHandler('turf:playerLeft', function(turfId)
    local src = source
    if turfPlayers[turfId] then
        turfPlayers[turfId][src] = nil
        
        local counts = {attacker = 0, defender = 0}
        for playerId, _ in pairs(turfPlayers[turfId]) do
            local xPlayer = ESX.GetPlayerFromId(playerId)
            if xPlayer then
                local identifier = xPlayer.identifier
                local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
                local familyId = result[1] and (result[1].family_id or result[1].familyid or result[1].familyId) or nil
                
                if not familyId then
                    local ownerResult = MySQL.query.await('SELECT id FROM mk_families WHERE owner = ?', {identifier})
                    familyId = ownerResult[1] and ownerResult[1].id or nil
                end
                
                if familyId == turfData[turfId].attacker then
                    counts.attacker = counts.attacker + 1
                elseif turfData[turfId].owner and familyId == turfData[turfId].owner then
                    counts.defender = counts.defender + 1
                end
            end
        end
        
        local attackerMembers = GetOnlineFamilyMembers(turfData[turfId].attacker or 0)
        local defenderMembers = {}
        if turfData[turfId].owner then
            defenderMembers = GetOnlineFamilyMembers(turfData[turfId].owner)
        end
        
        local allowedPlayers = {}
        for _, playerId in ipairs(attackerMembers) do
            table.insert(allowedPlayers, playerId)
        end
        for _, playerId in ipairs(defenderMembers) do
            table.insert(allowedPlayers, playerId)
        end
        
        for _, playerId in ipairs(allowedPlayers) do
            TriggerClientEvent('turf:updatePlayerCount', playerId, counts)
        end
    end
end)

RegisterServerEvent('turf:getData')
AddEventHandler('turf:getData', function()
    local src = source
    TriggerClientEvent('turf:receiveData', src, turfData)
end)

AddEventHandler('playerConnecting', function()
    local src = source
    Citizen.Wait(5000)
    IsPlayerFamilyMember(src)
end)

RegisterServerEvent('turf:setWeaponRestriction')
AddEventHandler('turf:setWeaponRestriction', function(allowedWeapons)
    local src = source
    playerWeaponRestrictions[src] = allowedWeapons
    TriggerClientEvent('turf:weaponRestricted', src, allowedWeapons)
end)

RegisterServerEvent('turf:removeWeaponRestriction')
AddEventHandler('turf:removeWeaponRestriction', function()
    local src = source
    playerWeaponRestrictions[src] = nil
    TriggerClientEvent('turf:weaponUnrestricted', src)
end)

AddEventHandler('playerDropped', function()
    local src = source
    playerWeaponRestrictions[src] = nil
end)

RegisterNetEvent('ox_inventory:usedItem')
AddEventHandler('ox_inventory:usedItem', function(source, name, slot, metadata)
    local src = source
    if playerWeaponRestrictions[src] then
        local allowedWeapons = playerWeaponRestrictions[src]
        local isAllowed = false
        
        for _, weapon in ipairs(allowedWeapons) do
            if name == weapon or name == "weapon_unarmed" then
                isAllowed = true
                break
            end
        end
        
        if string.find(name, "weapon_") and not isAllowed then
            TriggerClientEvent('ox_inventory:disarm', src)
            TriggerClientEvent('esx:showNotification', src, 'You can only use allowed weapons in this turf!')
        end
    end
end)

RegisterServerEvent('turf:requestBlipUpdate')
AddEventHandler('turf:requestBlipUpdate', function(turfId, color)
    TriggerClientEvent('turf:updateBlipColors', -1, turfId, color, nil)
end)

RegisterServerEvent('turf:getTimeLeft')
AddEventHandler('turf:getTimeLeft', function()
    local src = source
    local timeLeft = GetTimeUntilReset()
    TriggerClientEvent('turf:updateTimer', src, timeLeft)
end)

RegisterNetEvent('turf:updateTimer')
AddEventHandler('turf:updateTimer', function(timeLeft)
    SendNUIMessage({
        type = 'updateTimer',
        timeLeft = timeLeft
    })
end)

RegisterServerEvent('turf:checkPlayerBucket')
AddEventHandler('turf:checkPlayerBucket', function()
    local src = source
    local playerBucket = GetPlayerRoutingBucket(src)
    if playerBucket >= 2333 and playerBucket <= 2339 then
        TriggerClientEvent('turf:playerDied', src)
    end
end)

RegisterServerEvent('turf:playerDied')
AddEventHandler('turf:playerDied', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        SetPlayerRoutingBucket(src, 0)
        TriggerClientEvent('esx_ambulancejob:revive', src)
        SetEntityCoords(GetPlayerPed(src), -822.8918, -1230.6718, 7.3374)
        SetEntityHeading(GetPlayerPed(src), 341.7666)
    end
end)

AddEventHandler('esx:onPlayerDeath', function(playerId, deathCause)
    local playerBucket = GetPlayerRoutingBucket(playerId)
    
    if playerBucket >= 2333 and playerBucket <= 2339 then
        local turfId = playerBucket - 2332
        
        local victimPlayer = ESX.GetPlayerFromId(playerId)
        if not victimPlayer then 
            return 
        end
        
        local victimName = victimPlayer.getName() or "Unknown"
        local victimFamilyId = GetPlayerFamilyId(playerId)
        
        local killerPlayerId = deathCause and deathCause.killerServerId or nil
        local killerName = "Unknown"
        local killerFamilyId = nil
        local weapon = "Fists"
        
        if killerPlayerId and killerPlayerId ~= playerId then
            local killerPlayer = ESX.GetPlayerFromId(killerPlayerId)
            if killerPlayer then
                killerName = killerPlayer.getName() or "Unknown"
                killerFamilyId = GetPlayerFamilyId(killerPlayerId)
                if deathCause and deathCause.weaponHash then
                    if deathCause.weaponHash == GetHashKey("weapon_revolver") then
                        weapon = "Revolver"
                    elseif deathCause.weaponHash == GetHashKey("weapon_carbinerifle") then
                        weapon = "Carbine"
                    else
                        weapon = "Unknown Weapon"
                    end
                end
            end
        end
        
        local killerTeam = "neutral"
        local victimTeam = "neutral"
        
        if turfData[turfId] and turfData[turfId].contested then
            if killerFamilyId and killerFamilyId == turfData[turfId].attacker then
                killerTeam = "attacker"
            elseif killerFamilyId and killerFamilyId == turfData[turfId].owner then
                killerTeam = "defender"
            end
            
            if victimFamilyId and victimFamilyId == turfData[turfId].attacker then
                victimTeam = "attacker"
            elseif victimFamilyId and victimFamilyId == turfData[turfId].owner then
                victimTeam = "defender"
            end
            
            local attackerMembers = GetOnlineFamilyMembers(turfData[turfId].attacker or 0)
            local defenderMembers = {}
            if turfData[turfId].owner then
                defenderMembers = GetOnlineFamilyMembers(turfData[turfId].owner)
            end
            
            local allowedPlayers = {}
            for _, playerId in ipairs(attackerMembers) do
                table.insert(allowedPlayers, playerId)
            end
            for _, playerId in ipairs(defenderMembers) do
                table.insert(allowedPlayers, playerId)
            end
            
            for _, playerId in ipairs(allowedPlayers) do
                TriggerClientEvent('turf:playerKilled', playerId, killerName, victimName, weapon, killerTeam, victimTeam)
            end
        end
    end
end)

AddEventHandler('esx:playerLoaded', function(playerId)
    Citizen.Wait(2000)
    IsPlayerFamilyMember(playerId)
end)

RegisterServerEvent('turf:getTurfData')
AddEventHandler('turf:getTurfData', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    local identifier = xPlayer.identifier
    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
    local familyId = nil
    
    if result and #result > 0 then
        familyId = result[1].family_id or result[1].familyid or result[1].familyId
    else
        local ownerResult = MySQL.query.await('SELECT * FROM mk_families WHERE owner = ?', {identifier})
        if ownerResult and #ownerResult > 0 then
            familyId = ownerResult[1].id
        end
    end
    
    if not familyId then
        TriggerClientEvent('esx:showNotification', src, 'You must be in a family to use this command!')
        return
    end
    
    local familyAttacksLeft = 10
    if familyId then
        MySQL.execute('INSERT IGNORE INTO family_turf_stats (family_id, attacks_left) VALUES (?, ?)', {familyId, 10})
        local familyStats = MySQL.query.await('SELECT attacks_left FROM family_turf_stats WHERE family_id = ?', {familyId})
        if familyStats and #familyStats > 0 then
            familyAttacksLeft = familyStats[1].attacks_left or 10
        end
    end
    
    local turfDataWithOwners = {}
    
    for i, turf in ipairs(turfData) do
        local turfInfo = MySQL.query.await('SELECT owner_family, defends_left FROM turf_data WHERE turf_id = ?', {i})
        local ownerName = "Uncontrolled"
        local ownerColor = "#666666"
        local defendsLeft = 15
        
        if turfInfo and #turfInfo > 0 then
            defendsLeft = turfInfo[1].defends_left or 15
            if turfInfo[1].owner_family then
                local ownerFamily = MySQL.query.await('SELECT name, color FROM mk_families WHERE id = ?', {turfInfo[1].owner_family})
                if ownerFamily and #ownerFamily > 0 then
                    ownerName = ownerFamily[1].name
                    ownerColor = ownerFamily[1].color or "#FF3B3B"
                end
            end
        end
        
        table.insert(turfDataWithOwners, {
            id = i,
            name = turf.name,
            owner = ownerName,
            ownerColor = ownerColor,
            contested = turf.contested or false,
            defendsLeft = defendsLeft
        })
    end
    
    TriggerClientEvent('turf:showTurfTablet', src, {
        turfs = turfDataWithOwners,
        familyAttacksLeft = familyAttacksLeft
    })
end)

RegisterServerEvent('turf:checkJuiceShopOwner')
AddEventHandler('turf:checkJuiceShopOwner', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    local identifier = xPlayer.identifier
    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
    local familyId = nil
    
    if result and #result > 0 then
        familyId = result[1].family_id or result[1].familyid or result[1].familyId
    else
        local ownerResult = MySQL.query.await('SELECT * FROM mk_families WHERE owner = ?', {identifier})
        if ownerResult and #ownerResult > 0 then
            familyId = ownerResult[1].id
        end
    end
    
    if familyId then
        local turfInfo = MySQL.query.await('SELECT owner_family FROM turf_data WHERE turf_id = ?', {7})
        if turfInfo and #turfInfo > 0 and turfInfo[1].owner_family == familyId then
            TriggerClientEvent('turf:addJuiceShopTarget', src)
        end
    end
end)

RegisterServerEvent('turf:getTurfInfo')
AddEventHandler('turf:getTurfInfo', function(turfId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    local identifier = xPlayer.identifier
    
    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {
        identifier
    })
    
    local familyId = nil
    
    if result and #result > 0 then
        familyId = result[1].family_id or result[1].familyid or result[1].familyId
    else
        local ownerResult = MySQL.query.await('SELECT * FROM mk_families WHERE owner = ?', {
            identifier
        })
        
        if ownerResult and #ownerResult > 0 then
            familyId = ownerResult[1].id
        else
            TriggerClientEvent('esx:showNotification', src, 'You are not in a family!')
            return
        end
    end
    
    MySQL.execute('INSERT IGNORE INTO turf_data (turf_id, defends_left) VALUES (?, ?)', {
        turfId, 15
    })
    
    MySQL.execute('INSERT IGNORE INTO family_turf_stats (family_id, attacks_left) VALUES (?, ?)', {
        familyId, 10
    })
    
    local turfInfo = MySQL.query.await('SELECT * FROM turf_data WHERE turf_id = ?', {turfId})
    local ownerName = "Uncontrolled"
    local defendsLeft = 15
    local attacksLeft = 10
    local canAttack = true
    
    if turfInfo and #turfInfo > 0 then
        if turfInfo[1].owner_family then
            local ownerFamily = MySQL.query.await('SELECT name FROM mk_families WHERE id = ?', {turfInfo[1].owner_family})
            ownerName = ownerFamily[1] and ownerFamily[1].name or "Unknown"
            
            if turfInfo[1].owner_family == familyId then
                canAttack = false
            end
        end
        defendsLeft = turfInfo[1].defends_left or 15
    end
    
    local familyStats = MySQL.query.await('SELECT attacks_left FROM family_turf_stats WHERE family_id = ?', {familyId})
    if familyStats and #familyStats > 0 then
        attacksLeft = familyStats[1].attacks_left or 10
    end
    
    local timeLeft = GetTimeUntilReset()
    
    TriggerClientEvent('turf:showTurfUI', src, {
        id = turfId,
        owner = ownerName,
        defendsLeft = defendsLeft,
        attacksLeft = attacksLeft,
        timeLeft = timeLeft,
        canAttack = canAttack
    })
end)

RegisterServerEvent('turf:openJuiceShop')
AddEventHandler('turf:openJuiceShop', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    local identifier = xPlayer.identifier
    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
    local familyId = nil
    
    if result and #result > 0 then
        familyId = result[1].family_id or result[1].familyid or result[1].familyId
    else
        local ownerResult = MySQL.query.await('SELECT * FROM mk_families WHERE owner = ?', {identifier})
        if ownerResult and #ownerResult > 0 then
            familyId = ownerResult[1].id
        end
    end
    
    if familyId then
        local turfInfo = MySQL.query.await('SELECT owner_family FROM turf_data WHERE turf_id = ?', {7})
        if turfInfo and #turfInfo > 0 and turfInfo[1].owner_family == familyId then
            TriggerClientEvent('turf:showJuiceShop', src)
        else
            TriggerClientEvent('esx:showNotification', src, 'Your family does not own this turf!')
        end
    else
        TriggerClientEvent('esx:showNotification', src, 'You are not in a family!')
    end
end)

RegisterServerEvent('turf:getFamilyRankings')
AddEventHandler('turf:getFamilyRankings', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    local identifier = xPlayer.identifier
    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
    local playerFamilyId = nil
    
    if result and #result > 0 then
        playerFamilyId = result[1].family_id or result[1].familyid or result[1].familyId
    else
        local ownerResult = MySQL.query.await('SELECT * FROM mk_families WHERE owner = ?', {identifier})
        if ownerResult and #ownerResult > 0 then
            playerFamilyId = ownerResult[1].id
        end
    end
    
    if not playerFamilyId then
        TriggerClientEvent('esx:showNotification', src, 'You must be in a family to use this command!')
        return
    end
    
    local canClaim = false
    
    local families = MySQL.query.await('SELECT * FROM mk_families')
    local familyRankings = {}
    
    if families and #families > 0 then
        for _, family in ipairs(families) do
            local memberCount = 0
            local memberResult = MySQL.query.await('SELECT COUNT(*) as count FROM mk_families_members WHERE family_id = ?', {family.id})
            if memberResult and #memberResult > 0 then
                memberCount = memberResult[1].count or 0
            end
            
            memberCount = memberCount + 1
            
            local turfCount = 0
            local turfResult = MySQL.query.await('SELECT COUNT(*) as count FROM turf_data WHERE owner_family = ?', {family.id})
            if turfResult and #turfResult > 0 then
                turfCount = turfResult[1].count or 0
            end
            
            local balance = family.balance or 0
            
            local ownerName = "Unknown Owner"
            local ownerData = MySQL.query.await('SELECT firstname, lastname FROM users WHERE identifier = ?', {family.owner})
            if ownerData and #ownerData > 0 then
                ownerName = (ownerData[1].firstname or "Unknown") .. " " .. (ownerData[1].lastname or "Owner")
            end
            
            table.insert(familyRankings, {
                name = family.name or "Unknown Family",
                zones = turfCount,
                members = memberCount,
                balance = balance,
                ownerName = ownerName,
                id = family.id
            })
        end
        
        table.sort(familyRankings, function(a, b)
            if a.zones == b.zones then
                if a.members == b.members then
                    return a.balance > b.balance
                end
                return a.members > b.members
            end
            return a.zones > b.zones
        end)
    else
        table.insert(familyRankings, {
            name = "Test Family 1",
            zones = 3,
            members = 5,
            balance = 100000,
            ownerName = "John Doe",
            id = 1
        })
        table.insert(familyRankings, {
            name = "Test Family 2",
            zones = 2,
            members = 8,
            balance = 75000,
            ownerName = "Jane Smith",
            id = 2
        })
    end
    
    if xPlayer then
        local identifier = xPlayer.identifier
        local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
        local familyId = nil
        local playerRank = nil
        
        if result and #result > 0 then
            familyId = result[1].family_id
            playerRank = result[1].rank or 'member'
        else
            local ownerResult = MySQL.query.await('SELECT * FROM mk_families WHERE owner = ?', {identifier})
            if ownerResult and #ownerResult > 0 then
                familyId = ownerResult[1].id
                playerRank = 'boss'
            end
        end
        
        if familyId and (playerRank == 'boss' or playerRank == 'underboss') then
            for i = 1, math.min(10, #familyRankings) do
                if familyRankings[i].id == familyId then
                    local lastClaim = MySQL.query.await('SELECT last_claim FROM family_awards WHERE family_id = ?', {familyId})
                    
                    if not lastClaim or #lastClaim == 0 or (os.time() - lastClaim[1].last_claim) >= 86400 then
                        canClaim = true
                    end
                    break
                end
            end
        end
    end
    
    print("Family rankings count:", #familyRankings)
    for i, family in ipairs(familyRankings) do
        print("Family " .. i .. ":", family.name, "Zones:", family.zones, "Members:", family.members)
    end
    
    TriggerClientEvent('turf:showFamilyRankings', src, {families = familyRankings, canClaim = canClaim})
end)

RegisterServerEvent('turf:claimAward')
AddEventHandler('turf:claimAward', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    local identifier = xPlayer.identifier
    local result = MySQL.query.await('SELECT * FROM mk_families_members WHERE identifier = ?', {identifier})
    local familyId = nil
    local playerRank = nil
    
    if result and #result > 0 then
        familyId = result[1].family_id or result[1].familyid or result[1].familyId
        playerRank = result[1].rank or result[1].grade or 'member'
    else
        local ownerResult = MySQL.query.await('SELECT * FROM mk_families WHERE owner = ?', {identifier})
        if ownerResult and #ownerResult > 0 then
            familyId = ownerResult[1].id
            playerRank = 'boss'
        end
    end
    
    if not familyId then
        TriggerClientEvent('esx:showNotification', src, 'You are not in a family!')
        return
    end
    
    if playerRank ~= 'boss' and playerRank ~= 'underboss' then
        TriggerClientEvent('esx:showNotification', src, 'Only boss or underboss can claim awards!')
        return
    end
    
    local families = MySQL.query.await('SELECT * FROM mk_families ORDER BY id')
    local familyRankings = {}
    
    if families and #families > 0 then
        for _, family in ipairs(families) do
            local memberCount = MySQL.query.await('SELECT COUNT(*) as count FROM mk_families_members WHERE family_id = ?', {family.id})
            local memberTotal = memberCount[1] and memberCount[1].count or 0
            
            local ownerResult = MySQL.query.await('SELECT COUNT(*) as count FROM mk_families WHERE owner = ? AND id = ?', {family.owner, family.id})
            if ownerResult[1] and ownerResult[1].count > 0 then
                memberTotal = memberTotal + 1
            end
            
            local turfCount = MySQL.query.await('SELECT COUNT(*) as count FROM turf_data WHERE owner_family = ?', {family.id})
            local zones = turfCount[1] and turfCount[1].count or 0
            
            local balance = family.balance or 0
            
            table.insert(familyRankings, {
                zones = zones,
                balance = balance,
                id = family.id
            })
        end
        
        table.sort(familyRankings, function(a, b)
            if a.zones == b.zones then
                return a.balance > b.balance
            end
            return a.zones > b.zones
        end)
    end
    
    local familyRank = nil
    for i = 1, math.min(10, #familyRankings) do
        if familyRankings[i].id == familyId then
            familyRank = i
            break
        end
    end
    
    if not familyRank then
        TriggerClientEvent('esx:showNotification', src, 'Your family is not in top 10!')
        return
    end
    
    local lastClaim = MySQL.query.await('SELECT last_claim FROM family_awards WHERE family_id = ?', {familyId})
    
    if lastClaim and #lastClaim > 0 and (os.time() - lastClaim[1].last_claim) < 86400 then
        TriggerClientEvent('esx:showNotification', src, 'Award already claimed today!')
        return
    end
    
    MySQL.execute('INSERT INTO family_awards (family_id, last_claim) VALUES (?, ?) ON DUPLICATE KEY UPDATE last_claim = ?', {
        familyId, os.time(), os.time()
    })
    
    MySQL.execute('UPDATE mk_families SET balance = balance + 100000 WHERE id = ?', {familyId})
    
    TriggerClientEvent('esx:showNotification', src, 'Award claimed! $100,000 added to family balance!')
    TriggerClientEvent('turf:closeFamilyRankings', src)
end)

RegisterServerEvent('turf:closeFamilyRankings')
AddEventHandler('turf:closeFamilyRankings', function()
    local src = source
end)
