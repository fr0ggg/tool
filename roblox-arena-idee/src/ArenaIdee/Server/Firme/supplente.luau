-- SUPPLENTE (stella D): si piazza davanti e incassa come sempre, ma non sa i nomi di nessuno. Ogni
-- tanto sfoglia il registro, punta il dito su un nemico ("TU, COME TI CHIAMI?"): un cerchio si accende
-- sotto di lui e uno sotto il supplente, uniti da un raggio. "CAMBIO DI POSTO!": il supplente salta al
-- posto del nemico e lo schiaccia, mentre il nemico viene sbalzato dove stava il supplente, e gira su
-- se stesso senza capire dove andare ("DOVE SONO?").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(245, 240, 220)
	local SWAP = Color3.fromRGB(255, 170, 60)
	local NAMES = { "TU, COME TI CHIAMI?", "E TU CHI SEI?", "PRESENTE? ASSENTE?" }

	local function rollCall(me, t, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec) and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SWAP)
		S.hold(me, 2.4)
		local home = S.ground(me.pos)
		local land = S.ground(G.pos(t))
		me.facing = G.flatDir(home, land)
		S.say(model, NAMES[math.random(1, #NAMES)], CHALK, 1.1)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.2)
		local book = S.part({ size = Vector3.new(1.4, 0.3, 1), color = Color3.fromRGB(60, 80, 140), life = 0.9 })
		book.CFrame = CFrame.new(home + UP * ((me.height or 4) * 0.6)) * CFrame.Angles(0.6, 0, 0)
		S.spin(book, 1, 0.8, "z")
		S.warn(land, 3.5, 0.8, c)
		S.warn(home, 3.5, 1.3, c)
		S.show("beamto", land + UP, { from = home + UP * 2, c = c, dur = 0.8 })
		S.show("glyphs", t, { tx = "?", c = CHALK, n = 5, mode = "rise", dur = 0.8 })
		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", (home + land) / 2 + UP * 5, { tx = "CAMBIO DI POSTO!", c = c })
				S.pose(model, "ArmR", CFrame.new(), 0.2)
				-- il nemico vola dove stava il supplente
				if t.alive then
					local d = home - land
					local flat = Vector3.new(d.X, 0, d.Z)
					G.knock(t, flat * 1.6 + UP * 45)
				end
				-- il supplente salta al posto del nemico
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = S.ground(home:Lerp(land, a))
						me.hover = 6 * 4 * a * (1 - a)
					end
				end, function()
					me.hover = 0
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.shake(land, 1)
					S.show("props", land, { mode = "cube", c = CHALK, n = 6, r = 3, size = 0.3 })
					-- schiaccia chi e' rimasto li', e chi e' stato sbalzato atterra con un tonfo
					local _, list = S.hit(me, home, 4, 7 * k, { knock = 10, fx = item.fx, bag = rec })
					local skip = {}
					for i = 1, #(list or {}) do
						skip[list[i].u] = true
					end
					S.hit(me, land, 3.5, 7 * k, { knock = 25, stun = 0.5, fx = item.fx, bag = rec, skip = skip })
				end)
			end },
			{ 1.6, function()
				if t.alive and S.alive(rec) then
					S.say(G.pos(t), "DOVE SONO?", c, 0.9)
					S.status(t, "confuse", 1.4, 1, me)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 2.2, fn = function(me, t)
				return rollCall(me, t, rec)
			end }
		end,
	}
end
