-- MOTOSEGA (stella I, melee): i quattro tagli rumorosi restano. Al primo colpo e poi ogni cinque accanto
-- al nemico spunta da terra un grosso TRONCO e la motosega ti scappa di mano per fare la SCULTRICE: gli gira
-- attorno in una nuvola di segatura, "ZZZIIIN!"... e quando la segatura si posa il tronco e' diventato una
-- RANA DI LEGNO, con gli occhioni. "CRA!": la rana si acquatta (il cerchio e' l'avviso) e salta addosso al
-- nemico, poi fa un secondo balzo dove e' finito. Alla fine si sbriciola in trucioli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(225, 195, 140)
	local WOOD = Color3.fromRGB(165, 120, 75)
	local DARK = Color3.fromRGB(60, 40, 25)

	local function carve(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cO = item.colors[1] or Color3.fromRGB(240, 120, 30)
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local X = S.ground(P + side * 6)
		local L = 3.3
		local log = S.part({ shape = "Cylinder", size = Vector3.new(4, 3, 3), color = WOOD, mat = "Wood", cf = CFrame.new(X - UP * 2) * CFrame.Angles(0, 0, math.pi / 2), life = 1.5 })
		S.anim(0.3, function(a)
			if log.Parent then
				log.CFrame = CFrame.new(X + UP * (4 * a - 2)) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end)
		local saw = S.prop("chainsaw", "", { cO, item.colors[2] or Color3.fromRGB(30, 30, 30), item.colors[3] or Color3.fromRGB(180, 185, 190) }, 3)
		S.remove(saw, 1.5)
		local start = G.pos(u) + UP * 2
		S.anim(1.1, function(a)
			if not saw.Parent then
				return
			end
			local ang = a * math.pi * 5
			local p = X + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.6 + UP * (0.8 + a * 2.5)
			if a < 0.15 then
				p = start:Lerp(p, a / 0.15)
			end
			S.place(saw, CFrame.lookAt(p, Vector3.new(X.X, p.Y, X.Z)) * CFrame.Angles(0, 0, math.sin(a * 80) * 0.1))
		end)
		S.say(saw, "ZZZIIIN!", cO, 0.8)
		-- la rana: corpo, testa, occhi, zampe (pose rispetto a st.cf)
		local frog = {
			{ S.part({ shape = "Ball", size = Vector3.new(3, 2, 3.4), color = WOOD, mat = "Wood", transp = 1, life = L }), CFrame.new(0, 1, 0) },
			{ S.part({ shape = "Ball", size = Vector3.new(2.4, 1.6, 2), color = WOOD, mat = "Wood", transp = 1, life = L }), CFrame.new(0, 1.9, -1.3) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.new(1, 1, 1), transp = 1, life = L }), CFrame.new(-0.6, 2.7, -1.5) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.new(1, 1, 1), transp = 1, life = L }), CFrame.new(0.6, 2.7, -1.5) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = DARK, transp = 1, life = L }), CFrame.new(-0.6, 2.75, -1.9) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = DARK, transp = 1, life = L }), CFrame.new(0.6, 2.75, -1.9) },
			{ S.part({ size = Vector3.new(0.8, 0.6, 2.4), color = WOOD, mat = "Wood", transp = 1, life = L }), CFrame.new(-1.5, 0.3, 0.4) },
			{ S.part({ size = Vector3.new(0.8, 0.6, 2.4), color = WOOD, mat = "Wood", transp = 1, life = L }), CFrame.new(1.5, 0.3, 0.4) },
		}
		local st = { cf = CFrame.lookAt(X, X + G.flatDir(X, P)), sq = 1, on = false }
		S.loop(function()
			if not frog[1][1].Parent then
				return false
			end
			if st.on then
				local base = st.cf
				for i = 1, #frog do
					local off = frog[i][2]
					frog[i][1].CFrame = base * CFrame.new(off.Position.X, off.Position.Y * st.sq, off.Position.Z)
				end
			end
			return true
		end, L)
		local function leap(to, dmg, word, after)
			local from = st.cf.Position
			local dir = G.flatDir(from, to)
			if dir.Magnitude < 0.1 then
				dir = d
			end
			S.anim(0.25, function(a)
				st.sq = 1 - 0.35 * a
			end, function()
				S.anim(0.4, function(a)
					local p = from:Lerp(to, a) + UP * (12 * a * (1 - a))
					st.cf = CFrame.lookAt(p, p + dir)
					st.sq = 1.25 - 0.25 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", to + UP * 5, { tx = word, c = c, size = 1.2 })
					S.fx("thud", { pos = to, r = 3 })
					S.hit(u, to, 3.5, dmg, { knock = 18, up = 10, fx = item.fx, bag = w })
					if after then
						after()
					end
				end)
			end)
		end
		S.seq({
			{ 0.3, function()
				S.show("props", X + UP * 2, { mode = "cube", c = DUST, n = 12, size = 0.25 })
				S.show("smoke", X + UP * 2, { c = DUST, n = 5, r = 2.5 })
			end },
			{ 0.8, function()
				S.show("props", X + UP * 3, { mode = "cube", c = DUST, n = 10, size = 0.25 })
				S.warn(P, 3.5, 1.45, c)
			end },
			{ 1.2, function()
				if log.Parent then
					S.remove(log)
				end
				if saw.Parent then
					S.fly(saw, S.cf(saw).Position, G.pos(u) + UP * 2, 0.3, 3, function()
						S.remove(saw)
					end)
				end
				st.on = true
				for i = 1, #frog do
					frog[i][1].Transparency = 0
				end
				S.say(X + UP * 5, "CRA!", WOOD, 0.6)
			end },
			{ 1.5, function()
				leap(P, 8 * k, "CRA-TOC!", function()
					local Q = (e.alive and S.ground(G.pos(e))) or (P + d * 4)
					S.warn(Q, 3.5, 0.75, c)
					G.after(0.1, function()
						leap(Q, 4 * k, "CRA!")
					end, "motosega")
				end)
			end },
			{ 3.0, function()
				local p = st.cf.Position
				S.show("props", p + UP * 1.5, { mode = "cube", c = DUST, n = 10, size = 0.3 })
				for i = 1, #frog do
					S.fade(frog[i][1], 0.25)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			carve(ps, item, w)
		end,
	}
end
