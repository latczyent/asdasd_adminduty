if Config.Commands then
  
    if IsDuplicityVersion() then

        ESX.RegisterCommand('aduty', {'offadmin'}, function(xPlayer, args, showError)
          ASD.SetDutyState(xPlayer.source, true)
        end, false, {help = _U('command_aduty')})

        ESX.RegisterCommand('atag', {'offadmin'}, function(xPlayer, args, showError)
          ASD.SetTagState(xPlayer.source)
        end, false, {help = _U('command_aduty')})

    else

        RegisterCommand("tognames", function()
            ASD.PlayerNames = not ASD.PlayerNames
        end, false)

        RegisterCommand("togtarget", function()
          ASD.TargetEye = not ASD.TargetEye

          ASD.ShowCrosshair(ASD.TargetEye)
      end, false)

    end

end