-- ====================== LOGO BETÖLTÉS ======================
function ASD.LoadLogo()
    local txd = CreateRuntimeTxd("asdasd_adminduty")
    
    print("^2[asdasd_adminduty] ^0Logo betöltés indul...")

    for group, data in pairs(Config.Admins) do
        local path = "settings/logos/" .. data.logo
        local texture = CreateRuntimeTextureFromImage(txd, group, path)
        
        if texture then
            ASD.LoadedLogos[group] = true
            print("^2[LOGO] ^0Sikeres: " .. group .. " (" .. data.logo .. ")")
        else
            print("^1[LOGO] ^0HIÁNYZIK: " .. path)
        end
    end

    -- Kilépett játékosok logói
    CreateRuntimeTextureFromImage(txd, "droppedplayer", "settings/logos/droppedplayer.png")
    CreateRuntimeTextureFromImage(txd, "droppedplayere", "settings/logos/droppedplayere.png")
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local gameTimer = GetGameTimer()
        
        -- FORGÁS SZÁMÍTÁSA: 
        -- Az osztó (20) határozza meg a sebességet. Minél kisebb, annál gyorsabb.
        local rotation = (gameTimer / 20) % 360.0 
        
        -- FEL-LE MOZGÁS SZÁMÍTÁSA (Bobbing):
        local bobbing = math.sin(gameTimer / 500) * 0.01

        for id, admin in pairs(ASD.AdminsOnDuty or {}) do
            local targetPed = GetPlayerPed(GetPlayerFromServerId(id))
            if targetPed ~= 0 then
                local coords = GetEntityCoords(targetPed)
                local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z + 1.2)
                
                if onScreen then
                    -- A 'rotation' változót tettük a 7. paraméter helyére (heading)
                    -- Az _y-hoz pedig hozzáadtuk a 'bobbing' értéket a mozgáshoz
                    DrawSprite("asdasd_adminduty", admin.group, _x, _y + bobbing, 0.05, 0.09, rotation, 255, 255, 255, 255)
                end
            end
        end
    end
end)

-- ====================== ADMIN TERÜLET (ZÓNA) ======================
function ASD.DrawAreas()
    while true do
        Wait(0)
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        for id, area in pairs(ASD.Areas or {}) do
            local dist = #(coords - area.coords)

            -- Kék zóna marker
            DrawMarker(28, 
                area.coords.x, area.coords.y, area.coords.z - 50.0, 
                0,0,0, 0,0,0, 
                Config.AdminArea.radius, Config.AdminArea.radius, Config.AdminArea.radius, 
                50, 150, 255, 80, false, false, 2, nil, nil, false)

            if dist < Config.AdminArea.radius then
                if not ASD.InAdminArea then
                    SetLocalPlayerAsGhost(true)
                    ASD.InAdminArea = true
                    print("^2[asdasd_adminduty] ^0Beléptél az ADMIN TERÜLETRE")
                end
            else
                if ASD.InAdminArea then
                    SetLocalPlayerAsGhost(false)
                    ASD.InAdminArea = false
                end
            end
        end
    end
end