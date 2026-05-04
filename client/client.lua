-- Client-side script for FiveM Phone

ESX = nil
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

-- Phone state
local hasPhone = false
local phoneNumber = nil
local isPhoneOpen = false

-- Register commands
RegisterCommand('phone', function()
    if hasPhone then
        OpenPhone()
    else
        ESX.ShowNotification('You don\'t have a phone!')
    end
end, false)

-- Open phone UI
function OpenPhone()
    if not isPhoneOpen then
        isPhoneOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'openPhone',
            phoneNumber = phoneNumber
        })
    end
end

-- Close phone UI
function ClosePhone()
    if isPhoneOpen then
        isPhoneOpen = false
        SetNuiFocus(false, false)
        SendNUIMessage({
            action = 'closePhone'
        })
    end
end

-- NUI callbacks
RegisterNUICallback('closePhone', function(data, cb)
    ClosePhone()
    cb('ok')
end)

-- Check if player has phone
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if ESX.GetPlayerData().inventory then
            for k, v in pairs(ESX.GetPlayerData().inventory) do
                if v.name == Config.PhoneModel and v.count > 0 then
                    if not hasPhone then
                        hasPhone = true
                        TriggerServerEvent('phone:getPhoneNumber')
                    end
                    break
                else
                    hasPhone = false
                    phoneNumber = nil
                end
            end
        end
    end
end)

-- Receive phone number from server
RegisterNetEvent('phone:setPhoneNumber')
AddEventHandler('phone:setPhoneNumber', function(number)
    phoneNumber = number
end)

-- Placeholder for other features
-- Calls
local inCall = false
local currentCall = nil

RegisterNUICallback('startCall', function(data, cb)
    local number = data.number
    TriggerServerEvent('phone:startCall', number)
    cb('ok')
end)

RegisterNUICallback('endCall', function(data, cb)
    TriggerServerEvent('phone:endCall')
    cb('ok')
end)

RegisterNetEvent('phone:incomingCall')
AddEventHandler('phone:incomingCall', function(callerNumber)
    -- Show incoming call UI
    SendNUIMessage({
        action = 'incomingCall',
        number = callerNumber
    })
end)

RegisterNUICallback('acceptCall', function(data, cb)
    TriggerServerEvent('phone:acceptCall')
    cb('ok')
end)

RegisterNUICallback('declineCall', function(data, cb)
    TriggerServerEvent('phone:declineCall')
    cb('ok')
end)

RegisterNetEvent('phone:callAccepted')
AddEventHandler('phone:callAccepted', function()
    inCall = true
    -- Enable voice chat or something
end)

RegisterNetEvent('phone:callEnded')
AddEventHandler('phone:callEnded', function()
    inCall = false
    -- Disable voice
end)

-- SMS
RegisterNUICallback('sendSMS', function(data, cb)
    TriggerServerEvent('phone:sendSMS', data.number, data.message)
    cb('ok')
end)

RegisterNetEvent('phone:receiveSMS')
AddEventHandler('phone:receiveSMS', function(from, message)
    -- Show SMS in UI
    SendNUIMessage({
        action = 'receiveSMS',
        from = from,
        message = message
    })
end)