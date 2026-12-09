-- UN DUE TRE STELLA (stella R, aura): chi ti sta vicino resta congelato, come sempre. In piu' dietro al
-- nemico spunta una STELLA gialla con le gambette che gli gira le spalle e conta: "UN... DUE... TRE...".
-- Poi si gira di scatto: "STELLA!" e chi e' nel cerchio resta fermo come una statuina. Ma la stella l'ha
-- visto tremare: "TI SEI MOSSO! TORNA ALLA PARTENZA!", fa un saltello e con una soffiata lo rispedisce
-- dietro la riga di gesso. Nessuno esce dal gioco: si ricomincia!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 50)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local INK = Color3.fromRGB(40, 35, 30)
	local CHALK = Color3.fromRGB(235, 240, 250)

	local function play(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YELLOW
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local home = P + d * 7
		local body = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cY, life = L })
		local pts = {}
		for i = 1, 5 do
			pts[i] = S.part({ size = Vector3.new(0.9, 2, 0.6), color = cY, life = L })
		end
		local eyes = { S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = INK, life = L }), S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = INK, life = L }) }
		local mouth = S.part({ size = Vector3.new(0.8, 0.15, 0.1), color = INK, life = L })
		local legs = { S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = cW, life = L }), S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = cW, life = L }) }
		local st = { yaw = 0, hop = 0, off = 0, rise = 0, wob = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and body.Parent) then
				return false
			end
			-- yaw 0 = spalle al nemico, yaw pi = lo guarda in faccia
			local look = d * math.cos(st.yaw) + side * math.sin(st.yaw)
			local base = home - d * st.off + UP * (-3 + 3 * st.rise)
			local C = base + UP * (3.6 + st.hop)
			local F = CFrame.lookAt(C, C + look) * CFrame.Angles(0, 0, math.sin(t * 7) * 0.08 * st.wob)
			body.CFrame = F
			for i = 1, 5 do
				pts[i].CFrame = F * CFrame.Angles(0, 0, i * math.pi * 2 / 5) * CFrame.new(0, 1.6, 0)
			end
			eyes[1].CFrame = F * CFrame.new(-0.4, 0.3, -1)
			eyes[2].CFrame = F * CFrame.new(0.4, 0.3, -1)
			mouth.CFrame = F * CFrame.new(0, -0.35, -1.05)
			for j = 1, 2 do
				local sx = (j == 1) and -0.45 or 0.45
				local sw = math.sin(t * 12 + j * math.pi) * 0.3 * st.wob
				legs[j].CFrame = CFrame.lookAt(base + UP * 1.6, base + UP * 1.6 + look) * CFrame.new(sx, 0, 0) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -0.8, 0)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.warn(P, 6, 1.15, c)
		local counts = { "UN...", "DUE...", "TRE..." }
		for i = 1, 3 do
			G.after(0.15 + i * 0.25, function()
				S.show("label", home + UP * (7 + i * 0.4), { tx = counts[i], c = cY, size = 0.7 + i * 0.1 })
			end, "stella conta")
		end
		S.seq({
			{ 1.0, function()
				S.anim(0.15, function(a)
					st.yaw = math.pi * a
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.show("label", home + UP * 9, { tx = "STELLA!", c = cY, size = 1.5 })
				S.show("sparkle", P + UP * 3, { c = cW, n = 10, r = 4 })
				S.fx("pulse", { c = c, pos = P, r = 6 })
				S.hit(u, P, 6, 5 * k, { knock = 0, freeze = 1.2, fx = item.fx, bag = bag })
				S.show("glyphs", P + UP * 4, { tx = "★", c = cY, n = 5, mode = "orbit", r = 2 })
			end },
			{ 1.6, function()
				st.wob = 1
				S.say(home + UP * 8, "TI SEI MOSSO! TORNA ALLA PARTENZA!", cY, 1.1)
				local P2 = S.ground(G.pos(e))
				st.P2 = P2
				local line = S.part({ size = Vector3.new(9, 0.12, 0.6), color = CHALK, mat = "Concrete", life = 1.8 })
				line.CFrame = S.face(P2 - d * 9 + UP * 0.08, side)
				S.warn(P2, 5, 0.7, c)
				S.anim(0.6, function(a)
					st.off = 3 * a
					st.hop = math.abs(math.sin(a * math.pi * 2)) * 1.4
				end)
			end },
			{ 2.3, function()
				if not (u.alive and st.P2) then
					return
				end
				local P2 = st.P2; print("DBG push", e.alive, (G.pos(e) - P2).Magnitude, (G.pos(e)-(P2+d*2)).Magnitude, bag.sceneDmg)
				S.show("label", P2 + UP * 7, { tx = "FIUUU!", c = cW, size = 1.1 })
				S.fx("cone", { c = cW, dir = -d, from = home - d * 3 + UP * 3, range = 10 })
				-- il centro del colpo sta fra lui e la stella: la spinta lo manda verso la partenza
				S.hit(u, P2 + d * 2, 5.5, 8 * k, { knock = 40, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				st.on = false
				S.show("confetti", home + UP * 4, { c = cY, c2 = cW, n = 12 })
				S.fade(body, 0.4)
				S.fade(mouth, 0.4)
				for i = 1, 5 do
					S.fade(pts[i], 0.4)
				end
				for j = 1, 2 do
					S.fade(eyes[j], 0.4)
					S.fade(legs[j], 0.4)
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
				play(ps, item)
			end, "un_due_tre_stella")
		end,
	}
end
