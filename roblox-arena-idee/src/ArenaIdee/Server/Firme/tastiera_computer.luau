-- TASTIERA DEL COMPUTER (stella O, melee): la tastierata in testa resta. Al primo colpo e poi ogni quattro,
-- dalla tastiera schizzano via i tasti e si piantano in fila per terra fino al nemico, scrivendo la frase
-- della rabbia: "A S D F G H J K L". Poi cadono uno sull'altro come un domino, "TAC-TAC-TAC...", fino
-- all'ultimo, il tastone INVIO, che si abbatte sul nemico (il cerchio avvisa): "INVIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LET = { "A", "S", "D", "F", "G", "H", "J", "K", "L" }
	local N = #LET

	local function domino(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.tastoT = G.now() + 2.5
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or Color3.fromRGB(245, 245, 245)
		local cG = item.colors[2] or Color3.fromRGB(180, 180, 190)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 90, 70))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = S.ground(G.pos(u) + d * 3)
		local stop = P - d * 5
		local len = math.max(4, (stop - A).Magnitude)
		local gap = len / (N - 1)
		local h = math.max(1.6, gap * 1.2)
		local TH = 0.6
		local L = 2.7
		local keys = {}
		local ang = {}
		local spots = {}
		local hand = G.pos(u) + UP * 2
		local function place(i)
			local g = spots[i]
			keys[i].CFrame = CFrame.lookAt(g, g + d) * CFrame.new(0, 0, -TH / 2) * CFrame.Angles(-ang[i], 0, 0) * CFrame.new(0, h / 2, TH / 2)
		end
		for i = 1, N do
			spots[i] = A + d * gap * (i - 1)
			ang[i] = 0
			keys[i] = S.part({ size = Vector3.new(1.5, h, TH), color = cK, cf = CFrame.new(hand), life = L })
			G.after(0.04 * i, function()
				local kp = keys[i]
				if not kp.Parent then
					return
				end
				S.fly(kp, hand, spots[i] + UP * (h / 2), 0.25, 2, function()
					if kp.Parent then
						place(i)
						S.say(kp, LET[i], Color3.fromRGB(40, 40, 50), 1.6)
					end
				end, 1)
			end, "tasto vola")
		end
		local G0 = P - d * 4.2
		local enter = S.part({ size = Vector3.new(2.6, 4.6, 0.9), color = cG, cf = CFrame.lookAt(G0, G0 + d) * CFrame.new(0, 2.3, 0), life = L })
		S.say(enter, "INVIO", Color3.fromRGB(40, 40, 50), 2.2)
		S.say(A + UP * 4, "GRRR... ASDFGHJKL!", c, 0.8)
		S.warn(P, 3.6, 1.15, c)
		-- il domino: un tasto alla volta cade in avanti
		local seen = {}
		for i = 1, N do
			G.after(0.75 + (i - 1) * 0.08, function()
				if not (u.alive and keys[i].Parent) then
					return
				end
				local prev = spots[i] + UP * h
				S.anim(0.14, function(a)
					if not keys[i].Parent then
						return
					end
					ang[i] = math.rad(78) * a * a
					place(i)
					local top = keys[i].CFrame * CFrame.new(0, h / 2, 0)
					S.sweep(u, prev, top.Position, 1.4, 2 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
					prev = top.Position
				end)
				if i % 3 == 0 then
					S.show("label", spots[i] + UP * 3, { tx = "TAC!", c = cK, size = 0.6 })
				end
			end, "tasto domino")
		end
		G.after(0.75 + N * 0.08, function()
			if not (u.alive and enter.Parent) then
				return
			end
			S.anim(0.2, function(a)
				if enter.Parent then
					enter.CFrame = CFrame.lookAt(G0, G0 + d) * CFrame.new(0, 0, -0.45) * CFrame.Angles(-math.rad(85) * a * a, 0, 0) * CFrame.new(0, 2.3, 0.45)
				end
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "INVIO!", c = c, size = 1.4 })
				S.show("props", P + UP * 2, { c = cK, n = 10, mode = "cube", size = 0.5 })
				S.fx("thud", { pos = P, r = 3.6 })
				S.hit(u, P, 3.6, 8 * k, { knock = 18, stun = 0.5, fx = item.fx, bag = bag })
				for i = 1, N do
					if keys[i].Parent then
						S.fade(keys[i], 0.5)
					end
				end
				S.fade(enter, 0.6)
			end)
		end, "tasto invio")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tastoT or 0) then
				return
			end
			domino(ps, item, w)
		end,
	}
end
