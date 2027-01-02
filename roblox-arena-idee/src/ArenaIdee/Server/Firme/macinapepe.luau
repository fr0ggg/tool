-- MACINAPEPE (stella J, shoot): i granelli di pepe a raffica restano. Al primo colpo e poi ogni quattro,
-- sopra il nemico compare un macinapepe di legno GIGANTE. La testa gira da sola, "CRIC... CRAC...", e a
-- ogni giro piove un anello di pepe nero che pizzica e fa girare la testa (il cerchio d'avviso e' gia'
-- acceso). Al terzo giro "UN PIZZICO IN PIU'!": il macinapepe cala di botto come un pestello, "MACINATO!",
-- poi rimbalza via girando su se stesso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(85, 50, 30)
	local DARK = Color3.fromRGB(30, 25, 25)
	local PEPPER = Color3.fromRGB(40, 35, 30)

	local function macina(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local wood = item.colors[1] or WOOD
		local dark = item.colors[2] or DARK
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 120, 60))
		local P = S.ground(G.pos(e))
		local R = 3.6
		local L = 3
		local body = S.part({ shape = "Cylinder", size = Vector3.new(4.5, 2.4, 2.4), color = wood, mat = "Wood", life = L })
		local waist = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.7, 2.7), color = dark, mat = "Metal", life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = wood, mat = "Wood", life = L })
		local knob = S.part({ size = Vector3.new(0.5, 0.9, 1.6), color = dark, mat = "Metal", life = L })
		local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.1, 0.1), color = PEPPER, transp = 0.4, life = L })
		local st = { y = 16, turn = 0, spin = 0, pour = 0 }
		S.loop(function(dt, t)
			if not (body.Parent and u.alive) then
				return false
			end
			local base = CFrame.new(P + UP * st.y) * CFrame.Angles(0, st.spin, 0)
			body.CFrame = base * CFrame.new(0, 2.25, 0) * CFrame.Angles(0, 0, math.pi / 2)
			waist.CFrame = base * CFrame.new(0, 4.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local top = base * CFrame.Angles(0, st.turn, 0)
			head.CFrame = top * CFrame.new(0, 5.6, 0)
			knob.CFrame = top * CFrame.new(0, 7.1, 0)
			if col.Parent then
				local h = math.max(0.1, st.y) * st.pour
				col.Size = Vector3.new(math.max(0.1, h), 1.6 * st.pour + 0.05, 1.6 * st.pour + 0.05)
				col.CFrame = CFrame.new(P + UP * (st.y - h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return t < L
		end, L)
		S.anim(0.35, function(a)
			st.y = 16 - 9 * S.ease.out(a)
		end)
		S.warn(P, R, 1.3, c)
		S.say(u.model, "UNA MACINATA?", wood, 0.8)
		local function giro(i)
			if not u.alive then
				return
			end
			local t0 = st.turn
			S.anim(0.3, function(a)
				st.turn = t0 + a * 2.1
			end)
			S.show("label", P + UP * 14, { tx = (i % 2 == 1) and "CRIC..." or "CRAC...", c = wood, size = 0.8 + i * 0.1 })
			S.anim(0.35, function(a)
				st.pour = math.sin(a * math.pi)
			end)
			S.show("glyphs", P + UP * 2, { tx = ".", c = PEPPER, n = 6 })
			S.fx("pulse", { c = PEPPER, pos = P + UP * 0.3, r = R })
			local _, list = S.hit(u, P, R, 2 * k, { knock = 0, fx = item.fx, bag = w })
			for j = 1, #(list or {}) do
				S.status(list[j].u, "confuse", 1, 1, u)
			end
		end
		S.seq({
			{ 0.6, function() giro(1) end },
			{ 1.05, function() giro(2) end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 15, "UN PIZZICO IN PIU'!", c, 0.8)
				S.warn(P, 3.2, 0.6, c)
				local t0 = st.turn
				S.anim(0.5, function(a)
					st.turn = t0 + a * 6
					st.y = 7 + a * 2
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.y = 9 - 9 * a
				end, function()
					S.show("label", P + UP * 9, { tx = "MACINATO!", c = c, size = 1.3 })
					S.fx("thud", { pos = P, r = 3.5 })
					S.shake(P, 0.6)
					S.hit(u, P, 3.2, 9 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = w })
					S.anim(0.6, function(a)
						st.y = 10 * math.sin(a * math.pi * 0.5)
						st.spin = a * 12
					end, function()
						S.fade(body, 0.3)
						S.fade(waist, 0.3)
						S.fade(head, 0.3)
						S.fade(knob, 0.3)
					end)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.maciT or -10) < 3 then
				return
			end
			w.maciT = G.now()
			macina(ps, item, w)
		end,
	}
end
