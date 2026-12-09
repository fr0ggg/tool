-- ZAFFERANO (stella K, aura): i nemici vicini perdono monete come sempre. In piu' accanto al nemico sboccia
-- un CROCO viola gigante con tre fili rossi di zafferano che si piegano come pennelli e gli dipingono per
-- terra un cerchio giallo tutto attorno (l'avviso): "UN PIZZICO!". Il cerchio si accende, "TUTTO GIALLO!",
-- e lo colora d'oro. Poi dal giallo zampilla una fontana di monete che lo sbalza in aria: "DLIN DLIN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local Z90 = CFrame.Angles(0, 0, math.pi / 2)
	local PETAL = Color3.fromRGB(150, 90, 200)
	local THREAD = Color3.fromRGB(230, 50, 30)
	local GOLD = Color3.fromRGB(255, 200, 30)
	local STEM = Color3.fromRGB(80, 160, 70)

	local function crocus(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PETAL
		local cT = item.colors[2] or THREAD
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local F = P - d * 7
		local R = 5.5
		local L = 3.2
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.6, 0.6), color = STEM, mat = "Grass", life = L })
		local petals, threads = {}, {}
		for i = 1, 6 do
			petals[i] = S.part({ size = Vector3.new(1.4, 3.2, 0.3), color = cP, life = L })
		end
		for i = 1, 3 do
			threads[i] = S.part({ size = Vector3.new(0.3, 3, 0.3), color = cT, neon = true, life = L })
		end
		local st = { h = 0.2, bend = 0, open = 0.2, swing = 0 }
		S.loop(function(dt, t)
			if not stem.Parent then
				return false
			end
			local H = 5 * st.h
			stem.Size = Vector3.new(math.max(0.2, H), 0.6, 0.6)
			stem.CFrame = CFrame.new(F + UP * H / 2) * Z90
			local top = F + UP * H
			for i = 1, 6 do
				local a = i * math.pi / 3 + t * 0.5
				local o = Vector3.new(math.cos(a), 0, math.sin(a))
				local base = CFrame.lookAt(top, top + o) * CFrame.Angles(st.open, 0, 0)
				petals[i].CFrame = base * CFrame.new(0, 1.6 * st.h, -0.3)
			end
			local look = CFrame.lookAt(top, top + d)
			for i = 1, 3 do
				local yaw = (i - 2) * 0.5 + math.sin(st.swing + i) * 0.4 * st.bend
				local cf = look * CFrame.Angles(0, yaw, 0) * CFrame.Angles(-st.bend * 1.3, 0, 0)
				threads[i].Size = Vector3.new(0.3, 3 + st.bend * 4, 0.3)
				threads[i].CFrame = cf * CFrame.new(0, (3 + st.bend * 4) / 2 * st.h, 0)
			end
			return t < L - 0.05
		end, L)
		S.anim(0.35, function(a)
			st.h = 0.2 + 0.8 * S.ease.back(a)
			st.open = 0.2 + 0.5 * a
		end)
		S.say(F + UP * 7, "UN PIZZICO!", cT, 0.9)
		S.warn(P, R, 1.3, c)
		local dabs = {}
		S.seq({
			{ 0.3, function()
				S.anim(0.9, function(a, dt)
					st.bend = math.min(1, a * 3)
					st.swing = st.swing + dt * 9
					local n = math.floor(a * 10)
					for i = #dabs + 1, n do
						local an = i / 10 * math.pi * 2
						dabs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6, 2.6), color = GOLD, neon = true, transp = 0.25, cf = CFrame.new(P + Vector3.new(math.cos(an), 0, math.sin(an)) * R + UP * 0.1) * Z90, life = 2.6 })
					end
				end)
			end },
			{ 1.3, function()
				st.bend = 0
				st.open = 1.1
				local glow = S.part({ shape = "Cylinder", size = Vector3.new(0.25, R * 2, R * 2), color = GOLD, neon = true, transp = 0.3, cf = CFrame.new(P + UP * 0.12) * Z90, life = 1.4 })
				S.fade(glow, 1.3)
				S.show("label", P + UP * 7, { tx = "TUTTO GIALLO!", c = c, size = 1.2 })
				S.show("spot", P, { c = GOLD, r = R, dur = 0.5 })
				if u.alive then
					S.hit(u, P, R, 7 * k, { knock = 6, slow = 2, fx = item.fx, bag = bag })
				end
			end },
			{ 1.8, function()
				S.warn(P, 3.5, 0.65, c)
				S.say(F + UP * 7, "ORO ROSSO!", cT, 0.7)
			end },
			{ 2.45, function()
				S.fx("coins", { pos = P + UP })
				S.fx("geyser", { c = GOLD, pos = P, r = 3 })
				S.show("label", P + UP * 8, { tx = "DLIN DLIN!", c = GOLD, size = 1.1 })
				if u.alive then
					S.hit(u, P, 3.5, 5 * k, { knock = 8, up = 16, fx = item.fx, bag = bag })
				end
				for i = 1, #dabs do
					S.fade(dabs[i], 0.4)
				end
				S.anim(0.5, function(a)
					st.h = 1 - 0.8 * a
				end)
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
				crocus(ps, item)
			end, "zafferano")
		end,
	}
end
