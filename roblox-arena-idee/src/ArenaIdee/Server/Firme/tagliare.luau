-- TAGLIARE (stella K, melee): i due fendenti larghissimi restano. Al primo colpo e poi ogni quattro attorno
-- al nemico spuntano due paletti dorati con un grande NASTRO ROSSO e il fiocco: "INAUGURAZIONE!" (il nastro
-- si accende, e' l'avviso). Dall'alto cala un coltellone da cucina: "ZAC!", taglia il nastro proprio sul
-- nemico, e le due meta' schioccano all'indietro come fruste attorno ai paletti. Coriandoli: "TAGLIATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 30, 40)
	local GOLD = Color3.fromRGB(240, 195, 60)

	local function ribbon(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(200, 205, 215)
		local cH = item.colors[2] or Color3.fromRGB(90, 60, 40)
		local c = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 4.5
		local H = 3
		local T = 3
		local st = { up = 0, cut = false, ang = 0, kY = 14 }
		local posts, halves = {}, {}
		for i = 1, 2 do
			posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(H + 0.6, 0.5, 0.5), color = GOLD, mat = "Metal", life = T })
			halves[i] = S.part({ size = Vector3.new(0.12, 0.9, R), color = RED, mat = "Fabric", life = T })
		end
		local bow = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.2, 0.8), color = RED, life = T })
		local blade = S.part({ size = Vector3.new(0.3, 6, 2), color = cB, mat = "Metal", life = T })
		local grip = S.part({ size = Vector3.new(0.6, 2.4, 0.9), color = cH, mat = "Wood", transp = 0, life = T })
		S.loop(function(dt, t)
			if not bow.Parent then
				return false
			end
			for i = 1, 2 do
				local sx = i == 1 and 1 or -1
				local base = S.ground(P + side * R * sx)
				local y = -H + (H + 0.3) * st.up
				posts[i].CFrame = CFrame.new(base + UP * (y + (H + 0.6) / 2 - 0.3)) * CFrame.Angles(0, 0, math.pi / 2)
				local pivot = base + UP * (y + H * 0.85)
				local a = st.ang * sx
				local cf = CFrame.lookAt(pivot, pivot - side * sx) * CFrame.Angles(0, a, 0)
				halves[i].CFrame = cf * CFrame.new(0, 0, -R / 2) * CFrame.Angles(0, 0, st.cut and math.sin(t * 30) * 0.3 or 0)
			end
			if not st.cut then
				bow.CFrame = CFrame.new(P + UP * ((-H + (H + 0.3) * st.up) + H * 0.85))
			end
			local kp = P + UP * (H + 3 + st.kY) - d * 0.3
			local ck = CFrame.lookAt(kp, kp + side)
			blade.CFrame = ck
			grip.CFrame = ck * CFrame.new(0, 4.2, 0)
			return t < T - 0.05
		end, T)
		S.anim(0.3, function(a)
			st.up = S.ease.back(a)
		end)
		S.show("label", P + UP * 7, { tx = "INAUGURAZIONE!", c = GOLD, size = 1.1 })
		S.fx("line", { c = c, from = S.ground(P + side * R) + UP * 0.2, to = S.ground(P - side * R) + UP * 0.2, w = 1.5 })
		S.warn(P, 3, 0.9, c)
		local seen = {}
		S.seq({
			{ 0.9, function()
				S.anim(0.12, function(a)
					st.kY = 14 - 17 * a
				end)
			end },
			{ 1.02, function()
				st.cut = true
				S.fade(bow, 0.4)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZAC!", c = cB, size = 1.3 })
				S.fx("pop", { c = RED, pos = P + UP * 2, r = 3 })
				S.hit(u, P, 3, 5 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = w })
			end },
			{ 1.1, function()
				local lastL = P + UP * 2
				local lastR = P + UP * 2
				S.anim(0.4, function(a)
					st.ang = a * math.pi * 1.5
					if not u.alive then
						return
					end
					for i = 1, 2 do
						local tip = halves[i].CFrame * Vector3.new(0, 0, -R / 2)
						local last = i == 1 and lastL or lastR
						S.sweep(u, last, tip, 1.6, 4 * k, { knock = 22, up = 8, fx = item.fx, bag = w }, seen)
						if i == 1 then
							lastL = tip
						else
							lastR = tip
						end
					end
				end)
				S.anim(0.3, function(a)
					st.kY = -3 + 17 * a
				end)
			end },
			{ 1.6, function()
				S.show("label", P + UP * 8, { tx = "TAGLIATO!", c = GOLD, size = 1.2 })
				S.show("confetti", P + UP * 4, { c = RED, c2 = GOLD, n = 16 })
				S.say(P + UP * 5, "CLAP CLAP!", GOLD, 0.8)
			end },
			{ 2.4, function()
				for i = 1, 2 do
					S.fade(posts[i], 0.4)
					S.fade(halves[i], 0.4)
				end
				S.fade(blade, 0.3)
				S.fade(grip, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.15, function()
				ribbon(ps, item, w)
			end, "tagliare")
		end,
	}
end
