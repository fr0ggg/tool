-- EGIDA (stella J, shield): lo scudo della dea para tutto quello che arriva davanti, come sempre. In piu'
-- accanto a te compaiono cinque SCUDI FANTASMA di bronzo in fila, come una falange: battono a terra
-- "UN! DUE!" mentre per terra si accende la corsia dorata (l'avviso). Poi "FALANGE!": il muro di scudi
-- avanza a passo di marcia, ingoia i colpi che gli arrivano contro e alla fine da' una "SPINTA!" enorme.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRONZE = Color3.fromRGB(205, 140, 70)
	local GOLD = Color3.fromRGB(255, 210, 80)
	local N = 5
	local GAP = 2.7
	local LEN = 16

	local function phalanx(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		local cB = item.colors[1] or BRONZE
		local dir = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		local right = Vector3.new(-dir.Z, 0, dir.X)
		local start = S.ground(G.pos(u) + dir * 3)
		local stop = start + dir * LEN
		-- la corsia d'avviso e il cerchio della spinta finale
		local lane = S.part({ size = Vector3.new(N * GAP + 1, 0.06, LEN), cf = S.face((start + stop) / 2 + UP * 0.08, dir), color = c, neon = true, transp = 0.6, life = 2.4 })
		S.warn(stop, 6, 2.1, c)
		local shields = {}
		for i = 1, N do
			local disk = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.4, 3.4), color = cB, mat = "Metal", transp = 0.3, life = 3 })
			local boss = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, transp = 0.2, life = 3 })
			shields[i] = { disk = disk, boss = boss, x = (i - (N + 1) / 2) * GAP }
		end
		local st = { d = 0, bob = 0 }
		local function put()
			for i = 1, N do
				local s = shields[i]
				if s.disk.Parent then
					local hop = math.abs(math.sin(st.bob * math.pi + i * 0.6)) * 0.5
					local p = start + dir * st.d + right * s.x + UP * (2.1 + hop)
					local cf = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, math.pi / 2, 0)
					s.disk.CFrame = cf
					s.boss.CFrame = CFrame.new(p + dir * 0.3)
				end
			end
		end
		put()
		S.fx("spawn", { c = c, pos = start, r = 5 })
		S.say(shields[3].disk, "UN! DUE!", c, 0.8)
		S.anim(0.85, function(a)
			st.bob = a * 4
			put()
		end)
		-- marcia: avanza a scatti, ingoia i proiettili, travolge chi incontra
		local seen = {}
		G.after(0.9, function()
			if not u.alive then
				return
			end
			S.show("label", start + UP * 6, { tx = "FALANGE!", c = c, size = 1.2 })
			S.anim(1.2, function(a)
				local steps = a * 4
				local f = math.floor(steps)
				st.d = LEN * (f + S.ease.out(steps - f)) / 4
				st.bob = steps
				put()
				if not u.alive then
					return
				end
				local mid = start + dir * st.d + UP * 2
				S.sweep(u, mid - right * (N * GAP / 2), mid + right * (N * GAP / 2), 1.6, 6 * k, { knock = 12, fx = item.fx, bag = bag }, seen)
				local pr = S.projectiles(u, mid, N * GAP / 2 + 2)
				for j = 1, #pr do
					S.absorb(pr[j])
					S.show("label", pr[j].pos, { tx = "TONK!", c = cB, size = 0.6 })
				end
			end, function()
				if not u.alive then
					return
				end
				S.show("label", stop + UP * 6, { tx = "SPINTA!", c = c, size = 1.4 })
				S.show("ring", stop + UP, { c = c, r = 6, n = 2 })
				S.shake(stop, 0.8)
				S.hit(u, stop, 6, 9 * k, { knock = 45, up = 10, fx = item.fx, bag = bag })
				for i = 1, N do
					local s = shields[i]
					if s.disk.Parent then
						S.fly(s.disk, s.disk.Position, s.disk.Position + dir * 4 + UP * 2, 0.3, 1)
						S.fade(s.disk, 0.5)
						S.fade(s.boss, 0.3)
					end
				end
				S.fade(lane, 0.3)
			end)
		end, "egida marcia")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			phalanx(ps, item)
		end,
	}
end
