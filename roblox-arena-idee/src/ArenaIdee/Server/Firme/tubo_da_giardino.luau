-- TUBO DELL'ACQUA (stella L, beam): il getto che spazza via resta. Al primo uso e poi uno si' e uno no,
-- davanti al nemico spunta la punta del tubo che sgocciola appena: "TUTTO QUI?". Dal cielo scende un
-- POLLICE gigante che la schiaccia, il vecchio trucco: l'acqua si apre a ventaglio e lo innaffia di qua e
-- di la' ("FSSSH! FSSSH!"). Poi il pollice si toglie di colpo: "SPLOSH!", un getto dritto lo spedisce via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 170, 70)
	local YEL = Color3.fromRGB(250, 210, 60)
	local SKIN = Color3.fromRGB(240, 195, 155)
	local WATER = Color3.fromRGB(90, 180, 255)
	local L = 3.2

	local function turn(v, ang)
		return CFrame.Angles(0, ang, 0):VectorToWorldSpace(v)
	end

	local function thumb(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GREEN
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local N = S.ground(P - d * 7) + UP * 1
		local T = S.ground(G.pos(u) + d * 2) + UP * 0.4
		local mid = (T + N) / 2
		local hose = S.part({ shape = "Cylinder", size = Vector3.new((N - T).Magnitude, 0.7, 0.7), color = cG, life = L,
			cf = CFrame.lookAt(mid, N) * CFrame.Angles(0, math.pi / 2, 0) })
		local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.9, 0.9), color = cY, mat = "Metal", life = L,
			cf = CFrame.lookAt(N + d * 0.5, N + d * 2) * CFrame.Angles(0, math.pi / 2, 0) })
		local nail = S.part({ size = Vector3.new(1.3, 0.5, 1.1), color = Color3.fromRGB(255, 225, 215), life = L })
		local finger = S.part({ size = Vector3.new(1.6, 4, 1.6), color = item.colors[3] or SKIN, life = L })
		local st = { y = 12, wob = 0 }
		S.loop(function(dt, t)
			if not finger.Parent then
				return false
			end
			local q = N + d * 1.1 + UP * (st.y + 2) + side * math.sin(t * 20) * 0.12 * st.wob
			finger.CFrame = CFrame.lookAt(q, q + d)
			nail.CFrame = finger.CFrame * CFrame.new(0, -1.2, -0.85)
			return t < L
		end, L)
		S.say(N + UP * 3, "GLU... TUTTO QUI?", c, 0.8)
		S.fx("drop", { c = c, pos = N + d * 1.5 })
		S.warn(P, 5.5, 1.4, c)
		S.anim(0.5, function(a)
			st.y = 12 - 12 * S.ease.out(a) + 0.3
		end)
		local function fan(ang, txt)
			if not u.alive then
				return
			end
			local dd = turn(d, ang)
			S.show("label", P + UP * 5, { tx = txt, c = c, size = 1 })
			for i = -1, 1 do
				local v = turn(dd, i * 0.45)
				S.fx("line", { c = c, from = N + d * 1.5, to = N + d * 1.5 + v * 12 + UP * 0.5, w = 0.5 })
			end
			S.fx("cone", { c = c, dir = dd, from = N + d * 1.5, range = 13 })
			S.cone(u, N, dd, 13, 75, 3 * k, { knock = 10, slow = 1.2, fx = item.fx, bag = w })
		end
		S.seq({
			{ 0.55, function()
				st.wob = 1
				S.say(finger, "IL TRUCCO DEL POLLICE!", SKIN, 0.8)
			end },
			{ 0.85, function()
				fan(0.3, "FSSSH!")
			end },
			{ 1.35, function()
				fan(-0.3, "FSSSH!")
				S.warn(P, 3.5, 0.75, c)
			end },
			{ 1.75, function()
				st.wob = 0
				S.anim(0.25, function(a)
					st.y = 0.3 + 6 * S.ease.out(a)
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLOSH!", c = c, size = 1.4 })
				S.fx("line", { big = true, c = c, from = N + d * 1.5, to = P + d * 4 + UP * 2, w = 1.4 })
				S.fx("blast", { c = c, pos = P, r = 3.5 })
				S.hit(u, P, 3.5, 6 * k, { knock = 35, up = 10, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				S.fade(finger, 0.4)
				S.fade(nail, 0.4)
				S.fade(nozzle, 0.4)
				S.fade(hose, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() - (w.polT or -10) < 3 then
				return
			end
			w.polT = G.now()
			thumb(ps, item, w)
		end,
	}
end
