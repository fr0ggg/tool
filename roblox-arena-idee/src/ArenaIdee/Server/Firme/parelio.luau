-- PARELIO (stella M, summon): il finto sole che attira gli attacchi dei nemici resta. In piu' ai due lati del
-- nemico spuntano altri DUE SOLI FINTI, ognuno col suo alone, e litigano su chi e' quello vero:
-- "IL SOLE SONO IO!" "NO, SONO IO!". Si gonfiano a turno per sembrare piu' grandi, poi si sparano un raggio
-- di sole a vicenda proprio attraverso il nemico (il cerchio e' l'avviso). Alla fine si lanciano uno contro
-- l'altro: "BONK!", il nemico in mezzo prende la capocciata, e i due soli restano li' a vedere le stelle.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 225, 90)
	local HALO = Color3.fromRGB(255, 170, 60)
	local EYE = Color3.fromRGB(60, 40, 20)

	local function quarrel(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or SUN
		local cH = item.colors[2] or HALO
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local suns = {}
		for i = 1, 2 do
			suns[i] = {
				s = (i == 1) and 1 or -1,
				ball = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cS, neon = true, life = L }),
				halo = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 5.2, 5.2), color = cH, transp = 0.5, life = L }),
				e1 = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = EYE, life = L }),
				e2 = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = EYE, life = L }),
				g = 1,
				x = 7,
			}
		end
		local st = { rise = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and suns[1].ball.Parent) then
				return false
			end
			for i = 1, 2 do
				local s = suns[i]
				local p = P + side * (s.x * s.s) + UP * (5 + 8 * (1 - st.rise) + math.sin(t * 3 + i) * 0.3)
				local cf = CFrame.lookAt(p, Vector3.new(P.X, p.Y, P.Z))
				s.ball.Size = Vector3.new(3, 3, 3) * s.g
				s.ball.CFrame = cf
				s.halo.Size = Vector3.new(0.2, 5.2 * s.g, 5.2 * s.g)
				s.halo.CFrame = cf * CFrame.Angles(t * 2, 0, 0)
				s.e1.CFrame = cf * CFrame.new(-0.5 * s.g, 0.4 * s.g, -1.35 * s.g)
				s.e2.CFrame = cf * CFrame.new(0.5 * s.g, 0.4 * s.g, -1.35 * s.g)
			end
			return S.alive(rec)
		end, L)
		local function puff(i)
			S.anim(0.3, function(a)
				suns[i].g = 1 + 0.45 * math.sin(a * math.pi)
			end)
		end
		S.anim(0.4, function(a)
			st.rise = S.ease.out(a)
		end)
		S.say(suns[1].ball, "IL SOLE SONO IO!", cS, 0.6)
		puff(1)
		S.seq({
			{ 0.45, function()
				S.say(suns[2].ball, "NO, SONO IO!", cS, 0.6)
				puff(2)
				S.warn(P, 3.2, 0.7, c)
			end },
			{ 1.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local a, b = suns[1].ball.Position, suns[2].ball.Position
				S.fx("line", { c = c, from = a, to = b, w = 0.6 })
				S.show("label", P + UP * 8, { tx = "ZZAP!", c = c, size = 1 })
				S.hit(u, P, 3.2, 5 * k, { knock = 0, burn = 1, fx = item.fx, bag = rec })
				S.say(suns[1].ball, "GRRR!", cH, 0.5)
				S.warn(P, 4, 0.75, c)
			end },
			{ 1.45, function()
				for i = 1, 2 do
					local s = suns[i]
					S.anim(0.35, function(a)
						s.x = 7 + 2 * a
					end)
				end
			end },
			{ 1.8, function()
				for i = 1, 2 do
					local s = suns[i]
					S.anim(0.12, function(a)
						s.x = 9 - 7.6 * a
					end)
				end
			end },
			{ 1.92, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "BONK!", c = cS, size = 1.4 })
				S.show("glyphs", P + UP * 7, { tx = "*", c = cS, n = 8, mode = "spin" })
				S.shake(P, 0.6)
				S.hit(u, P, 4, 9 * k, { knock = 20, up = 10, stun = 0.8, fx = item.fx, bag = rec })
				for i = 1, 2 do
					local s = suns[i]
					S.anim(0.4, function(a)
						s.x = 1.4 + 4 * S.ease.out(a)
					end)
				end
			end },
			{ 2.5, function()
				S.say(suns[2].ball, "CHE STELLE...", cH, 0.6)
				for i = 1, 2 do
					for _, p in pairs(suns[i]) do
						if typeof(p) == "Instance" then
							S.fade(p, 0.6)
						end
					end
				end
			end },
			{ 3.3, function()
				st.on = false
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.35, function()
				quarrel(rec)
			end, "parelio")
		end,
	}
end
