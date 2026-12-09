-- MOTOZAPPA (stella I, mount): la motozappa avanza a balzi come sempre, ma ogni tanto il motore fa i
-- capricci: "TOSS... TOSS..." e dal tubo di scarico partono tre RITORNI DI FIAMMA, nuvolette nere che
-- cadono attorno al nemico (ognuna col suo cerchio) facendo "BANG!". Poi il motore si sblocca:
-- "BRRRAAAM!", la fresa gira a mille e la motozappa sfreccia dritta sulla corsia segnata, zappando via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(45, 45, 50)
	local METAL = Color3.fromRGB(90, 90, 95)
	local DIRT = Color3.fromRGB(120, 85, 55)

	local function tantrum(me, t, rec)
		local model = me.model
		if me.zappa or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 50))
		me.zappa = true
		S.hold(me, 3.3)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		me.facing = d
		-- tubo di scarico e fresa (rullo che gira davanti)
		local pipe = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.5, 0.5), color = METAL, mat = "Metal", life = 3.4 })
		local roller = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 1.3, 1.3), color = item.colors[1] or Color3.fromRGB(200, 40, 40), mat = "Metal", life = 3.4 })
		local st = { spin = 4, roll = 0, cough = 0 }
		S.loop(function(dt, tt)
			if not (me.alive and pipe.Parent) or tt > 3.3 then
				return false
			end
			local g = S.ground(me.pos)
			st.roll = st.roll + dt * st.spin
			local shake = Vector3.new(0, math.sin(tt * 40) * 0.12 * st.cough, 0)
			pipe.CFrame = CFrame.new(g - d * 1.2 + UP * 3.8 + shake) * CFrame.Angles(0, 0, math.pi / 2 + 0.3)
			roller.CFrame = CFrame.lookAt(g + d * 2.4 + UP * 0.7, g + d * 3.4 + UP * 0.7) * CFrame.Angles(st.roll, 0, 0)
			return true
		end, 3.4)
		st.cough = 1
		S.say(model, "TOSS... TOSS...", Color3.fromRGB(230, 230, 230), 0.9)
		-- tre ritorni di fiamma attorno al nemico
		for i = 1, 3 do
			local Pi = P + side * ((i - 2) * 3.6)
			G.after(0.1 + (i - 1) * 0.3, function()
				if not (me.alive and S.alive(rec) and pipe.Parent) then
					return
				end
				S.warn(Pi, 2.3, 0.65, c)
				S.show("smoke", pipe.Position, { c = SMOKE, n = 2 })
				local puff = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = SMOKE, life = 1 })
				S.fly(puff, pipe.Position + UP * 0.8, Pi + UP * 0.8, 0.6, 5, function()
					S.remove(puff)
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", Pi + UP * 4, { tx = "BANG!", c = c, size = 0.8 })
					S.fx("poof", { c = SMOKE, pos = Pi, r = 2.3 })
					S.hit(me, Pi, 2.3, 4 * k, { knock = 14, fx = item.fx, bag = rec })
				end)
			end, "motozappa scoppio")
		end
		-- la corsia: poi la corsa
		local D = Vector3.new(P.X - O.X, 0, P.Z - O.Z).Magnitude
		local E = O + d * (D + 6)
		G.after(1.4, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			st.cough = 0
			st.spin = 25
			local len = (E - O).Magnitude
			S.part({ size = Vector3.new(3.6, 0.12, len), color = c, neon = true, transp = 0.55, life = 0.8, cf = S.face(O + d * (len / 2) + UP * 0.08, d) })
			S.warn(P, 3, 0.8, c)
			S.say(model, "BRRRAAAM!", c, 0.8)
		end, "motozappa corsia")
		G.after(2.2, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local seen, last = {}, O + UP * 2
			S.anim(0.5, function(a)
				if not me.alive then
					return
				end
				me.pos = S.ground(O:Lerp(E, a))
				local p = me.pos + UP * 2
				S.sweep(me, last, p, 2.6, 8 * k, { knock = 32, up = 12, slow = 1.5, fx = item.fx, bag = rec }, seen)
				last = p
				if math.floor(a * 6) ~= math.floor((a - 0.04) * 6) then
					S.show("props", me.pos + UP, { mode = "cube", c = DIRT, n = 3, size = 0.5 })
				end
			end, function()
				S.show("label", E + UP * 5, { tx = "ZAPPATO!", c = DIRT, size = 1 })
				S.fade(pipe, 0.4)
				S.fade(roller, 0.4)
			end)
		end, "motozappa corsa")
		G.after(3.3, function()
			me.zappa = nil
		end, "motozappa fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 35,
				pause = 3.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return tantrum(me, t, rec)
				end,
			}
		end,
	}
end
