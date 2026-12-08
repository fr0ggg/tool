-- PUPAZZO DI NEVE (stella B): tre palle di neve arrivano rotolando da tre parti, crescono e si
-- impilano da sole ("PLOF! PLOF! PLOF!"), poi uno sbuffo di neve e il pupazzo e' vivo. In battaglia alterna:
--  - NASO-FRECCIA: inclina la testa, una riga arancione segna la mira e il naso a carota parte come una
--    freccia: trapassa chi e' sulla riga e lo rallenta. Gliene spunta subito uno nuovo ("NASO NUOVO!").
--  - TESTA-CANNONE: la testa gira come una torretta e spara tre palle di neve ad arco (un cerchio
--    azzurro per ciascuna): chi viene preso resta congelato un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(240, 248, 255)
	local ICE = Color3.fromRGB(150, 215, 255)
	local CARROT = Color3.fromRGB(255, 130, 30)

	-- entrata: tre palle rotolano verso il punto e si impilano
	local function assemble(me, rec)
		local h = math.clamp(me.height or 5, 3, 12)
		local g = me.pos
		local hide = -(h + 3)
		S.hold(me, 2.4) -- prima di nasconderlo: S.release rimette l'altezza di adesso
		me.hover = hide
		local sizes = { h * 0.5, h * 0.36, h * 0.26 }
		local tops = { sizes[1] * 0.5, sizes[1] * 0.92 + sizes[2] * 0.4, sizes[1] * 0.92 + sizes[2] * 0.8 + sizes[3] * 0.4 }
		local balls = {}
		for i = 1, 3 do
			local a = i * math.pi * 2 / 3 + 0.4
			local from = S.ground(g + Vector3.new(math.cos(a), 0, math.sin(a)) * 14)
			local b = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = SNOW, mat = "Snow", life = 3 })
			balls[i] = b
			local d = G.flatDir(from, g)
			local axis = Vector3.new(-d.Z, 0, d.X)
			S.seq({
				{ (i - 1) * 0.45, function()
					S.anim(0.6, function(t)
						if not b.Parent then
							return
						end
						local sz = 1 + (sizes[i] - 1) * t
						b.Size = Vector3.new(sz, sz, sz)
						local p = from:Lerp(g, t)
						local y = (i == 1) and (sz * 0.5) or (sz * 0.5 + t * t * tops[i])
						b.CFrame = CFrame.new(p + UP * y) * CFrame.fromAxisAngle(axis, t * 10)
					end, function()
						if b.Parent then
							b.CFrame = CFrame.new(g + UP * tops[i])
							S.say(g + UP * (tops[i] + 2), "PLOF!", SNOW, 0.6)
							S.fx("poof", { pos = g + UP * tops[i], r = sizes[i] * 0.6, c = SNOW })
						end
					end)
				end },
			})
		end
		S.seq({
			{ 1.8, function()
				for i = 1, 3 do
					S.remove(balls[i])
				end
				if not me.alive then
					return
				end
				me.hover = 0
				S.fx("poof", { pos = g + UP * h * 0.5, r = h * 0.8, c = SNOW })
				S.show("glyphs", g + UP * h, { tx = "*", c = ICE, mode = "burst", n = 10 })
				if me.model then
					S.say(me.model, "BRRR... CHE BEL FRESCO!", ICE, 1.4)
				end
			end },
		})
	end

	-- naso-freccia: riga d'avviso 0,6 s, poi la carota trapassa la riga
	local function carrot(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 5, 3, 12)
		local nose = G.pos(me) + UP * (h * 0.35) + me.facing * (h * 0.15)
		local tp = G.pos(t)
		local d = tp - nose
		d = Vector3.new(d.X, d.Y * 0.3, d.Z)
		if d.Magnitude < 0.5 then
			d = me.facing
		end
		d = d.Unit
		local far = nose + d * 34
		S.hold(me, 1.4)
		S.pose(model, "Head", CFrame.Angles(math.rad(-20), 0, 0), 0.3)
		S.say(model, "MIRA... NASO!", CARROT, 0.8)
		S.fx("line", { from = nose, to = far, c = CARROT, w = 0.25 })
		S.warn(S.ground(tp), 2.5, 0.6, CARROT)
		S.seq({
			{ 0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "Head", CFrame.Angles(math.rad(10), 0, 0), 0.08)
				local c = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 0.5, 0.5), color = CARROT, life = 1.2 })
				local tip = S.part({ size = Vector3.new(0.3, 0.3, 0.3), color = Color3.fromRGB(60, 160, 60), life = 1.2 })
				local seen = {}
				local last = nose
				S.anim(0.5, function(a)
					local p = nose:Lerp(far, a)
					if c.Parent then
						c.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 20, 0, 0)
						tip.CFrame = CFrame.new(p - d * 1.2)
					end
					local hits = S.sweep(me, last, p, 1.6, 9 * k, { knock = 25, slow = 2, fx = item.fx, bag = rec }, seen)
					for i = 1, #hits do
						S.show("label", G.pos(hits[i]) + UP * 3, { tx = "TUNK!", c = CARROT })
					end
					last = p
				end, function()
					S.remove(c)
					S.remove(tip)
					S.fx("poof", { pos = far, r = 2, c = SNOW })
				end)
			end },
			{ 1.0, function()
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.2)
					local n = S.part({ size = Vector3.new(0.1, 0.1, 0.1), color = CARROT, life = 0.8 })
					local at = G.pos(me) + UP * (h * 0.35) + me.facing * (h * 0.2)
					S.anim(0.4, function(a)
						if n.Parent then
							n.Size = Vector3.new(0.3, 0.3, 0.2 + 1.2 * S.ease.back(a))
							n.CFrame = S.face(at, me.facing)
						end
					end)
					S.say(model, "NASO NUOVO!", CARROT, 0.9)
				end
			end },
		})
		return true
	end

	-- testa-cannone: gira come una torretta e spara tre palle ad arco
	local function turret(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 5, 3, 12)
		local c = G.fxColor(item.fx, ICE)
		S.hold(me, 2.2)
		S.say(model, "TESTA... A RAFFICA!", ICE, 1)
		for i = 1, 3 do
			S.seq({
				{ (i - 1) * 0.12, function()
					if model.Parent then
						S.pose(model, "Head", CFrame.Angles(0, math.rad(120 * i), 0), 0.12)
					end
				end },
			})
		end
		local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
		for i = 1, 3 do
			S.seq({
				{ 0.4 + (i - 1) * 0.25, function()
					if not (me.alive and S.alive(rec) and t.alive) then
						return
					end
					local off = (i == 2) and 0 or (i == 1 and -4 or 4)
					local land = S.ground(G.pos(t) + side * off)
					S.warn(land, 3.5, 0.7, c)
					local head = G.pos(me) + UP * (h * 0.4)
					S.fx("muzzle", { pos = head, c = SNOW })
					S.pose(model, "Head", CFrame.Angles(math.rad(-15), 0, 0), 0.08)
					local b = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SNOW, mat = "Snow", life = 1.5 })
					S.fly(b, head, land + UP * 0.6, 0.7, 7, function()
						S.remove(b)
						if not S.alive(rec) then
							return
						end
						S.fx("poof", { pos = land, r = 3.5, c = c })
						local n, list = S.hit(me, land, 3.5, 5 * k, { knock = 8, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "freeze", 1, 1, me)
						end
						if n > 0 then
							S.show("label", land + UP * 3, { tx = "BRRR!", c = c })
						end
					end)
				end },
			})
		end
		S.seq({
			{ 1.5, function()
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.25)
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive then
					assemble(me, rec)
				end
			end
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 4.5,
				range = 34,
				pause = 1.5,
				next = G.now() + 2.6,
				fn = function(me, t)
					if not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					n = n + 1
					if n % 2 == 1 then
						return carrot(me, t, rec)
					end
					return turret(me, t, rec)
				end,
			}
		end,
	}
end
