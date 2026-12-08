--[[
	MoveList: l'elenco delle mosse disponibili.
	Ogni mossa e' un ModuleScript dentro la cartella "Moves" e viene caricata solo
	quando serve. L'ordine (e quali mosse sono attive) lo decide Config.Moves.
]]

local Config = require(script.Parent.Config)

local MoveList = {}

local folder = script.Parent:WaitForChild("Moves")
local cache = {}
local failed = {}

-- la mossa con quell'Id, oppure nil
function MoveList.get(id)
	if type(id) ~= "string" then
		return nil
	end
	if cache[id] then
		return cache[id]
	end
	if failed[id] then
		return nil
	end
	local module = folder:FindFirstChild(id)
	if not module or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	if not ok or type(result) ~= "table" then
		failed[id] = true
		warn("[EclipseBlade] la mossa '" .. id .. "' non si carica: " .. tostring(result))
		return nil
	end
	cache[id] = result
	return result
end

-- gli Id delle mosse attive, nell'ordine di Config.Moves
function MoveList.ids()
	local out = {}
	local seen = {}
	local wanted = Config.Moves
	if type(wanted) == "table" then
		for i = 1, #wanted do
			local id = wanted[i]
			if type(id) == "string" and not seen[id] and folder:FindFirstChild(id) then
				seen[id] = true
				out[#out + 1] = id
			end
		end
	end
	if #out == 0 then
		-- Config.Moves vuoto o sbagliato: tutte, in ordine alfabetico
		local children = folder:GetChildren()
		for i = 1, #children do
			if children[i]:IsA("ModuleScript") then
				out[#out + 1] = children[i].Name
			end
		end
		table.sort(out)
	end
	return out
end

function MoveList.has(id)
	local ids = MoveList.ids()
	for i = 1, #ids do
		if ids[i] == id then
			return true
		end
	end
	return false
end

return MoveList
