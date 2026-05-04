Config = {}
Config.Locale = GetConvar('esx:locale', 'hu')

Config.DisablePlayersBlip = false
Config.TargetEyeDefault = true
Config.SetInvisibleWhenNoclip = false
Config.Commands = true
Config.PermissionManagement = true
Config.DrawDistance = 20.0

Config.KeyBinds = { -- Input parameter IDs: https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
    AdminPanel = {
        command = 'adminpanel',
        keybind = 'O',
        keybindlabel = 'Open adminduty panel'
    },
    Noclip = {
        command = 'anoclip',
        keybind = 'PAGEUP',
        keybindlabel = 'Toggle noclip'
    }
}

Config.DrawText = {
    top = 1.1,
    alpha = 150,
    scale = 0.3
}

Config.Logo = {
    top = 1.4,
    alpha = 255,
    width = 0.65,
    height = 0.65,
    bobUpAndDown = false,
    faceCamera = true,
    rotate = false
}

Config.AdminArea = {
    sprite = 269,
    colour = 30,
    alpha = 255,

    rsprite = 161,
    rcolour = 30,
    ralpha = 255,
    radius = 35.0
}

Config.Admins = {

    ["owner"] = {
        label = "<font color='#83ffb7'>Owner</font> ",
        notifylabel = "<font color='#83ffb7'>Owner</font> ",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },

    
    ["co-owner"] = {
        label = "<font color='#b0ff00'>Co-Owner</font> ",
        notifylabel = "<font color='#b0ff00'>Co-Owner</font> ",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },

    ["operationdirector"] = {
        label = "<font color='#00ffd4'>Operation Director</font> ",
        notifylabel = "<font color='#00ffd4'>Operation Director</font> ",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },
    
        ["operationmanager"] = {
        label = "<font color='#ff0000'>Operation Manager</font> ",
        notifylabel = "<font color='#ff0000'>Operation Manager</font> ",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },

        ["operator"] = {
        label = "<font color='#4f34eb'>Operator</font> ",
        notifylabel = "<font color='#4f34eb'>Operator</font>",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },
    
    ["admincontroller"] = {
        label = "<font color='#00fff6'>Admin Controller</font> ",
        notifylabel = "<font color='#00fff6'>Admin Controller</font> ",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },

    ["sa"] = {
        label = "<font color='#006dff'>SuperAdmin</font> ",
        notifylabel = "<font color='#006dff'>SuperAdmin</font> ",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },

    ["admin4"] = {
        label = "<font color='#78fccb'>Admin4</font> ",
        notifylabel = "<font color='#78fccb'>Admin4</font> ",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },

    ["admin3"] = {
        label = "<font color='#62bd98'>Admin3</font> ",
        notifylabel = "<font color='#62bd98'>Admin3</font> ",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },

    ["admin2"] = {
        label = "<font color='#60cc97'>Admin2</font> ",
        notifylabel = "<font color='#60cc97'>Admin2</font> ",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },

    ["admin1"] = {
        label = "<font color='#1cb374'>Admin1</font> ",
        notifylabel = "<font color='#1cb374'>Admin</font> ",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },

    ["moderator"] = {
        label = "<font color='#96ffdc'>Moderator</font> ",
        notifylabel = "<font color='#96ffdc'>Moderator</font>",
        logo = "alogo.png",
        permissions = {
            ['kill'] = true,
            ['revive'] = true,
            ['goto'] = true,
            ['gotoback'] = true,
            ['bring'] = true,
            ['bringback'] = true,
            ['spectate'] = true,
        }
    },

}

Config.DutyWhitelist = {
    ["moderator"] = true,
    ["admin1"] = true,
    ["admin2"] = true,
    ["admin3"] = true,
    ["admin4"] = true,
    ["sa"] = true,
    ["admincontroller"] = true,
    ["operator"] = true,
    ["operationmanager"] = true,
    ["operationdirector"] = true,
    ["co-owner"] = true,
    ["owner"] = true,
}





















Config.DutyNotification = function(source, fullname, name, state, group)
    if Config.Admins[group] then
        local grouplabel = Config.Admins[group].notifylabel

        local offtext = _U("duty_offnotification", grouplabel, name)
        local ontext  = _U("duty_onnotification", grouplabel, name)

        local text = state and ontext or offtext
        
        -- Típus és Cím beállítása
        local type = state and 'success' or 'error'
        local title = state and "Szolgálatba lépés" or "Szolgálat leadása"

        -- JAVÍTÁS: A 'source' helyett '-1'-et írtam, így MINDENKI látja az üzenetet
        TriggerClientEvent('SY_Notify:Alert', -1, title, text, 5000, type)
    end
end

Config.Notification = function(text, time, type, source)
    local notifyType = type or 'info'
    local duration = time or 5000
    local title = "Mexico Military"

    if source then
        -- Ha konkrét játékosnak küldjük (pl. DM üzenet)
        TriggerClientEvent('SY_Notify:Alert', source, title, text, duration, notifyType)
        return
    end
    
    -- Ha nincs forrás, akkor ez is menjen mindenkinek? 
    -- Ha globális üzenetnek szánod, akkor itt is írd át az 1-et -1-re:
    TriggerClientEvent('SY_Notify:Alert', -1, title, text, duration, notifyType)
end


--- Use admin skin for group

--[[

    ["admin"] = {
        label = "<font color='#CF5151'>Admin</font> ",
        notifylabel = "(Admin) ",
        logo = "alogo.png",
        skin = {

            ["male"] = {
                ['helmet_1']     = 91,
                ['helmet_2']     = 0,
                ['mask_1']       = 0,
                ['mask_2']       = 0,
                ['arms']         = 17,
                ['tshirt_1']     = 15,
                ['tshirt_2']     = 0,
                ['torso_1']      = 178,
                ['torso_2']      = 0,
                ['pants_1']      = 77,
                ['pants_2']      = 0,
                ['shoes_1']      = 55,
                ['shoes_2']      = 0,
            },

            ["female"] = {
                ['helmet_1']     = 91,
                ['helmet_2']     = 0,
                ['mask_1']       = 0,
                ['mask_2']       = 0,
                ['arms']         = 17,
                ['tshirt_1']     = 15,
                ['tshirt_2']     = 0,
                ['torso_1']      = 178,
                ['torso_2']      = 0,
                ['pants_1']      = 77,
                ['pants_2']      = 0,
                ['shoes_1']      = 55,
                ['shoes_2']      = 0,
            }
            
        }
    },

]]--

-- Use admin ped for groups

--[[

    ["admin"] = {
        label = "<font color='#CF5151'>Admin</font> ",
        notifylabel = "(Admin) ",
        logo = "alogo.png",
        ped = `a_f_y_juggalo_01`
    },

]]

Config.Debug = false