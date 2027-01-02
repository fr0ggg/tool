-- SIAMO ARRIVATI (stella P, aura): "Quanto manca?" e i nemici attorno a te perdono la testa, come sempre. In
-- piu' attorno al nemico gira una macchinina gialla con un bimbo sul sedile dietro che saluta con la mano (il
-- cerchio e' l'avviso). A ogni giro il bimbo chiede "QUANTO MANCA?" e la macchinina gli da' una spintarella.
-- Sopra il nemico scende un cartello stradale che conta: 3... 2... 1... "SIAMO ARRIVATI!": il cartello si
-- pianta per terra, "BOING!", e il bimbo tutto contento lancia i coriandoli: "EVVIVA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 210, 50)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local DARK = Color3.fromRGB(40, 40, 45)
	local SKIN = Color3.fromRGB(240, 200, 160)
	local SIGN = Color3.fromRGB(60, 150, 90)

	local function trip(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YELLOW
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local R = 6.5
		local toMe = G.flatDir(P, G.pos(u))
		if toMe.Magnitude < 0.1 then
			toMe = Vector3.new(0, 0, 1)
		end
		local L = 3.8
		local car = S.part({ size = Vector3.new(2, 1.2, 3.6), color = cY, life = L })
		local top = S.part({ size = Vector3.new(1.8, 1, 1.8), color = cY, transp = 0.2, life = L })
		local wheels = {}
		for i = 1, 4 do
			wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = DARK, life = L })
		end
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = SKIN, life = L })
		local cap = S.part({ size = Vector3.new(0.9, 0.3, 1.1), color = cO, life = L })
		local arm = S.part({ size = Vector3.new(0.25, 1.1, 0.25), color = SKIN, life = L })
		local pole = S.part({ size = Vector3.new(0.4, 6, 0.4), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = L })
		local plate = S.part({ size = Vector3.new(4, 1.8, 0.2), color = SIGN, life = L })
		local st = { ang = 0, spd = 0, sign = 14, hop = 0, wave = 0 }
		S.loop(function(dt, t)
			if not car.Parent then
				return false
			end
			st.ang = st.ang + dt * st.spd
			local p = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R
			local fwd = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
			local cf = CFrame.lookAt(p + UP * (0.95 + st.hop + math.abs(math.sin(t * 12)) * 0.1), p + UP * 0.95 + fwd)
			car.CFrame = cf
			top.CFrame = cf * CFrame.new(0, 1, 0.5)
			wheels[1].CFrame = cf * CFrame.new(-1.1, -0.45, -1.1)
			wheels[2].CFrame = cf * CFrame.new(1.1, -0.45, -1.1)
			wheels[3].CFrame = cf * CFrame.new(-1.1, -0.45, 1.1)
			wheels[4].CFrame = cf * CFrame.new(1.1, -0.45, 1.1)
			head.CFrame = cf * CFrame.new(0, 1.9 + math.abs(math.sin(t * 7)) * 0.2, 1)
			cap.CFrame = head.CFrame * CFrame.new(0, 0.4, -0.15)
			arm.CFrame = cf * CFrame.new(0.6, 2.1, 1) * CFrame.Angles(0, 0, -0.4 + math.sin(t * (8 + st.wave * 10)) * 0.6)
			local scf = CFrame.lookAt(P + UP * st.sign, P + UP * st.sign + toMe)
			pole.CFrame = scf
			plate.CFrame = scf * CFrame.new(0, 2.4, 0) * CFrame.Angles(0, 0, math.sin(t * 3) * 0.08)
			return u.alive
		end, L)
		S.anim(0.5, function(a)
			st.spd = 4.5 * a
		end)
		S.warn(P, 4, 2.6, c)
		S.say(head, "PARTIAMO!", cO, 0.6)
		local function nudge()
			if not u.alive then
				return
			end
			S.say(head, "QUANTO MANCA?", cY, 0.6)
			S.show("glyphs", P + UP * 5, { tx = "?", c = cO, n = 5, mode = "spin" })
			st.hop = 0.6
			G.after(0.15, function()
				st.hop = 0
			end)
			local _, list = S.hit(u, P, 4, 3 * k, { knock = 5, fx = item.fx, bag = bag })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "confuse", 0.8)
			end
		end
		S.seq({
			{ 0.5, function()
				S.anim(0.6, function(a)
					st.sign = 14 - 4 * a
				end)
				S.show("count", P + UP * 11, { n = 3, tx = "ARRIVATI!", c = cY, c2 = cO, dur = 2.1, size = 1.2 })
			end },
			{ 1.1, nudge },
			{ 1.75, nudge },
			{ 2.3, function()
				S.anim(0.25, function(a)
					st.sign = 10 - 7 * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SIAMO ARRIVATI!", c = cY, size = 1.3 })
					S.fx("thud", { pos = P, r = 4 })
					S.hit(u, P, 4, 8 * k, { knock = 12, up = 22, stun = 0.6, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.7, function()
				st.spd = 1
				st.wave = 1
				S.say(head, "EVVIVA!", cO, 0.8)
				S.show("confetti", P + UP * 4, { c = cY, c2 = cO, n = 16 })
			end },
			{ 3.3, function()
				for _, p in ipairs({ car, top, head, cap, arm, pole, plate, wheels[1], wheels[2], wheels[3], wheels[4] }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				trip(ps, item)
			end, "siamo_arrivati")
		end,
	}
end
