-- PANCIA CHE BRONTOLA (stella O, aura): il brontolio che fa tremare la terra attorno a te resta. In piu' il
-- "GRRR..." scappa via sottoterra: un'onda di zolle corre dritta fino al nemico. Sotto i suoi piedi la terra
-- fa le bolle come una pentola, "BLUB! BLUB!", e si gonfia una BOLLA ROSA enorme che trema tutta (il cerchio
-- e' l'avviso)... "GRRROOOAAAR!": scoppia e lo sbalza via. E tu, tutto rosso: "...SCUSATE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 160, 175)
	local EARTH = Color3.fromRGB(125, 90, 60)

	local function rumble(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		local dist = (Vector3.new(P.X, 0, P.Z) - Vector3.new(O.X, 0, O.Z)).Magnitude
		local L = 3.4
		local clods = {}
		for i = 1, 4 do
			clods[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.2, 1.6), color = EARTH, mat = "Ground", life = 1 })
		end
		local blubs = {}
		for i = 1, 5 do
			blubs[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cP, mat = "Glass", transp = 1, life = L })
		end
		local dome = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cP, mat = "Glass", transp = 0.35, life = L })
		-- run = dove arriva l'onda (0..1), blub = bolle accese, grow = bolla grande, wob = tremolio
		local st = { run = 0, blub = false, grow = 0, wob = 0 }
		S.loop(function(dt, t)
			if not dome.Parent then
				return false
			end
			for i = 1, 4 do
				if clods[i].Parent then
					local f = math.clamp(st.run - (i - 1) * 0.06, 0, 1)
					clods[i].CFrame = CFrame.new(O:Lerp(P, f) + UP * (0.2 + math.abs(math.sin(t * 18 + i)) * 0.5))
				end
			end
			for i = 1, 5 do
				local f = (t * 1.3 + i / 5) % 1
				local a = i * 1.25
				blubs[i].Transparency = st.blub and (0.3 + 0.6 * f) or 1
				blubs[i].Size = Vector3.new(1, 1, 1) * (0.6 + f)
				blubs[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a) * 2.2, f * 4, math.sin(a) * 2.2))
			end
			local w = math.sin(t * 30) * st.wob
			local r = 0.5 + 7 * st.grow
			dome.Size = Vector3.new(r * (1 + w), r * 0.8 * (1 - w), r * (1 + w))
			dome.CFrame = CFrame.new(P + UP * r * 0.15)
			return u.alive
		end, L)
		S.say(u.model, "GRRR...", cP, 0.8)
		S.anim(math.clamp(dist / 40, 0.3, 0.6), function(a)
			st.run = a * 1.2
		end, function()
			st.blub = true
			S.warn(P, 4, 0.7, c)
			S.show("label", P + UP * 5, { tx = "BLUB! BLUB!", c = cP, size = 0.8 })
		end)
		G.after(1.35, function()
			if not u.alive then
				return
			end
			S.show("glyphs", P + UP * 2, { tx = "o", c = cP, mode = "rise", n = 6 })
			S.hit(u, P, 4, 4 * k, { knock = 4, up = 10, slow = 1.2, fx = item.fx, bag = bag })
			S.warn(P, 5, 1, c)
			S.anim(0.9, function(a)
				st.grow = S.ease.out(a)
				st.wob = 0.04 + 0.1 * a
			end)
		end, "pancia blub")
		G.after(2.4, function()
			st.blub = false
			if not u.alive then
				return
			end
			S.show("label", P + UP * 8, { tx = "GRRROOOAAAR!", c = c, size = 1.5 })
			S.show("ring", P + UP * 0.5, { c = cP, r = 6, n = 3, dur = 0.6 })
			S.fx("quake", { pos = P, r = 7 })
			S.shake(P, 0.6)
			S.hit(u, P, 5, 9 * k, { knock = 38, up = 12, fx = item.fx, bag = bag })
			S.fx("pop", { pos = P + UP * 2, r = 5, c = cP })
			S.remove(dome)
			for i = 1, 5 do
				S.remove(blubs[i])
			end
		end, "pancia roar")
		G.after(2.8, function()
			if u.alive then
				S.say(u.model, "...SCUSATE!", cP, 1)
				S.show("tint", u, { c = Color3.fromRGB(255, 90, 110), dur = 0.9 })
			end
		end, "pancia scusate")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				rumble(ps, item)
			end, "pancia_brontola")
		end,
	}
end
