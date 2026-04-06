--#selene: allow(incorrect_standard_library_use)
------------------------------------------------------------------------------------
--How to use:
--
--1)lune run lune/utils/buildFromDev
--
--  will prompt to select place
--
--2)lune run lune/utils/buildFromDev <place>
--
--  takes <place> argument
--
--  example: lune run lune/utils/buildFromDev main
--
------------------------------------------------------------------------------------
local utils = require("./utils")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local placesConfig = serde.decode("json", fs.readFile("PlacesConfig.json"))

local function init()
	local placeId, placeName, path = utils.checkArgs()

	utils.downloadResources(placeId, placeName, path)
	utils.createBuild(placesConfig.projectName, placeName)
end

init()
