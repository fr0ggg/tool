-- SIPARIO (stella K, shield): il sipario cala attorno a te e ferma i proiettili, come sempre. In piu'
-- davanti a te scende un secondo sipario rosso e oro chiuso, "INTERVALLO!": i colpi che ci finiscono
-- contro affondano nel velluto ("FLOP!"). Intanto sopra il nemico cala il SACCO DI SABBIA dei tiri di
-- scena (il cerchio e' l'avviso). "SECONDO ATTO!": il sipario si apre, la corda si sgancia e il sacco
-- gli piomba in testa: "TONF!". Piu' colpi ha ingoiato il velluto, piu' pesa il sacco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(180, 20, 35)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local SAND = Color3.fromRGB(200, 170, 120)
	local ROPE = Color3.fromRGB(150, 120, 80)

	local function act(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 50)
		local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3
		local C = S.ground(G.pos(u) + d * 4)
		local face = S.face(C, d)
		local rail = S.part({ size = Vector3.new(9, 0.5, 0.5), color = cG, mat = "Metal", life = L, cf = face * CFrame.new(0, 7.5, 0) })
		local left = S.part({ size = Vector3.new(4.4, 7, 0.4), color = cR, mat = "Fabric", life = L })
		local right = S.part({ size = Vector3.new(4.4, 7, 0.4), color = cR, mat = "Fabric", life = L })
		local hem = S.part({ size = Vector3.new(9, 0.4, 0.5), color = cG, life = L })
		local st = { open = 0, drop = 7, eaten = 0, P = nil, sy = 16, closed = true }
		local sack, rope
		S.loop(function(dt, t)
			if not left.Parent then
				return false
			end
			local y = 3.5 + st.drop
			left.CFrame = face * CFrame.new(-2.2 - st.open * 2.6, y, 0)
			right.CFrame = face * CFrame.new(2.2 + st.open * 2.6, y, 0)
			hem.CFrame = face * CFrame.new(0, y - 3.4, 0)
			hem.Transparency = st.open > 0.1 and 1 or 0
			if sack and sack.Parent and st.P then
				sack.CFrame = CFrame.new(st.P + UP * st.sy) * CFrame.Angles(0, t * 0.6, math.sin(t * 3) * 0.08)
				rope.Size = Vector3.new(0.2, 30 - st.sy, 0.2)
				rope.CFrame = CFrame.new(st.P + UP * (st.sy + 1.2 + (30 - st.sy) / 2))
			end
			-- il velluto chiuso ingoia i proiettili che arrivano
			if st.closed and u.alive then
				local pr = S.projectiles(u, C + UP * 3.5, 5)
				for i = 1, #pr do
					S.absorb(pr[i])
					st.eaten = st.eaten + 1
					S.show("label", pr[i].pos, { tx = "FLOP!", c = cR, size = 0.6 })
				end
			end
			return t < L
		end, L)
		S.anim(0.35, function(a)
			st.drop = 7 * (1 - S.ease.bounce(a))
		end)
		S.say(rail, "INTERVALLO!", cG, 0.9)
		G.after(0.3, function()
			if not u.alive then
				return
			end
			local t2 = S.enemy(u, 50)
			local P = S.ground(t2 and G.pos(t2) or (G.pos(u) + d * 14))
			st.P = P
			sack = S.part({ shape = "Ball", size = Vector3.new(3, 3.6, 3), color = SAND, mat = "Fabric", life = L - 0.3, cf = CFrame.new(P + UP * 16) })
			rope = S.part({ size = Vector3.new(0.2, 1, 0.2), color = ROPE, mat = "Fabric", life = L - 0.3, cf = CFrame.new(P + UP * 24) })
			S.say(P + UP * 20, "ATTENTI AL TIRO!", cG, 0.8)
			S.warn(P, 3.5, 1.2, c)
		end, "sipario sacco")
		S.seq({
			{ 1.1, function()
				st.closed = false
				S.show("label", C + UP * 9, { tx = "SECONDO ATTO!", c = cG, size = 1.1 })
				S.anim(0.3, function(a)
					st.open = S.ease.out(a)
				end)
			end },
			{ 1.3, function()
				if not st.P then
					return
				end
				local from = st.sy
				S.anim(0.18, function(a)
					st.sy = from + (1.8 - from) * a * a
				end)
			end },
			{ 1.5, function()
				if not (u.alive and st.P) then
					return
				end
				local extra = math.min(st.eaten, 3)
				S.show("label", st.P + UP * 7, { tx = "TONF!", c = cR, size = 1.2 + extra * 0.15 })
				S.shake(st.P, 0.7)
				S.fx("poof", { c = SAND, pos = st.P, r = 3.5 })
				S.hit(u, st.P, 3.5, (8 + extra * 3) * k, { knock = 8, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				S.say(C + UP * 9, "SIPARIO!", cR, 0.7)
				S.anim(0.4, function(a)
					st.drop = 8 * a * a
				end)
				if sack and sack.Parent then
					S.fade(sack, 0.5)
					S.fade(rope, 0.3)
				end
				S.fade(rail, 0.6)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			act(ps, item)
		end,
	}
end
