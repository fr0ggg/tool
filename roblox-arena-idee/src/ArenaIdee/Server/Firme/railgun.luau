-- CANNONE ELETTROMAGNETICO (stella H, shoot): i dardi elettrici restano. Al primo colpo e poi ogni terzo dal
-- cannone escono DUE BINARI veri che si allungano per terra verso il nemico, e sopra si accendono uno dopo
-- l'altro quattro anelli magnetici ("MAGNETI... ON!", barra di carica). Poi il proiettile corre sui binari
-- e a ogni anello va piu' veloce, "ZING ZING ZING ZZAK!", e trapassa tutta la fila. I binari restano carichi
-- e sfrigolano: chi ci resta in mezzo prende la scossa finale, poi si spengono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)

	local function rails(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		local goal = e and G.pos(e) or S.aim(u, ps.aim, 45)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(60, 180, 255))
		local from = G.pos(u)
		local d = G.flatDir(from, goal)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local LEN = 44
		local floor = S.ground(from) + UP * 0.35
		local A = from + d * 1.5
		local B = from + d * LEN
		-- i binari che si allungano
		local railL = S.part({ size = Vector3.new(0.35, 0.35, 0.2), color = STEEL, mat = "Metal", life = 2.6 })
		local railR = S.part({ size = Vector3.new(0.35, 0.35, 0.2), color = STEEL, mat = "Metal", life = 2.6 })
		S.anim(0.35, function(a)
			local L = math.max(0.2, (LEN - 1.5) * a)
			local m = floor + d * (1.5 + L / 2)
			railL.Size = Vector3.new(0.35, 0.35, L)
			railR.Size = Vector3.new(0.35, 0.35, L)
			railL.CFrame = S.face(m + side * 1.1, d)
			railR.CFrame = S.face(m - side * 1.1, d)
		end)
		-- gli anelli magnetici si accendono uno a uno
		local rings = {}
		for i = 1, 4 do
			S.seq({ { 0.15 + i * 0.15, function()
				if not u.alive then
					return
				end
				local at = floor + d * (4 + i * 7) + UP * 1.6
				rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.6, 3.6), cf = S.face(at, d) * CFrame.Angles(0, math.pi / 2, 0), color = c, neon = true, transp = 0.3, life = 2.4 - i * 0.15 })
				S.show("sparkle", at, { c = c, n = 4 })
			end } })
		end
		S.say(u.model, "MAGNETI... ON!", c, 0.8)
		S.show("meter", u, { tx = "CARICA", c = c, dur = 0.85 })
		-- il proiettile: parte lento e accelera a ogni anello
		local slug = S.part({ size = Vector3.new(0.8, 0.8, 2), color = Color3.new(1, 1, 1), neon = true, transp = 1, life = 2.6 })
		local st = { s = 1.5, v = 40, seen = {}, ring = 0 }
		S.loop(function(dt, t)
			if not (slug.Parent and u.alive) then
				return false
			end
			if t < 0.9 then
				return true
			end
			slug.Transparency = 0
			local s2 = math.min(LEN, st.s + st.v * dt)
			local a = from + d * st.s
			local b = from + d * s2
			S.sweep(u, a, b, 2, 14 * k, { knock = 30, stun = 0.4, fx = item.fx, bag = w }, st.seen)
			st.s = s2
			slug.CFrame = CFrame.lookAt(b, b + d)
			local r = math.floor((st.s - 4) / 7)
			if r > st.ring and r <= 4 then
				st.ring = r
				st.v = st.v + 45
				S.show("label", b + UP * 3, { tx = (r == 4) and "ZZAK!" or "ZING", c = c, size = (r == 4) and 1.1 or 0.6 })
			end
			if st.s >= LEN then
				S.fx("beamhit", { c = c, pos = b })
				S.remove(slug)
				return false
			end
			return true
		end, 2.2)
		-- i binari sfrigolano: la scossa finale tra le rotaie
		S.seq({ { 1.4, function()
			railL.Material = Enum.Material.Neon
			railR.Material = Enum.Material.Neon
			railL.Color = c
			railR.Color = c
			S.warn(floor + d * (LEN / 2), 3, 0.6, c)
		end }, { 2.0, function()
			if not u.alive then
				return
			end
			S.fx("bolt", { c = c, from = floor + side * 1.1 + d * 2, to = floor - side * 1.1 + d * (LEN - 2) })
			S.show("label", floor + d * (LEN / 2) + UP * 4, { tx = "SFRIIIZ!", c = c, size = 0.9 })
			S.line(u, A, B, 1.6, 5 * k, { knock = 6, slow = 1.2, fx = item.fx, bag = w })
			S.fade(railL, 0.5)
			S.fade(railR, 0.5)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			rails(ps, item, w)
		end,
	}
end
