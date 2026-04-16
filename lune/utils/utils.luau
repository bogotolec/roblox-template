--#selene: allow(incorrect_standard_library_use)

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local remodel = require("../libs/remodel")
local serde = require("@lune/serde")

local placesConfig = serde.decode("json", fs.readFile("PlacesConfig.json"))

local module = {}

function module.checkArgs()
	local placeName = process.args[1]
	local path = process.args[2] or "resources"

	if not placesConfig.experiences.DEV.placeIds[placeName] then
		error(`placeName is not valid`)
	end

	local placeId = placesConfig.experiences.DEV.placeIds[placeName] :: number

	if not placeId or typeof(placeId) ~= typeof(0) then
		error(`placeId for {placeName} is not valid`)
	end

	return placeId, placeName, path
end

local function savePrefabs(game, service: string, placeName: string, path: string)
	local folder = game[service]:FindFirstChild("Prefabs") or roblox.Instance.new("Folder")
	folder.Name = "Prefabs"

	fs.writeFile(`{path}/{placeName}/{service}Prefabs.rbxm`, roblox.serializeModel({ folder }))
end

function module.downloadResources(placeId: number, placeName: string, path: string)
	local game = remodel.readPlaceAsset(placeId) :: any -- sorry

	if not path then
		path = "resources"
	end

	if not fs.isDir(path) then
		fs.writeDir(path)
	end

	if not fs.isDir(`{path}/{placeName}`) then
		fs.writeDir(`{path}/{placeName}`)
	end

	if placeName == "common" then
		savePrefabs(game, "ReplicatedStorage", placeName, path)
		savePrefabs(game, "ReplicatedFirst", placeName, path)
		savePrefabs(game, "ServerStorage", placeName, path)
	else
		fs.writeFile(`{path}/{placeName}/Workspace.rbxm`, roblox.serializeModel({ game.Workspace }))
		fs.writeFile(`{path}/{placeName}/Lighting.rbxm`, roblox.serializeModel({ game.Lighting }))
		fs.writeFile(
			`{path}/{placeName}/MaterialService.rbxm`,
			roblox.serializeModel({ game.MaterialService })
		)
		fs.writeFile(
			`{path}/{placeName}/StarterGui.rbxm`,
			roblox.serializeModel({ game.StarterGui })
		)
		fs.writeFile(`{path}/{placeName}/Teams.rbxm`, roblox.serializeModel({ game.Teams }))

		savePrefabs(game, "ReplicatedStorage", placeName, path)
		savePrefabs(game, "ReplicatedFirst", placeName, path)
		savePrefabs(game, "ServerStorage", placeName, path)
	end

	local soundsFolder = roblox.Instance.new("Folder")
	for _, d in pairs(game.SoundService:GetChildren()) do
		d.Parent = soundsFolder
	end

	fs.writeFile(
		`{path}/{placeName}/SoundServicePrefabs.rbxm`,
		roblox.serializeModel({ soundsFolder })
	)
end

function module.createBuild(projectName: string, placeName: string)
	if placeName == "common" then
		print("OK")
		return
	end

	local result = process.exec("rojo", {
		`build`,
		`-o`,
		`{projectName}-{placeName}.rbxl`,
		`build/{placeName}.project.json`,
	})

	if result.ok then
		print("OK", result.stdout)
	else
		print("FAIL", result.stderr)
		process.exit(result.code)
	end
end

return module
