--!strict

local fs = require("@lune/fs")
local serde = require("@lune/serde")

type BranchInfo = {
	experienceId: string,
	placeIds: {
		[string]: string,
	},
}

type PlacesConfig = {
	projectName: string,
	experiences: {
		DEV: BranchInfo,
		TEST: BranchInfo,
		RC: BranchInfo,
		PROD: BranchInfo,
	},
}

local PORT = 34874
local Config: PlacesConfig = serde.decode("json", fs.readFile("PlacesConfig.json"))

local function getServePort(place: string?): number
	if not place or not Config.experiences.DEV.placeIds[place] then
		return PORT
	end

	local orderedPlaces = {}
	for place, _ in pairs(Config.experiences.DEV.placeIds) do
		table.insert(orderedPlaces, place)
	end

	table.sort(orderedPlaces)
	return PORT + (table.find(orderedPlaces, place) or 0)
end

local function generateBranchPrefabsTable(
	pathPrefix: string,
	service: string,
	place: string,
	addCode: boolean,
	addPrefabs: boolean
)
	local result = {}

	if addCode then
		result["$path"] = `{pathPrefix}src/{place}/{service}`
	else
		result["$className"] = "Folder"
	end

	if addPrefabs then
		result["Prefabs"] = {
			["$path"] = `{pathPrefix}resources/{place}/{service}Prefabs.rbxm`,
		}
	end

	return result
end

local function generateServiceTable(
	pathPrefix: string,
	service: string,
	place: string?,
	addCode: boolean,
	addPrefabs: boolean
)
	local result = {
		["$className"] = service,
	}

	if place then
		result["common"] =
			generateBranchPrefabsTable(pathPrefix, service, "common", addCode, addPrefabs)
		result[place] = generateBranchPrefabsTable(pathPrefix, service, place, addCode, addPrefabs)
	else
		for place, _ in pairs(Config.experiences.DEV.placeIds) do
			result[place] =
				generateBranchPrefabsTable(pathPrefix, service, place, addCode, addPrefabs)
		end
	end

	if service == "ReplicatedStorage" then
		result["Packages"] = {
			["$path"] = `{pathPrefix}Packages`,
		}
	elseif service == "ServerStorage" then
		result["ServerPackages"] = {
			["$path"] = `{pathPrefix}ServerPackages`,
		}
	end

	return result
end

local function generateProjectTable(isRelease: boolean, place: string?)
	local pathPrefix = if place then "../" else ""

	local result = {
		name = `{Config.projectName}` .. if place then `-{place}` else "",
		servePort = getServePort(),
		tree = {
			["$className"] = "DataModel",
			ReplicatedStorage = generateServiceTable(
				pathPrefix,
				"ReplicatedStorage",
				place,
				true,
				true
			),
			ReplicatedFirst = generateServiceTable(
				pathPrefix,
				"ReplicatedFirst",
				place,
				true,
				true
			),
			ServerScriptService = generateServiceTable(
				pathPrefix,
				"ServerScriptService",
				place,
				true,
				false
			),
			ServerStorage = generateServiceTable(pathPrefix, "ServerStorage", place, false, true),
			SoundService = generateServiceTable(pathPrefix, "SoundService", place, false, true),
			StarterPlayer = {
				["$className"] = "StarterPlayer",
				StarterPlayerScripts = generateServiceTable(
					pathPrefix,
					"StarterPlayerScripts",
					place,
					true,
					false
				),
				StarterCharacterScripts = generateServiceTable(
					pathPrefix,
					"StarterCharacterScripts",
					place,
					true,
					false
				),
				-- if needed, you can add custom properties here
				-- ["$properties"] = {
				-- 	["CharacterWalkSpeed"] = 16,
				-- 	["CharacterMaxSlopeAngle"] = 45,
				-- 	["CharacterUseJumpPower"] = false,
				-- 	["CharacterJumpHeight"] = 3,
				-- 	["CameraMaxZoomDistance"] = 32,
				-- },
			},
		},
	}

	result.tree.ServerStorage["PlacesConfig"] = {
		["$path"] = `{pathPrefix}PlacesConfig.json`,
	} :: any

	if place then
		result.tree["Workspace"] = { ["$path"] = `{pathPrefix}resources/{place}/Workspace.rbxm` }
		result.tree["Lighting"] = { ["$path"] = `{pathPrefix}resources/{place}/Lighting.rbxm` }
		result.tree["StarterGui"] = { ["$path"] = `{pathPrefix}resources/{place}/StarterGui.rbxm` }
		result.tree["MaterialService"] =
			{ ["$path"] = `{pathPrefix}resources/{place}/MaterialService.rbxm` }
		result.tree["Teams"] = { ["$path"] = `{pathPrefix}resources/{place}/Teams.rbxm` }

		-- if needed, add Players here
	end

	if isRelease then
		result["globIgnorePaths"] = {
			"**.spec.lua",
			"**.spec.luau",
			"**.story.lua",
			"**.story.luau",
			"**.storybook.lua",
			"**.storybook.luau",
		}
	else
		result.tree.ReplicatedStorage["DevPackages"] = {
			["$path"] = `{pathPrefix}DevPackages`,
		} :: any -- sorry :()
	end

	result.tree["HttpService"] = {
		["$className"] = "HttpService",
		["$properties"] = {
			["HttpEnabled"] = true,
		},
	}

	result.tree["TextChatService"] = {
		["$className"] = "TextChatService",
		["$properties"] = {
			["ChatVersion"] = "TextChatService",
		},
	}

	result.tree["VoiceChatService"] = {
		["$className"] = "VoiceChatService",
		["$properties"] = {
			["EnableDefaultVoice"] = true,
			["UseAudioApi"] = "Enabled",
		},
	}

	return result
end

local function generateProjectFiles()
	for place, _ in pairs(Config.experiences.TEST.placeIds) do
		fs.writeFile(
			`build/{place}.project.json`,
			serde.encode("json", generateProjectTable(false, place), true)
		)
		fs.writeFile(
			`build/{place}-release.project.json`,
			serde.encode("json", generateProjectTable(true, place), true)
		)
	end

	fs.writeFile(`default.project.json`, serde.encode("json", generateProjectTable(false), true))
end

local function validatePath(path: string)
	if not fs.isDir(path) then
		fs.writeDir(path)
	end
end

local function isContainingFile(path: string): boolean
	for _, newPath in pairs(fs.readDir(path)) do
		if fs.isFile(`{path}/{newPath}`) or isContainingFile(`{path}/{newPath}`) then
			return true
		end
	end

	return false
end

local function gitignore(path: string)
	if not isContainingFile(path) then
		fs.writeFile(`{path}/.gitignore`, "")
	end
end

local function validateSrcFolder()
	validatePath("src/")

	local services = {
		"ReplicatedStorage",
		"ReplicatedFirst",
		"ServerScriptService",
		"StarterPlayerScripts",
		"StarterCharacterScripts",
	}

	for place, _ in pairs(Config.experiences.DEV.placeIds) do
		validatePath(`src/{place}`)
		for _, service in pairs(services) do
			validatePath(`src/{place}/{service}`)
			gitignore(`src/{place}/{service}`)
		end
	end
end

local function main()
	validateSrcFolder()
	generateProjectFiles()
end
main()
