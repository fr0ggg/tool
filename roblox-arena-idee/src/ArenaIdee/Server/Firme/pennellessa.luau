-- PENNELLESSA (stella Q, melee): le pennellate larghe che rallentano restano. Al primo colpo e poi ogni
-- quinto sopra il nemico scende una pennellessa gigante che fa la PASSATA INCROCIATA dell'imbianchino:
-- prima una mano di traverso lungo la corsia accesa, "SCIAAAC!", poi una mano per lungo, "SCIOOOC!".
-- Dove le due strisce si incrociano la vernice fa un nodo e schizza in alto: "MANO INCROCIATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local TIN = Color3.fromRGB(190, 195, 200)
	local L = 3
	local SPAN = 8

	local function cross(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.crossT = G.now() + L
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local c = G.fxColor(item.fx, Color3.fromRGB(110, 180, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local bristle = S.part({ size = Vector3.new(4.5, 1.6, 0.9), color = item.colors[2] or Color3.new(1, 1, 1), mat = "Fabric", life = L })
		local ferrule = S.part({ size = Vector3.new(4.7, 0.7, 1.05), color = TIN, mat = "Metal", life = L })
		local handle = S.part({ size = Vector3.new(1, 3.6, 0.7), color = cW, mat = "Wood", life = L })
		-- strisce: corsia d'avviso e vernice stesa, una per passata
		local lanes, trails = {}, {}
		for i = 1, 2 do
			local ax = (i == 1) and side or d
			lanes[i] = S.part({ size = Vector3.new(4.6, 0.12, SPAN * 2), color = c, neon = true, transp = 1, cf = S.face(P + UP * 0.06, ax), life = L })
			trails[i] = S.part({ size = Vector3.new(4.4, 0.16, 0.1), color = c, mat = "Glass", transp = 1, life = L })
		end
		local st = { pos = P - side * SPAN + UP * 12, ax = side, tilt = 0.2 }
		S.loop(function()
			if not bristle.Parent then
				return false
			end
			local root = CFrame.lookAt(st.pos, st.pos + st.ax) * CFrame.Angles(st.tilt, 0, 0)
			bristle.CFrame = root * CFrame.new(0, 0.8, 0)
			ferrule.CFrame = root * CFrame.new(0, 1.9, 0)
			handle.CFrame = root * CFrame.new(0, 4, 0)
			return u.alive
		end, L)
		local function stroke(i, ax, word)
			local a0 = P - ax * SPAN
			local seen = {}
			local prev = a0
			st.ax = ax
			trails[i].Transparency = 0.15
			S.say(P + UP * 7, word, c, 0.5)
			S.anim(0.45, function(a)
				st.pos = a0 + ax * (SPAN * 2 * S.ease.inOut(a))
				st.tilt = 0.45 + math.sin(a * 20) * 0.08
				local len = math.max(0.1, SPAN * 2 * S.ease.inOut(a))
				trails[i].Size = Vector3.new(4.4, 0.16, len)
				trails[i].CFrame = S.face(a0 + ax * (len / 2) + UP * (0.1 + i * 0.03), ax)
				if u.alive then
					S.sweep(u, prev, st.pos, 2.3, 4 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = bag }, seen)
				end
				prev = st.pos
			end, function()
				lanes[i].Transparency = 1
			end)
		end
		-- 1: scende sul bordo e la prima corsia si accende
		S.say(P + UP * 9, "PASSATA INCROCIATA!", cW, 0.7)
		S.anim(0.3, function(a)
			st.pos = P - side * SPAN + UP * (12 * (1 - S.ease.out(a)))
		end)
		lanes[1].Transparency = 0.55
		S.seq({
			{ 0.7, function()
				stroke(1, side, "SCIAAAC!")
			end },
			{ 1.0, function()
				lanes[2].Transparency = 0.55
				S.warn(P, 4, 1.15, c)
			end },
			{ 1.2, function()
				local from = st.pos
				S.anim(0.35, function(a)
					st.pos = from:Lerp(P - d * SPAN, a) + UP * (math.sin(a * math.pi) * 4)
					st.tilt = 0.2
				end)
			end },
			{ 1.6, function()
				stroke(2, d, "SCIOOOC!")
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "MANO INCROCIATA!", c = c, size = 1.2 })
				S.show("props", P + UP, { mode = "ball", c = c, c2 = Color3.new(1, 1, 1), n = 10, size = 0.5 })
				S.fx("geyser", { c = c, pos = P, r = 3.5 })
				S.hit(u, P, 4, 7 * k, { knock = 8, up = 12, slow = 2, fx = item.fx, bag = bag })
			end },
			{ 2.45, function()
				for _, p in ipairs({ bristle, ferrule, handle, trails[1], trails[2] }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.crossT or 0) then
				return
			end
			cross(ps, item, w)
		end,
	}
end
