-- ASTEROIDE (stella B): un asteroide infuocato piomba accanto a te, ci salti sopra e lo cavalchi
-- come una tavola da surf spaziale: serpeggia verso il nemico (la scia d'avviso si vede prima),
-- sale in alto e si schianta. Cratere, e schegge luminose che schizzano su chi e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 130, 40)
	local GLOW = Color3.fromRGB(120, 230, 255)
	local ROCK = Color3.fromRGB(90, 80, 75)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local RH = 3 * sz
		local crashR = math.clamp(7 * math.sqrt(sz), 6, 12)
		local c = G.fxColor(item.fx, FIRE)
		local rock = S.model(item, { height = RH })
		rec.model = rock
		local home = G.pos(u)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local landAt = S.ground(home + side * 4)
		local sky = landAt - dir * 25 + UP * 60

		-- 1) arriva dal cielo infuocato e si pianta accanto a te (entrata: niente danni)
		S.warn(landAt, 3, 0.7, c)
		local trail = S.part({ shape = "Ball", size = Vector3.new(RH, RH, RH), color = c, neon = true, transp = 0.4, life = 1 })
		S.fly(rock, sky, landAt, 0.7, 0, function()
			S.remove(trail)
			S.fx("boom", { pos = landAt, r = 4, c = c })
			S.shake(landAt, 1.2)
			S.show("smoke", landAt, { c = ROCK, n = 3 })
		end, 1.5)
		S.anim(0.7, function(a)
			if trail.Parent and rock.Parent then
				trail.CFrame = CFrame.new(S.cf(rock).Position + UP * RH * 0.5)
				trail.Transparency = 0.4 + 0.5 * a
			end
		end)

		-- bersaglio: il nemico piu' vicino (o dritto davanti)
		local e = S.enemy(u, 45)
		local tgt = e and S.ground(G.pos(e)) or S.ground(home + dir * 24)
		local fwd = G.flatDir(landAt, tgt)
		print("DBG start", tgt, home, e)
		local fside = Vector3.new(-fwd.Z, 0, fwd.X)
		local P0 = landAt + UP * RH
		local Q = tgt - fwd * 3 + UP * 14
		local SURF, SLAM = 1.5, 0.35
		local function path(t)
			if t <= SURF then
				local a = t / SURF
				local p = P0:Lerp(Q, S.ease.inOut(a))
				return p + fside * math.sin(a * math.pi * 2) * 4 + UP * math.sin(a * math.pi) * 2
			end
			local a = math.min(1, (t - SURF) / SLAM)
			return Q:Lerp(tgt + UP * RH * 0.4, a * a)
		end

		-- 2) "SALI!": salto sopra, la scia d'avviso fino al bersaglio
		S.seq({
			{ 0.8, function()
				if not (S.alive(rec) and u.alive and rock.Parent) then
					return
				end
				S.say(u.model, "SALI A BORDO!", GLOW, 1)
				G.motion(u, "impulse", UP * 40 + G.flatDir(G.pos(u), landAt) * 8)
				S.fx("line", { from = landAt + UP * 0.3, to = tgt + UP * 0.3, c = c, w = 1.2 })
				S.warn(tgt, crashR, 0.6 + SURF + SLAM, c)
			end },
			-- 0,6 s prima dello schianto corregge la mira sul nemico (con un avviso nuovo)
			{ 1.4 + SURF + SLAM - 0.6, function()
				if not (S.alive(rec) and e and e.alive) then
					return
				end
				local now = S.ground(G.pos(e))
				print("DBG retarget", now, tgt, G.pos(u))
				if (now - tgt).Magnitude > 1.5 and (now - tgt).Magnitude < 18 then
					tgt = now
					S.warn(tgt, crashR, 0.6, c)
				end
			end },
			{ 1.4, function()
				if not (S.alive(rec) and rock.Parent) then
					return
				end
				S.say(rock, "WHOOOSH!", FIRE, 1)
				local seen = {}
				local last = path(0)
				local nextPush = 0
				S.anim(SURF + SLAM, function(a, dt)
					if not rock.Parent then
						return
					end
					local t = a * (SURF + SLAM)
					local p = path(t)
					local look = p - last
					local face = Vector3.new(look.X, 0, look.Z)
					if face.Magnitude < 0.01 then
						face = fwd
					end
					S.place(rock, CFrame.lookAt(p - UP * RH, p - UP * RH + face.Unit) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.2))
					S.sweep(u, last, p, 3, 5 * k, { fx = item.fx, knock = 35, bag = rec }, seen)
					last = p
					-- tu stai in piedi sopra la roccia
					if u.alive and t >= nextPush then
						nextPush = t + 0.1
						local want = path(math.min(SURF + SLAM, t + 0.12)) + UP * 2.5
						local v = (want - G.pos(u)) / 0.12
						if v.Magnitude > 140 then
							v = v.Unit * 140
						end
						G.motion(u, "dash", v, 0.15)
					end
				end, function()
					-- 3) schianto: cratere e rimbalzo
					if not (S.alive(rec) and rock.Parent) then
						return
					end
					S.fx("crater", { pos = tgt, r = crashR })
					print("DBG crash", tgt, e and G.pos(e), G.pos(u))
					S.boom(u, tgt + UP, crashR, 16 * k, { fx = item.fx, knock = 60, c = c, bag = rec })
					S.shake(tgt, 2.5)
					S.show("label", tgt + UP * 6, { tx = "CRATERE!", c = FIRE })
					if u.alive then
						G.motion(u, "impulse", UP * 45 - fwd * 18)
					end
					-- 4) schegge luminose: ognuna col suo avviso
					local near = G.targets(u.team, tgt, 16)
					for i = 1, 6 do
						local land
						local t = near[i + 1]
						if t and i <= 2 then
							land = S.ground(G.pos(t.u))
						else
							local ang = i / 6 * math.pi * 2
							land = S.ground(tgt + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (5 + (i % 2) * 4))
						end
						S.warn(land, 3, 0.6, GLOW)
						local shard = S.part({ size = Vector3.new(0.8, 0.8, 1.4), color = GLOW, neon = true, life = 1.5 })
						S.fly(shard, tgt + UP * 2, land + UP * 0.5, 0.6, 6, function()
							S.remove(shard)
							if S.alive(rec) then
								S.fx("pop", { pos = land + UP, r = 2.5, c = GLOW })
								S.hit(u, land + UP, 3, 5 * k, { fx = item.fx, knock = 15, bag = rec })
							end
						end, 2)
					end
					S.seq({
						{ 1.2, function()
							if rock.Parent then
								S.show("sparkle", rock, { c = GLOW })
								S.fade(rock, 0.8)
							end
						end },
					})
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
