-- CALDO (stella T, aura): che afa! chi ti sta vicino suda e rallenta, come sempre. In piu' accanto al nemico
-- compare un GHIACCIOLO gigante arancione e giallo, appeso a testa in giu' al suo bastoncino, che suda
-- goccioloni da cartone animato: "CHE CALDO... MI SCIOLGO!". Le gocce gli schizzano addosso una alla volta
-- (ognuna ha il suo cerchietto), "PLIC!", "PLOC!", "PLUC!", e il ghiacciolo si accorcia e si fa molle.
-- Alla fine scivola giu' dal bastoncino, "SPLOSH!": una pozza fresca e appiccicosa si allarga sotto i piedi
-- del nemico e lo rallenta. Resta solo il bastoncino che dondola: "ERA COSI' BUONO...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local YELLOW = Color3.fromRGB(255, 215, 70)
	local WOOD = Color3.fromRGB(215, 175, 120)
	local SWEAT = Color3.fromRGB(140, 210, 255)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or ORANGE
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local Q = P + sd * 3 + UP * 8.5
		local L = 3.8
		local top = S.part({ size = Vector3.new(2.6, 2.4, 1.2), color = cY, mat = "Ice", life = L })
		local tip = S.part({ size = Vector3.new(2.6, 2.6, 1.2), color = cO, mat = "Ice", life = L })
		local stick = S.part({ size = Vector3.new(0.5, 3, 0.3), color = WOOD, mat = "Wood", life = L })
		local sweat = {}
		for i = 1, 2 do
			sweat[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.8, 0.5), color = SWEAT, transp = 0.2, life = L })
		end
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = cO, transp = 0.2, life = L })
		-- melt: quanto e' sciolto (0..1); drop: caduta del pezzo (nil = attaccato); sw: dondolio del bastoncino
		local st = { melt = 0, drop = nil, sw = 0, pool = 0 }
		S.loop(function(dt, t)
			if not stick.Parent then
				return false
			end
			-- appeso a testa in giu', inclinato verso il nemico; trema dal caldo
			local H = S.face(Q, d) * CFrame.Angles(0, 0, 0.35 + math.sin(t * 3) * 0.05 + st.sw * math.sin(t * 9) * 0.3)
			stick.CFrame = H * CFrame.new(0, 1.5, 0)
			local h = 2.6 * (1 - 0.55 * st.melt)
			if st.drop then
				top.CFrame = CFrame.new(st.drop + UP * 1.2)
				tip.CFrame = CFrame.new(st.drop) * CFrame.Angles(0, 0, 0.6)
			else
				top.CFrame = H * CFrame.new(0, -1.2, 0) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.04 * st.melt)
				tip.Size = Vector3.new(2.6 - 0.6 * st.melt, h, 1.2)
				tip.CFrame = H * CFrame.new(0, -2.4 - h / 2, 0)
			end
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local f = (t * 0.8 + i * 0.5) % 1
				sweat[i].CFrame = H * CFrame.new(s * 1.45, -1 - f * 3, -0.2)
				sweat[i].Transparency = 0.2 + f * 0.7
			end
			pool.Size = Vector3.new(0.2, 0.5 + st.pool * 10, 0.5 + st.pool * 10)
			pool.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(top, "CHE CALDO... MI SCIOLGO!", cY, 0.9)
		local function drip(t0, tx)
			S.seq({
				{ t0, function()
					if e.alive and (G.pos(e) - P).Magnitude < 8 then
						P = S.ground(G.pos(e))
					end
					S.warn(P, 2.8, 0.55, c)
				end },
				{ t0 + 0.25, function()
					local from = tip.Position - UP * 1.5
					local drop = S.part({ shape = "Ball", size = Vector3.new(1, 1.3, 1), color = cO, transp = 0.1, life = 0.6 })
					S.anim(0.3, function(a)
						drop.CFrame = CFrame.new(from:Lerp(P + UP * 2.5, a * a))
					end)
					st.melt = math.min(1, st.melt + 0.33)
				end },
				{ t0 + 0.55, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5.5, { tx = tx, c = SWEAT, size = 0.9 })
					S.hit(u, P, 2.8, 3 * k, { knock = 3, slow = 1, fx = item.fx, bag = bag })
				end },
			})
		end
		drip(0.2, "PLIC!")
		drip(0.75, "PLOC!")
		drip(1.3, "PLUC!")
		S.seq({
			{ 1.95, function()
				S.warn(P, 5, 0.7, c)
				local from = tip.Position
				local land = S.ground(P + sd * 1.5) + UP * 0.6
				st.sw = 1
				S.anim(0.4, function(a)
					st.drop = from:Lerp(land, a * a)
				end)
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLOSH!", c = cO, size = 1.3 })
				S.show("props", P + UP * 1, { mode = "ball", c = cY, n = 10, size = 0.4 })
				S.fade(top, 0.3)
				S.fade(tip, 0.3)
				S.anim(0.25, function(a)
					st.pool = S.ease.out(a)
				end)
				S.hit(u, P, 5, 7 * k, { knock = 10, up = 8, slow = 2, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				S.say(stick, "ERA COSI' BUONO...", cY, 0.8)
			end },
			{ 3.35, function()
				S.fade(stick, 0.4)
				S.fade(pool, 0.4)
				S.fade(sweat[1], 0.3)
				S.fade(sweat[2], 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "caldo")
		end,
	}
end
