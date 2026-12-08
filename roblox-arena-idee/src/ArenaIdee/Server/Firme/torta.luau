-- TORTA (stella B): lanci una torta alla panna in faccia al nemico: "SPLAT!", la crema gli resta
-- sulla testa e non ci vede piu' (confuso). Poi, accanto a lui, la torta si moltiplica in una pila
-- altissima di torte che traballa ("OPS... OPS...") e crolla di lato su chi c'e' sotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 250, 235)
	local PINK = Color3.fromRGB(255, 160, 200)
	local CHOCO = Color3.fromRGB(110, 65, 40)
	local FLAME = Color3.fromRGB(255, 180, 60)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)
	local NLAYER = 7

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local cols = { item.colors[1] or CREAM, PINK, CHOCO }
		rec.bits = {}
		local pie = S.model(item, { height = 1.2 * sz })
		rec.model = pie
		local hand = G.pos(u) + dir * 2 + UP * 2
		S.place(pie, CFrame.new(hand))
		S.grow(pie, 0.3, 1, 0.3)
		S.say(u.model, "UNA TORTA PER TE!", PINK, 1)
		local victim, impact

		-- 1) torta in faccia
		S.seq({
			{ 0.4, function()
				if not (S.alive(rec) and u.alive and pie.Parent) then
					return
				end
				local e = S.enemy(u, 40)
				impact = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 14)
				S.warn(impact, 2.8, 0.6, CREAM)
				-- la torta vola verso la faccia (si vede arrivare per 0,6 s)
				local from = S.cf(pie).Position
				S.anim(0.6, function(a)
					if not pie.Parent then
						return
					end
					if e and e.alive and (S.ground(G.pos(e)) - impact).Magnitude < 10 then
						impact = S.ground(G.pos(e))
					end
					local p = from:Lerp(impact + UP * 2.5, a) + UP * (4 * a * (1 - a) * 3)
					S.place(pie, CFrame.lookAt(p, p + dir) * CFrame.Angles(a * 6, 0, 0))
				end, function()
					if not S.alive(rec) then
						return
					end
					S.remove(pie)
					S.fx("poof", { pos = impact + UP * 2.5, r = 3, c = CREAM })
					S.show("label", impact + UP * 5, { tx = "SPLAT!", c = PINK })
					local _, list = S.hit(u, impact + UP, 2.8, 7 * k, { fx = item.fx, knock = 8, bag = rec })
					victim = list[1] and list[1].u
					for i = 1, #list do
						local t = list[i].u
						S.status(t, "confuse", 2.5, 1, u)
						S.show("tint", t, { c = CREAM, dur = 2.5 })
						if t.model then
							S.say(t.model, "NON CI VEDO!", CREAM, 1.2)
						end
					end
					-- la crema resta sulla faccia per un po'
					if victim then
						local blob = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * sz, color = CREAM, life = 2.6 })
						local cherry = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(220, 30, 40), life = 2.6 })
						rec.bits[#rec.bits + 1] = blob
						rec.bits[#rec.bits + 1] = cherry
						local vt = victim
						S.anim(2.5, function(a)
							if blob.Parent and vt.alive then
								local hp = G.pos(vt) + UP * ((vt.height or 5) * 0.45)
								blob.CFrame = CFrame.new(hp)
								cherry.CFrame = CFrame.new(hp + UP * sz)
							end
						end, function()
							if blob.Parent then
								S.fade(blob, 0.2)
								S.fade(cherry, 0.2)
							end
						end)
					end
				end)
			end },
		})

		-- 2) la pila di torte cresce accanto al nemico
		local layers = {}
		local st = { ang = 0 }
		local B, axis, fall, side, LH
		S.seq({
			{ 1.5, function()
				if not (S.alive(rec) and u.alive and impact) then
					return
				end
				local at = victim and victim.alive and S.ground(G.pos(victim)) or impact
				local line = G.flatDir(G.pos(u), at)
				side = Vector3.new(-line.Z, 0, line.X)
				B = S.ground(at + side * 5)
				fall = -side
				axis = UP:Cross(fall).Unit
				LH = 1.1 * sz
				S.say(B + UP * 3, "SI MOLTIPLICA!", PINK, 1)
				for i = 1, NLAYER do
					G.after((i - 1) * 0.12, function()
						if not S.alive(rec) then
							return
						end
						local d = (3.4 - i * 0.18) * sz
						local p = S.part({ shape = "Cylinder", size = Vector3.new(LH * 0.95, d, d), color = cols[((i - 1) % 3) + 1], life = 7 })
						layers[i] = { part = p, y = (i - 0.5) * LH, born = G.now() }
						rec.bits[#rec.bits + 1] = p
						S.fx("pop", { pos = B + UP * (i * LH), r = 1.5, c = p.Color })
					end, "torta pila")
				end
				G.after(NLAYER * 0.12, function()
					if not S.alive(rec) then
						return
					end
					local candle = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.3, 0.3), color = PINK, life = 7 })
					local fire = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = FLAME, neon = true, life = 7 })
					layers[NLAYER + 1] = { part = candle, y = NLAYER * LH + 0.6, born = G.now(), upright = true }
					layers[NLAYER + 2] = { part = fire, y = NLAYER * LH + 1.4, born = G.now(), upright = true }
					rec.bits[#rec.bits + 1] = candle
					rec.bits[#rec.bits + 1] = fire
				end, "torta candelina")
				-- la pila segue l'angolo di caduta
				S.loop(function(dt, t)
					if not S.alive(rec) then
						return false
					end
					local any = false
					local rot = CFrame.new(B) * CFrame.fromAxisAngle(axis, st.ang)
					for i, l in pairs(layers) do
						if l.part.Parent and not l.free then
							any = true
							local pop = math.min(1, (G.now() - l.born) / 0.15)
							local cf = rot * CFrame.new(0, l.y * (0.6 + 0.4 * pop), 0)
							if l.upright then
								l.part.CFrame = cf * FLAT
							else
								l.part.CFrame = cf * CFrame.Angles(0, t * 0.5 + i, 0) * FLAT
							end
						end
					end
					return any or t < 1.5
				end, 6)
			end },
			-- 3) traballa: avviso lungo la linea dove cadra'
			{ 2.6, function()
				if not (S.alive(rec) and B) then
					return
				end
				S.say(B + UP * (NLAYER * LH + 2), "OPS... OPS...", PINK, 1)
				local LEN = NLAYER * LH + 1
				for i = 1, 3 do
					S.warn(S.ground(B + fall * (LEN * i / 3.2)), 2.8, 0.9, PINK)
				end
				S.anim(0.9, function(a)
					st.ang = math.sin(a * math.pi * 6) * math.rad(6) * (0.5 + a)
				end)
			end },
			-- 4) crolla
			{ 3.5, function()
				if not (S.alive(rec) and B) then
					return
				end
				local a0 = st.ang
				S.anim(0.45, function(a)
					st.ang = a0 + (math.pi / 2 - a0) * a * a
				end, function()
					if not S.alive(rec) then
						return
					end
					local LEN = NLAYER * LH + 1
					local tip = B + fall * LEN
					S.line(u, B + UP, tip + UP, 2.8, 11 * k, { fx = item.fx, knock = 40, stun = 0.5, bag = rec })
					S.shake((B + tip) / 2, 1.8)
					S.show("props", (B + tip) / 2, { c = CREAM, c2 = PINK, mode = "ball", n = 10 })
					S.show("label", (B + tip) / 2 + UP * 5, { tx = "CRASH DI PANNA!", c = PINK })
					S.fx("poof", { pos = tip, r = 4, c = CREAM })
					for _, l in pairs(layers) do
						if l.part.Parent then
							S.fade(l.part, 0.8)
						end
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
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
				S.remove(rec.model)
			end
		end,
	}
end
