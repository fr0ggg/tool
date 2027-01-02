-- TEMPESTA DI SABBIA (stella G, aura): la sabbia che acceca e rallenta resta. In piu' il vento ulula
-- "UUUUH..." e dal deserto arrivano rotolando tre CESPUGLI SECCHI, uno dopo l'altro e da tre lati: prima
-- per terra si accende la loro corsia color ocra, poi il cespuglio la percorre saltellando e travolge chi
-- c'e' sopra. Alla fine si incastrano tutti e tre sul nemico e il vento li fa girare in un mulinello.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 190, 120)
	local OCHRE = Color3.fromRGB(200, 140, 50)
	local BRUSH = Color3.fromRGB(150, 110, 60)

	local function storm(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or SAND
		local c2 = G.fxColor(item.fx, item.colors[2] or OCHRE)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		S.say(u.model, "UUUUH...", c1, 0.8)
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			local base = G.flatDir(G.pos(u), P)
			local L = 26
			local weeds = {}
			for i = 1, 3 do
				local ang = (i - 2) * 0.9
				local d = Vector3.new(base.X * math.cos(ang) - base.Z * math.sin(ang), 0, base.X * math.sin(ang) + base.Z * math.cos(ang))
				local a = P - d * (L / 2)
				local t0 = (i - 1) * 0.45
				G.after(t0, function()
					if not u.alive then
						return
					end
					local mid = (a + P) / 2 + UP * 0.1
					local lane = S.part({ size = Vector3.new(2.6 * sz, 0.08, L / 2 + 2), cf = CFrame.lookAt(mid, mid + d), color = c2, neon = true, transp = 0.5, life = 1.3 })
					G.after(0.6, function()
						S.fade(lane, 0.3)
					end, "sabbia")
				end, "sabbia")
				G.after(t0 + 0.6, function()
					if not u.alive then
						return
					end
					local r = 2.2 * sz
					local weed = S.part({ shape = "Ball", size = Vector3.new(r, r, r), color = BRUSH, mat = "Grass", transp = 0.25, life = 2.6, pos = a })
					weeds[i] = weed
					local seen = {}
					local last = a + UP * r / 2
					S.anim(0.5, function(f)
						if not weed.Parent then
							return
						end
						local p = a:Lerp(P, f) + UP * (r / 2 + math.abs(math.sin(f * 9)) * 1.2)
						weed.CFrame = CFrame.new(p) * CFrame.Angles(f * 12, 0, f * 5)
						S.sweep(u, last, p, r / 2 + 0.6, 4 * k, { knock = 25, slow = 1, fx = item.fx, bag = bag }, seen)
						last = p
						if math.floor(f * 6) % 2 == 0 then
							S.fx("drop", { c = c1, pos = S.ground(p) })
						end
					end, function()
						S.show("label", P + UP * (4 + i), { tx = "TUMP!", c = BRUSH, size = 0.7 })
					end)
				end, "sabbia")
			end
			-- i tre cespugli girano sul nemico, poi il mulinello li scaglia via
			local tSpin = 2 * 0.45 + 1.1
			G.after(tSpin, function()
				S.warn(P, 4 * sz, 0.6, c2)
				S.fx("vortex", { c = c1, pos = P, r = 4 * sz, time = 0.9 })
				S.anim(0.6, function(f)
					for i = 1, 3 do
						local w = weeds[i]
						if w and w.Parent then
							local an = f * 12 + i * 2.1
							w.CFrame = CFrame.new(P + Vector3.new(math.cos(an), 0, math.sin(an)) * 2.2 * sz + UP * (1 + f * 3))
						end
					end
				end)
			end, "sabbia")
			G.after(tSpin + 0.6, function()
				for i = 1, 3 do
					local w = weeds[i]
					if w and w.Parent then
						local out = Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1))
						S.fly(w, w.Position, w.Position + out * 14 + UP * 3, 0.5, 4)
						S.remove(w, 0.55)
					end
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "MULINELLO!", c = c1, size = 1.2 })
				S.show("smoke", P + UP * 2, { c = c1, n = 8 })
				S.hit(u, P, 4 * sz, 7 * k, { knock = 30, up = 35, slow = 1.5, fx = item.fx, bag = bag })
			end, "sabbia")
		end, "sabbia")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			storm(ps, item)
		end,
	}
end
