-- SPARARETE (stella H, shoot): la rete appiccicosa parte come sempre. Al primo colpo e poi ogni tre
-- dalla canna esce una BOLAS: tre palle di piombo legate a tre corde che ti girano sopra la testa
-- ("VORTICA...") mentre a terra si accende la corsia di tiro. Poi parte girando come un'elica: chi
-- la prende ne viene avvolto, le corde si stringono a spirale e resta impacchettato ("IMPACCHETTATO!").
-- Alla fine le tre palle si scontrano sopra di lui: "TOC!" e lo fanno saltellare via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAD = Color3.fromRGB(70, 72, 80)
	local ROPE = Color3.fromRGB(230, 200, 90)

	local function bolas(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or ROPE)
		local d = S.dir(u, ps.aim)
		local L, SPEED = 30, 60
		local balls, ropes = {}, {}
		for i = 1, 3 do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = LEAD, mat = "Metal", life = 3 })
			ropes[i] = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, mat = "Fabric", life = 3 })
		end
		local knotP = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, life = 3 })
		local st = { r = 2.6, ang = 0 }
		local function draw(center, r, spin)
			if knotP.Parent then
				knotP.CFrame = CFrame.new(center)
			end
			for i = 1, 3 do
				local a = spin + i * math.pi * 2 / 3
				local p = center + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
				if balls[i].Parent then
					balls[i].CFrame = CFrame.new(p)
				end
				local len = (p - center).Magnitude
				if ropes[i].Parent and len > 0.05 then
					ropes[i].Size = Vector3.new(0.12, 0.12, len)
					ropes[i].CFrame = CFrame.lookAt((p + center) / 2, p)
				end
			end
		end
		local function clear()
			for i = 1, 3 do
				S.remove(balls[i])
				S.remove(ropes[i])
			end
			S.remove(knotP)
		end
		-- avviso: corsia di tiro e bolas che gira sopra la testa
		local o = S.ground(G.pos(u))
		S.part({ size = Vector3.new(2.5, 0.1, L), color = c, neon = true, transp = 0.5, life = 0.65,
			cf = S.face(o + d * (L / 2) + UP * 0.08, d) })
		S.say(u.model, "VORTICA...", c, 0.6)
		S.loop(function(dt, t)
			if not (u.alive and u.root and knotP.Parent) then
				clear()
				return false
			end
			st.ang = st.ang + dt * 14
			if t < 0.6 then
				draw(u.root.Position + UP * 3.5, 2.6, st.ang)
				return true
			end
			if not st.pos then
				st.pos = u.root.Position + UP * 1.5 + d * 2
				st.from = st.pos
				st.seen = {}
				S.show("label", st.pos + UP * 2, { tx = "FIUUU!", c = c, size = 0.8 })
			end
			if st.v then
				-- avvolto: le corde si stringono a spirale attorno a lui
				local a = math.min(1, (t - st.tv) / 0.6)
				if not st.v.alive then
					clear()
					return false
				end
				draw(G.pos(st.v) + UP * (0.5 + a * 1.5), 2.6 - a * 1.8, st.ang * (1 + a))
				if a >= 1 then
					S.show("label", G.pos(st.v) + UP * 5, { tx = "TOC!", c = LEAD, size = 1.1 })
					S.hitOne(u, st.v, 4 * k, { knock = 10, up = 18, fx = item.fx, bag = w })
					clear()
					return false
				end
				return true
			end
			local nxt = st.pos + d * SPEED * dt
			local hits = S.sweep(u, st.pos, nxt, 2.4, 4 * k, { knock = 0, fx = item.fx, bag = w }, st.seen)
			st.pos = nxt
			draw(st.pos, 2.4, st.ang)
			if hits[1] then
				st.v = hits[1]
				st.tv = t
				S.status(st.v, "glue", 1.4, 1, u)
				S.show("label", G.pos(st.v) + UP * 5, { tx = "IMPACCHETTATO!", c = c, size = 1 })
			elseif (st.pos - st.from).Magnitude > L then
				S.show("smoke", st.pos, { c = c, n = 3 })
				clear()
				return false
			end
			return true
		end, 3)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			bolas(ps, item, w)
		end,
	}
end
