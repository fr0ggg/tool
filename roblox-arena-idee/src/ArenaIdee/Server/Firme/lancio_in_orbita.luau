-- SPEDIRE IN ORBITA (stella R, melee): i montanti col guantone restano. Al primo colpo e poi ogni quattro,
-- accanto al nemico spunta da terra una torre bianca e blu tutta tacche, come il "misura la tua forza" delle
-- giostre, ma con le scritte NUVOLE, LUNA e ORBITA. Sotto il nemico si accende il bersaglio (l'avviso) e un
-- guantone gigante sbuca da terra: un colpo di prova, il cursore arriva solo a NUVOLE, "RIPROVA!". Il
-- guantone si ricarica, "MONTANTE!": il nemico vola su, il cursore schizza in cima e suona il campanello,
-- "DING! ORBITA!", e lassu' brilla una stellina.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 90, 210)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local RED = Color3.fromRGB(225, 40, 50)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local TH = 14

	local function striker(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.orbT = G.now() + 3.5
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or BLUE
		local c = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local T = P + d:Cross(UP) * 4.5
		local L = 3.6
		local tower = S.part({ size = Vector3.new(1.3, TH, 1.3), color = WHITE, life = L })
		local bands = {}
		for i = 1, 3 do
			bands[i] = S.part({ size = Vector3.new(1.45, 0.5, 1.45), color = cG, neon = true, life = L })
		end
		local puck = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.2, 2.2), color = RED, life = L })
		local bell = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = GOLD, mat = "Metal", life = L })
		local glove = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = RED, life = L })
		local thumb = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = RED, life = L })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(2, 2.6, 2.6), color = WHITE, life = L })
		-- ty = torre (sale da terra), py = altezza del cursore, gy = guantone (sotto terra = -5)
		local st = { ty = -TH, py = 0.5, gy = -5 }
		local HS = { 4.5, 8.5, 12.5 }
		S.loop(function()
			if not tower.Parent then
				return false
			end
			local b = T + UP * st.ty
			tower.CFrame = CFrame.new(b + UP * TH / 2)
			for i = 1, 3 do
				bands[i].CFrame = CFrame.new(b + UP * HS[i])
			end
			puck.CFrame = CFrame.new(b + UP * st.py) * CFrame.Angles(0, 0, math.pi / 2)
			bell.CFrame = CFrame.new(b + UP * (TH + 0.8))
			local g = P + UP * st.gy
			glove.CFrame = CFrame.new(g)
			thumb.CFrame = CFrame.new(g + d * 1.6 + UP * -0.4)
			cuff.CFrame = CFrame.new(g - UP * 2.2) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		local function punch(h, done)
			S.anim(0.14, function(a)
				st.gy = -5 + (5 + h) * S.ease.out(a)
			end, function()
				done()
				S.anim(0.35, function(a)
					st.gy = h - (h + 5) * a
				end)
			end)
		end
		S.anim(0.35, function(a)
			st.ty = -TH * (1 - S.ease.back(a))
		end)
		S.say(T + UP * (TH + 3), "QUANTO IN ALTO?", cG, 0.8)
		S.warn(P, 3.2, 0.7, c)
		S.seq({
			{ 0.4, function()
				local names = { "NUVOLE", "LUNA", "ORBITA" }
				for i = 1, 3 do
					S.say(T + UP * HS[i] + d * -1.2, names[i], cG, 2.6)
				end
			end },
			{ 0.75, function()
				punch(1, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "PROVA...", c = WHITE, size = 0.9 })
					S.hit(u, P, 3.2, 4 * k, { knock = 4, up = 10, fx = item.fx, bag = bag })
					S.anim(0.6, function(a)
						st.py = 0.5 + 4 * math.sin(a * math.pi)
					end)
				end)
			end },
			{ 1.45, function()
				S.say(bell, "RIPROVA!", GOLD, 0.6)
				S.warn(P, 3.5, 0.85, c)
				S.shake(P, 0.2)
			end },
			{ 2.3, function()
				punch(5, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "MONTANTE!", c = RED, size = 1.4 })
					S.fx("jump", { c = cG, pos = P })
					S.hit(u, P, 3.5, 10 * k, { knock = 6, up = 45, fx = item.fx, bag = bag })
					S.anim(0.45, function(a)
						st.py = 0.5 + (TH - 0.5) * S.ease.out(a)
					end, function()
						S.show("label", T + UP * (TH + 3), { tx = "DING! ORBITA!", c = GOLD, size = 1.3 })
						S.show("sparkle", bell, { c = GOLD, n = 10 })
						S.show("glyphs", P + UP * 26, { tx = "*", c = GOLD, mode = "spin", n = 3 })
					end)
				end)
			end },
			{ 3.1, function()
				S.anim(0.4, function(a)
					st.ty = -TH * a
					st.py = 0.5
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.orbT or 0) then
				return
			end
			striker(ps, item, w)
		end,
	}
end
