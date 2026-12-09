-- SFIDA (stella T, buff): sfida accettata, ogni colpo che dai ti ridà un po' di vita, come sempre. In piu' parte
-- la GARA DELLE BIGLIE come in spiaggia: per terra si scava da sola una pista a spirale che finisce proprio
-- sotto il nemico, dove sventola una bandierina (il traguardo e' l'avviso). "TI SFIDO: LA MIA CONTRO LA TUA!".
-- Due biglie giganti, una rossa e una d'oro, corrono lungo la spirale sorpassandosi, "SORPASSO!", "NO, IO!",
-- e arrivano al centro nello stesso istante facendolo saltare in aria: "PAREGGIO! RIVINCITA?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local SAND = Color3.fromRGB(215, 185, 130)
	local NM, R0, TURNS = 16, 9, 1.6

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local a0 = math.atan2(-d.Z, -d.X)
		local L = 3.8
		-- punto della spirale (s = 0 fuori, s = 1 al centro)
		local function spot(s, lane)
			local an = a0 + s * TURNS * 2 * math.pi
			local r = R0 * (1 - s) + lane
			return S.ground(P + Vector3.new(math.cos(an), 0, math.sin(an)) * math.max(r, 0))
		end
		local mk = {}
		for i = 1, NM do
			local s = (i - 1) / NM
			local a, b = spot(s, 0), spot(s + 0.5 / NM, 0)
			mk[i] = S.part({ size = Vector3.new(1.8, 0.2, (b - a).Magnitude * 2 + 0.4), color = SAND, mat = "Sand", transp = 1, life = L })
			mk[i].CFrame = CFrame.lookAt(a + UP * 0.1, b + UP * 0.1)
		end
		local pole = S.part({ size = Vector3.new(0.2, 4, 0.2), color = Color3.fromRGB(240, 240, 240), life = L, pos = P + UP * 2 + d * 2.6 })
		local flag = S.part({ size = Vector3.new(0.1, 1.2, 1.8), color = c1, life = L })
		local mb = {}
		for i = 1, 2 do
			mb[i] = { s = 0, p = spot(0, 0), seen = {}, b = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = i == 1 and c1 or c2, mat = "Glass", transp = 0.15, life = L }) }
		end
		local st = { go = false, y = 0 }
		S.loop(function(dt, t)
			if not flag.Parent then
				return false
			end
			flag.CFrame = CFrame.new(P + UP * 3.4 + d * 2.6) * CFrame.Angles(0, math.sin(t * 6) * 0.3, 0) * CFrame.new(0, 0, 0.9)
			for i = 1, 2 do
				local m = mb[i]
				local np = spot(m.s, i == 1 and 0.45 or -0.45) + UP * (0.85 + st.y)
				if st.go and u.alive and m.s > 0.7 then
					S.sweep(u, m.p, np, 0.8, 2 * k, { knock = 4, fx = item.fx, bag = bag }, m.seen)
				end
				m.b.CFrame = CFrame.new(np) * CFrame.Angles(t * 8, 0, t * 5)
				m.p = np
			end
			return u.alive
		end, L)
		-- la pista si scava da fuori verso il centro
		S.anim(0.5, function(a)
			local n = math.floor(a * NM + 0.5)
			for i = 1, n do
				mk[i].Transparency = 0
			end
		end)
		S.say(u.model, "TI SFIDO: LA MIA CONTRO LA TUA!", c1, 1)
		S.warn(P, 3.4, 2.4, c)
		S.seq({
			{ 0.6, function()
				st.go = true
				-- la rossa parte forte e poi cala, la d'oro parte piano e recupera: arrivano insieme
				S.anim(2.0, function(a)
					mb[1].s = math.min(1, a + math.sin(a * math.pi) * 0.12)
					mb[2].s = math.min(1, a - math.sin(a * math.pi) * 0.12 + math.sin(a * math.pi * 2) * 0.05)
				end)
			end },
			{ 1.1, function()
				S.show("label", mb[1].p + UP * 3, { tx = "SORPASSO!", c = c1, size = 0.8 })
			end },
			{ 1.7, function()
				S.show("label", mb[2].p + UP * 3, { tx = "NO, IO!", c = c2, size = 0.8 })
			end },
			{ 2.0, function()
				S.warn(P, 3.6, 0.6, c)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "TOC!", c = c2, size = 1.4 })
				S.show("confetti", P + UP * 3, { c = c1, c2 = c2, n = 12 })
				S.hit(u, P, 3.6, 9 * k, { knock = 6, up = 30, fx = item.fx, bag = bag })
				S.anim(0.5, function(a)
					st.y = 6 * a * (1 - a) * 2
				end)
			end },
			{ 3.0, function()
				S.say(P + UP * 6, "PAREGGIO! RIVINCITA?", c2, 0.8)
			end },
			{ 3.4, function()
				S.fade(pole, 0.3)
				S.fade(flag, 0.3)
				for i = 1, 2 do
					S.fade(mb[i].b, 0.3)
				end
				for i = 1, NM do
					S.fade(mk[i], 0.3)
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
			G.after(0.2, function()
				go(ps, item)
			end, "sfida")
		end,
	}
end
