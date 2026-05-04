ASD = {}
ASD.Players = {}
ASD.NearPlayers = {}
ASD.LoadedLogos = {}
ASD.Areas = {}
ASD.AdminDuty = false
ASD.AdminsOnDuty = {}

------- THREADS -------

CreateThread(function()
    ASD.LoadLogo()
    CreateThread(ASD.DrawLoop)
    CreateThread(ASD.CheckPlayerLoop)
    CreateThread(ASD.DrawAreas)
    CreateThread(ASD.InDutyDraws)
    CreateThread(ASD.TargetEyeInDuty)
    if Config.PermissionManagement then
        CreateThread(ASD.CheckGroup)
    end
end)

RegisterNetEvent("asdasd_adminduty:dutystate", function(status)
    ASD.AdminDuty = status
    local group = LocalPlayer.state.group2

    if ASD.AdminDuty then
        if ASD.TargetEye then
            ASD.ShowCrosshair(true)
        end

        if Config.Admins[group] then
            if Config.Admins[group].ped then
                local model = Config.Admins[group].ped

                ASD.SetPed(model)
            end

            if Config.Admins[group].skin then
                ESX.TriggerServerCallback("esx_skin:getPlayerSkin", function(skin)

                    local sex = skin.sex == 0 and 'male' or 'female'

                    if Config.Admins[group].skin[sex] then
                        local adminskin = Config.Admins[group].skin[sex]

                        TriggerEvent('skinchanger:loadClothes', skin, adminskin)
                    end

                end)
            end
        end

        ASD.RefreshOnDuty()

    else
        if Config.Admins[group] then
            if ASD.TargetEye then
                ASD.ShowCrosshair(false)
            end

            if Config.Admins[group].skin or Config.Admins[group].ped then

                ESX.TriggerServerCallback("esx_skin:getPlayerSkin", function(skin)

                    if Config.Admins[group].ped then
                        local model = skin.sex == 0 and `mp_m_freemode_01` or `mp_f_freemode_01`

                        ASD.SetPed(model)
                    end

                    TriggerEvent('skinchanger:loadSkin', skin)
                    TriggerEvent('esx:restoreLoadout')
                end)

            end
        end
    end
end)

RegisterNetEvent("asdasd_adminduty:loadareas", function(areas)
    for i, datas in pairs(areas) do
        local id = tostring(datas.id)

        local blip = AddBlipForCoord(datas.coords.x, datas.coords.y, datas.coords.z)

        SetBlipSprite(blip, Config.AdminArea.sprite)
        SetBlipColour(blip, Config.AdminArea.colour)
        SetBlipAlpha(blip, Config.AdminArea.alpha)
        SetBlipAsShortRange(blip, true)

        AddTextEntry('asdasd_adminarea', _U('adminarea_blip', datas.name))
        BeginTextCommandSetBlipName('asdasd_adminarea')
        AddTextComponentSubstringPlayerName('me')
        EndTextCommandSetBlipName(blip)

        local radiusblip = AddBlipForRadius(datas.coords.x, datas.coords.y, datas.coords.z, Config.AdminArea.radius)

        SetBlipSprite(radiusblip, Config.AdminArea.rsprite)
        SetBlipColour(radiusblip, Config.AdminArea.rcolour)
        SetBlipAlpha(radiusblip, Config.AdminArea.ralpha)

        ASD.Areas[id] = {
            coords = datas.coords,
            blip = blip,
            radiusblip = radiusblip
        }
    end

end)

RegisterNetEvent("asdasd_adminduty:setadminarea", function(datas)
    local id = tostring(datas.id)

    if datas.status then
        local blip = AddBlipForCoord(datas.coords.x, datas.coords.y, datas.coords.z)

        SetBlipSprite(blip, Config.AdminArea.sprite)
        SetBlipColour(blip, Config.AdminArea.colour)
        SetBlipAlpha(blip, Config.AdminArea.alpha)
        SetBlipAsShortRange(blip, true)

        AddTextEntry('asdasd_adminarea', _U('adminarea_blip', datas.name))
        BeginTextCommandSetBlipName('asdasd_adminarea')
        AddTextComponentSubstringPlayerName('me')
        EndTextCommandSetBlipName(blip)

        local radiusblip = AddBlipForRadius(datas.coords.x, datas.coords.y, datas.coords.z, Config.AdminArea.radius)

        SetBlipSprite(radiusblip, Config.AdminArea.rsprite)
        SetBlipColour(radiusblip, Config.AdminArea.rcolour)
        SetBlipAlpha(radiusblip, Config.AdminArea.ralpha)

        ASD.Areas[id] = {
            coords = datas.coords,
            blip = blip,
            radiusblip = radiusblip
        }
    else
        if ASD.Areas[id] then
            local blip = ASD.Areas[id]

            RemoveBlip(blip.blip)
            RemoveBlip(blip.radiusblip)

            ASD.Areas[id] = nil
        end
    end
end)

RegisterNetEvent("asdasd_adminduty:addplayer", function(index, datas)
    ASD.Players[tostring(index)] = datas
end)

RegisterNetEvent("asdasd_adminduty:removeplayer", function(index)
    if ASD.Players[tostring(index)] then
        ASD.Players[tostring(index)] = nil
    end
end)

RegisterNetEvent("asdasd_adminduty:setadminondutys", function(state, source, name, group)
    source = tostring(source)
    if state then
        ASD.AdminsOnDuty[source] = {
            name = name,
            group = group
        }
    else
        if ASD.AdminsOnDuty[source] then
            ASD.AdminsOnDuty[source] = nil
        end
    end
    ASD.RefreshAdminsOnDuty()
end)

RegisterNetEvent("asdasd_adminduty:loadadminsplayers", function(players, admins)
    ASD.Players = players
    ASD.AdminsOnDuty = admins
end)

---- PLAYER INTERACTIONS ----

RegisterNetEvent("asdasd_adminduty:killplayer", function()
    local myped = PlayerPedId()

    SetEntityHealth(myped, 0)
end)

RegisterNetEvent("asdasd_adminduty:goto", function(back, coords)
    local myped = PlayerPedId()
    local mycoords = GetEntityCoords(myped)

    if not back then
        SetEntityCoords(myped, coords.x, coords.y, coords.z)
        ASD.BackCoords = mycoords
        return
    end

    if ASD.BackCoords then
        SetEntityCoords(myped, ASD.BackCoords.x, ASD.BackCoords.y, ASD.BackCoords.z)
        ASD.BackCoords = nil
    end
end)

RegisterNetEvent('asdasd_adminduty:spectate', function(target, coords)
    DoScreenFadeOut(500)
    local myped = PlayerPedId()
    ASD.BackCoords = GetEntityCoords(myped)

    local oldtagstate = LocalPlayer.state.asdasd_atag

    if oldtagstate then
        TriggerServerEvent('asdasd_adminduty:hidelogo', true)
    end

    Wait(500)

    SetEntityCoords(myped, coords.x, coords.y, coords.z)

    local player = GetPlayerFromServerId(target)
    local targetPed = GetPlayerPed(player)

    if targetPed and targetPed ~= -1 and myped ~= targetPed then
        NetworkSetInSpectatorMode(true, targetPed)
    end

    SetEntityVisible(myped, false)

    Wait(250)
    DoScreenFadeIn(500)

    while NetworkIsInSpectatorMode() and targetPed and targetPed ~= 0 and targetPed ~= myped do
        if IsControlPressed(0, 194) then
            DoScreenFadeOut(500)
            Wait(500)
            NetworkSetInSpectatorMode(false)
        end

        SetEntityCoords(myped, GetEntityCoords(targetPed)-vector(0, 0, 20.0))
        Wait(100)
    end

    SetEntityVisible(myped, true)
    if ASD.BackCoords then
        SetEntityCoords(myped, ASD.BackCoords.x, ASD.BackCoords.y, ASD.BackCoords.z)
    end
    
    if oldtagstate then
        TriggerServerEvent('asdasd_adminduty:hidelogo', false)
    end

    Wait(250)
    DoScreenFadeIn(500)
end)

exports("isAdminDuty", function()
    print(ASD.AdminDuty)
    return ASD.AdminDuty
end)


local adminLogo = nil

-- Kép betöltése textúraként (Runtime Texture)
CreateThread(function()
    local txd = CreateRuntimeTxd('AdminLabels')
    adminLogo = CreateRuntimeTextureFromImage(txd, 'logo', 'html/imgs/aLogo.png')
end)

CreateThread(function()
    while true do
        local sleep = 1500
        local playerPed = PlayerPedId()
        
        -- Csak akkor nézzük a többieket, ha mi is látni akarjuk, vagy magunkat
        -- Itt a saját fejed fölé rakjuk be:
        if Entity(playerPed).state.asdasd_adminduty then
            sleep = 0
            local coords = GetEntityCoords(playerPed)
            -- A kép magassága a fej felett (+1.2 egység)
            DrawAdminLogo(coords + vector3(0, 0, 1.2))
        end
        Wait(sleep)
    end
end)

-- Rajzoló funkció
function DrawAdminLogo(coords)
    local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if onScreen then
        -- DrawSprite(textureDict, textureName, screenX, screenY, width, height, heading, r, g, b, a)
        DrawSprite('AdminLabels', 'logo', _x, _y, 0.05, 0.09, 0.0, 255, 255, 255, 255)
    end
end




-- Keresd meg a gombnyomást (pl. Config.OpenKey vagy hasonló)
if IsControlJustPressed(0, Config.OpenKey) then
    local xPlayer = ESX.GetPlayerData()
    local myGroup = xPlayer.group -- Vagy Player(source).state.group

    -- JAVÍTÁS: Itt engedélyezzük az offadmint is!
    if Config.Admins[myGroup] or myGroup == "offadmin" then
        OpenAdminDutyMenu() -- Vagy ahogy a funkciód neve van
    else
        -- Opcionális: üzenet ha nem admin
        -- ESX.ShowNotification("Nincs jogod ehhez a menühöz.")
    end
end