--#selene: allow(incorrect_standard_library_use)
------------------------------------------------------------------------------------
--How to use:
--
--1)lune run lune/utils/downloadResources
--
--  will prompt to select place
--
--2)lune run lune/utils/downloadResources <place>
--
--  takes <place> argument
--
--  example: lune run lune/utils/downloadResources main
--
--3)lune run lune/utils/downloadResources <place> <path to the output folder>
--
--  takes <place> and <path to the output folder> arguments, default path is "resources"
--  if argument <place> is invalid, will prompt to select place
--
--  example: lune run lune/utils/downloadResources wrongPlace otherFolder/resources
--
------------------------------------------------------------------------------------
local utils = require("./utils")

local function init()
	local placeId, placeName, path = utils.checkArgs()

	utils.downloadResources(placeId, placeName, path)
end

init()
