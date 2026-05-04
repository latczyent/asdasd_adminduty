
ASD = {}
ASD.Players = {}
ASD.AdminsOnDuty = {}

-- Segédfüggvény: Lekéri a ranghoz tartozó címkét a Configból
local function GetAdminLabel(group)
    if Config.Admins[group] then
        return Config.Admins[group].label
    end
    return group:upper()
end

-- ====================== FIX: GROUP SYNC ======================
function ASD.SyncGroup(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return "user" end
    
    local group = xPlayer.getGroup() or "user"
    
    Player(source).state.group = group
    Player(source).state.group2 = group   
    
    return group
end

-- Player Loaded
AddEventHandler('esx:playerLoaded', function(source, xPlayer)
    local group = ASD.SyncGroup(source)
    
    ASD.Players[source] = {
        name = GetPlayerName(source),
        identifier = xPlayer.identifier,
        group = group,
        job = xPlayer.job.label
    }

    TriggerClientEvent("asdasd_adminduty:loadadminsplayers", source, ASD.Players, ASD.AdminsOnDuty)
end)

-- Duty function
function ASD.SetDutyState(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local group = ASD.SyncGroup(source)
    local steamName = GetPlayerName(source)
    local adminLabel = GetAdminLabel(group)

    local current = Player(source).state.asdasd_adminduty or false
    local newState = not current
    Player(source).state.asdasd_adminduty = newState

    local uzenet = ""
    local tipus = ""
    
    if newState then
        -- ================= BELÉPÉS =================
        Player(source).state.asdasd_ondutytime = os.time()
        TriggerClientEvent("asdasd_adminduty:dutystate", source, true)
        
        -- Szöveg összeállítása zárójel nélkül
        uzenet = string.format("%s %s belépett adminszolgálatba!", adminLabel, steamName)
        tipus = "success"
    else
        -- ================= KILÉPÉS =================
        local dutyTime = os.time() - (Player(source).state.asdasd_ondutytime or os.time())
        local total = (Player(source).state.asdasd_alldutytime or 0) + dutyTime
        Player(source).state.asdasd_alldutytime = total
        TriggerClientEvent("asdasd_adminduty:dutystate", source, false)
        
        -- Szöveg összeállítása zárójel nélkül
        uzenet = string.format("%s %s kilépett adminszolgálatból!", adminLabel, steamName)
        tipus = "error"
    end

    -- Globális értesítés küldése MINDENKINEK a kairoo:Notify-al
    -- A -1 jelenti, hogy minden játékos megkapja a szerveren
    TriggerClientEvent('kairoo:Notify', -1, uzenet, tipus, 8000)

    -- Eredeti funkciók hívása
    Config.DutyNotification(source, xPlayer.getName(), steamName, newState, group)
    TriggerClientEvent("asdasd_adminduty:setadminondutys", -1, newState, source, steamName, adminLabel)
end

ESX.RegisterServerCallback("asdasd_adminduty:duty", function(source, cb)
    ASD.SetDutyState(source)
    cb(true)
end)

ESX.RegisterCommand('aduty', {'offadmin'}, function(xPlayer)
    if xPlayer then ASD.SetDutyState(xPlayer.source) end
end, false)

RegisterNetEvent("asdasd_adminduty:adminarea")
AddEventHandler("asdasd_adminduty:adminarea", function(status, coords)
    local source = source
    local steamName = GetPlayerName(source)
    TriggerClientEvent("asdasd_adminduty:updateAdminArea", -1, status, coords, steamName)
end)