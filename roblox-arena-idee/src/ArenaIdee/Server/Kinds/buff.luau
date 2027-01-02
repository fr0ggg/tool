-- BUFF: potenzia chi lo usa (e con x.team anche gli alleati vicini).
return function(G)
	local K = {}

	local BAD = { "burn", "poison", "freeze", "stun", "slow", "sticky", "confuse", "charm", "blind", "shrink", "glue", "grab", "sleep" }

	local function scaleChar(u, f, time)
		if not u.player then
			return
		end
		local char = u.model
		local base = char:GetAttribute("BaseScale") or 1
		pcall(function()
			char:ScaleTo(base * f)
		end)
		G.after(time, function()
			if char.Parent then
				pcall(function()
					char:ScaleTo(base)
				end)
			end
		end, "scala")
	end

	local function apply(u, stat, amt, time, item)
		if stat == "heal" then
			G.heal(u, amt > 1 and amt or 40, u)
		elseif stat == "speed" or stat == "jump" or stat == "power" then
			G.buff(u, stat, amt > 1 and amt or 1.5, time)
		elseif stat == "armor" then
			local frac = amt >= 1 and (1 - 1 / math.max(1.01, amt)) or amt
			if amt == 1 then
				frac = 0.4
			end
			G.buff(u, "armor", frac, time)
		elseif stat == "regen" then
			G.buff(u, "regen", amt > 1 and amt or 8, time)
		elseif stat == "invis" then
			G.buff(u, "invis", 1, time)
		elseif stat == "fly" then
			G.buff(u, "fly", 1, time)
		elseif stat == "gravity" then
			G.buff(u, "gravity", 1, time)
			G.buff(u, "jump", 1.6, time)
		elseif stat == "giant" then
			scaleChar(u, math.max(1.5, amt > 1 and amt or 2), time)
			G.buff(u, "power", 1.5, time)
			G.buff(u, "armor", 0.3, time)
		elseif stat == "tiny" then
			scaleChar(u, 0.5, time)
			G.buff(u, "speed", 1.4, time)
		elseif stat == "cleanse" then
			for i = 1, #BAD do
				if u.status[BAD[i]] then
					G.clearStatus(u, BAD[i])
				end
			end
			u.immune = {}
			for i = 1, #BAD do
				u.immune[BAD[i]] = true
			end
			G.after(time, function()
				u.immune = nil
			end, "immune")
		elseif stat == "reflect" then
			G.buff(u, "reflect", amt > 1 and 1 or (amt == 1 and 0.5 or amt), time)
		elseif stat == "lifesteal" then
			G.buff(u, "lifesteal", amt == 1 and 0.3 or math.min(1, amt), time)
		end
	end

	function K.use(u, item, aim, ps)
		local p = item.p
		local stat = p.stat or "heal"
		local amt = p.amt or 1
		local time = (p.time or 8)
		local who = { u }
		if p.team then
			local list = G.allies(u.team, G.pos(u), 22)
			for i = 1, #list do
				if list[i].u ~= u and not list[i].u.isBuild then
					who[#who + 1] = list[i].u
				end
			end
		end
		for i = 1, #who do
			apply(who[i], stat, amt * (item.count > 1 and (1 + 0.25 * (item.count - 1)) or 1), time, item)
			if p.extra and p.extra ~= "none" then
				apply(who[i], p.extra, p.extra == "heal" and 20 or 1.25, time, item)
			end
			if item.fx.fire or item.fx.ice or item.fx.shock then
				-- un potenziamento "elementale" da' anche un'aura leggera
				G.zone({ owner = who[i], follow = who[i], pos = G.pos(who[i]), r = 7, time = time, every = 0.6, dmg = 4, fx = item.fx })
			end
		end
		G.fx("buff", { model = u.model, stat = stat, time = time, c = item.colors[1] })
	end

	return K
end
