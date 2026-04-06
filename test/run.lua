--!strict

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local TestEZ = require(ReplicatedStorage.DevPackages.TestEZ)

local results = (TestEZ :: any).TestBootstrap:run({
	ReplicatedStorage,
	ServerScriptService,
	ServerStorage,
	ReplicatedFirst,
	StarterPlayer,
} :: { Instance })

if results.failureCount > 0 then
	error(`{results.failureCount} tests failed`)
end
