-- RAGGI DALLE MANI (stella Q, beam): il raggione largo che respinge resta. Al primo colpo e poi ogni terzo
-- le tue mani diventano due pennelli di luce colorata e DISEGNANO IN ARIA sopra il nemico, tratto dopo
-- tratto, una gigantesca faccina sorridente: cerchio, occhi, sorriso. "TA-DAN!": la faccina fa l'occhiolino,
-- poi cade di piatto sul nemico come un timbro, "SMACK!", rimbalza ("BOING!") e svanisce in coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 90, 200)
	local CYAN = Color3.fromRGB(80, 230, 255)
	local GOLD = Color3.fromRGB(255, 220, 70)
	local SEG = 12
	local R = 4

	local function doodle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.doodleBusy = G.now() + 2.8
		local k = S.mul(item)
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or CYAN
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		-- i pezzi del disegno, in coordinate della faccina (piano X/Y)
		local rel, parts = {}, {}
		local segL = 2 * math.pi * R / SEG + 0.2
		for i = 1, SEG do
			local a = (i - 0.5) * math.pi * 2 / SEG
			rel[i] = CFrame.new(math.cos(a) * R, math.sin(a) * R, 0) * CFrame.Angles(0, 0, a)
			parts[i] = S.part({ size = Vector3.new(0.5, segL, 0.5), color = (i % 2 == 0) and c1 or c2, neon = true, transp = 1, life = 2.8 })
		end
		rel[SEG + 1] = CFrame.new(-1.4, 1.2, 0)
		parts[SEG + 1] = S.part({ shape = "Ball", size = Vector3.new(1, 1.4, 0.5), color = c1, neon = true, transp = 1, life = 2.8 })
		rel[SEG + 2] = CFrame.new(1.4, 1.2, 0)
		parts[SEG + 2] = S.part({ shape = "Ball", size = Vector3.new(1, 1.4, 0.5), color = c2, neon = true, transp = 1, life = 2.8 })
		for j = 0, 2 do
			local a = -math.pi / 2 + (j - 1) * 0.6
			rel[SEG + 3 + j] = CFrame.new(math.cos(a) * 2.2, math.sin(a) * 2.2 + 0.2, 0) * CFrame.Angles(0, 0, a + math.pi / 2)
			parts[SEG + 3 + j] = S.part({ size = Vector3.new(1.5, 0.45, 0.5), color = GOLD, neon = true, transp = 1, life = 2.8 })
		end
		local st = { h = 10, flat = 0, wink = 1 }
		S.loop(function()
			if not parts[1].Parent then
				return false
			end
			local C = P + UP * (st.h + 0.3)
			local pv = CFrame.lookAt(C, C + d) * CFrame.Angles(-math.pi / 2 * st.flat, 0, 0)
			for i = 1, #parts do
				local r = rel[i]
				if i == SEG + 2 then
					-- l'occhio destro fa l'occhiolino
					parts[i].Size = Vector3.new(1, 1.4 * st.wink + 0.15, 0.5)
				end
				parts[i].CFrame = pv * r
			end
			return true
		end, 2.8)
		-- le mani disegnano: un tratto alla volta, coi due raggi colorati
		local function hand(sx)
			return u.root.CFrame * CFrame.new(sx, 0.6, -1.2)
		end
		for i = 1, #parts do
			G.after(0.06 * i, function()
				if not (u.alive and parts[i].Parent) then
					return
				end
				parts[i].Transparency = 0
				S.fx("line", { c = (i % 2 == 0) and c1 or c2, from = hand(i % 2 == 0 and -1.2 or 1.2).Position, to = parts[i].Position, w = 0.3 })
			end, "raggi disegno")
		end
		S.say(u.model, "DISEGNO DI LUCE!", c2, 0.8)
		S.warn(P, R + 0.5, 1.4, c)
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 16, { tx = "TA-DAN!", c = GOLD, size = 1.2 })
				S.anim(0.3, function(a)
					st.wink = 1 - math.sin(a * math.pi) * 0.9
				end)
			end },
			-- giu' di piatto come un timbro
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.anim(0.22, function(a)
					st.h = 10 * (1 - a * a)
					st.flat = a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "SMACK!", c = c1, size = 1.4 })
					S.shake(P, 0.4)
					S.hit(u, P, R + 0.5, 6 * k, { knock = 8, up = 14, stun = 0.4, fx = item.fx, bag = w })
					S.warn(P, R + 1.5, 0.55, c)
				end)
			end },
			-- rimbalza e ricade
			{ 1.7, function()
				S.anim(0.6, function(a)
					st.h = math.sin(a * math.pi) * 4
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "BOING!", c = c2, size = 1.2 })
					S.show("confetti", P + UP * 2, { c = c1, c2 = c2, n = 16 })
					S.hit(u, P, R + 1.5, 6 * k, { knock = 26, up = 8, fx = item.fx, bag = w })
					for i = 1, #parts do
						S.fade(parts[i], 0.35)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.doodleBusy or 0) then
				return
			end
			doodle(ps, item, w)
		end,
	}
end
