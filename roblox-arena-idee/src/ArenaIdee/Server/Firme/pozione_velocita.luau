-- POZIONE DI VELOCITA' (stella H, potere): una sorsata e corri come il vento, come sempre. In piu' sei cosi'
-- veloce che fai ANDATA E RITORNO dai posti piu' lontani in un lampo: "FFFT!", una scia gialla sparisce
-- all'orizzonte e un attimo dopo sei gia' qui con un ricordino da tirare al nemico (il cerchio e' l'avviso):
-- una palla di neve "DALLA MONTAGNA!", una manciata d'onda "DAL MARE!" e una pigna gigante "DAL BOSCO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 225, 60)
	local SKY = Color3.fromRGB(120, 210, 255)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local CONE = Color3.fromRGB(120, 75, 40)

	local function streak(a, b, c)
		local s = S.part({ size = Vector3.new(0.7, 0.7, math.max(1, (b - a).Magnitude)), cf = CFrame.lookAt((a + b) / 2, b), color = c, neon = true, transp = 0.2, life = 0.5, shadow = false })
		S.fade(s, 0.35)
	end

	local function trip(u, ps, item, st, n)
		if not (u.alive and st.P) then
			return
		end
		local c = G.fxColor(item.fx, item.colors[1] or YELLOW)
		local O = G.pos(u)
		local away = Vector3.new(math.cos(n * 2.1), 0, math.sin(n * 2.1))
		local far = O + away * 45 + UP * 2
		streak(O + UP * 2, far, c)
		S.show("smoke", O, { c = c, n = 5, r = 1.5 })
		S.show("label", O + UP * 5, { tx = "FFFT!", c = c, size = 0.7 })
		G.after(0.3, function()
			if u.alive then
				streak(far, G.pos(u) + UP * 2, c)
				S.show("label", G.pos(u) + UP * 5, { tx = "ZOOM!", c = c, size = 0.7 })
			end
		end, "pozione ritorno")
	end

	local function souvenir(u, item, st, spec)
		if not (u.alive and st.P) then
			return
		end
		local P = st.P
		local from = G.pos(u) + st.d * 2 + UP * 3
		local obj = S.part({ shape = "Ball", size = spec.size, color = spec.color, mat = spec.mat, transp = spec.transp or 0, life = 2 })
		obj.CFrame = CFrame.new(from)
		S.say(u.model, spec.tx, item.colors[1] or YELLOW, 0.7)
		S.warn(P, spec.r, 0.75, spec.color)
		S.fly(obj, from, P + UP * 1, 0.7, spec.arc, function()
			S.remove(obj)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 5, { tx = spec.hit, c = spec.color, size = spec.big and 1.3 or 0.9 })
			S.show("props", P + UP, { mode = spec.mode, c = spec.color, c2 = spec.c2, n = 10, size = 0.5 })
			S.hit(u, P, spec.r, spec.dmg * S.mul(item), { knock = spec.knock, up = spec.up, slow = spec.slow, fx = item.fx, bag = st.bag })
			if spec.big then
				S.shake(P, 0.5)
				S.fx("thud", { pos = P, r = 3.5 })
			end
		end, 1)
	end

	local function rush(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local cSea = item.colors[3] or SKY
		local st = { bag = { item = item } }
		S.say(u.model, "SLURP! ANDATA E RITORNO!", item.colors[1] or YELLOW, 0.7)
		local goods = {
			{ tx = "DALLA MONTAGNA!", hit = "SPLAF!", size = Vector3.new(1.8, 1.8, 1.8), color = SNOW, mat = "Snow", mode = "ball", c2 = SKY, r = 3.5, dmg = 3, knock = 4, slow = 1.5, arc = 5 },
			{ tx = "DAL MARE!", hit = "SPLASH!", size = Vector3.new(2.4, 1.8, 2.4), color = cSea, mat = "Glass", transp = 0.3, mode = "ball", c2 = SNOW, r = 4, dmg = 3, knock = 14, arc = 4 },
			{ tx = "DAL BOSCO!", hit = "TONF!", size = Vector3.new(2.2, 3, 2.2), color = CONE, mat = "Wood", mode = "wedge", c2 = Color3.fromRGB(60, 120, 50), r = 4, dmg = 7, knock = 12, up = 22, arc = 8, big = true },
		}
		S.seq({
			{ 0.2, function()
				local e = u.alive and S.enemy(u, 50)
				st.P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				st.d = G.flatDir(G.pos(u), st.P)
				if st.d.Magnitude < 0.1 then
					st.d = S.dir(u, ps.aim)
				end
				trip(u, ps, item, st, 1)
			end },
			{ 0.55, function()
				souvenir(u, item, st, goods[1])
			end },
			{ 1.25, function()
				trip(u, ps, item, st, 2)
			end },
			{ 1.6, function()
				souvenir(u, item, st, goods[2])
			end },
			{ 2.3, function()
				trip(u, ps, item, st, 3)
			end },
			{ 2.65, function()
				souvenir(u, item, st, goods[3])
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rush(ps, item)
		end,
	}
end
