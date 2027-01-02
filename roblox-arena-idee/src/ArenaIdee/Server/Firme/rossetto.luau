-- ROSSETTO (stella L, shoot): i baci stampati che inseguono restano. Al primo colpo e poi ogni quattro
-- accanto a te spunta un ROSSETTO gigante: il cappuccio salta via e la punta rossa sale girando, "UN
-- BACIONE!". Sopra il nemico compaiono due LABBRONE rosse (sotto c'e' il cerchio d'avviso) che scendono
-- come un timbro: "SMACK!". Il nemico resta incantato tra i cuoricini e per terra rimane lo stampo del bacio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 80)
	local PINK = Color3.fromRGB(255, 120, 170)

	local function kiss(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cL = item.colors[1] or Color3.fromRGB(220, 30, 60)
		local cC = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, PINK)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(G.pos(u) + side * 3.5)
		local T = 3.4
		local case = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.6, 1.6), color = cC, mat = "Metal", life = T,
			cf = CFrame.new(B + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2) })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.7, 1.7), color = cC, mat = "Metal", life = T,
			cf = CFrame.new(B + UP * 4) * CFrame.Angles(0, 0, math.pi / 2) })
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1.2, 1.2), color = cL, life = T })
		local st = { up = 0, twist = 0 }
		S.loop(function(dt, t)
			if not stick.Parent then
				return false
			end
			stick.CFrame = CFrame.new(B + UP * (2.2 + st.up)) * CFrame.Angles(0, st.twist, math.pi / 2) * CFrame.Angles(0.2, 0, 0)
			return t < T - 0.05
		end, T)
		S.fly(cap, cap.Position, cap.Position + UP * 4 - d * 2, 0.35, 2, function()
			S.fade(cap, 0.3)
		end, 1)
		S.anim(0.5, function(a)
			st.up = 2 * S.ease.out(a)
			st.twist = a * math.pi * 3
		end)
		S.say(B + UP * 7, "UN BACIONE!", cL, 0.9)
		local P = S.ground(G.pos(e))
		local F = S.face(P, d)
		local lips = {}
		local shape = { { -1.2, -0.8, 3.4 }, { 1.2, -0.8, 3.4 }, { 0, 1.0, 4.6 } }
		for i = 1, 3 do
			lips[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, shape[i][3], shape[i][3]), color = cL, life = T })
		end
		local gap = S.part({ size = Vector3.new(4.6, 0.65, 0.25), color = cL:Lerp(Color3.new(0, 0, 0), 0.5), life = T })
		local ls = { y = 16, sq = 1 }
		S.loop(function(dt, t)
			if not lips[1].Parent then
				return false
			end
			local base = F * CFrame.new(0, ls.y, 0)
			for i = 1, 3 do
				lips[i].Size = Vector3.new(0.6 * ls.sq, shape[i][3], shape[i][3])
				lips[i].CFrame = base * CFrame.new(shape[i][1], 0, shape[i][2]) * CFrame.Angles(0, 0, math.pi / 2)
			end
			gap.CFrame = base * CFrame.new(0, 0.05, 0.1)
			return t < T - 0.05
		end, T)
		S.warn(P, 4.5, 1.1, c)
		S.anim(0.5, function(a)
			ls.y = 16 - 6 * S.ease.out(a)
		end)
		S.seq({
			{ 0.8, function()
				S.anim(0.3, function(a)
					ls.y = 10 - 9.8 * a * a
				end)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				ls.sq = 0.4
				S.show("label", P + UP * 6, { tx = "SMACK!", c = cL, size = 1.4 })
				S.show("glyphs", P + UP * 3, { tx = "♥", c = PINK, n = 8 })
				S.shake(P, 0.6)
				local _, list = S.hit(u, P, 4.5, 9 * k, { knock = 14, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "charm", 1.3, 1, u)
				end
			end },
			{ 1.6, function()
				S.say(P + UP * 5, "MUAH!", PINK, 0.8)
				S.anim(0.3, function(a)
					st.up = 2 * (1 - a)
				end)
			end },
			{ 2.6, function()
				for _, p in ipairs({ lips[1], lips[2], lips[3], gap, case, stick }) do
					if p.Parent then
						S.fade(p, 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			kiss(ps, item, w)
		end,
	}
end
