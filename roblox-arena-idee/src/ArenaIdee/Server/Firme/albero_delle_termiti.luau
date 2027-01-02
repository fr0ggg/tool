-- ALBERO DELLE TERMITI (stella T, strike): l'albero rosicchiato che crolla sui nemici resta. In piu' accanto
-- al nemico la terra si crepa e cresce un TERMITAIO alto come un palazzo, con le finestrelle che si accendono
-- piano dopo piano, e sotto i piedi del nemico sale il suo ascensore di terra: "PIANO TERRA!", "PRIMO
-- PIANO!", "ATTICO!" (il cerchio e' l'avviso). In cima c'e' un albero secco tutto bucherellato: una termite
-- col caschetto si affaccia, "SOLO RESIDENTI!", e il ramo piu' lungo si piega e lo spazza via: "TOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAY = Color3.fromRGB(190, 130, 80)
	local BARK = Color3.fromRGB(110, 80, 55)
	local LIGHT = Color3.fromRGB(255, 220, 110)
	local HAT = Color3.fromRGB(255, 170, 30)
	local FLOORS = { "PIANO TERRA!", "PRIMO PIANO!", "ATTICO!" }

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cC = CLAY:Lerp(item.colors[2] or CLAY, 0.3)
		local cB = item.colors[1] or BARK
		local c = G.fxColor(item.fx, LIGHT)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = d:Cross(UP).Unit
		local M = P + side * 4
		local L = 4
		local tiers = {}
		for i = 1, 3 do
			tiers[i] = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 5 - i, 5 - i), color = cC:Lerp(cB, (i - 1) * 0.15), mat = "Ground", life = L })
		end
		local wins = {}
		for i = 1, 6 do
			wins[i] = S.part({ size = Vector3.new(0.5, 0.6, 0.1), color = Color3.fromRGB(60, 40, 30), life = L })
		end
		local lift = S.part({ size = Vector3.new(3.6, 0.6, 3.6), color = cC, mat = "Ground", life = L })
		local trunk = S.part({ size = Vector3.new(0.9, 3.5, 0.9), color = cB, mat = "Wood", life = L })
		local branch = S.part({ size = Vector3.new(0.5, 0.5, 6), color = cB, mat = "Wood", life = L })
		local termite = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(245, 230, 200), life = L })
		local hat = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = HAT, life = L })
		-- g = crescita del termitaio (0..3 piani), lh = altezza dell'ascensore, br = angolo del ramo
		local st = { g = 0, lh = 0, br = 0, peek = 0 }
		S.loop(function(dt, t)
			if st.done or not lift.Parent then
				return false
			end
			local top = 0
			for i = 1, 3 do
				local grow = math.clamp(st.g - (i - 1), 0, 1)
				local h = 3.4 * grow
				tiers[i].Size = Vector3.new(math.max(0.1, h), 5 - i, 5 - i)
				tiers[i].CFrame = CFrame.new(M + UP * (top + h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				top = top + h
			end
			for i = 1, 6 do
				local fl = math.ceil(i / 2)
				local r = (5 - fl) / 2 + 0.02
				local s = (i % 2 == 0) and 1 or -1
				local wp = M - side * r * 0.8 + d * s * r * 0.55 + UP * ((fl - 1) * 3.4 + 1.8)
				wins[i].CFrame = S.face(wp, -side) * CFrame.Angles(0, s * 0.6, 0)
				local lit = st.g >= fl and st.lh / 2.2 + 1 >= fl
				wins[i].Color = lit and LIGHT or Color3.fromRGB(60, 40, 30)
				wins[i].Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
			end
			lift.CFrame = CFrame.new(P + UP * (st.lh + 0.3))
			local tp = M + UP * top
			trunk.CFrame = CFrame.new(tp + UP * 1.75)
			branch.CFrame = S.face(M + UP * (st.lh + 2.5), -side) * CFrame.Angles(0, st.br, 0) * CFrame.new(0, 0, -3)
			termite.CFrame = CFrame.new(tp + UP * (1 + st.peek) - side * 0.6)
			hat.CFrame = CFrame.new(tp + UP * (1.4 + st.peek) - side * 0.6)
			return true
		end, L)
		S.warn(P, 3, 1.85, c)
		S.show("smoke", M + UP, { c = cC, n = 5 })
		for i = 1, 3 do
			G.after(0.1 + (i - 1) * 0.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local g0 = st.g
				S.anim(0.3, function(a)
					st.g = g0 + S.ease.out(a)
				end)
			end, "termitaio cresce")
			G.after(0.6 + (i - 1) * 0.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local h0 = st.lh
				S.anim(0.2, function(a)
					st.lh = h0 + 2.2 * S.ease.back(a)
				end)
				S.show("label", P + UP * (5 + i * 2), { tx = FLOORS[i], c = LIGHT, size = 0.8 + i * 0.1 })
				S.hit(u, P, 3, 3 * k, { knock = 0, up = 14 + i * 3, fx = item.fx, bag = rec })
			end, "termitaio piano")
		end
		local T
		S.seq({
			{ 1.8, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.25, function(a)
					st.peek = 0.6 * a
				end)
				S.say(hat, "SOLO RESIDENTI!", HAT, 0.8)
				T = S.ground((e and e.alive) and G.pos(e) or P)
				S.warn(T, 4.2, 0.7, c)
				S.anim(0.6, function(a)
					st.br = -0.9 * S.ease.out(a)
				end)
			end },
			{ 2.5, function()
				if not (S.alive(rec) and u.alive and T) then
					return
				end
				S.anim(0.15, function(a)
					st.br = -0.9 + 1.9 * a
				end)
				S.show("label", T + UP * 7, { tx = "TOING!", c = cB, size = 1.2 })
				S.show("props", T + UP * 3, { c = cB, c2 = cC, n = 8, mode = "cube" })
				S.hit(u, T + side * 2.5, 4.2, 8 * k, { knock = 34, up = 16, fx = item.fx, bag = rec })
			end },
			{ 3.0, function()
				S.anim(0.5, function(a)
					st.g = 3 * (1 - a)
					st.lh = 6.6 * (1 - a)
					st.br = 1 - a
				end)
			end },
			{ 3.55, function()
				st.done = true
				for _, p in ipairs({ lift, trunk, branch, termite, hat }) do
					S.fade(p, 0.25)
				end
				for i = 1, 3 do
					S.fade(tiers[i], 0.25)
				end
				for i = 1, 6 do
					S.fade(wins[i], 0.25)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.1
			rec.expires = G.now() + 4.1
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "albero_delle_termiti")
		end,
	}
end
