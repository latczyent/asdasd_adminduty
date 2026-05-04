ASD.FormatSeconds = function(seconds)
    local secondsInADay = 24 * 60 * 60
    local secondsInAnHour = 60 * 60
    local secondsInAMinute = 60

    local days = math.floor(seconds / secondsInADay)
    seconds = seconds % secondsInADay

    local hours = math.floor(seconds / secondsInAnHour)
    seconds = seconds % secondsInAnHour

    local minutes = math.floor(seconds / secondsInAMinute)
    seconds = seconds % secondsInAMinute

    local timeString = ""

    if days > 0 then
        timeString = timeString .. days .. " n "
    end

    if hours > 0 then
        timeString = timeString .. hours .. " ó "
    end

    if minutes > 0 then
        timeString = timeString .. minutes .. " p "
    end

    if seconds > 0 then
        timeString = timeString .. seconds .. " mp"
    end

    return timeString
end


ASD.DrawTextAboveHead = function(ped, x, y, z)
    local settings = Config.DrawText

    SetTextScale(settings.scale, settings.scale)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, settings.alpha)
    SetTextOutline()
    SetTextCentre(1)
    SetTextEntry(ped)
    SetDrawOrigin(x, y, z+settings.top, 0)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end

ASD.DrawLoop = function()
    while true do
        sleep = 500
        for ped, v in pairs(ASD.NearPlayers) do
            if v.dist < Config.DrawDistance then
                sleep = 0
                local coords = GetEntityCoords(ped)
                ASD.DrawTextAboveHead(ped, coords.x, coords.y, coords.z)
                if ASD.LoadedLogos[v.group] then
                    DrawMarker(43, coords.x, coords.y, coords.z+Config.Logo.top, 0.0, 0.0, 0.0, 90.0, 0.0, 0.0, Config.Logo.width, Config.Logo.height, 0.0, 255, 255, 255, Config.Logo.alpha, Config.Logo.bobUpAndDown, Config.Logo.faceCamera, 0, Config.Logo.rotate, "asdasd_adminduty", v.group, false)
                else
                    AddTextEntry('logonotfound', 'LOGO NOT FOUND')
                    ASD.DrawTextAboveHead('logonotfound', coords.x, coords.y, coords.z+0.1)
                end
            end
        end
        Wait(sleep)
    end
end

local GAMERTAGS = {}
local PLAYERBLIPS = {}
ASD.PlayerNames = true

ASD.InDutyDraws = function()
    SetMpGamerTagsVisibleDistance(2000.0)

    while true do
        sleep = 500

        if ASD.AdminDuty and ASD.PlayerNames then
            local myped = PlayerPedId()
            local tagid

            for i, player in ipairs(ESX.Game.GetPlayers()) do
                local serverid = GetPlayerServerId(player)
                local playerdatas = Player(serverid).state

                local playerped = GetPlayerPed(player)
                local playercoords = GetEntityCoords(playerped)
                local job = playerdatas.job and playerdatas.job.label or 'Loading...'
                local steamname = playerdatas.steamname or 'Loading...'

                if playerdatas.rev_weaponban then
                    steamname = playerdatas.steamname and '~r~'..playerdatas.steamname or '~r~Loading...'
                end

                if not GAMERTAGS[playerped] and playerped ~= myped then
                    tagid = CreateFakeMpGamerTag(playerped, steamname..' | '..serverid..' | '..job)

                    SetMpGamerTagVisibility(tagid, 2, true)
                    SetMpGamerTagAlpha(tagid, 2, 150)
                    SetMpGamerTagAlpha(tagid, 0, 150)

                    GAMERTAGS[playerped] = tagid
                else
                    if playerped ~= myped then
                        tagid = GAMERTAGS[playerped]

                        if not IsMpGamerTagActive(tagid) then
                            tagid = CreateFakeMpGamerTag(playerped, steamname..' | '..serverid..' | '..job)

                            SetMpGamerTagVisibility(tagid, 2, true)
                            SetMpGamerTagAlpha(tagid, 2, 150)
                            SetMpGamerTagAlpha(tagid, 0, 150)

                            GAMERTAGS[playerped] = tagid
                        end
                    end
                end

                if GAMERTAGS[playerped] and playerped ~= myped then
                    if NetworkIsPlayerTalking(player) then
                        SetMpGamerTagVisibility(tagid, 4, true)
                        SetMpGamerTagAlpha(tagid, 4, 255)
                        SetMpGamerTagColour(tagid, 4, 18)
                    else
                        SetMpGamerTagVisibility(tagid, 4, false)
                        SetMpGamerTagAlpha(tagid, 4, 0)
                    end
                end

                if not PLAYERBLIPS[playerped] and playerped ~= myped then
                    local blip = AddBlipForEntity(playerped)

                    SetBlipSprite(blip, 1)
                    SetBlipNameToPlayerName(blip, player)
                    ShowHeadingIndicatorOnBlip(blip, true)
                    SetBlipCategory(blip, 7)

                    PLAYERBLIPS[playerped] = blip
                end
            end
        else
            for i,v in pairs(GAMERTAGS) do
                if IsMpGamerTagActive(v) then
                    RemoveMpGamerTag(v)

                    GAMERTAGS[i] = nil
                end
            end

            for i,v in pairs(PLAYERBLIPS) do
                RemoveBlip(v)

                PLAYERBLIPS[i] = nil
            end
            sleep = 1000
        end

        Wait(sleep)
    end
end

ASD.TargetEye = true

ASD.TargetEyeInDuty = function()
    local show

    while true do
        sleep = 1000
        if ASD.AdminDuty then
            sleep = ASD.TargetEye and 100 or 1000
            local found, entity, coords = ASD.RayCastGamePlayCamera(false, false, 200.0)

            if found and ASD.TargetEye then
                if IsEntityAPed(entity) then
                    if IsPedAPlayer(entity) and entity ~= PlayerPedId() then
                    
                        if IsControlPressed(0, 47) then
                            while not IsControlReleased(0, 47) do Wait(0) end
                            local player = NetworkGetPlayerIndexFromPed(entity)
                            local source = GetPlayerServerId(player)
                            local playername = GetPlayerName(player)

                            ExecuteCommand('tx '..playername)
                        end

                        if not show then
                            show = true
                            local player = NetworkGetPlayerIndexFromPed(entity)
                            local source = GetPlayerServerId(player)
                            local playername = GetPlayerName(player)

                            local health = GetEntityHealth(entity) or 0
                            local maxhealth = GetEntityMaxHealth(entity) or 0
                            local armour = GetPedArmour(entity) or 0
                            local maxarmour = GetPlayerMaxArmour(entity) ~= 0 or 200
                            local playername = GetPlayerName(GetPlayerFromServerId(source)) or 'Ismeretlen'

                            SendNUIMessage({
                                type = 'showplayerinfo',
                                name = Player(source).state.name or '<span>YOU HAVE OLD ESX</span>',
                                health = (health/maxhealth)*100,
                                armour = (armour/maxarmour)*100,
                                playernames = Player(source).state.asdasd_playernames or false,
                                group = Player(source).state.group
                            })
                        end

                    else
                        if show then
                            SendNUIMessage({
                                type = 'hideplayerinfo',
                            })
                            show = false
                        end
                    end

                else
                    if show then
                        SendNUIMessage({
                            type = 'hideplayerinfo',
                        })
                        show = false
                    end
                end

            else
                if show then
                    SendNUIMessage({
                        type = 'hideplayerinfo',
                    })
                    show = false
                end
            end

        end

        Wait(sleep)
    end
end

ASD.ShowCrosshair = function(show)
    SendNUIMessage({
        type = 'crosshair',
        show = show
    })
end

ASD.CheckPlayerLoop = function()
    Wait(1000)
    while true do
        sleep = 500

        ASD.NearPlayers = {}

        for i, player in ipairs(ESX.Game.GetPlayers()) do
            local serverid = GetPlayerServerId(player)
            local playerdatas = Player(serverid).state

            if playerdatas.asdasd_adminduty and playerdatas.asdasd_atag then
                local playerped = GetPlayerPed(player)
                local playercoords = GetEntityCoords(playerped)
                local onScreen = World3dToScreen2d(playercoords.x, playercoords.y, playercoords.z)

                if onScreen then
                    local group = Config.Admins[playerdatas.group] and Config.Admins[playerdatas.group].label or 'Unknown'
                    AddTextEntry(playerped, string.format("%s%s", group, playerdatas.steamname))

                    ASD.NearPlayers[playerped] = {
                        group = playerdatas.group,
                        dist = #(playercoords - GetEntityCoords(PlayerPedId()))
                    }
                end
            end
        end

        Wait(sleep)
    end
end

ASD.LoadLogo = function()
	local TXD = CreateRuntimeTxd("asdasd_adminduty")

    for i,v in pairs(Config.Admins) do
        local success = CreateRuntimeTextureFromImage(TXD, i, "settings/logos/"..v.logo)

        if success and success ~= 0 then
            ASD.LoadedLogos[i] = true
        end
    end
end

local GODMODE = false

ASD.GodMode = function(godmode)
    GODMODE = godmode

    CreateThread(function()
        while GODMODE do
            if ASD.AdminDuty then
                SetPlayerInvincible(PlayerId(), true)
                SetPedCanRagdoll(PlayerPedId(), false)
                SetPlayerFallDistance(PlayerId(), 99999999.0)
            else
                SetPlayerInvincible(PlayerId(), false)
                SetPedCanRagdoll(PlayerPedId(), true)
                SetPlayerFallDistance(PlayerId(), 10.0)
            end
            Wait(500)
        end
        SetPlayerInvincible(PlayerId(), false)
        SetPedCanRagdoll(PlayerPedId(), true)
        SetPlayerFallDistance(PlayerId(), 10.0)
    end)
end

local INVISIBLE = false

ASD.Invisible = function(invisible)
    INVISIBLE = invisible

    CreateThread(function()
        while INVISIBLE do
            local ped = PlayerPedId()

            if ASD.AdminDuty then
                SetEntityAlpha(ped, 50, false)
                SetEntityVisible(ped, false, 0)
                SetEntityLocallyVisible(ped)
            else
                SetEntityVisible(ped, true, 0)
                ResetEntityAlpha(ped)
                Wait(500)
            end
          Wait(0)
        end
        local ped = PlayerPedId()
		SetEntityVisible(ped, true, 0)
		ResetEntityAlpha(ped)
    end)
end

local SPEEDRUN = false

ASD.SpeedRun = function(speedrun)
    SPEEDRUN = speedrun

    CreateThread(function()
        while SPEEDRUN do
            local player = PlayerId()

            if ASD.AdminDuty then
                ResetPlayerStamina(player)
                SetRunSprintMultiplierForPlayer(player, 1.49)
            else
                SetRunSprintMultiplierForPlayer(player, 1.0)
            end
          Wait(1000)
        end

        local player = PlayerId()
        SetRunSprintMultiplierForPlayer(player, 1.0)
    end)
end

local SUPERJUMP = false

ASD.SuperJump = function(superjump)
    SUPERJUMP = superjump

    CreateThread(function()
        while SUPERJUMP do
            if ASD.AdminDuty then
                SetSuperJumpThisFrame(PlayerId())
            else
               Wait(1000) 
            end
          Wait(0)
        end
    end)
end

ASD.InAdminArea = false

ASD.DrawAreas = function()
    local scaleformHandle = RequestScaleformMovie("mp_big_message_freemode")
    while not HasScaleformMovieLoaded(scaleformHandle) do
      Citizen.Wait(0)
    end

    BeginScaleformMovieMethod(scaleformHandle, "SHOW_SHARD_WASTED_MP_MESSAGE")
    PushScaleformMovieMethodParameterString(_U('admin_area_header'))
    PushScaleformMovieMethodParameterString(_U('admin_area_text'))
    PushScaleformMovieMethodParameterInt(5)
    EndScaleformMovieMethod()

    local area = Config.AdminArea

    while true do
        sleep = 1000

        local myped = PlayerPedId()
        local mycoords = GetEntityCoords(myped)

        for i, v in pairs(ASD.Areas) do
            local dist = #(v.coords-mycoords)
            
            if dist < area.radius+100.0 then
                sleep = 0

                DrawMarker(28, v.coords.x, v.coords.y, v.coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, area.radius, area.radius, area.radius, 50, 150, 255, 150, false, true, 2, nil, nil, false)
                
                if dist < area.radius then
                    PushScaleformMovieMethodParameterString(_U('admin_area_header'))
                    PushScaleformMovieMethodParameterString(_U('admin_area_text'))
                    DrawScaleformMovie(scaleformHandle, 0.5, 0.1, 1.0, 1.0, 255, 255, 255, 255)

                    if not ASD.InAdminArea then
                        SetLocalPlayerAsGhost(true)
                        ASD.InAdminArea = i
                    end
                else
                    if ASD.InAdminArea then
                        SetLocalPlayerAsGhost(false)
                        ASD.InAdminArea = false
                    end
                end
            end
        end

        if ASD.InAdminArea then
            if not ASD.Areas[ASD.InAdminArea] then
                SetLocalPlayerAsGhost(false)
                ASD.InAdminArea = false
            end
        end

        Wait(sleep)
    end
end

ASD.CheckGroup = function()
    local oldgroup = false

    while true do
        local group = LocalPlayer.state.group

        if group and group ~= "offadmin" then
            if oldgroup then
                if oldgroup ~= group then
                    oldgroup = group
                    TriggerServerEvent("asdasd_adminduty:checkgroup")
                end
            else
                oldgroup = group
            end
        end
        Wait(1000)
    end
end

ASD.RequestModel = function(hash)
    while not HasModelLoaded(hash) do
        RequestModel(hash)
        Wait(0)
    end
end

ASD.SetPed = function(model)
    ASD.RequestModel(model)
    SetPlayerModel(PlayerId(), model)
    SetModelAsNoLongerNeeded(model)
    TriggerEvent('esx:restoreLoadout')
end

ASD.RayCastGamePlayCamera = function(fflags, ignore, distance)
	local coords, normal = GetWorldCoordFromScreenCoord(0.5, 0.5)
	local destination = coords + normal * (distance or 10)
	local handle = StartShapeTestLosProbe(coords.x, coords.y, coords.z, destination.x, destination.y, destination.z,
		flags or 511, PlayerPedId(), ignore or 4)

	while true do
		Wait(0)
		local retval, hit, endCoords, surfaceNormal, materialHash, entityHit = GetShapeTestResultIncludingMaterial(handle)

		if retval ~= 1 then
			return hit, entityHit, endCoords, surfaceNormal, materialHash
		end
	end
end

---- CL UTILS -------

RegisterNetEvent("asdasd_adminduty:reviveplayer", ASD.OnRevive)