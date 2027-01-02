-- SONAGLIO (stella L, melee): i colpi col trillo che rintrona restano. Al primo colpo e poi ogni cinque
-- attorno al nemico si chiude la PALLA TRASPARENTE di un sonaglio gigante, col manico giallo, e lui diventa
-- uno dei sonaglini dentro! "SHAKA SHAKA!": il sonaglio viene scosso, le palline colorate gli rimbalzano
-- addosso, "TRILL!". Poi "DLIN DLON!": la palla scoppia in coriandoli e lui esce tutto rintronato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 215, 60)
	local SKY = Color3.fromRGB(120, 195, 255)
	local BEADS = { Color3.fromRGB(255, 90, 130), Color3.fromRGB(110, 220, 120), Color3.fromRGB(255, 165, 40) }
	local L = 3.2

	local function rattle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local cY = item.colors[1] or YEL
		local cB = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 7 * math.clamp(item.size or 1, 0.8, 1.4)
		local st = { s = 0, shake = 0 }
		local ball = S.part({ shape = "Ball", size = Vector3.new(R, R, R), color = cB, transp = 0.7, mat = "Glass", life = L })
		local collar = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.6, 2.6), color = cY, life = L })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(4.5, 1, 1), color = cY, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cY, life = L })
		local beads = {}
		for i = 1, 3 do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = BEADS[i], neon = true, life = L })
		end
		local hdir = (UP * 0.8 + side * 0.6).Unit
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			local s = math.max(0.05, st.s)
			local sw = math.sin(t * 28) * st.shake
			local center = P + UP * (R * 0.5 - 0.6) + side * sw * 1.3
			ball.Size = Vector3.new(R, R, R) * s
			ball.CFrame = CFrame.new(center)
			local top = center + hdir * (R * 0.5 * s)
			local rot = CFrame.lookAt(top, top + hdir) * CFrame.Angles(0, math.pi / 2, 0)
			collar.CFrame = rot
			handle.CFrame = rot * CFrame.new(-2.4 * s, 0, 0)
			knob.CFrame = CFrame.new(top + hdir * 4.8 * s)
			for i = 1, 3 do
				local f = t * (5 + i * 1.7) * (0.4 + st.shake)
				local off = Vector3.new(math.sin(f + i * 2), math.cos(f * 1.3 + i), math.sin(f * 0.7 - i)) * R * 0.3
				beads[i].CFrame = CFrame.new(center + off * s)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.s = S.ease.back(a)
		end)
		S.say(P + UP * (R + 2), "SEI UN SONAGLINO!", cY, 0.9)
		S.warn(P, R * 0.5 + 0.5, 0.75, c)
		local function shake(txt, at)
			if not u.alive then
				return
			end
			st.shake = 1
			S.show("label", P + UP * (R + 1), { tx = txt, c = cY, size = 1 })
			S.show("glyphs", P + UP * 3, { tx = "♪", c = c, n = 5 })
			S.hit(u, P, R * 0.5 + 0.5, 3 * k, { knock = 0, stun = 0.35, fx = item.fx, bag = w })
			if at then
				S.warn(P, R * 0.5 + 0.5, at, c)
			end
		end
		S.seq({
			{ 0.75, function()
				shake("SHAKA SHAKA!", 0.6)
			end },
			{ 1.35, function()
				shake("TRILL!", 0.75)
			end },
			{ 1.9, function()
				st.shake = 2
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				st.shake = 0
				S.show("label", P + UP * (R + 2), { tx = "DLIN DLON!", c = cY, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cB, c2 = cY, n = 16 })
				S.fx("pop", { c = cB, pos = P + UP * 3, r = R * 0.6 })
				local _, list = S.hit(u, P, R * 0.5 + 0.5, 5 * k, { knock = 14, up = 18, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2)
				end
				S.remove(ball)
				for i = 1, 3 do
					S.fly(beads[i], beads[i].Position, S.ground(P + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 6), 0.5, 4)
				end
				S.fade(collar, 0.4)
				S.fade(handle, 0.4)
				S.fade(knob, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.sonT or -10) < 3 then
				return
			end
			w.sonT = G.now()
			rattle(ps, item, w)
		end,
	}
end
