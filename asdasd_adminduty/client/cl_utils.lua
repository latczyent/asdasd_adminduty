--- FUNCTIONS ---

ASD.OnRevive = function()
    local myped = PlayerPedId()
    local coords = GetEntityCoords(myped)

    SetEntityCoordsNoOffset(myped, coords.x, coords.y, coords.z, false, false, false)
    NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, 200.0, true, false)
    ClearPedBloodDamage(myped)

    TriggerEvent('esx_basicneeds:resetStatus')
    TriggerServerEvent('esx:onPlayerSpawn')
    TriggerEvent('esx:onPlayerSpawn')
    TriggerEvent('playerSpawned')

    --exports.asdasd_ambulance:RevivePlayer()
end

--- KEYBINDS ----

RegisterKeyMapping('dutypanel', 'Adminduty Panel', 'keyboard', 'M')