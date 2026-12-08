-- PALLA DI FUOCO (stella B, arma): i tiri normali restano. Ogni terzo tiro il fuoco cresce davanti
-- alle tue mani fino a diventare grande come te ("SCOTTA..."), mentre per terra si accende la corsia.
-- La lanci: rotola lungo la corsia bruciando chi travolge e, dove finisce (cerchio segnato), esplode
-- in sei palline infuocate che rimbalzano due volte ciascuna, ognuna col suo cerchio a terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local CORE = Color3.fromRGB(255, 230, 120)

	local function fireball(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, item.colors[1] or FIRE)
		local dir = S.dir(u, ps.aim)
		local D = 5 * sz
		local L = math.clamp(26 * (item.speedMul or 1), 18, 36)
		local opts = { bag = w, fx = item.fx, knock = 30, burn = 1.5 }
		item.ready = math.max(item.ready or 0, G.now() + 3.2)

		-- 1) il fuoco cresce davanti alle mani
		local ball = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, transp = 0.1, life = 4 })
		local core = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = CORE, neon = true, life = 4 })
		S.say(u.model, "SCOTTA...", c, 0.8)
		S.fx("aura", { model = u.model, c = c, r = 3, time = 0.8 })
		local g0 = S.ground(G.pos(u))
		S.fx("line", { from = g0 + dir * 3 + UP * 0.15, to = g0 + dir * (3 + L) + UP * 0.15, c = c, w = D * 0.5 })
		S.warn(g0 + dir * 6, D * 0.6, 0.8, c)
		S.anim(0.8, function(a)
			if ball.Parent and u.alive and u.root then
				local s = 0.6 + (D - 0.6) * S.ease.out(a)
				local p = u.root.Position + S.dir(u, ps.aim) * (1.5 + s * 0.5) + UP * (s * 0.3)
				ball.Size = Vector3.new(s, s, s)
				core.Size = Vector3.new(s * 0.6, s * 0.6, s * 0.6)
				ball.CFrame = CFrame.new(p)
				core.CFrame = CFrame.new(p)
			end
		end)

		S.seq({
			-- 2) rotola bruciando
			{ 0.8, function()
				if not (ball.Parent and u.alive and u.root) then
					S.remove(ball)
					S.remove(core)
					return
				end
				dir = S.dir(u, ps.aim)
				S.say(u.model, "ROTOLA!", c, 0.6)
				local start = S.ground(u.root.Position + dir * 3) + UP * (D / 2)
				local stop = S.ground(start + dir * L) + UP * (D / 2)
				local landAt = S.ground(stop)
				S.warn(landAt, 7 * sz, 1.1, c)
				local side = Vector3.new(-dir.Z, 0, dir.X)
				local prev = start
				local seen = {}
				local spark = 0
				S.anim(1.1, function(a, dt)
					if not ball.Parent then
						return
					end
					local p = start:Lerp(stop, a)
					p = Vector3.new(p.X, S.ground(p).Y + D / 2, p.Z)
					local roll = CFrame.fromAxisAngle(side, -a * L / (D / 2))
					ball.CFrame = CFrame.new(p) * roll
					core.CFrame = CFrame.new(p)
					local hits = S.sweep(u, prev, p, D / 2, 6 * k, opts, seen)
					for i = 1, #hits do
						S.say(G.pos(hits[i]) + UP * 2, "AHIA!", CORE, 0.6)
					end
					spark = spark + dt
					if spark > 0.15 then
						spark = 0
						S.fx("pop", { pos = S.ground(p) + UP * 0.3, r = 1.2, c = c })
					end
					prev = p
				end, function()
					-- 3) esplode in sei palline che rimbalzano
					S.remove(ball)
					S.remove(core)
					if not u.alive then
						return
					end
					S.boom(u, landAt, 7 * sz, 8 * k, { bag = w, fx = item.fx, c = c })
					S.show("label", landAt, { tx = "FWOOOM!", c = c })
					S.shake(landAt, 1.5)
					for i = 1, 6 do
						local ang = (i / 6) * math.pi * 2 + math.random() * 0.4
						local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local p1 = S.ground(landAt + d * (6 + math.random() * 3))
						local p2 = S.ground(p1 + d * 5)
						S.warn(p1, 2.2, 0.6, c)
						S.warn(p2, 2.2, 1.0, c)
						local s = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2) * sz, color = c, neon = true, life = 2.5 })
						S.seq({
							{ 0.05, function()
								S.fly(s, landAt + UP, p1 + UP * 0.6, 0.55, 5, function()
									S.hit(u, p1, 2.2, 3 * k, opts)
									S.fx("pop", { pos = p1, r = 1.5, c = c })
									S.fly(s, p1 + UP * 0.6, p2 + UP * 0.6, 0.4, 3, function()
										S.hit(u, p2, 2.2, 3 * k, opts)
										S.fx("poof", { pos = p2, r = 1.5, c = c })
										S.fade(s, 0.3)
									end)
								end)
							end },
						})
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 3 ~= 2 then
				return false
			end
			return fireball(ps, item, w)
		end,
	}
end
