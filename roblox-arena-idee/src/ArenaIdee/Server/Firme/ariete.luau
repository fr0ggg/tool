-- ARIETE (stella F, cavalcatura): l'ariete carica come sempre, ma ogni tanto si pianta e davanti al nemico
-- spunta da terra un portone di legno con le borchie di ferro. L'ariete prende la rincorsa a tre tempi,
-- indietreggiando sempre di piu' ("UNO!... DUE!... TRE!") mentre la corsia d'avviso si accende. Poi
-- "SFONDA!": parte a testa bassa, il portone va in mille pezzi ("SBADABUM!") e le assi volano addosso a
-- chi c'e' dietro, che resta stordito tra le schegge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 75, 40)
	local IRON = Color3.fromRGB(90, 90, 100)
	local DUST = Color3.fromRGB(200, 170, 120)
	local COUNT = { "UNO!", "DUE!", "TRE!" }

	local function batter(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or WOOD)
		S.hold(me, 3)
		local home = me.pos
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(home, tp)
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local doorAt = S.ground(tp - d * 2.5)
		-- il portone sale da terra: due ante, due fasce di ferro
		local planks = {}
		for i = 1, 4 do
			planks[i] = S.part({ size = Vector3.new(1.4, 7, 0.6), color = (i % 2 == 0) and c or WOOD, mat = "Wood", life = 3.5 })
		end
		local bands = { S.part({ size = Vector3.new(6, 0.4, 0.7), color = IRON, mat = "Metal", life = 3.5 }), S.part({ size = Vector3.new(6, 0.4, 0.7), color = IRON, mat = "Metal", life = 3.5 }) }
		local function placeDoor(h)
			local cf = S.face(doorAt + UP * (3.5 - 7 * (1 - h)), d)
			for i = 1, 4 do
				if planks[i].Parent then
					planks[i].CFrame = cf * CFrame.new((i - 2.5) * 1.45, 0, 0)
				end
			end
			bands[1].CFrame = cf * CFrame.new(0, 2, -0.1)
			bands[2].CFrame = cf * CFrame.new(0, -2, -0.1)
		end
		placeDoor(0)
		S.anim(0.35, function(a)
			placeDoor(S.ease.back(a))
		end)
		S.fx("uproot", { pos = doorAt, r = 3 })
		S.say(doorAt + UP * 8, "TOC TOC?", IRON, 0.6)
		-- rincorsa a tre tempi
		for i = 1, 3 do
			G.after(0.25 + (i - 1) * 0.45, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.say(model, COUNT[i], c, 0.4)
				local back = home - d * (1.2 * i)
				local start = me.pos
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = S.ground(start:Lerp(back, S.ease.out(a)))
						me.facing = d
					end
				end)
				S.fx("poof", { pos = back, r = 1.2, c = DUST })
			end, "ariete rincorsa")
		end
		G.after(0.6, function()
			if me.alive then
				for i = 1, 4 do
					S.warn(S.ground(home:Lerp(doorAt, i / 4)), 3.2, 1.3, c)
				end
				S.warn(S.ground(doorAt + d * 4), 5.5, 1.35, c)
			end
		end, "ariete corsia")
		-- SFONDA!
		G.after(1.6, function()
			if not (me.alive and S.alive(rec) and model.Parent) then
				return
			end
			S.say(model, "SFONDA!", c, 0.6)
			local from = me.pos
			local to = S.ground(doorAt + d * 1)
			local seen, prev = {}, from
			S.anim(0.35, function(a)
				if not me.alive then
					return
				end
				me.pos = from:Lerp(to, a * a)
				me.facing = d
				S.sweep(me, prev, me.pos, 3, 6 * k, { knock = 30, fx = item.fx, bag = rec }, seen)
				prev = me.pos
			end, function()
				for i = 1, 2 do
					S.remove(bands[i])
				end
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- il portone esplode in assi che volano in avanti
				S.show("label", doorAt + UP * 7, { tx = "SBADABUM!", c = c, size = 1.6 })
				S.show("props", doorAt + UP * 3, { mode = "wedge", c = WOOD, c2 = IRON, n = 10, size = 0.6 })
				S.shake(doorAt, 1.5)
				for i = 1, 4 do
					local p = planks[i]
					if p.Parent then
						local goal = S.ground(doorAt + d * (6 + i) + side * ((i - 2.5) * 2.2))
						S.fly(p, p.Position, goal + UP * 0.4, 0.4, 3, function()
							S.fade(p, 0.5)
						end, 1)
					end
				end
				local blast = S.ground(doorAt + d * 4)
				S.hit(me, blast, 5.5, 12 * k, { knock = 60, up = 15, stun = 1, fx = item.fx, bag = rec })
				S.show("smoke", blast, { c = DUST, n = 8, r = 4 })
			end)
		end, "ariete sfonda")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 8, range = 24, pause = 3, fn = function(me, t)
				return batter(me, t, rec)
			end }
		end,
	}
end
