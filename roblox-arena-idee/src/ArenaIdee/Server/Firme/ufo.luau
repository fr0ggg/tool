-- UFO (stella A): luci colorate in cielo e un suono strano "UUuuIIIuu~": il disco scende (cinematica),
-- si ferma sopra un nemico e accende il raggio traente: chi resta nella luce viene sollevato, fatto girare
-- in aria e sganciato sugli altri come una bomba. Lo fa due volte, poi riparte verso il cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEAM = Color3.fromRGB(150, 255, 150)
	local LIGHTS = { Color3.fromRGB(255, 80, 80), Color3.fromRGB(80, 200, 255), Color3.fromRGB(255, 230, 80) }
	local ALT = 14

	local function target(u, from, dir, skip)
		local t = nil
		if G.Ideas and G.Ideas.enemyInFront and not skip then
			t = G.Ideas.enemyInFront(u, from, dir, 50)
		end
		if t then
			return t
		end
		local list = G.targets(u.team, from, 50)
		for i = 1, #list do
			if list[i].u ~= skip then
				return list[i].u
			end
		end
		return nil
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.6, 2.5)
		local H = math.clamp(5 * size, 3.5, 12)
		local fx = item.fx or {}
		local c = (fx.fire or fx.ice or fx.shock or fx.poison) and G.fxColor({ fire = fx.fire, ice = fx.ice, shock = fx.shock, poison = fx.poison }, BEAM) or BEAM
		local ufo = S.model(item, { height = H })
		rec.model = ufo
		local state = { cur = spot + UP * 70 + dir * 20, beam = nil, spin = 0 }
		local lights = {}
		for i = 1, 3 do
			lights[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8) * size, color = LIGHTS[i], neon = true })
		end
		local beam = S.part({ shape = "Cylinder", size = Vector3.new(1, 8, 8), color = c, neon = true, transp = 1 })
		rec.parts = { lights[1], lights[2], lights[3], beam }
		-- un ciclo solo: dondola, luci che cambiano colore, raggio sotto il disco
		S.loop(function(dt, t)
			if not (S.alive(rec) and ufo.Parent) then
				for i = 1, #rec.parts do
					S.remove(rec.parts[i])
				end
				return false
			end
			local p = state.cur + UP * math.sin(t * 2.2) * 0.4
			S.place(ufo, CFrame.new(p) * CFrame.Angles(math.sin(t * 1.7) * 0.06, t * 1.5, math.cos(t * 1.3) * 0.06))
			for i = 1, 3 do
				local a = t * 3 + i * 2.09
				lights[i].CFrame = CFrame.new(p + Vector3.new(math.cos(a) * H * 0.45, -0.2, math.sin(a) * H * 0.45))
				lights[i].Color = LIGHTS[((math.floor(t * 4) + i) % 3) + 1]
			end
			if state.beam then
				local g = S.ground(p)
				local len = math.max(1, p.Y - g.Y)
				beam.Size = Vector3.new(len, 7, 7)
				beam.CFrame = CFrame.new(g + UP * (len * 0.5)) * CFrame.Angles(0, t * 2, math.pi / 2)
				beam.Transparency = 0.65 + math.sin(t * 12) * 0.08
			else
				beam.Transparency = 1
			end
			return true
		end, 12)
		local function moveTo(to, time, done)
			local from = state.cur
			S.anim(time, function(a)
				state.cur = from:Lerp(to, S.ease.inOut(a))
			end, done)
		end
		-- 1) arrivo: luci in cielo e suono strano
		local hoverAt = S.ground(spot) + UP * ALT
		S.say(hoverAt + UP * 4, "UUuuIIIuu~", c, 1.4)
		moveTo(hoverAt, 1.1)
		if u then
			local side = Vector3.new(-dir.Z, 0, dir.X)
			S.cine(u, {
				title = "UN DISCO VOLANTE!",
				c = c,
				shots = {
					{ from = G.pos(u) - dir * 4 + UP * 2, at = state.cur, to = G.pos(u) - dir * 4 + UP * 2.5, t = 0.9, fov = 60 },
					{ from = hoverAt + side * 12 - UP * 9, at = hoverAt, t = 1.1, fov = 50 },
				},
			})
		end
		-- 2) rapimento: sopra il nemico, raggio (avviso 0,8 s), su, giro, sgancio sugli altri
		local abduct
		abduct = function(retry)
			if not (S.alive(rec) and u and u.alive) then
				return
			end
			local t = target(u, G.pos(u), S.dir(u), nil)
			if not t and not retry then
				-- nessuno in vista: gira un attimo e riprova
				S.say(ufo, "BIP BIP?", c, 0.6)
				G.after(0.8, function()
					abduct(true)
				end, "ufo")
				return
			end
			-- vola sopra il bersaglio seguendolo (l'avviso parte quando e' sopra)
			local from = state.cur
			S.anim(0.7, function(a)
				local over = (t and t.alive) and S.ground(G.pos(t)) or S.ground(from)
				state.cur = from:Lerp(over + UP * ALT, S.ease.inOut(a))
			end, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local g = S.ground(state.cur)
				state.beam = true
				S.warn(g, 4, 0.8, c)
				S.say(ufo, "BZZZZZ...", c, 0.8)
				local lifted = {}
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for _, e in ipairs(G.targets(u.team, g, 4.5)) do
							lifted[#lifted + 1] = e.u
							S.status(e.u, "lift", 1.6, 1, u)
							G.knock(e.u, UP * 75)
							S.say(G.pos(e.u) + UP * 3, "AIUTOOO!", Color3.new(1, 1, 1), 1)
						end
						if #lifted > 0 then
							S.fx("vortex", { pos = g + UP * 6, r = 4, time = 1.3, c = c })
						else
							S.say(ufo, "BIP?", c, 0.6)
						end
					end },
					{ 2.0, function()
						state.beam = nil
						if not (S.alive(rec) and u.alive) or #lifted == 0 then
							return
						end
						local other = target(u, g, S.dir(u), lifted[1])
						local drop = other and S.ground(G.pos(other)) or g
						if other and (S.ground(G.pos(other)) - g).Magnitude > 25 then
							drop = g
						end
						S.warn(drop, 7, 0.7, Color3.fromRGB(255, 90, 60))
						S.say(ufo, "SGANCIO!", c, 0.7)
						S.seq({
							{ 0.4, function()
								for i = 1, #lifted do
									local o = lifted[i]
									if o.alive then
										local d = drop - G.pos(o)
										G.knock(o, Vector3.new(d.X, 0, d.Z) * 2.2 - UP * 60)
									end
								end
							end },
							{ 0.7, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.fx("boom", { pos = drop, r = 7, c = c })
								S.fx("quake", { pos = drop, r = 8 })
								S.shake(drop, 1.5)
								local _, list = S.hit(u, drop, 7, 10 * k, { knock = 60, fx = item.fx, bag = rec })
								local got = {}
								for i = 1, #list do
									got[list[i].u] = true
								end
								for i = 1, #lifted do
									local o = lifted[i]
									if o.alive and not got[o] then
										S.hit(u, G.pos(o), 0.5, 6 * k, { knock = 20, bag = rec })
									end
								end
							end },
						})
					end },
				})
			end)
		end
		S.seq({
			{ 1.3, function()
				abduct(false)
			end },
			{ 5.2, function()
				abduct(false)
			end },
			-- 3) riparte verso il cielo
			{ 9.0, function()
				state.beam = nil
				if ufo.Parent then
					S.say(ufo, "UIIIuuu~", c, 0.8)
					moveTo(state.cur + UP * 60 - dir * 10, 0.8, function()
						S.remove(ufo)
					end)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 9.9
			rec.expires = G.now() + 9.9
			local u = S.owner(rec)
			dir = dir or S.dir(u)
			run(rec, spot or S.front(u, 10), dir)
		end,
		onEnd = function(rec)
			if rec.parts then
				for i = 1, #rec.parts do
					S.remove(rec.parts[i])
				end
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.5)
			end
		end,
	}
end
