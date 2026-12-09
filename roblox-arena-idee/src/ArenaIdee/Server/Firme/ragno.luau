-- RAGNO (stella B): il ragno si cala dal cielo appeso a un filo ("ZIIIP!"), pianta due paletti di
-- seta e tesse una ragnatela gigante fra i due punti. Chi la tocca resta appiccicato; il ragno
-- corre da lui (cerchio bianco), lo impacchetta in un bozzolo e lo calcia via rotolando.
-- Se nessuno ci casca, spara un filo sul nemico piu' vicino e lo trascina nella tela.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILK = Color3.fromRGB(245, 245, 250)

	local function strand(rec, a, b, w)
		local len = math.max(0.2, (b - a).Magnitude)
		local p = S.part({ size = Vector3.new(w or 0.18, w or 0.18, len), cf = CFrame.lookAt((a + b) / 2, b), color = SILK, neon = true, transp = 0.15, life = 9 })
		rec.web = rec.web or {}
		rec.web[#rec.web + 1] = p
		return p
	end

	local function clearWeb(rec)
		for _, p in ipairs(rec.web or {}) do
			if p.Parent then
				S.fade(p, 0.5)
			end
		end
		rec.web = {}
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local P = S.ground(spot)
		local W = 8 * math.sqrt(math.clamp(item.size or 1, 0.7, 2))
		local A, B = S.ground(P - side * W), S.ground(P + side * W)
		local spider = S.model(item, { height = 2.5 })
		rec.model = spider
		local sh = 1.2
		local spPos = P + UP * 18
		local function put(p, look)
			if spider.Parent then
				S.place(spider, S.face(p, look or dir))
			end
		end
		put(spPos)
		local thread = S.part({ size = Vector3.new(0.12, 0.12, 1), color = SILK, neon = true, life = 10 })
		local top = P + UP * 40
		local function threadTo(p)
			if thread.Parent then
				local len = math.max(0.2, (top - p).Magnitude)
				thread.Size = Vector3.new(0.12, 0.12, len)
				thread.CFrame = CFrame.lookAt((top + p) / 2, p)
			end
		end
		threadTo(spPos)

		-- 1) si cala dal filo
		S.say(spider, "ZIIIP!", SILK, 0.9)
		S.anim(0.9, function(a)
			spPos = P + UP * (18 * (1 - S.ease.out(a)) + sh * 0)
			put(spPos)
			threadTo(spPos + UP * 1.5)
		end, function()
			S.fx("thud", { pos = P, r = 2 })
			if thread.Parent then
				S.fade(thread, 0.4)
			end
		end)

		-- 2) tesse la ragnatela fra due paletti
		local webOn = false
		S.seq({
			{ 1.0, function()
				if not S.alive(rec) then
					return
				end
				S.say(spider, "TESSO!", SILK, 0.8)
				strand(rec, A, A + UP * 6, 0.35)
				strand(rec, B, B + UP * 6, 0.35)
				S.fx("spawn", { pos = A, r = 1.5, c = SILK })
				S.fx("spawn", { pos = B, r = 1.5, c = SILK })
				local lines = {
					{ A + UP * 0.8, B + UP * 0.8 }, { A + UP * 3, B + UP * 3 }, { A + UP * 5.5, B + UP * 5.5 },
					{ A + UP * 0.5, B + UP * 5.5 }, { A + UP * 5.5, B + UP * 0.5 }, { P + UP * 0.3, P + UP * 6 },
				}
				for i = 1, #lines do
					S.seq({
						{ i * 0.1, function()
							if S.alive(rec) then
								strand(rec, lines[i][1], lines[i][2])
								S.fx("pop", { pos = (lines[i][1] + lines[i][2]) / 2, r = 1, c = SILK })
							end
						end },
					})
				end
			end },
			{ 1.7, function()
				webOn = true
			end },
		})

		-- 3) appiccicati, impacchettati e calciati via
		local stuck, queue = {}, {}
		local busy = false
		local shots = 0
		local nextShot = 2.4
		local function wrap(t)
			busy = true
			local from = spPos
			local at = S.ground(G.pos(t))
			S.warn(at, 3, 0.6, SILK)
			S.anim(0.5, function(a)
				spPos = from:Lerp(at - G.flatDir(from, at) * 1.5, a)
				put(spPos, G.flatDir(from, at))
			end)
			S.seq({
				{ 0.6, function()
					busy = false
					if not (S.alive(rec) and t.alive) then
						return
					end
					local q = G.pos(t)
					if Vector3.new(q.X - at.X, 0, q.Z - at.Z).Magnitude > 4 then
						return
					end
					S.hitOne(u, t, 7 * k, { knock = 0, fx = item.fx, bag = rec })
					S.show("label", q + UP * 4, { tx = "IMPACCHETTATO!", c = SILK })
					local away = G.flatDir(spPos, q)
					G.knock(t, away * 50 + UP * 12)
					local cocoon = S.part({ size = Vector3.new(3.4, 4.2, 3.4), shape = "Ball", color = SILK, mat = "Fabric", life = 2 })
					local spin = 0
					S.loop(function(dt, tt)
						if tt > 1.3 or not t.alive or not cocoon.Parent then
							if cocoon.Parent then
								S.fx("poof", { pos = cocoon.Position, r = 2, c = SILK })
							end
							S.remove(cocoon)
							return false
						end
						spin = spin + dt * 10
						cocoon.CFrame = S.face(G.pos(t), away) * CFrame.Angles(-spin, 0, 0)
						return true
					end, 2)
				end },
			})
		end
		S.loop(function(dt, tt)
			if tt > 7.6 or not S.alive(rec) then
				return false
			end
			if not webOn then
				return true
			end
			-- chi tocca la tela resta appiccicato
			local list = G.targets(u.team, P, W + 3)
			for i = 1, #list do
				local o = list[i].u
				if not stuck[o] and G.hitDist(o, A + UP * 1.5, B + UP * 1.5) <= 1.8 + (o.radius or 1) then
					stuck[o] = true
					S.status(o, "glue", 1.5, 1, u)
					S.status(o, "sticky", 3, 1, u)
					S.say(G.pos(o) + UP * 3, "APPICCICATO!", SILK, 0.9)
					queue[#queue + 1] = o
				end
			end
			if not busy and #queue > 0 then
				local o = table.remove(queue, 1)
				if o.alive then
					wrap(o)
				end
			elseif not busy and tt >= nextShot and shots < 2 then
				-- filo sul nemico piu' vicino: lo trascina nella tela
				local e = G.nearestEnemy(u.team, P, 30)
				if e and not stuck[e] then
					shots = shots + 1
					nextShot = tt + 2.6
					busy = true
					local at = S.ground(G.pos(e))
					S.warn(at, 3, 0.6, SILK)
					S.say(spider, "PSST!", SILK, 0.6)
					local line = S.part({ size = Vector3.new(0.15, 0.15, 1), color = SILK, neon = true, life = 1.4 })
					S.anim(1.2, function(a)
						if not line.Parent then
							return
						end
						local a0 = spPos + UP
						local b0 = (a < 0.5) and a0:Lerp(at + UP, a * 2) or G.pos(e)
						local len = math.max(0.2, (b0 - a0).Magnitude)
						line.Size = Vector3.new(0.15, 0.15, len)
						line.CFrame = CFrame.lookAt((a0 + b0) / 2, b0)
					end, function()
						S.remove(line)
					end)
					S.seq({
						{ 0.6, function()
							local q = G.pos(e)
							if not (S.alive(rec) and e.alive) or Vector3.new(q.X - at.X, 0, q.Z - at.Z).Magnitude > 4 then
								busy = false
								return
							end
							S.anim(0.5, function(a, dt2)
								if e.alive then
									local d = P - G.pos(e)
									local flat = Vector3.new(d.X, 0, d.Z)
									if flat.Magnitude > 1 then
										G.pull(e, flat.Unit * math.min(flat.Magnitude, 35 * dt2))
									end
								end
							end, function()
								busy = false
								if e.alive and not stuck[e] then
									stuck[e] = true
									S.status(e, "glue", 1.5, 1, u)
									S.say(G.pos(e) + UP * 3, "APPICCICATO!", SILK, 0.9)
									queue[#queue + 1] = e
								end
							end)
						end },
					})
				else
					nextShot = tt + 1
				end
			end
			return true
		end, 8)

		-- 4) se ne va risalendo
		S.seq({
			{ 7.8, function()
				clearWeb(rec)
				if spider.Parent then
					S.say(spider, "RISALGO IL FILO!", SILK, 0.7)
					local from = spPos
					S.anim(0.6, function(a)
						put(from + UP * 20 * a * a)
					end, function()
						S.remove(spider)
					end)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 8.6
			rec.expires = G.now() + 8.6
			local u = S.owner(rec)
			dir = dir or S.dir(u)
			run(rec, spot or S.front(u, 9), dir)
		end,
		onEnd = function(rec)
			clearWeb(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
