local showLogoGlobal = true 
local adminLogos = {}

-- 1. SEGÉDFÜGGVÉNYEK ÉS RANGOK
local function GetRangNev(group)
    if not group then return "JÁTÉKOS" end
    local g = tostring(group):upper()
    if g == "SUPERADMIN" then return "FŐADMIN"
    elseif g == "ADMIN" then return "ADMIN"
    elseif g == "OWNER" then return "Tulajdonos"
    else return g end
end

-- 2. TEXTÚRA BETÖLTÉSE
CreateThread(function()
    local txd = CreateRuntimeTxd('AdminLabels')
    CreateRuntimeTextureFromImage(txd, 'logo', 'html/imgs/aLogo.png')
end)

-- 3. SZERVER ÜZENETEK FOGADÁSA
RegisterNetEvent("asdasd_adminduty:setadminondutys")
AddEventHandler("asdasd_adminduty:setadminondutys", function(state, src, steamName, group)
    if state then
        adminLogos[src] = { name = steamName, group = group }
    else
        adminLogos[src] = nil
    end
end)

-- 4. A PARANCS ÉS A PANEL MEGNYITÁSA (HIBJAVÍTÁSSAL)
RegisterCommand("dutypanel", function(source, args, rawcommand)
    local source = GetPlayerServerId(PlayerId())
    local group = Player(source).state.group2

    if Config.Admins[group] then
        TriggerScreenblurFadeIn(500)
        
        -- Itt a javítás: ha nil az idő, 0-át küldünk a FormatSeconds-nek
        local dutyTime = Player(source).state.asdasd_ondutytime or 0
        local allDutyTime = Player(source).state.asdasd_alldutytime or 0

        SendNUIMessage({
            type = 'open',
            players = ASD.Players,
            infos = {
                rang = group,
                dutytime = dutyTime,
                dutyfulltime = ASD.FormatSeconds(allDutyTime),
            },
            adminsonduty = ASD.AdminsOnDuty,
            locale = Config.Locale
        })
        SetNuiFocus(true, true)
    end
end, false)

RegisterNUICallback("close", function()
    TriggerScreenblurFadeOut(500)
    SetNuiFocus(false, false)
end)

RegisterNUICallback("adminbuttons", function(datas)
    if datas.action == 'duty' then
        ESX.TriggerServerCallback("asdasd_adminduty:duty", function(success)
            if success then
                SendNUIMessage({
                    type = 'refresh',
                    adminduty = datas.status
                })
            end
        end)
        return
    end

    -- LOGÓ KAPCSOLÓ (Ha a gomb BE van pipálva, a logó ELTŰNIK)
    if datas.action == "adminlogo" then
        showLogoGlobal = not datas.status 
        return
    end

    if datas.action == "godmode" then
        ASD.GodMode(datas.status)
        return
    end

    if datas.action == "invisible" then
        ASD.Invisible(datas.status)
        return
    end

    if datas.action == "speedrun" then
        ASD.SpeedRun(datas.status)
        return
    end

    if datas.action == "superjump" then
        ASD.SuperJump(datas.status)
        return
    end

    if datas.action == "noclip" then
        noclip = datas.status
        Noclip()
        return
    end

    if datas.action == "adminarea" then
        local myped = PlayerPedId()
        local coords = GetEntityCoords(myped)
        TriggerServerEvent("asdasd_adminduty:adminarea", datas.status, coords)
    end
end)

-- 5. RAJZOLÓ CIKLUS
CreateThread(function()
    while true do
        local sleep = 1000
        if showLogoGlobal and next(adminLogos) ~= nil then 
            local myCoords = GetEntityCoords(PlayerPedId())
            for serverId, data in pairs(adminLogos) do
                local player = GetPlayerFromServerId(serverId)
                if player ~= -1 then
                    local ped = GetPlayerPed(player)
                    if DoesEntityExist(ped) then
                        local pedCoords = GetEntityCoords(ped)
                        if #(myCoords - pedCoords) < 35.0 then
                            sleep = 0
                            local onScreen, _x, _y = World3dToScreen2d(pedCoords.x, pedCoords.y, pedCoords.z + 1.35)
                            if onScreen then
                                DrawSprite('AdminLabels', 'logo', _x, _y, 0.10, 0.15, 0.0, 255, 255, 255, 255)
                                local szoveg = string.format("[%s] %s", GetRangNev(data.group), data.name)
                                SetTextScale(0.35, 0.35)
                                SetTextFont(4)
                                SetTextColour(255, 255, 255, 255)
                                SetTextOutline()
                                SetTextEntry("STRING")
                                SetTextCentre(1)
                                AddTextComponentString(szoveg)
                                DrawText(_x, _y + 0.08)
                            end
                        end
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

-- 6. REFRESH ÉS EGYEBEK (HIBJAVÍTÁSSAL)
ASD.RefreshOnDuty = function()
    local source = GetPlayerServerId(PlayerId())
    local group = Player(source).state.group2
    
    -- Itt is hozzáadva az 'or 0' hibavédelem
    local dutyTime = Player(source).state.asdasd_ondutytime or 0
    local allDutyTime = Player(source).state.asdasd_alldutytime or 0

    SendNUIMessage({
        type = 'refreshonduty',
        infos = {
            rang = group,
            dutytime = dutyTime,
            dutyfulltime = ASD.FormatSeconds(allDutyTime),
        }
    })
end

-- A többi maradhat változatlanul...
RegisterNUICallback("playerinteraction", function(data, cb)
    local target = tonumber(data.source)
    local action = data.action
    ESX.TriggerServerCallback('asdasd_admininduty:interaction', function(success)
        local text = success and 'Sikeres művelet' or 'Sikertelen művelet'
        Config.Notification(text, 5000, success and 'success' or 'error')
    end, target, action)
end)

RegisterNetEvent("asdasd_adminduty:refreshnui", function(status)
    SendNUIMessage({
        type = 'refresh',
        adminduty = status
    })
end)

ASD.RefreshAdminsOnDuty = function()
    SendNUIMessage({
        type = 'refreshonlineadmins',
        adminsonduty = ASD.AdminsOnDuty
    })
end







local adminAreaActive = false
local adminAreaCoords = nil
local adminAreaRadius = 18.0
local adminBlip = nil
local adminBlipRadius = nil

RegisterNetEvent("asdasd_adminduty:updateAdminArea")
AddEventHandler("asdasd_adminduty:updateAdminArea", function(status, coords, adminName)
    adminAreaActive = status
    adminAreaCoords = coords
    
    -- Takarítás (Régi blipek törlése)
    if adminBlip then RemoveBlip(adminBlip) adminBlip = nil end
    if adminBlipRadius then RemoveBlip(adminBlipRadius) adminBlipRadius = nil end

    if status and coords then
        -- 1. A PAJZS IKON (ID: 153 a pajzs)
        adminBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(adminBlip, 269) -- Ez a Pajzs ikon
        SetBlipColour(adminBlip, 2)   -- Zöld szín
        SetBlipScale(adminBlip, 1.2)  -- Kicsit nagyobb, hogy látszódjon
        SetBlipAsShortRange(adminBlip, false)
        
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Adminterület (" .. adminName .. ")")
        EndTextCommandSetBlipName(adminBlip)

        -- 2. A terület körzete a térképen
        adminBlipRadius = AddBlipForRadius(coords.x, coords.y, coords.z, adminAreaRadius)
        SetBlipColour(adminBlipRadius, 2)
        SetBlipAlpha(adminBlipRadius, 80)
    end
    
    -- Kilépéskori visszaállítás
    if not status then
        local myPed = PlayerPedId()
        ResetEntityAlpha(myPed)
        SetEntityInvincible(myPed, false)
    end
end)

-- LOGIKA (9m kör rajzolás, 18m védelem)
CreateThread(function()
    while true do
        local sleep = 1000
        if adminAreaActive and adminAreaCoords then
            local myPed = PlayerPedId()
            local myCoords = GetEntityCoords(myPed)
            local dist = #(myCoords - adminAreaCoords)

            -- 9 méteres vizuális kör (Átmérő: 18.0)
            if dist < 150.0 then
                sleep = 0
                DrawMarker(28, adminAreaCoords.x, adminAreaCoords.y, adminAreaCoords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 18.0, 18.0, 18.0, 0, 255, 0, 60, false, false, 2, nil, nil, false)
            end

            -- 18 méteres védelem
            if dist <= adminAreaRadius then
                sleep = 0 
                if GetEntityAlpha(myPed) ~= 150 then
                    SetEntityAlpha(myPed, 150, false)
                    SetEntityInvincible(myPed, true)
                end
                DisablePlayerFiring(myPed, true)
                local controls = {24, 25, 140, 141, 142, 257, 263}
                for _, control in ipairs(controls) do DisableControlAction(0, control, true) end
                if IsPedInMeleeCombat(myPed) then ClearPedTasksImmediately(myPed) end
            else
                if GetEntityAlpha(myPed) < 255 then
                    ResetEntityAlpha(myPed)
                    SetEntityInvincible(myPed, false)
                end
            end
        end
        Wait(sleep)
    end
end)