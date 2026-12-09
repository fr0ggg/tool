-- SCHIACCIALATTINE (stella N, melee): le pressate che appiattiscono restano. Al primo colpo e poi ogni
-- quattro sopra il nemico cala una PRESSA GIGANTE con la leva rossa: attorno a lui si alzano quattro
-- colonne, sale la barra "PRESSIONE" e il piatto scende piano piano (il cerchio e' l'avviso). "CRUNCH!":
-- il nemico resta piatto e piccolo come una lattina. Poi dalla pressa esce lo scontrino con la monetina:
-- "5 CENT DI CAUZIONE!", che gli rimbalza in testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local GOLD = Color3.fromRGB(255, 205, 60)

	local function press(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or Color3.fromRGB(210, 40, 40)
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local cols = {}
		for i = 1, 4 do
			cols[i] = S.part({ size = Vector3.new(0.6, 9, 0.6), color = cS, mat = "Metal", life = L })
		end
		local top = S.part({ size = Vector3.new(6.4, 1, 6.4), color = cS, mat = "Metal", life = L })
		local plate = S.part({ size = Vector3.new(5, 0.8, 5), color = cR, mat = "Metal", life = L })
		local lever = S.part({ size = Vector3.new(0.4, 0.4, 4), color = cR, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = Color3.fromRGB(30, 30, 30), life = L })
		local st = { rise = 0, y = 8, lev = -0.7 }
		S.loop(function(dt, t)
			if not top.Parent then
				return false
			end
			local base = P + UP * (st.rise - 9)
			for i = 1, 4 do
				local a = i * math.pi / 2 + math.pi / 4
				cols[i].CFrame = CFrame.new(base + Vector3.new(math.cos(a) * 3.6, 4.5, math.sin(a) * 3.6))
			end
			top.CFrame = CFrame.new(base + UP * 9.3)
			plate.CFrame = CFrame.new(P + UP * (st.y + st.rise - 9))
			local hinge = CFrame.new(base + UP * 9.3 + Vector3.new(3.4, 0, 0)) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.lev, 0, 0)
			lever.CFrame = hinge * CFrame.new(0, 0, -2)
			knob.CFrame = hinge * CFrame.new(0, 0, -4)
			return true
		end, L)
		S.say(u.model, "SOTTO PRESSA!", cR, 0.8)
		S.warn(P, 3.5, 1.3, c)
		S.anim(0.35, function(a)
			st.rise = 9 * S.ease.back(a)
		end)
		S.seq({
			{ 0.4, function()
				S.show("meter", P + UP * 11, { tx = "PRESSIONE", c = cR, dur = 0.9 })
				S.anim(0.9, function(a)
					st.y = 8 - 3 * a
					st.lev = -0.7 + 0.5 * a
				end)
			end },
			{ 1.3, function()
				S.anim(0.1, function(a)
					st.y = 5 - 4.4 * a
					st.lev = -0.2 + 1.2 * a
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CRUNCH!", c = cS, size = 1.4 })
				S.show("props", P + UP, { mode = "cyl", c = cS, c2 = cR, n = 6 })
				S.shake(P, 0.8)
				S.hit(u, P, 3.5, 10 * k, { knock = 2, stun = 0.6, fx = item.fx, bag = w })
				S.status(e, "shrink", 2.5)
			end },
			{ 1.9, function()
				S.anim(0.3, function(a)
					st.y = 0.6 + 7 * a
					st.lev = 1 - 1.7 * a
				end)
				S.warn(P, 2, 0.6, GOLD)
				local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = GOLD, neon = true, life = 1.3 })
				S.fly(coin, P + UP * 8, P + UP * 1.2, 0.6, 5, function()
					if u.alive then
						S.show("label", P + UP * 5, { tx = "5 CENT DI CAUZIONE!", c = GOLD, size = 1 })
						S.fx("coins", { pos = P + UP })
						S.hit(u, P, 2, 3 * k, { knock = 4, stun = 0.3, fx = item.fx, bag = w })
					end
				end, 3)
			end },
			{ 2.6, function()
				S.anim(0.4, function(a)
					st.rise = 9 * (1 - a)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			press(ps, item, w)
		end,
	}
end
