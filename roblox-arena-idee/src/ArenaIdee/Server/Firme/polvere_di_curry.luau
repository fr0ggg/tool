-- POLVERE DI CURRY (stella P, force): la nuvola di spezie che soffia via resta. Al primo uso e poi ogni tre,
-- sopra il nemico la polvere dorata si raccoglie in due DITA GIGANTI, pollice e indice, come quelle di un
-- cuoco: "UN PIZZICO...". Le dita si aprono, scendono (il cerchio e' l'avviso) e "PIC!" lo pizzicano e lo
-- sollevano. Poi si strofinano fra loro e gli fanno piovere addosso la spezia: "...QUANTO BASTA!". Chi resta
-- sotto la pioggia dorata scotta e gira a vuoto. Le dita salutano e tornano polvere: "PERFETTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OCHRE = Color3.fromRGB(215, 150, 40)
	local YELLOW = Color3.fromRGB(250, 205, 60)

	local function pinch(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.curT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or OCHRE
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.2
		local fingers, tips = {}, {}
		for i = 1, 2 do
			fingers[i] = S.part({ size = Vector3.new(1.5, 5.4, 1.5), color = cO, mat = "Sand", transp = 1, life = L })
			tips[i] = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = cY, mat = "Sand", transp = 1, life = L })
		end
		local knuckle = S.part({ size = Vector3.new(3.2, 1.6, 1.8), color = cO, mat = "Sand", transp = 1, life = L })
		local st = { y = 15, open = 0.85, rub = 0, vis = 1 }
		S.loop(function(dt, t)
			if not knuckle.Parent then
				return false
			end
			local base = S.face(P + UP * st.y, d)
			knuckle.CFrame = base * CFrame.new(0, 0.4, 0)
			knuckle.Transparency = st.vis
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				local rub = st.rub * math.sin(t * 30) * sx
				local F = base * CFrame.new(sx * 0.9, 0, 0) * CFrame.Angles(rub, 0, sx * st.open) * CFrame.new(0, -2.7, 0)
				fingers[i].CFrame = F
				tips[i].CFrame = F * CFrame.new(0, -2.6, 0)
				fingers[i].Transparency = st.vis
				tips[i].Transparency = st.vis
			end
			return true
		end, L)
		S.show("smoke", P + UP * 14, { c = cY, n = 6 })
		S.say(P + UP * 17, "UN PIZZICO...", cO, 0.8)
		S.warn(P, 3.2, 0.85, c)
		S.anim(0.8, function(a)
			st.vis = 1 - 0.85 * math.min(1, a * 2)
			st.y = 15 - 9 * S.ease.out(a)
		end)
		S.seq({
			{ 0.9, function()
				S.anim(0.12, function(a)
					st.open = 0.85 - 0.75 * a
				end)
			end },
			{ 1.02, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PIC!", c = cY, size = 1 })
				S.hit(u, P, 3.2, 4 * k, { up = 18, stun = 0.4, fx = item.fx, bag = bag })
				S.anim(0.35, function(a)
					st.y = 6 + 3 * S.ease.out(a)
				end)
			end },
			{ 1.45, function()
				st.rub = 0.25
				S.warn(P, 5, 0.7, c)
				S.say(P + UP * 13, "...QUANTO BASTA!", cO, 0.8)
				S.show("glyphs", P + UP * 7, { tx = "*.", c = cY, mode = "rain", n = 14, r = 4, dur = 0.8 })
				S.show("smoke", P + UP * 4, { c = cO, n = 5 })
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				st.rub = 0
				S.fx("cloud", { c = cY, pos = P, r = 5, time = 1 })
				S.hit(u, P, 5, 7 * k, { knock = 6, fx = item.fx, bag = bag })
				for _, t in ipairs(S.targets(u.team, P, 5)) do
					S.status(t, "confuse", 1.5)
				end
			end },
			{ 2.45, function()
				S.say(knuckle, "PERFETTO!", cY, 0.5)
				S.anim(0.25, function(a)
					st.open = 0.1 + 0.6 * math.sin(a * math.pi)
				end)
			end },
			{ 2.75, function()
				S.show("smoke", P + UP * 9, { c = cY, n = 6 })
				S.anim(0.4, function(a)
					st.vis = 0.15 + 0.85 * a
					st.y = 9 + 3 * a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.curT or 0) then
				return
			end
			pinch(ps, item, w)
		end,
	}
end
