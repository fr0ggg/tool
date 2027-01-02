-- CIELO A PECORELLE (stella M, summon): le nuvolette a pecorella scendono e caricano a testate come sempre.
-- In piu' altre tre pecorelle di nuvola si mettono in fila davanti al nemico e giocano alla CAVALLINA... ma la
-- cavallina e' lui! "UNA!", "DUE!": una alla volta prendono la rincorsa e gli saltano sopra, rimbalzandogli
-- sulla testa a pancia piena, "BEEE-BOING!" (il cerchio e' l'avviso). La terza, la piu' cicciona, non salta
-- oltre: gli si siede addosso, diventa grigia e gli scarica in testa un acquazzone: "TRE... SCROSCIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOL = Color3.fromRGB(250, 250, 255)
	local FACE = Color3.fromRGB(70, 70, 80)
	local RAIN = Color3.fromRGB(110, 150, 210)
	local WORDS = { "UNA!", "DUE!", "TRE..." }

	local function leapfrog(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WOOL
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.6
		local sheep = {}
		for i = 1, 3 do
			local g = (i == 3) and 1.35 or 1
			sheep[i] = {
				g = g,
				x = -7 - (i - 1) * 3,
				y = 0,
				parts = {
					S.part({ shape = "Ball", size = Vector3.new(2.2, 2, 2.2) * g, color = cW, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7) * g, color = cW, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7) * g, color = cW, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.9, 1, 1.1) * g, color = FACE, life = L }),
					S.part({ size = Vector3.new(1.4, 0.2, 0.35) * g, color = FACE, life = L }),
				},
			}
		end
		local st = { on = true }
		S.loop(function(dt, t)
			if not (st.on and sheep[1].parts[1].Parent) then
				return false
			end
			for i = 1, 3 do
				local s = sheep[i]
				local g = s.g
				local p = P + d * s.x + UP * (3 + s.y + math.sin(t * 6 + i) * 0.15)
				local cf = CFrame.lookAt(p, p + d)
				local q = s.parts
				q[1].CFrame = cf
				q[2].CFrame = cf * CFrame.new(-0.8 * g, 0.5 * g, 0.5 * g)
				q[3].CFrame = cf * CFrame.new(0.8 * g, 0.5 * g, 0.5 * g)
				q[4].CFrame = cf * CFrame.new(0, 0.2 * g, -1.3 * g)
				q[5].CFrame = cf * CFrame.new(0, 0.55 * g, -1.2 * g) * CFrame.Angles(0, 0, math.sin(t * 8 + i) * 0.3)
			end
			return S.alive(rec)
		end, L)
		local function hop(i, over)
			local s = sheep[i]
			local x0 = s.x
			S.say(s.parts[1], WORDS[i], cW, 0.5)
			S.anim(0.45, function(a)
				if over then
					s.x = x0 + (7 - x0) * a
					s.y = 3 * math.sin(a * math.pi) + 1.2 * a
				else
					s.x = x0 * (1 - a)
					s.y = 5 * math.sin(a * math.pi * 0.5) - 3 * a * a + 2
				end
			end)
		end
		S.warn(P, 3.4, 1.0, c)
		S.say(P + UP * 9, "A CAVALLINA!", cW, 0.6)
		S.seq({
			{ 0.55, function()
				hop(1, true)
			end },
			{ 0.78, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "BEEE-BOING!", c = cW, size = 1 })
				S.hit(u, P, 3.4, 3 * k, { knock = 0, up = 6, fx = item.fx, bag = rec })
				sheep[2].x = -7
				sheep[3].x = -10
			end },
			{ 0.95, function()
				hop(2, true)
				S.warn(P, 3.4, 0.6, c)
			end },
			{ 1.18, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "BEEE-BOING!", c = cW, size = 1 })
				S.hit(u, P, 3.4, 3 * k, { knock = 0, up = 6, fx = item.fx, bag = rec })
				sheep[3].x = -7
			end },
			{ 1.3, function()
				S.warn(P, 4.2, 0.85, RAIN)
			end },
			{ 1.6, function()
				hop(3, false)
			end },
			{ 2.05, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local s = sheep[3]
				for j = 1, 3 do
					s.parts[j].Color = Color3.fromRGB(140, 145, 160)
				end
				S.show("label", P + UP * 9, { tx = "SCROSCIO!", c = RAIN, size = 1.3 })
				S.show("glyphs", P + UP * 6, { tx = "|", c = RAIN, n = 14 })
				S.fx("cloud", { c = RAIN, pos = P + UP * 6, r = 4, time = 0.8 })
				S.hit(u, P, 4.2, 8 * k, { knock = 12, stun = 0.6, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 2.7, function()
				for i = 1, 3 do
					for j = 1, 5 do
						S.fade(sheep[i].parts[j], 0.5)
					end
				end
			end },
			{ 3.3, function()
				st.on = false
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.35, function()
				leapfrog(rec)
			end, "cielo_a_pecorelle")
		end,
	}
end
