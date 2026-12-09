-- CALAMITA DA FRIGO (stella R, force): attiri i nemici come i souvenir sul frigo, come sempre. Al primo uso
-- e poi ogni terzo, dietro al nemico sale da terra la grande PORTA BIANCA DEL FRIGO, piena di calamite ricordo
-- (un cuore, una stella, un pesciolino, un sole). "MANCA UNA CALAMITA!": la porta lo attira e lui ci resta
-- appiccicato sopra, "CLAC!" (il cerchio e' l'avviso). Poi una voce dall'interno: "CHI APRE IL FRIGO?!", la
-- porta si spalanca di colpo, "SBLAM!", e lui viene sbattuto via insieme a una pioggia di calamite.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOOR = Color3.fromRGB(245, 248, 250)
	local GREY = Color3.fromRGB(170, 175, 185)
	local RED = Color3.fromRGB(225, 50, 70)
	local YEL = Color3.fromRGB(255, 205, 50)
	local ORA = Color3.fromRGB(255, 140, 50)
	local W, HH = 4.2, 7.4

	local function fridge(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.frigoT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cD = item.colors[2] or DOOR
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local L = 3.4
		local Hp = P + d * 1.8
		local look = CFrame.lookAt(Hp, Hp - d)
		local door = S.part({ size = Vector3.new(W, HH, 0.7), color = cD, life = L })
		local handle = S.part({ size = Vector3.new(0.3, 2.6, 0.35), color = GREY, mat = "Metal", life = L })
		-- calamite: posizione sulla porta (relativa al centro), forma e colore
		local mags = {
			{ S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.3), color = cR, life = L }), Vector3.new(-0.95, 2.2, 0) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.3), color = cR, life = L }), Vector3.new(-0.5, 2.2, 0) },
			{ S.part({ size = Vector3.new(0.6, 0.6, 0.3), color = cR, life = L }), Vector3.new(-0.72, 1.9, 0), 0.785 },
			{ S.part({ size = Vector3.new(0.8, 0.8, 0.3), color = YEL, life = L }), Vector3.new(0.6, 1.4, 0), 0 },
			{ S.part({ size = Vector3.new(0.8, 0.8, 0.3), color = YEL, life = L }), Vector3.new(0.6, 1.4, 0), 0.785 },
			{ S.part({ shape = "Ball", size = Vector3.new(1.1, 0.6, 0.3), color = ORA, life = L }), Vector3.new(-0.8, -0.6, 0) },
			{ S.part({ size = Vector3.new(0.5, 0.5, 0.3), color = ORA, life = L }), Vector3.new(-0.05, -0.6, 0), 0.785 },
			{ S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.9, 0.9), color = YEL, neon = true, life = L }), Vector3.new(0.7, -1.6, 0), "disc" },
		}
		-- y: salita da terra; ang: apertura (0 chiusa, negativo verso di te); wob: calamite che tremano
		local st = { y = -HH - 1, ang = 0, wob = 0, off = 0 }
		S.loop(function(dt, t)
			if not door.Parent then
				return false
			end
			local cf = look * CFrame.new(W / 2, st.y, 0) * CFrame.Angles(0, st.ang, 0) * CFrame.new(-W / 2, HH / 2, 0)
			door.CFrame = cf
			handle.CFrame = cf * CFrame.new(-W / 2 + 0.5, 0, -0.5)
			for i = 1, #mags do
				local m = mags[i]
				if m[1].Parent and st.off == 0 then
					local o = m[2] + Vector3.new(0, math.sin(t * 30 + i) * 0.08 * st.wob, -0.5)
					local r = CFrame.new()
					if m[3] == "disc" then
						r = CFrame.Angles(0, math.pi / 2, 0)
					elseif type(m[3]) == "number" then
						r = CFrame.Angles(0, 0, m[3])
					end
					m[1].CFrame = cf * CFrame.new(o) * r
				end
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.y = (-HH - 1) * (1 - S.ease.back(a))
		end)
		S.fx("uproot", { pos = Hp, r = 2.5 })
		S.say(Hp + UP * 9, "MANCA UNA CALAMITA!", cR, 0.8)
		S.warn(P, 3, 0.7, c)
		S.seq({
			{ 0.3, function()
				st.wob = 1
				S.fx("force", { c = c, mode = "pull", pos = Hp + UP * 3, r = 6, time = 0.5 })
			end },
			{ 0.72, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLAC!", c = cR, size = 1.2 })
				S.hit(u, Hp, 3.6, 4 * k, { knock = -14, stun = 1.1, fx = item.fx, bag = bag })
				st.wob = 0.3
			end },
			{ 1.05, function()
				S.say(door, "CHI APRE IL FRIGO?!", cD, 0.7)
				S.warn(P, 3.6, 0.65, c)
				st.wob = 1.5
			end },
			{ 1.6, function()
				S.anim(0.25, function(a)
					st.ang = -1.9 * S.ease.back(a)
				end)
			end },
			{ 1.72, function()
				if not u.alive then
					return
				end
				local hinge = (look * CFrame.new(W / 2, 0, 0)).Position
				S.show("label", P + UP * 7, { tx = "SBLAM!", c = c, size = 1.4 })
				S.shake(P, 0.6)
				st.off = 1
				for i = 1, #mags do
					local m = mags[i][1]
					if m.Parent then
						S.fly(m, m.Position, P + Vector3.new(math.random() * 8 - 4, 0.3, math.random() * 8 - 4), 0.5, 4)
					end
				end
				S.hit(u, hinge, 6, 9 * k, { knock = 34, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				S.anim(0.25, function(a)
					st.ang = -1.9 * (1 - a)
				end)
			end },
			{ 2.75, function()
				S.anim(0.4, function(a)
					st.y = (-HH - 1) * a * a
				end)
				for i = 1, #mags do
					S.fade(mags[i][1], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.frigoT or 0) then
				return
			end
			fridge(ps, item, w)
		end,
	}
end
