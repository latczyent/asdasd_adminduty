-- ________   ______   ______         ________   ______   ______     
--/_______/\ /_____/\ /_____/\       /_______/\ /_____/\ /_____/\    
-- \::: _  \ \\::::_\/_\:::_ \ \      \::: _  \ \\::::_\/_\:::_ \ \   
--  \::(_)  \ \\:\/___/\\:\ \ \ \   ___\::(_)  \ \\:\/___/\\:\ \ \ \  
--   \:: __  \ \\_::._\:\\:\ \ \ \ /__/\\:: __  \ \\_::._\:\\:\ \ \ \ 
--    \:.\ \  \ \ /____\:\\:\/.:| |\::\ \\:.\ \  \ \ /____\:\\:\/.:| |
--     \__\/\__\/ \_____\/ \____/_/ \:_\/ \__\/\__\/ \_____\/ \____/_/


noclip = false
noclipsettings = {}

function Noclip()
	CreateThread(SettingsLoop)

	local myped = PlayerPedId()

	FreezeEntityPosition(myped, true)

	while noclip do
		if ASD.AdminDuty then
			if IsControlJustPressed(0, 87) then
			
				while not IsControlJustReleased(0, 87) do
					local x,y,z,h = RayCastGamePlayCamera(1000.0)

					local newcoords = ((GetEntityCoords(myped)-vector3(0,0,1.0))+vector3(x,y,z)*noclipsettings["speed"])

					SetEntityCoords(myped, newcoords)
					SetEntityHeading(myped, h-180)

					Wait(0)
				end

			end

			if IsControlJustPressed(0, 8) then
			
				while not IsControlJustReleased(0, 8) do
					local x,y,z,h = RayCastGamePlayCamera(1000.0)

					local newcoords = ((GetEntityCoords(myped)-vector3(0,0,1.0))-vector3(x,y,z)*noclipsettings["speed"])

					SetEntityCoords(myped, newcoords)
					SetEntityHeading(myped, h)

					Wait(0)
				end

			end
		else
			FreezeEntityPosition(myped, false)
			Wait(1000)
		end

		Wait(0)
	end

	noclipsettings = {}
	FreezeEntityPosition(myped, false)
end

function SettingsLoop()
	noclipsettings["speed"] = 1

	while noclip do
		if ASD.AdminDuty then

			HelpText(_U('noclip_instructions', noclipsettings["speed"]), false)

			if IsControlJustPressed(0, 21) then
				if noclipsettings["speed"] < 100 then
					noclipsettings["speed"] = noclipsettings["speed"] + 4	
				end

			elseif IsControlJustPressed(0, 55) then
				if noclipsettings["speed"] > 1 then
					noclipsettings["speed"] = noclipsettings["speed"] - 4
				end

			elseif IsControlJustPressed(0, 19) then
				noclipsettings["speed"] = 1

			elseif IsControlJustPressed(0, 137) then
				local mycoords = GetEntityCoords(PlayerPedId())
				local detectg, zcoord, offsets = GetGroundZCoordWithOffsets(mycoords.x, mycoords.y, mycoords.z)
				SetEntityCoords(PlayerPedId(), mycoords.x, mycoords.y, zcoord)

			end

			DisableControlAction(2, 36, true)

		else
			Wait(1000)
		end
	  Wait(0)
	end
end

 function HelpText(text, sound)
	AddTextEntry(GetCurrentResourceName(), text)
	BeginTextCommandDisplayHelp(GetCurrentResourceName())
	EndTextCommandDisplayHelp(0, 0, (sound == true), -1)
end

function RotationToDirection(rotation)
	local adjustedRotation = 
	{ 
		x = (math.pi / 180) * rotation.x, 
		y = (math.pi / 180) * rotation.y, 
		z = (math.pi / 180) * rotation.z 
	}
	local direction = 
	{
		x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)), 
		y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)), 
		z = math.sin(adjustedRotation.x)
	}
	return direction
end

function RayCastGamePlayCamera(distance)
	local cameraRotation = GetGameplayCamRot()
	local direction = RotationToDirection(cameraRotation)

	return direction.x, direction.y, direction.z, cameraRotation.z
end