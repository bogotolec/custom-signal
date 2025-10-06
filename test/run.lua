--!strict

local ServerScriptService = game:GetService("ServerScriptService")

local TestEZ = require(ServerScriptService.DevPackages.TestEZ)

TestEZ.TestBootstrap:run({ ServerScriptService })
