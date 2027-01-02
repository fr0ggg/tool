--[[
	COSTO di un'idea in Ispirazione: lo stesso calcolo sul server (che decide) e sul client
	(anteprima sul bottone CREATE mentre scrivi).
	  Costo.tier(entry, mods, Elenco) -> 1/2/3
	  Costo.compute(r, repeats, Config, Elenco) -> costo, livello   (r = risultato del Parser)
]]

local Costo = {}

local function family(entry, Elenco)
	local m = type(entry.m) == "string" and entry.m or ""
	local recipe = string.match(m, "^([%w_]+)") or m
	local e = Elenco and Elenco[recipe]
	return e and e[1] or "Oggetti"
end

function Costo.tier(entry, mods, Elenco)
	local cd = entry.cd or 1
	local t = 1
	if cd >= 6 then
		t = 2
	end
	if cd >= 12 then
		t = 3
	end
	if family(entry, Elenco) == "Grandi" and t < 2 then
		t = 2
	end
	local size = entry.s or 1
	for i = 1, #(mods or {}) do
		size = size * (mods[i].size or 1)
	end
	if size >= 2 and t < 3 then
		t = t + 1
	end
	return t
end

function Costo.compute(r, repeats, Config, Elenco)
	if r.ult and not r.template then
		return Config.InspirationMax, 3
	end
	local t = Costo.tier(r.entry, r.mods, Elenco)
	local c = Config.CostByTier[t] + #(r.mods or {}) * Config.CostPerMod
	if (r.count or 0) > 0 then
		c = c * Config.CostQuantity
	end
	c = c * (1 + Config.RepeatPenalty * (repeats or 0))
	return math.floor(math.min(c, Config.InspirationMax) + 0.5), t
end

return Costo
