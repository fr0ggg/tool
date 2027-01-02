-- SBATTITORE (stella J, melee): i colpi che fanno girare la testa restano. Al primo colpo e poi ogni
-- quattro, attorno al nemico compare una ciotola di vetro gigante (il cerchio d'avviso) e dal cielo
-- scendono le due fruste dello sbattitore, che girano come matte: "MONTA... MONTA...". Dentro la
-- ciotola cresce la panna a punte, sempre piu' alta, finche' "A NEVE!": la panna esplode e lancia
-- in aria chi c'e' dentro, tutto confuso. Per finire cade dall'alto la ciliegina: "CILIEGINA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 252, 240)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local CHERRY = Color3.fromRGB(210, 25, 45)

	local function aNeve(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local steel = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 210, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 4
		local L = 3.1
		local bowl = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.1, 0.1), color = Color3.fromRGB(190, 225, 240), mat = "Glass", transp = 0.55, life = L })
		local beat = {}
		for i = 1, 2 do
			beat[i] = {
				S.part({ size = Vector3.new(0.3, 5, 0.3), color = steel, mat = "Metal", life = L }),
				S.part({ size = Vector3.new(0.15, 2.6, 2), color = steel, mat = "Metal", transp = 0.2, life = L }),
				S.part({ size = Vector3.new(2, 2.6, 0.15), color = steel, mat = "Metal", transp = 0.2, life = L }),
			}
		end
		local foam = {}
		for i = 1, 5 do
			foam[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = CREAM, life = L })
		end
		local st = { r = 0, y = 9, spin = 0, f = 0 }
		S.warn(P, R, 1.6, c)
		S.say(u.model, "MONTO TUTTO!", steel, 0.8)
		S.anim(0.3, function(a)
			st.r = R * S.ease.back(a)
		end)
		S.loop(function(dt, t)
			if not (bowl.Parent and u.alive) then
				return false
			end
			bowl.Size = Vector3.new(1.8, st.r * 2, st.r * 2)
			bowl.CFrame = CFrame.new(P + UP * 0.9) * CFrame.Angles(0, 0, math.pi / 2)
			st.spin = st.spin + dt * 20
			for i = 1, 2 do
				local sgn = (i == 1) and 1 or -1
				local base = CFrame.new(P + side * 1.2 * sgn + UP * st.y) * CFrame.Angles(0, st.spin * sgn, 0)
				beat[i][1].CFrame = base * CFrame.new(0, 3.8, 0)
				beat[i][2].CFrame = base * CFrame.new(0, 0.6, 0)
				beat[i][3].CFrame = base * CFrame.new(0, 0.6, 0)
			end
			for i = 1, 5 do
				local a = i * 1.256 + t * 2
				local s = st.f * (1.4 + (i % 3) * 0.5)
				foam[i].Size = Vector3.new(s, s, s)
				foam[i].CFrame = CFrame.new(P + UP * (0.6 + s * 0.35) + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.8)
			end
			return t < L
		end, L)
		S.anim(0.4, function(a)
			st.y = 9 - 8 * S.ease.out(a)
		end)
		S.seq({
			{ 0.4, function()
				S.show("label", P + UP * 7, { tx = "MONTA...", c = CREAM, size = 0.8 })
				S.anim(1.2, function(a)
					st.f = 0.4 + a * 1.4
				end)
			end },
			{ 0.9, function()
				if u.alive then
					S.show("label", P + UP * 7.5, { tx = "MONTA...", c = CREAM, size = 1 })
					S.hit(u, P, R, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = w })
				end
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 8, "A NEVE!", c, 0.9)
				S.flash(P + UP * 2, CREAM, R + 1)
				S.show("confetti", P + UP * 2, { c = CREAM, c2 = Color3.fromRGB(255, 235, 200), n = 14 })
				st.f = 2.6
				local _, list = S.hit(u, P, R, 9 * k, { knock = 6, up = 26, fx = item.fx, bag = w })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 1.5, 1, u)
				end
				S.anim(0.4, function(a)
					st.y = 1 + 9 * a
					st.f = 2.6 * (1 - a)
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.warn(P, 2, 0.6, CHERRY)
				local ch = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = CHERRY, life = 1 })
				S.fly(ch, P + UP * 16, P + UP * 0.7, 0.6, 0, function()
					S.remove(ch, 0.3)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "CILIEGINA!", c = CHERRY, size = 1 })
					S.hit(u, P, 2.2, 3 * k, { knock = 4, fx = item.fx, bag = w })
				end)
			end },
			{ 2.7, function()
				if bowl.Parent then
					S.fade(bowl, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.neveT or -10) < 3.1 then
				return
			end
			w.neveT = G.now()
			aNeve(ps, item, w)
		end,
	}
end
