-- BONACCIA (stella K, aura): la calma piatta che addormenta chi ti sta vicino resta. In piu' sotto il nemico
-- il pavimento diventa un MARE LISCIO come uno specchio, con una barchetta di carta che gira piano con la
-- vela floscia: "...NEANCHE UN ALITO". Tutto si ferma (il cerchio e' l'avviso), dal cielo scende UNA goccia
-- gigante: "PLIC!", e dal punto partono tre onde rotonde che travolgono chi sta sull'acqua.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(150, 215, 240)
	local PAPER = Color3.fromRGB(250, 250, 245)
	local DROP = Color3.fromRGB(90, 170, 255)

	local function calm(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SEA
		local c = G.fxColor(item.fx, DROP)
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
		local R = 7
		local L = 3.4
		local sea = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.2, 0.2), color = cS, mat = "Glass", transp = 0.25, life = L, cf = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
		local hull = S.part({ size = Vector3.new(0.9, 0.5, 2), color = PAPER, mat = "Fabric", life = L })
		local mast = S.part({ size = Vector3.new(0.12, 2, 0.12), color = PAPER, life = L })
		local sail = S.part({ shape = "Wedge", size = Vector3.new(0.1, 1.6, 1.1), color = PAPER, mat = "Fabric", life = L })
		local drop = S.part({ shape = "Ball", size = Vector3.new(1.8, 2.6, 1.8), color = c, mat = "Glass", transp = 1, life = L })
		-- st.D = dove cade la goccia: segue il nemico finche' non si accende il cerchio
		local st = { g = 0, ang = 0, sag = 0, dropY = 26, D = P }
		S.loop(function(dt, t)
			if not sea.Parent then
				return false
			end
			sea.Size = Vector3.new(0.2, 2 * R * st.g, 2 * R * st.g)
			st.ang = st.ang + 0.6 * (dt or 0.03)
			local bp = P + Vector3.new(math.cos(st.ang) * 3.5, 0.5 + math.sin(t * 2) * 0.08, math.sin(st.ang) * 3.5)
			local fwd = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
			local base = CFrame.lookAt(bp, bp + fwd)
			hull.CFrame = base
			mast.CFrame = base * CFrame.new(0, 1.2, 0)
			sail.CFrame = base * CFrame.new(0, 1.3 - st.sag * 0.5, 0.5) * CFrame.Angles(st.sag * 1.2, 0, 0)
			if not st.lock and e and e.alive then
				st.D = S.ground(G.pos(e))
			end
			drop.CFrame = CFrame.new(st.D + UP * st.dropY)
			return true
		end, L)
		S.anim(0.4, function(a)
			st.g = S.ease.out(a)
		end)
		S.anim(1.2, function(a)
			st.sag = a
		end)
		S.say(hull, "...NEANCHE UN ALITO", cS, 1.2)
		S.show("glyphs", P + UP * 3, { tx = "zZ", c = cS, n = 6 })
		local seen = {}
		local function wave(r, dmg, opts)
			local _, list = S.hit(u, st.D, r, dmg, opts)
			for i = 1, #(list or {}) do
				seen[list[i].u] = true
			end
		end
		S.seq({
			{ 0.5, function()
				if u.alive then
					S.hit(u, P, R, 1.5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				end
			end },
			{ 0.75, function()
				st.lock = true
				S.warn(st.D, 3.2, 0.6, c)
				S.warn(st.D, R, 1.25, cS)
			end },
			{ 0.8, function()
				drop.Transparency = 0.2
				S.anim(0.5, function(a)
					st.dropY = 26 - 25 * a * a
				end)
			end },
			{ 1.3, function()
				drop.Transparency = 1
				if not u.alive then
					return
				end
				S.show("label", st.D + UP * 5, { tx = "PLIC!", c = c, size = 1.4 })
				S.fx("geyser", { c = c, pos = st.D, r = 2 })
				S.show("ring", st.D + UP * 0.4, { c = c, r = 3, dur = 0.4 })
				wave(3.2, 8 * k, { knock = 10, up = 8, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 1.6, function()
				if u.alive then
					S.show("ring", st.D + UP * 0.4, { c = cS, r = 5, dur = 0.4 })
					wave(5, 4 * k, { knock = 18, skip = seen, fx = item.fx, bag = bag })
				end
			end },
			{ 1.9, function()
				if u.alive then
					S.show("ring", st.D + UP * 0.4, { c = cS, r = 7, dur = 0.4 })
					wave(R, 3 * k, { knock = 24, skip = seen, fx = item.fx, bag = bag })
				end
			end },
			{ 2.5, function()
				S.say(P + UP * 3, "...TORNA LA CALMA.", cS, 0.8)
				S.fade(sea, 0.6)
				S.fade(hull, 0.6)
				S.fade(mast, 0.6)
				S.fade(sail, 0.6)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			calm(ps, item)
		end,
	}
end
