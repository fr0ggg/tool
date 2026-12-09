-- FREDDO CANE (stella P, summon): il cagnolone di ghiaccio morde e congela come sempre, ma ha un freddo
-- cane! Porta una sciarpetta a righe e batte i denti: "BRRR...". Ogni tanto vede il nemico e gli fa le
-- feste: "UN AMICO!", la coda scodinzola sempre piu' forte e a ogni giro ci si attacca neve, finche' sulla
-- punta c'e' una palla di neve enorme. Poi la coda fa da catapulta: la palla vola sopra la sua testa e
-- piomba sul nemico (il cerchio e' l'avviso): "SCODINZOLO POLARE!", e lui resta congelato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 60, 60)
	local SNOW = Color3.fromRGB(245, 250, 255)

	local function frame(me)
		local f = me.facing or Vector3.new(0, 0, -1)
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, -1)
		end
		local p = me.pos or G.pos(me)
		return CFrame.lookAt(p, p + Vector3.new(f.X, 0, f.Z))
	end

	local function wag(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 220, 255))
		local h = me.height or 4
		local r = me.radius or 1.5
		local P = S.ground(G.pos(t))
		S.hold(me, 2.2)
		S.say(me.model, "UN AMICO!", c, 0.7)
		S.show("glyphs", me.model, { tx = "<3", c = RED, mode = "rise", n = 3 })
		local ball = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = SNOW, mat = "Sand", life = 2.4 })
		local st = { w = 0, sp = 0, sz = 0.6, on = true }
		S.loop(function(dt, tt)
			if not (st.on and ball.Parent and me.alive) then
				return false
			end
			st.sp = math.min(30, st.sp + dt * 26)
			st.w = st.w + dt * st.sp
			local ang = math.sin(st.w) * 0.9
			if me.model and tt >= (st.np or 0) then
				st.np = tt + 0.07
				S.pose(me.model, "Tail", CFrame.Angles(0, ang, 0), 0.07)
			end
			local tip = frame(me) * CFrame.Angles(0, ang * 0.6, 0) * CFrame.new(0, h * 0.75, r * 1.3 + st.sz * 0.4)
			ball.CFrame = tip
			if st.sz < 3 then
				st.sz = st.sz + dt * 2.4
				ball.Size = Vector3.new(st.sz, st.sz, st.sz)
			end
			return true
		end, 1.3)
		S.seq({
			{ 0.5, function()
				S.show("smoke", ball, { c = SNOW, n = 4 })
			end },
			{ 0.7, function()
				if not t.alive then
					return
				end
				P = S.ground(G.pos(t))
				S.warn(P, 4, 0.85, c)
			end },
			{ 1.25, function()
				st.on = false
				if not (me.alive and S.alive(rec) and ball.Parent) then
					return
				end
				if me.model then
					S.pose(me.model, "Tail", CFrame.Angles(math.rad(-70), 0, 0), 0.12)
				end
				local from = ball.Position
				S.fly(ball, from, P + UP * 1.5, 0.4, 7, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 6, { tx = "SCODINZOLO POLARE!", c = c, size = 1.2 })
					S.show("props", P + UP * 1.5, { mode = "ball", c = SNOW, c2 = c, n = 10, size = 0.5 })
					S.fx("nova", { c = c, pos = P, r = 4 })
					S.hit(me, P, 4, 8 * k, { knock = 14, freeze = 1, fx = item.fx, bag = rec })
					S.fade(ball, 0.2)
				end)
			end },
			{ 1.9, function()
				if me.alive and me.model then
					S.pose(me.model, "Tail", CFrame.new(), 0.2)
					S.say(me.model, "BAU! ...BRRR.", SNOW, 0.7)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			local item = rec.item
			local cR = item.colors[3] or RED
			local L = 22
			local scarf = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.5, 1.5), color = cR, mat = "Fabric", life = L })
			local stripe = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.55, 1.55), color = SNOW, mat = "Fabric", life = L })
			local tail = S.part({ size = Vector3.new(0.5, 1.4, 0.15), color = cR, mat = "Fabric", life = L })
			S.loop(function(dt, t)
				if not (u.alive and scarf.Parent and S.alive(rec)) then
					if scarf.Parent then
						S.fade(scarf, 0.2)
						S.fade(stripe, 0.2)
						S.fade(tail, 0.2)
					end
					return false
				end
				local h = u.height or 4
				local r = u.radius or 1.5
				local s = math.clamp(h / 4, 0.6, 2)
				local cf = frame(u) * CFrame.new(0, h * 0.62, -r * 0.9) * CFrame.Angles(0.3, 0, 0)
				scarf.Size = Vector3.new(0.7, 1.5, 1.5) * s
				stripe.Size = Vector3.new(0.25, 1.55, 1.55) * s
				scarf.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				stripe.CFrame = scarf.CFrame
				tail.CFrame = cf * CFrame.new(0.5 * s, -0.6 * s, 0.6 * s) * CFrame.Angles(math.sin(t * 6) * 0.3, 0, 0)
				return true
			end, L)
			G.after(0.6, function()
				if u.alive then
					S.say(u.model, "BRRR...", SNOW, 0.7)
				end
			end, "freddo cane brrr")
			u.special = {
				every = 6,
				range = 26,
				pause = 2.2,
				fn = function(me, t)
					return wag(me, t, rec)
				end,
			}
		end,
	}
end
