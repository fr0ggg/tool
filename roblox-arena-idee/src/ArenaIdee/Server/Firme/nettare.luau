-- NETTARE (stella S, buff): la bevanda dei colibri' ti rigenera e ti fa saltare piu' in alto, come sempre.
-- In piu' accanto al nemico sboccia un fiore a campanella con una goccia d'oro dentro, e arriva un COLIBRI'
-- ronzante che ci infila il becco lungo: "SLURP! SLURP! SLURP!", mentre la barra dello zucchero si riempie.
-- Pieno di zucchero, "ZUCCHERO A MILLE!", sfreccia attorno al nemico disegnando degli otto velocissimi e gli
-- passa addosso a ogni incrocio (il cerchio e' l'avviso). Alla fine torna da te volando all'indietro: "ZIIIP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BIRD = Color3.fromRGB(40, 170, 120)
	local THROAT = Color3.fromRGB(230, 60, 110)
	local BELL = Color3.fromRGB(250, 120, 170)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local INK = Color3.fromRGB(20, 20, 25)
	local STEM = Color3.fromRGB(80, 150, 60)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cN = item.colors[1] or GOLD
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Fl = S.ground(P + side * 6)
		local bellPos = Fl + UP * 3.6
		local L = 3.5
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.4, 0.4), color = STEM, life = L, cf = CFrame.new(Fl + UP * 1.7) * CFrame.Angles(0, 0, math.pi / 2) })
		local bell = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.8, 2.4), color = BELL, mat = "Fabric", life = L, cf = CFrame.new(bellPos) })
		local drop = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cN, neon = true, life = L, cf = CFrame.new(bellPos + UP * 1.2) })
		local body = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 2), color = BIRD, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = THROAT, life = L })
		local beak = S.part({ size = Vector3.new(0.12, 0.12, 1.8), color = INK, life = L })
		local eye = S.part({ shape = "Ball", size = Vector3.new(0.25, 0.25, 0.25), color = INK, life = L })
		local wings = {}
		for i = 1, 2 do
			wings[i] = S.part({ size = Vector3.new(2, 0.08, 0.8), color = BIRD, transp = 0.3, life = L })
		end
		local start = G.pos(u) + UP * 4
		local sip = bellPos - side * 2.6 + UP * 0.4
		-- pos = dove sta, look = verso dove guarda, bob = becco nel fiore
		local st = { pos = start, look = side, bob = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local p = st.pos + UP * math.sin(t * 9) * 0.15
			local cf = CFrame.lookAt(p, p + st.look) * CFrame.new(0, 0, -st.bob)
			body.CFrame = cf
			head.CFrame = cf * CFrame.new(0, 0.3, -1.1)
			beak.CFrame = cf * CFrame.new(0, 0.3, -2.3)
			eye.CFrame = cf * CFrame.new(0.35, 0.5, -1.3)
			local fl = math.sin(t * 70) * 0.9
			wings[1].CFrame = cf * CFrame.new(0.5, 0.4, 0) * CFrame.Angles(0, 0, fl) * CFrame.new(1, 0, 0)
			wings[2].CFrame = cf * CFrame.new(-0.5, 0.4, 0) * CFrame.Angles(0, 0, -fl) * CFrame.new(-1, 0, 0)
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.pos = start:Lerp(sip, S.ease.out(a))
		end, function()
			st.look = side
			S.show("meter", bellPos + UP * 4, { tx = "ZUCCHERO", c = cN, dur = 0.9 })
		end)
		for j = 1, 3 do
			S.seq({
				{ 0.4 + j * 0.25, function()
					S.say(bell, "SLURP!", cN, 0.3)
					S.anim(0.2, function(a)
						st.bob = 0.6 * math.sin(a * math.pi)
					end)
					local s = 1.2 * (1 - j / 3) + 0.05
					drop.Size = Vector3.new(s, s, s)
				end },
			})
		end
		S.warn(P, 4, 1.8, c)
		S.seq({
			{ 1.15, function()
				S.say(body, "ZUCCHERO A MILLE!", cG, 0.8)
				S.show("sparkle", st.pos, { c = cN, n = 8 })
				local from = st.pos
				S.anim(0.4, function(a)
					st.pos = from:Lerp(P + UP * 3.5, S.ease.inOut(a))
					st.look = G.flatDir(from, P)
				end)
			end },
			{ 1.75, function()
				S.warn(P, 4, 1.1, c)
			end },
			{ 1.6, function()
				-- otto orizzontale (lemniscata): passa dal centro a ogni mezzo giro
				local seen, prev, last = {}, 0, st.pos
				S.anim(1.2, function(a)
					local w = a * 1.2 * math.pi * 2 / 0.6
					local s = math.sin(w)
					local p = P + UP * 3.5 + d * (6 * s) + side * (6 * s * math.cos(w))
					if (s >= 0) ~= (prev >= 0) then
						seen = {}
					end
					prev = s
					local v = p - last
					if v.Magnitude > 0.01 then
						st.look = v.Unit
					end
					st.pos = p
					if u.alive then
						S.sweep(u, last, p, 2.4, 2.5 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
					end
					last = p
				end)
			end },
			{ 2.85, function()
				S.say(body, "ZIIIP!", cG, 0.6)
				local from = st.pos
				local home = G.pos(u) + UP * 4
				st.look = G.flatDir(home, from)
				S.anim(0.4, function(a)
					st.pos = from:Lerp(home, a)
				end)
				S.fade(bell, 0.3)
				S.fade(stem, 0.3)
				S.fade(drop, 0.3)
			end },
			{ 3.25, function()
				for _, p in ipairs({ body, head, beak, eye, wings[1], wings[2] }) do
					S.fade(p, 0.2)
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
			end, "nettare")
		end,
	}
end
