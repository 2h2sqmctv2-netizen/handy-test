-- Server-side script for FiveM Phone

ESX = nil
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Phone numbers storage (in production, use database)
local phoneNumbers = {}

-- Generate unique phone number
function GeneratePhoneNumber()
    local number
    repeat
        number = Config.NumberPrefix .. tostring(math.random(1000000, 9999999))
    until not phoneNumbers[number]
    phoneNumbers[number] = true
    return number
end

-- Get or assign phone number
RegisterServerEvent('phone:getPhoneNumber')
AddEventHandler('phone:getPhoneNumber', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = xPlayer.identifier
    
    -- Check if player already has a number (in DB)
    MySQL.Async.fetchAll('SELECT phone_number FROM users WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(result)
        if result[1] and result[1].phone_number then
            TriggerClientEvent('phone:setPhoneNumber', source, result[1].phone_number)
        else
            -- Assign new number
            local newNumber = GeneratePhoneNumber()
            MySQL.Async.execute('UPDATE users SET phone_number = @phone WHERE identifier = @identifier', {
                ['@phone'] = newNumber,
                ['@identifier'] = identifier
            })
            TriggerClientEvent('phone:setPhoneNumber', source, newNumber)
        end
    end)
end)

-- Handle phone loss (when item is removed, number changes on next buy)
-- This is handled by checking inventory on client, and assigning new number if not in DB

-- Placeholder for other server events
-- Calls
local activeCalls = {}

RegisterServerEvent('phone:startCall')
AddEventHandler('phone:startCall', function(number)
    local caller = source
    local callerNumber = GetPlayerPhoneNumber(caller)
    
    -- Find target player
    local target = GetPlayerByPhoneNumber(number)
    if target then
        activeCalls[caller] = { target = target, status = 'calling' }
        TriggerClientEvent('phone:incomingCall', target, callerNumber)
    else
        TriggerClientEvent('phone:notification', caller, 'Number not found')
    end
end)

RegisterServerEvent('phone:acceptCall')
AddEventHandler('phone:acceptCall', function()
    local player = source
    for caller, call in pairs(activeCalls) do
        if call.target == player then
            call.status = 'active'
            TriggerClientEvent('phone:callAccepted', caller)
            TriggerClientEvent('phone:callAccepted', player)
            break
        end
    end
end)

RegisterServerEvent('phone:declineCall')
AddEventHandler('phone:declineCall', function()
    local player = source
    for caller, call in pairs(activeCalls) do
        if call.target == player then
            TriggerClientEvent('phone:callEnded', caller)
            activeCalls[caller] = nil
            break
        end
    end
end)

RegisterServerEvent('phone:endCall')
AddEventHandler('phone:endCall', function()
    local player = source
    for caller, call in pairs(activeCalls) do
        if caller == player or call.target == player then
            TriggerClientEvent('phone:callEnded', caller)
            TriggerClientEvent('phone:callEnded', call.target)
            activeCalls[caller] = nil
            break
        end
    end
end)

function GetPlayerPhoneNumber(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    -- Assume phone number is stored in xPlayer
    return xPlayer.get('phone_number')
end

function GetPlayerByPhoneNumber(number)
    for _, playerId in ipairs(GetPlayers()) do
        if GetPlayerPhoneNumber(playerId) == number then
            return playerId
        end
    end
    return nil
end

-- SMS
RegisterServerEvent('phone:sendSMS')
AddEventHandler('phone:sendSMS', function(toNumber, message)
    local fromPlayer = source
    local fromNumber = GetPlayerPhoneNumber(fromPlayer)
    
    local toPlayer = GetPlayerByPhoneNumber(toNumber)
    if toPlayer then
        -- Save to DB
        MySQL.Async.execute('INSERT INTO phone_messages (from_number, to_number, message) VALUES (@from, @to, @msg)', {
            ['@from'] = fromNumber,
            ['@to'] = toNumber,
            ['@msg'] = message
        })
        TriggerClientEvent('phone:receiveSMS', toPlayer, fromNumber, message)
    else
        TriggerClientEvent('phone:notification', fromPlayer, 'Number not found')
    end
end)