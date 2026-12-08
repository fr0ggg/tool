-- Accesso unico ai moduli condivisi (ReplicatedStorage.EclipseBlade)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local root = ReplicatedStorage:WaitForChild("EclipseBlade")
local shared = root:WaitForChild("Shared")

local Shared = {}

Shared.Root = root
Shared.Config = require(shared:WaitForChild("Config"))
Shared.Timeline = require(shared:WaitForChild("Timeline"))
Shared.Choreography = require(shared:WaitForChild("Choreography"))
Shared.ImpactFrameData = require(shared:WaitForChild("ImpactFrameData"))

return Shared
