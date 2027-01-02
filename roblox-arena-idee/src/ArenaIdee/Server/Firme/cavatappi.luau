-- CAVATAPPI (stella I, melee): le avvitate normali restano. Al primo colpo e poi ogni quarto, sopra il
-- nemico cala una SPIRALE d'argento gigante col manico di legno (cerchio d'avviso) che lo chiude dentro
-- come un tappo. "GIRA... GIRA...": la spirale si avvita e si stringe, e a ogni giro gli succhia un po' di
-- vita. Poi il manico tira su di scatto: "STAP!", il nemico salta in aria come un tappo e il tappo vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local CORK = Color3.fromRGB(190, 140, 80)
	local N = 12

	local function uncork(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cS = item.colors[1] or SILVER
		local cW = item.colors[2] or Color3.fromRGB(140, 95, 55)
		local c = G.fxColor(item.fx, Color3.fromRGB(190, 60, 120))
		local P = S.ground(G.pos(e))
		local H = 8 * sz
		local beads = {}
		for i = 1, N do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * 0.9 * sz, color = cS, mat = "Metal", life = 3.3 })
		end
		local bar = S.part({ shape = "Cylinder", size = Vector3.new(6 * sz, 0.9, 0.9), color = cW, mat = "Wood", life = 3.3 })
		local stem = S.part({ size = Vector3.new(0.5, 2, 0.5), color = cS, mat = "Metal", life = 3.3 })
		local st = { y = 14, r = 4 * sz, rot = 0, spin = 0 }
		S.loop(function(dt, t)
			if not bar.Parent then
				return false
			end
			st.rot = st.rot + st.spin * dt
			for i = 1, N do
				local a = st.rot + i * 0.95
				local h = (i - 1) / (N - 1) * H
				beads[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a) * st.r, st.y + h + 0.5, math.sin(a) * st.r))
			end
			local top = P + UP * (st.y + H + 1.5)
			stem.CFrame = CFrame.new(top - UP * 0.6) * CFrame.Angles(0, st.rot, 0)
			bar.CFrame = CFrame.new(top + UP * 0.5) * CFrame.Angles(0, st.rot, 0)
			return true
		end, 3.3)
		S.warn(P, 4 * sz, 0.9, c)
		S.anim(0.5, function(a)
			st.y = 14 * (1 - S.ease.out(a))
		end)
		local function tick(n)
			if not u.alive then
				return
			end
			S.show("label", P + UP * (H + 3), { tx = (n == 1) and "GIRA..." or "GIRA... GIRA...", c = cS, size = 0.9 })
			S.show("sparkle", P + UP * 3, { c = c, n = 4 })
			S.hit(u, P, st.r + 0.4, 3 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = w })
		end
		S.seq({
			{ 0.55, function()
				S.say(bar, "SCRIC SCRIC!", cS, 0.6)
				st.spin = 6
				S.anim(1.6, function(a)
					st.r = (4 - 1.8 * a) * sz
				end)
			end },
			{ 1.0, function()
				tick(1)
			end },
			{ 1.4, function()
				tick(2)
				S.warn(P, 3 * sz, 0.9, c)
			end },
			{ 1.8, function()
				tick(3)
				st.spin = 14
			end },
			-- STAP: il manico tira su e il nemico salta come un tappo
			{ 2.3, function()
				st.spin = 2
				S.anim(0.35, function(a)
					st.y = 12 * S.ease.out(a)
				end)
				S.fade(bar, 0.5)
				S.fade(stem, 0.5)
				for i = 1, N do
					S.fade(beads[i], 0.5)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "STAP!", c = CORK, size = 1.4 })
				S.show("ring", P + UP, { c = c, r = 5 })
				S.hit(u, P, 3.2 * sz, 7 * k, { knock = 8, up = 55, fx = item.fx, bag = w })
				local cork = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.4, 1.4) * sz, cf = CFrame.new(P + UP * 4) * CFrame.Angles(0, 0, math.pi / 2), color = CORK, mat = "Sand", life = 1.2 })
				S.fly(cork, cork.Position, P + UP * 18 + Vector3.new(3, 0, 2), 0.9, 4, nil, 3)
				S.fade(cork, 1)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			uncork(ps, item, w)
		end,
	}
end
