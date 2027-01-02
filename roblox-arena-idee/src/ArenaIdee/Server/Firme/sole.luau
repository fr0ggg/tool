-- SOLE (stella B): il sole scende dal cielo e si ferma sopra di te, con gli occhiali da sole.
-- Tre ondate di calore (ognuna col suo cerchio d'avviso): i nemici sudano e diventano rossi come
-- aragoste. Poi abbassa gli occhiali, punta il nemico piu' forte e concentra un raggio rovente.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local HOT = Color3.fromRGB(255, 120, 40)
	local LOBSTER = Color3.fromRGB(255, 70, 50)
	local SWEAT = Color3.fromRGB(120, 200, 255)
	local BLACK = Color3.fromRGB(20, 20, 25)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 5 * sz
		local R = math.clamp(13 * math.sqrt(sz), 10, 20)
		local c = G.fxColor(item.fx, HOT)
		local sun = S.model(item, { height = H })
		rec.model = sun
		-- occhiali: due lenti e il ponte
		local lensL = S.part({ shape = "Cylinder", size = Vector3.new(0.2, H * 0.32, H * 0.32), color = BLACK, life = 10 })
		local lensR = S.part({ shape = "Cylinder", size = Vector3.new(0.2, H * 0.32, H * 0.32), color = BLACK, life = 10 })
		local bridge = S.part({ size = Vector3.new(H * 0.16, 0.15, 0.15), color = BLACK, life = 10 })
		rec.bits = { lensL, lensR, bridge }
		local st = { y = 0.6, glasses = 0.08, wink = 1, lift = 0, face = dir }
		local start = G.pos(u) + UP * 45
		S.place(sun, CFrame.new(start))

		-- il sole segue chi l'ha chiamato e guarda il nemico piu' vicino
		local t0 = G.now()
		S.loop(function(dt, t)
			if not (S.alive(rec) and sun.Parent) then
				for _, p in ipairs(rec.bits) do
					S.remove(p)
				end
				return false
			end
			local base = (u.alive and G.pos(u) or start) + UP * (8 + st.lift)
			local e = S.enemy(u, 40)
			if e then
				st.face = G.flatDir(base, G.pos(e))
			end
			local a = math.min(1, t / 1.0)
			local p = start:Lerp(base, S.ease.out(a)) + UP * math.sin(t * 2) * 0.3
			local cf = S.face(p, st.face)
			S.place(sun, cf * CFrame.Angles(0, 0, math.sin(t * 1.5) * 0.08))
			local mid = cf * CFrame.new(0, H * 0.5, 0)
			local ring = CFrame.Angles(0, math.pi / 2, 0)
			lensL.CFrame = mid * CFrame.new(-H * 0.18, H * st.glasses, -H * 0.5) * ring
			lensR.CFrame = mid * CFrame.new(H * 0.18, H * st.glasses, -H * 0.5) * ring
			lensR.Size = Vector3.new(0.2, H * 0.32 * st.wink, H * 0.32)
			bridge.CFrame = mid * CFrame.new(0, H * st.glasses + H * 0.04, -H * 0.52)
			return true
		end, 9)
		S.fx("spawn", { pos = start - UP * 20, r = 6, c = GOLD })
		S.seq({
			{ 0.9, function()
				if sun.Parent then
					S.say(sun, "CHE CALDUCCIO!", GOLD, 1.2)
					S.show("spot", sun, { c = GOLD, dur = 1 })
				end
			end },
		})

		-- 1) tre ondate di calore: avviso 0,6 s, poi il caldo (chi suda diventa un'aragosta)
		local sweated = {}
		for i = 1, 3 do
			local warnAt = 1.2 + (i - 1) * 0.9
			S.seq({
				{ warnAt, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local center = S.ground(G.pos(u))
					S.warn(center, R, 0.6, c)
					S.seq({
						{ 0.6, function()
							if not (S.alive(rec) and sun.Parent) then
								return
							end
							S.show("ring", center, { c = c, r = R, dur = 0.6 })
							S.fx("pulse", { pos = center, r = R, c = c })
							local _, list = S.hit(u, center, R, 3 * k, { fx = item.fx, knock = 0, bag = rec })
							for j = 1, #list do
								local t = list[j].u
								S.show("tint", t, { c = LOBSTER, dur = 2.5 })
								S.show("glyphs", t, { tx = "'", c = SWEAT, mode = "rain", dur = 0.8 })
								if not sweated[t] then
									sweated[t] = true
									if t.model then
										S.say(t.model, "SUDO!", SWEAT, 1)
									end
								end
							end
						end },
					})
				end },
			})
		end

		-- 2) il piu' forte: occhiali giu', mira, raggio rovente
		S.seq({
			{ 4.0, function()
				if not (S.alive(rec) and sun.Parent and u.alive) then
					return
				end
				local best, bestHp = nil, -1
				for _, e in ipairs(G.targets(u.team, G.pos(u), 45)) do
					local hp = G.getHp(e.u)
					if hp > bestHp then
						best, bestHp = e.u, hp
					end
				end
				S.anim(0.3, function(a)
					st.glasses = 0.08 - 0.22 * a
				end)
				S.say(sun, best and "TU, IL PIU' FORTE!" or "NESSUNO?", GOLD, 1.1)
				if not best then
					return
				end
				local tp = S.ground(G.pos(best))
				S.warn(tp, 4.5, 1.0, GOLD)
				-- il raggio si concentra: filo sottile che si stringe
				for j = 0, 3 do
					G.after(j * 0.25, function()
						if sun.Parent and S.alive(rec) then
							local from = S.cf(sun).Position + UP * H * 0.5
							S.fx("line", { from = from, to = tp + UP * 0.5, c = GOLD, w = 0.15 + j * 0.05 })
						end
					end, "sole mira")
				end
				S.seq({
					{ 1.0, function()
						if not (sun.Parent and S.alive(rec)) then
							return
						end
						local from = S.cf(sun).Position + UP * H * 0.5
						S.fx("line", { big = true, from = from, to = tp + UP * 0.5, c = HOT, w = 1.6 })
						S.fx("beamhit", { pos = tp + UP * 0.5, c = HOT })
						S.fx("crater", { pos = tp, r = 3 })
						S.hit(u, tp + UP, 4.5, 16 * k, { fx = item.fx, burn = 2, knock = 25, bag = rec })
						S.show("label", tp + UP * 5, { tx = "SFRIIIGOLA!", c = HOT })
						S.show("smoke", tp, { c = Color3.fromRGB(90, 80, 70), n = 4 })
					end },
				})
			end },
			-- 3) occhiolino, saluto e risale in cielo
			{ 6.2, function()
				if not (sun.Parent and S.alive(rec)) then
					return
				end
				st.wink = 0.15
				S.say(sun, "ABBRONZATI!", GOLD, 1)
				S.anim(1.2, function(a)
					st.lift = 40 * a * a
				end)
				S.seq({
					{ 0.3, function()
						st.wink = 1
					end },
					{ 0.8, function()
						if sun.Parent then
							S.fade(sun, 0.4)
						end
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 8
			rec.expires = G.now() + 8
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
