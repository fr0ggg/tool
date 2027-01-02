-- GATTO ROBOT (stella G, evocazione): balza con gli artigli come sempre, ma ogni tanto gli si apre lo
-- sportellino sulla schiena e ne salta fuori un TOPOLINO A CARICA con la chiavetta che gira. Il topolino
-- sfreccia fino ai piedi del nemico ("ZZZZIP!"), il gatto si acquatta con gli occhi rossi ("BERSAGLIO:
-- TOPO") e a terra si accende il cerchio: balzo d'acciaio, "MIAO.EXE!", e il topo scoppia in molle e bulloni.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local RED = Color3.fromRGB(255, 50, 60)
	local KEY = Color3.fromRGB(230, 190, 60)

	local function pounce(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local h = S.height(model)
		me.busy = true
		S.hold(me, 2.4)
		local hatch = S.lid(model, { size = Vector3.new(1.4, 0.2, 1.4), pos = Vector3.new(0, h * 0.85, 0), color = item.colors[1] or STEEL,
			hinge = Vector3.new(0, 0, 0.7) })
		hatch:open(0.25, 120)
		S.remove(hatch.part, 2.4)
		local mouse = S.part({ size = Vector3.new(0.9, 0.7, 1.5), color = STEEL, mat = "Metal", life = 2 })
		local key = S.part({ size = Vector3.new(0.1, 0.8, 0.5), color = KEY, mat = "Metal", life = 2 })
		local st = { pos = me.pos + UP * h, d = G.flatDir(me.pos, G.pos(t)), spin = 0 }
		local alive = true
		S.loop(function(dt)
			if not (alive and mouse.Parent) then
				return false
			end
			st.spin = st.spin + dt * 15
			local cf = S.face(st.pos + UP * 0.4, st.d)
			mouse.CFrame = cf
			key.CFrame = cf * CFrame.new(0, 0.7, 0.3) * CFrame.Angles(0, 0, st.spin)
			return true
		end, 2.1)
		-- il topolino salta fuori dallo sportello
		local out = S.ground(me.pos + st.d * 2)
		local up0 = st.pos
		S.anim(0.3, function(a)
			st.pos = up0:Lerp(out, a) + UP * (4 * a * (1 - a) * 2)
		end)
		local P
		G.after(0.35, function()
			if not (S.alive(rec) and t.alive) then
				return
			end
			-- mira bloccata: il topo corre ai piedi del nemico
			P = S.ground(G.pos(t))
			st.d = G.flatDir(out, P)
			S.say(mouse, "ZZZZIP!", KEY, 0.6)
			S.anim(0.4, function(a)
				st.pos = out:Lerp(P, a)
			end)
			S.warn(P, 4, 0.9, c)
			me.facing = G.flatDir(me.pos, P)
			S.say(model, "BERSAGLIO: TOPO", c, 0.9)
			S.show("tint", model, { c = c, dur = 0.8 })
			S.pose(model, "Tail", CFrame.Angles(math.rad(-50), 0, 0), 0.2)
		end, "gatto robot")
		-- il balzo d'acciaio
		G.after(1.25, function()
			if not (P and me.alive and S.alive(rec)) then
				return
			end
			local from = me.pos
			local h0 = me.hover or 0
			S.anim(0.3, function(a)
				if me.alive then
					me.pos = S.ground(from:Lerp(P, a))
					me.hover = h0 + 5 * math.sin(a * math.pi)
				end
			end, function()
				me.hover = h0
				alive = false
				S.remove(mouse)
				S.remove(key)
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 5, { tx = "MIAO.EXE!", c = c, size = 1.1 })
				S.show("props", P + UP, { mode = "cyl", c = STEEL, n = 8, size = 0.3 })
				S.fx("pop", { pos = P, r = 4, c = KEY })
				S.hit(me, P, 4, 9 * k, { knock = 30, up = 14, fx = item.fx, bag = rec })
			end)
		end, "gatto robot")
		G.after(2, function()
			hatch:close(0.2)
			if model.Parent then
				S.pose(model, "Tail", CFrame.new(), 0.3)
			end
			me.busy = nil
		end, "gatto robot")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 0.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return pounce(me, t, rec)
				end,
			}
		end,
	}
end
