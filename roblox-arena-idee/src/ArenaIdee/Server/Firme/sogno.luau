-- SOGNO (stella G, potere): salti lunghi e scendi piano come sempre. In piu' sotto il nemico piu' vicino si
-- gonfia una nuvoletta lilla morbida come un letto (il cerchio e' l'avviso): "Zzz..." e lui ci sprofonda e
-- viene sollevato piano in aria tra le stelline, come in un bel sogno. Poi arriva il sogno di CADERE:
-- "OH NO..." la nuvola si sfalda di colpo, lui precipita con un sobbalzo e si sveglia: "SVEGLIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(200, 170, 255)
	local PINK = Color3.fromRGB(255, 200, 230)

	local function dream(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or LILAC)
		local c2 = item.colors[2] or PINK
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			S.warn(P, R, 0.8, c)
			S.say(u.model, "SOGNI D'ORO...", c, 0.8)
			local puffs, lift = {}, 0.4
			for i = 1, 6 do
				local ang = i / 6 * math.pi * 2
				puffs[i] = { off = Vector3.new(math.cos(ang) * R * 0.55, 0, math.sin(ang) * R * 0.55), part = S.part({ shape = "Ball", size = Vector3.new(2.6, 1.6, 2.6), color = (i % 2 == 0) and c2 or c, transp = 0.2, life = 2.6 }) }
			end
			local caught = {}
			S.loop(function(dt, t)
				if t > 2.3 or not puffs[1].part.Parent then
					return false
				end
				local s = math.min(1, t / 0.5)
				for i = 1, #puffs do
					local p = puffs[i]
					if p.part.Parent then
						p.part.CFrame = CFrame.new(P + p.off * s + UP * (lift + math.sin(t * 4 + i) * 0.2))
					end
				end
				return true
			end, 2.5)
			G.after(0.8, function()
				if not u.alive then
					return
				end
				local n, list = S.hit(u, P, R, 3 * k, { knock = 0, up = 18, fx = item.fx, bag = bag })
				S.show("glyphs", P + UP * 4, { tx = "Zzz", c = c, n = 6 })
				for i = 1, #list do
					local o = list[i].u
					caught[#caught + 1] = o
					S.status(o, "lift", 1.1, 1, u)
				end
				S.anim(0.9, function(a)
					lift = 0.4 + 4 * S.ease.out(a)
				end)
			end, "sogno solleva")
			G.after(1.45, function()
				if not u.alive then
					return
				end
				S.warn(P, R, 0.6, c2)
				S.say(P + UP * 7, "OH NO...", c2, 0.6)
			end, "sogno avviso")
			G.after(2.05, function()
				for i = 1, #puffs do
					S.fx("poof", { pos = puffs[i].part.Position, r = 1.5, c = c })
					S.remove(puffs[i].part)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SVEGLIA!", c = Color3.fromRGB(255, 240, 120), size = 1.3 })
				S.fx("thud", { pos = P, r = 3 })
				for i = 1, #caught do
					local o = caught[i]
					if o.alive then
						G.knock(o, UP * -60)
						S.hitOne(u, o, 9 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = bag })
					end
				end
			end, "sogno caduta")
		end, "sogno")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			dream(ps, item)
		end,
	}
end
