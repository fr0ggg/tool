-- SPIGA (stella I, shoot): i chicchi a ventaglio partono come sempre. Al primo colpo e poi ogni quattro,
-- attorno al nemico spunta un cerchio di otto spighe verdi che crescono a vista d'occhio e diventano
-- d'oro ("MATURO!": e' l'avviso). Poi si piegano tutte verso il centro e un nastro di paglia le stringe:
-- chi c'e' dentro resta legato nel COVONE! Un attimo dopo le spighe scattano indietro sparando chicchi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(110, 170, 60)
	local GOLD = Color3.fromRGB(235, 190, 60)
	local STRAW = Color3.fromRGB(205, 165, 85)
	local N = 8

	local function sheaf(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local gold = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, gold)
		local P = S.ground(G.pos(e))
		local R = 4.5
		local st = { h = 0.3, lean = 0, col = GREEN }
		local stalks = {}
		for i = 1, N do
			local ang = i * math.pi * 2 / N
			stalks[i] = {
				off = Vector3.new(math.cos(ang), 0, math.sin(ang)),
				stem = S.part({ size = Vector3.new(0.3, 0.3, 1), color = GREEN, mat = "Grass", life = 3.2 }),
				ear = S.part({ size = Vector3.new(0.8, 0.8, 1.8), color = GREEN, mat = "Fabric", life = 3.2 }),
			}
		end
		-- un solo ciclo mette a posto tutte le spighe (altezza, piega, colore)
		S.loop(function(dt, t)
			if t > 3.1 then
				return false
			end
			for i = 1, N do
				local s = stalks[i]
				if s.stem.Parent then
					local base = P + s.off * R
					local up = UP * math.cos(st.lean) - s.off * math.sin(st.lean)
					local top = base + up * st.h
					s.stem.Size = Vector3.new(0.3, 0.3, st.h)
					s.stem.CFrame = CFrame.lookAt((base + top) / 2, top)
					s.ear.CFrame = CFrame.lookAt(top + up * 0.9, top + up * 2) * CFrame.Angles(0, 0, t * 2)
					s.ear.Color = st.col
				end
			end
			return true
		end, 3.2)
		S.say(u.model, "CRESCI!", gold, 0.7)
		S.warn(P, R, 1.25, c)
		S.anim(0.9, function(a)
			st.h = 0.3 + 5.7 * S.ease.back(a)
			st.col = GREEN:Lerp(gold, a)
		end)
		S.seq({
			{ 0.6, function()
				S.show("label", P + UP * 8, { tx = "MATURO!", c = gold, size = 0.9 })
			end },
			-- le spighe si chiudono: il covone
			{ 1.0, function()
				S.anim(0.25, function(a)
					st.lean = math.rad(52) * S.ease.out(a)
				end, function()
					if not u.alive then
						return
					end
					S.part({ shape = "Cylinder", size = Vector3.new(0.9, 3.4, 3.4), color = STRAW, mat = "Fabric", life = 1.3,
						cf = CFrame.new(P + UP * 3.2) * CFrame.Angles(0, 0, math.pi / 2) })
					S.show("label", P + UP * 8, { tx = "COVONE!", c = STRAW, size = 1.2 })
					S.hit(u, P, R, 6 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = w })
				end)
			end },
			-- avviso dello scatto
			{ 1.9, function()
				if u.alive then
					S.warn(P, R + 2, 0.6, c)
					S.say(P + UP * 6, "CRIC... CRIC...", STRAW, 0.6)
				end
			end },
			-- le spighe scattano indietro e sparano i chicchi
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.lean = math.rad(52) - math.rad(80) * a
				end)
				S.show("props", P + UP * 4, { mode = "ball", c = gold, n = 12, size = 0.4 })
				S.fx("pulse", { c = gold, pos = P, r = R + 2 })
				S.hit(u, P, R + 2, 5 * k, { knock = 40, up = 14, fx = item.fx, bag = w })
				for i = 1, N do
					S.fade(stalks[i].stem, 0.5)
					S.fade(stalks[i].ear, 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			sheaf(ps, item, w)
		end,
	}
end
