-- PIPISTRELLO (stella B): da uno sbuffo di fumo nero esce lo stormo, che sale a spirale strillando
-- "SQUIK SQUIK!". In battaglia il capo stormo chiama gli altri ("ECO!") e tutti insieme girano a
-- giostra attorno al nemico a altezze diverse. Ogni giro parte un "ping" del sonar: un anello viola si
-- stringe sul nemico (e' l'avviso) e quando si chiude lo colpisce; al terzo ping il nemico resta confuso
-- e cammina a casaccio, e dalla sua testa partono lucine che volano ai pipistrelli e li curano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(170, 90, 255)
	local DARK = Color3.fromRGB(40, 30, 55)
	local DRAIN = Color3.fromRGB(255, 80, 140)

	local function flock(rec)
		local out = {}
		for _, b in ipairs(rec.units) do
			if b.alive and b.model and b.model.Parent then
				out[#out + 1] = b
			end
		end
		return out
	end

	local function sonar(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local bats = flock(rec)
		if #bats == 0 then
			return false
		end
		local c = G.fxColor(item.fx, PURPLE)
		for i = 1, #bats do
			S.hold(bats[i], 3)
		end
		S.say(me.model, "ECO! ECO!", c, 0.9)
		S.show("glyphs", me.model, { tx = ")))", c = c, mode = "burst", n = 3 })
		local center = S.ground(G.pos(t))
		local starts = {}
		for i = 1, #bats do
			starts[i] = bats[i].pos
		end
		local spin = 0
		local R = 7
		S.loop(function(dt, tt)
			if not S.alive(rec) or tt > 2.8 then
				return false
			end
			if t.alive and tt < 2.2 then
				center = center:Lerp(S.ground(G.pos(t)), math.min(1, dt * 6))
			end
			spin = spin + dt * 3.2
			local into = math.min(1, tt / 0.5)
			for i = 1, #bats do
				local b = bats[i]
				if b.alive then
					local a = spin + i * math.pi * 2 / #bats
					local want = center + Vector3.new(math.cos(a), 0, math.sin(a)) * R
					b.pos = S.ground(starts[i]:Lerp(want, S.ease.out(into)))
					b.hover = 3 + (i % 3) * 1.6 + math.sin(tt * 6 + i) * 0.5
					b.facing = Vector3.new(-math.sin(a), 0, math.cos(a))
				end
			end
			return true
		end, 3)
		-- tre ping: anello che si stringe in 0,6 s, poi colpisce
		for p = 1, 3 do
			S.seq({
				{ 0.3 + (p - 1) * 0.75, function()
					if not (S.alive(rec) and t.alive) then
						return
					end
					local at = center
					S.warn(at, 3, 0.6, c)
					local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), color = c, neon = true, transp = 0.3, life = 0.8 })
					S.anim(0.6, function(a)
						if ring.Parent then
							local r = R * 2 * (1 - a) + 2 * a
							ring.Size = Vector3.new(0.2, r, r)
							ring.CFrame = CFrame.new(center + UP * (1.5 + a)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end, function()
						S.remove(ring)
						if not S.alive(rec) then
							return
						end
						local hitAt = center
						S.fx("pulse", { c = c, pos = hitAt + UP, r = 3 })
						local n, list = S.hit(me, hitAt, 3, 3 * k, { knock = 4, fx = item.fx, bag = rec })
						S.say(hitAt + UP * 4, (p == 3) and "SQUIIIIK!" or "PING!", c, 0.5)
						if p == 3 then
							for j = 1, #list do
								local o = list[j].u
								S.status(o, "confuse", 2.2, 1, me)
								S.show("glyphs", G.pos(o) + UP * 3, { tx = "?!", c = c, mode = "orbit", n = 4 })
								-- energia rubata: lucine che volano ai pipistrelli
								for q = 1, math.min(3, #bats) do
									local b = bats[q]
									local orb = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = DRAIN, neon = true, life = 1 })
									local from = G.pos(o) + UP * 2
									S.anim(0.6, function(a)
										if orb.Parent and b.alive then
											orb.CFrame = CFrame.new(from:Lerp(G.pos(b), a) + UP * math.sin(a * math.pi) * 2)
										end
									end, function()
										S.remove(orb)
										if b.alive then
											G.heal(b, 4, b)
										end
									end)
								end
							end
						end
					end)
				end },
			})
		end
		S.seq({
			{ 2.9, function()
				for i = 1, #bats do
					S.release(bats[i])
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local bats = flock(rec)
			if #bats == 0 then
				return
			end
			local g = S.ground(bats[1].pos)
			S.fx("poof", { pos = g + UP * 2, r = 6, c = DARK })
			S.show("smoke", g + UP, { c = DARK, n = 6 })
			S.say(g + UP * 6, "SQUIK SQUIK!", PURPLE, 1.2)
			local base = {}
			for i = 1, #bats do
				base[i] = bats[i].pos
				S.hold(bats[i], 1.4)
			end
			S.loop(function(dt, tt)
				if tt > 1.3 then
					return false
				end
				for i = 1, #bats do
					local b = bats[i]
					if b.alive then
						local a = tt * 7 + i * math.pi * 2 / #bats
						local r = 1 + tt * 3
						b.pos = S.ground(g + Vector3.new(math.cos(a), 0, math.sin(a)) * r)
						b.hover = 4 + 6 * math.sin(math.min(1, tt / 1.3) * math.pi)
					end
				end
				return true
			end, 1.4)
		end,
		onUnit = function(u, rec)
			u.hover = 4
			-- tutti possono chiamare la mossa, ma lo stormo la fa una volta sola alla volta
			u.special = {
				every = 6,
				range = 30,
				pause = 2.8,
				next = G.now() + 1.6,
				fn = function(me, t)
					if not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					if G.now() < (rec.nextSonar or 0) then
						return false
					end
					rec.nextSonar = G.now() + 6
					return sonar(me, t, rec)
				end,
			}
		end,
	}
end
