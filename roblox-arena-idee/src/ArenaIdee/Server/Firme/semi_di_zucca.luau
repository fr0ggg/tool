-- SEMI DI ZUCCA (stella L, shoot): la mitraglietta di semi a tre a tre resta. Al primo colpo e poi ogni
-- cinque si apre la GARA DI SPUTI della sagra: attorno al nemico si disegna un bersaglio a tre anelli.
-- Due semini di prova cadono sugli anelli esterni, "10!" e "50!"; poi prendi la mira e sputi il SEMONE
-- gigante ad arco che piomba proprio al centro: "CENTRO! 100 PUNTI!", e il nemico vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(245, 230, 190)
	local ORANGE = Color3.fromRGB(245, 140, 40)
	local RED = Color3.fromRGB(230, 60, 50)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local DISC = CFrame.Angles(0, 0, math.pi / 2) -- cilindro sdraiato a disco

	local function contest(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		w.semiBusy = G.now() + 3
		local k = S.mul(item)
		local cC = item.colors[1] or CREAM
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(e))
		local L = 2.6
		local rings = {}
		local cols = { RED, WHITE, RED }
		for i = 1, 3 do
			local dmt = (4 - i) * 3
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.08 + i * 0.03, dmt, dmt), color = cols[i], neon = i ~= 2, transp = 0.2, life = L, cf = CFrame.new(P + UP * (0.05 + i * 0.03)) * DISC })
		end
		S.say(u.model, "GARA DI SPUTI!", cO, 0.9)
		S.warn(P, 3, 1.4, c)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local tries = { { P + side * 3.8, "10!", 0.2 }, { P - side * 2.3, "50!", 0.5 } }
		for i = 1, 2 do
			local tr = tries[i]
			G.after(tr[3], function()
				if not (u.alive and u.root) then
					return
				end
				local s = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.3, 0.8), color = cC, life = 1.4 })
				S.fly(s, G.pos(u) + UP * 2, tr[1] + UP * 0.2, 0.4, 3, function()
					S.show("label", tr[1] + UP * 2.5, { tx = tr[2], c = WHITE, size = 0.8 })
					S.fade(s, 0.5)
				end)
			end, "semi prova")
		end
		G.after(0.8, function()
			if not (u.alive and u.root) then
				return
			end
			S.say(u.model, "PTUH!", cO, 0.5)
			local big = S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 2.6), color = cC, life = 1.6 })
			S.fly(big, G.pos(u) + UP * 2.5, P + UP * 0.6, 0.6, 9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CENTRO! 100 PUNTI!", c = cO, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cO, c2 = WHITE, n = 14 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 9 * k, { knock = 26, up = 10, fx = item.fx, bag = w })
				S.anim(0.5, function(a)
					if big.Parent then
						big.CFrame = CFrame.new(P + UP * (0.6 + 3 * math.sin(a * math.pi))) * CFrame.Angles(a * 8, 0, 0)
					end
				end, function()
					S.fade(big, 0.3)
					for j = 1, 3 do
						S.fade(rings[j], 0.4)
					end
				end)
			end, 2)
		end, "semi semone")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.semiBusy or 0) then
				return
			end
			contest(ps, item, w)
		end,
	}
end
