-- MONOCICLO (stella F, cavalcatura): carica barcollando come sempre. Ogni tanto si ferma in equilibrio,
-- ondeggia a destra e a sinistra ("OPLA'... OPLA'...") e sopra la sella compaiono tre clave da
-- giocoliere che volano in cerchio. Sotto il nemico si accende il cerchio: le clave partono una dopo
-- l'altra e gli rimbalzano in testa "BONK! BONK! BONK!", lasciandolo confuso. Finale: saltello "TA-DA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)

	local function juggle(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 120, 255))
		local band = item.colors[1] or Color3.fromRGB(230, 40, 40)
		S.hold(me, 2.8)
		local face = G.flatDir(me.pos, G.pos(t))
		S.say(model, "OPLA'... OPLA'...", band, 1)
		local clubs = {}
		for i = 1, 3 do
			clubs[i] = { p = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.45, 0.45), color = (i == 2) and band or WHITE, life = 3 }), free = true }
		end
		-- le clave girano in cascata e il monociclo ondeggia
		S.loop(function(dt, tt)
			local busy = false
			local h = S.height(model) + 1.5
			local side = Vector3.new(-face.Z, 0, face.X)
			for i = 1, 3 do
				local cl = clubs[i]
				if cl.free and cl.p.Parent then
					busy = true
					local ph = (tt * 1.6 + i / 3) % 1
					local ang = ph * math.pi * 2
					local p = me.pos + UP * (h + math.abs(math.sin(ang)) * 2.4) + side * (math.cos(ang) * 1.3)
					cl.p.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, tt * 12 + i)
				end
			end
			if busy and me.alive then
				me.facing = (face + Vector3.new(-face.Z, 0, face.X) * math.sin(tt * 9) * 0.5).Unit
			end
			return busy and me.alive and S.alive(rec)
		end, 3)
		local at = S.ground(G.pos(t))
		S.seq({
			{ 0.9, function()
				if t.alive then
					at = S.ground(G.pos(t))
				end
				S.warn(at, 3.5, 1.2, c)
			end },
		})
		for i = 1, 3 do
			S.seq({ { 1 + (i - 1) * 0.2, function()
				local cl = clubs[i]
				if not (cl.p.Parent and me.alive and S.alive(rec)) then
					return
				end
				cl.free = false
				S.fly(cl.p, cl.p.Position, at + UP * 4, 0.45, 4, function()
					if not (me.alive and S.alive(rec)) then
						S.remove(cl.p)
						return
					end
					S.show("label", at + UP * 6, { tx = "BONK!", c = band, size = 0.5 + i * 0.15 })
					local _, list = S.hit(me, at, 3.5, 4 * k, { knock = 6, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 0.8, 1, me)
						S.show("glyphs", list[j].u, { tx = "?", c = c, mode = "spin", dur = 0.8 })
					end
					S.fly(cl.p, at + UP * 4, S.ground(at + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4))) + UP * 0.3, 0.4, 3, function()
						S.fade(cl.p, 0.3)
					end, 2)
				end, 2)
			end } })
		end
		S.seq({ { 2, function()
			if not (me.alive and model.Parent) then
				return
			end
			S.say(model, "TA-DA!", band, 0.9)
			S.show("confetti", model, { c = band, c2 = WHITE, n = 12 })
			local h0 = me.hover or 0
			S.anim(0.45, function(a)
				if me.alive then
					me.hover = h0 + 3 * 4 * a * (1 - a)
				end
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.8,
				fn = function(me, t)
					return juggle(me, t, rec)
				end,
			}
		end,
	}
end
