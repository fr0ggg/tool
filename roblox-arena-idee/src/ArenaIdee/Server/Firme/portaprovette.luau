-- PORTAPROVETTE (stella O, shoot): il ventaglio di provette resta. Al primo colpo (poi ogni 6 secondi) il
-- portaprovette salta per terra vicino al nemico e diventa uno XILOFONO DI VETRO: una bacchetta suona le
-- cinque provette una dopo l'altra, "DO! RE! MI! FA! SOL!", e da ognuna sale una bolla del suo colore che
-- va a girargli sopra, inseguendolo. Le bolle si fondono in un bollone arcobaleno, "ACCORDO FINALE!"
-- (il cerchio e' l'avviso)... che gli piomba in testa e scoppia in una pioggia di intrugli: "PLINNN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local GLASS = Color3.fromRGB(225, 240, 255)
	local NOTES = { "DO!", "RE!", "MI!", "FA!", "SOL!" }

	local function concert(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 60)
		if not e then
			return
		end
		w.tubeT = G.now() + 6
		local k = S.mul(item)
		local bag = { item = item }
		local cols = {
			item.colors[1] or Color3.fromRGB(150, 240, 120),
			item.colors[2] or Color3.fromRGB(170, 90, 230),
			item.colors[3] or Color3.fromRGB(255, 150, 50),
			Color3.fromRGB(255, 100, 170),
			Color3.fromRGB(80, 190, 255),
		}
		local c = G.fxColor(item.fx, cols[1])
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P - d * 5 + side * 4)
		local L = 3.2
		local board = S.part({ size = Vector3.new(6, 0.5, 1.4), color = WOOD, mat = "Wood", life = L })
		local tubes, bubbles = {}, {}
		for i = 1, 5 do
			tubes[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.8, 0.8), color = cols[i], mat = "Glass", transp = 0.15, life = L })
			bubbles[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cols[i], transp = 0.25, life = L })
		end
		local rod = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.25, 0.25), color = GLASS, mat = "Glass", life = L })
		local big = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cols[1], transp = 1, life = L })
		-- at = dove sta il portaprovette, wob[i] = provetta che vibra, f[i] = bolla in volo (0 = nella provetta)
		local st = { at = O + UP * 3, wob = {}, f = {}, rod = 1, merge = 0, bigR = 0, bigY = 8, C = P, lock = false }
		for i = 1, 5 do
			st.wob[i] = 0
			st.f[i] = 0
		end
		local function tubeTop(i)
			return st.at + side * ((i - 3) * 1.15) + UP * 2.6
		end
		S.loop(function(dt, t)
			if not board.Parent then
				return false
			end
			board.CFrame = S.face(st.at + UP * 0.25, side)
			-- le bolle seguono il nemico finche' l'avviso non blocca il punto
			if not st.lock and e.alive then
				st.C = st.C:Lerp(S.ground(G.pos(e)), math.min(1, dt * 4))
			end
			for i = 1, 5 do
				local wb = math.sin(t * 60) * 0.15 * st.wob[i]
				st.wob[i] = math.max(0, st.wob[i] - dt * 3)
				tubes[i].CFrame = CFrame.new(st.at + side * ((i - 3) * 1.15) + UP * 1.5) * CFrame.Angles(wb, 0, math.pi / 2)
				local a = t * 2 + i * 1.26
				local orbit = st.C + UP * st.bigY + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 * (1 - st.merge)
				if bubbles[i].Parent then
					bubbles[i].CFrame = CFrame.new(tubeTop(i):Lerp(orbit, S.ease.out(st.f[i])))
				end
			end
			local rp = tubeTop(math.clamp(math.floor(st.rod + 0.5), 1, 5)) + d * -0.8 + UP * 0.5
			rod.CFrame = CFrame.lookAt(rp, rp + UP) * CFrame.Angles(math.pi / 2 + 0.6, 0, 0)
			if st.bigR > 0 and big.Parent then
				big.Transparency = 0.3
				big.Size = Vector3.new(1, 1, 1) * st.bigR
				big.Color = cols[1 + math.floor(t * 8) % 5]
				big.CFrame = CFrame.new(st.C + UP * st.bigY)
			end
			return u.alive
		end, L)
		local from = st.at
		S.anim(0.4, function(a)
			st.at = from:Lerp(Q, a) + UP * math.sin(a * math.pi) * 4
		end, function()
			st.at = Q
			S.fx("thud", { pos = Q, r = 2 })
		end)
		S.say(Q + UP * 3, "LEZIONE DI MUSICA!", cols[2], 0.8)
		for i = 1, 5 do
			G.after(0.45 + 0.17 * i, function()
				if not u.alive then
					return
				end
				st.rod = i
				st.wob[i] = 1
				S.show("label", tubeTop(i) + UP * 2, { tx = NOTES[i], c = cols[i], size = 0.6 + i * 0.08 })
				S.anim(0.45, function(a)
					st.f[i] = a
				end)
			end, "provette nota")
		end
		S.seq({
			{ 1.55, function()
				if not u.alive then
					return
				end
				st.lock = true
				P = st.C
				S.warn(P, 4.5, 0.65, c)
				S.show("label", P + UP * 11, { tx = "ACCORDO FINALE!", c = cols[5], size = 1.1 })
				S.anim(0.35, function(a)
					st.merge = a
					st.bigR = 4 * a
				end, function()
					for i = 1, 5 do
						S.remove(bubbles[i])
					end
				end)
			end },
			{ 1.95, function()
				S.anim(0.25, function(a)
					st.bigY = 8 - 6 * a * a
				end)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PLINNN!", c = cols[4], size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cols[2], c2 = cols[3], n = 14 })
				S.fx("pop", { c = c, pos = P + UP * 2, r = 4.5 })
				S.hit(u, P, 4.5, 9 * k, { knock = 12, slow = 1.5, fx = item.fx, bag = bag })
				S.remove(big)
			end },
			{ 2.6, function()
				S.fade(board, 0.4)
				S.fade(rod, 0.4)
				for i = 1, 5 do
					S.fade(tubes[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.tubeT or 0) then
				return
			end
			G.after(0.1, function()
				concert(ps, item, w)
			end, "portaprovette")
		end,
	}
end
