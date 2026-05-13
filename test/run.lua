--!strict

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local TestEZ = require(ReplicatedStorage.DevPackages.TestEZ)

local excluded: { Instance } = {
	ReplicatedStorage:FindFirstChild("Packages"),
	ReplicatedStorage:FindFirstChild("DevPackages"),
	ServerStorage:FindFirstChild("ServerPackages"),
}

local toTest = {}

for _, service in
	pairs({
		ReplicatedStorage,
		ServerScriptService,
		ServerStorage,
		ReplicatedFirst,
		StarterPlayer,
	} :: { Instance })
do
	for _, serviceChild in pairs(service:GetChildren()) do
		if not table.find(excluded, serviceChild) then
			table.insert(toTest, serviceChild)
		end
	end
end

local results = (TestEZ :: any).TestBootstrap:run(toTest)

if results.failureCount > 0 then
	error(`{results.failureCount} tests failed`)
end
