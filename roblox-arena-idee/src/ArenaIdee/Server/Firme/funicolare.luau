-- FUNICOLARE (stella I, cavalcatura): il vagone corre e travolge come sempre. Ogni tanto si ferma alla
-- "STAZIONE!" e davanti a lui si alza un binario a cremagliera tutto in salita verso il nemico. Il
-- vagoncino gemello ci sale piano piano, "TIC... TIC... TIC...", ma appena passa il perno il binario fa
-- da ALTALENA e si ribalta: "OPS!". Il vagoncino scende a tutta velocita' sul nemico: "IN DISCESAAA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAIL = Color3.fromRGB(110, 110, 120)
	local WOOD = Color3.fromRGB(130, 90, 55)
	local TILT = math.rad(18)

	local function ride(me, t, rec)
		local model = me.model
		if me.funiBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 80, 60))
		me.funiBusy = true
		S.hold(me, 2.2)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local D = math.clamp(Vector3.new(P.X - O.X, 0, P.Z - O.Z).Magnitude, 7, 28)
		O = P - d * D
		me.facing = d
		local L = D + 1
		local M = O + d * (D / 2)
		local h = (L / 2) * math.sin(TILT)
		local center = M + UP * h
		S.say(model, "STAZIONE!", Color3.fromRGB(255, 240, 200), 0.8)
		S.warn(P, 3.6, 1.25, c)
		local pivot = S.part({ shape = "Wedge", size = Vector3.new(1.6, h, 2.4), color = WOOD, mat = "Wood", life = 3,
			cf = S.face(M + UP * (h / 2), side) })
		local rails = {
			S.part({ size = Vector3.new(0.35, 0.35, L), color = RAIL, mat = "Metal", life = 3 }),
			S.part({ size = Vector3.new(0.35, 0.35, L), color = RAIL, mat = "Metal", life = 3 }),
			S.part({ size = Vector3.new(0.6, 0.25, L), color = item.colors[1] or Color3.fromRGB(200, 60, 50), mat = "DiamondPlate", life = 3 }),
		}
		local offs = { 1.2, -1.2, 0 }
		local car = S.model(item, { height = 2.6 })
		S.remove(car, 3)
		local ang = TILT
		local s = -L / 2 + 1.2
		local function along()
			return d * math.cos(ang) + UP * math.sin(ang)
		end
		local function place()
			local f = along()
			for i = 1, 3 do
				if rails[i].Parent then
					local p = center + side * offs[i]
					rails[i].CFrame = CFrame.lookAt(p, p + f)
				end
			end
			if car.Parent then
				local p = center + f * s + UP * 1.4
				S.place(car, CFrame.lookAt(p, p + f))
			end
			return center + f * s
		end
		place()
		-- salita lenta sulla cremagliera
		S.anim(0.7, function(a)
			if not S.alive(rec) then
				return
			end
			s = -L / 2 + 1.2 + (L / 2 + 0.3) * a
			local p = place()
			if math.floor(a * 4) ~= math.floor((a - 0.02) * 4) then
				S.show("label", p + UP * 4, { tx = "TIC", c = Color3.fromRGB(255, 255, 255), size = 0.6 })
			end
		end)
		-- l'altalena si ribalta
		G.after(0.72, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(car, "OPS!", Color3.fromRGB(255, 230, 120), 0.6)
			S.anim(0.22, function(a)
				ang = TILT - 2 * TILT * S.ease.inOut(a)
				place()
			end)
		end, "funicolare ribalta")
		-- discesa a tutta sul nemico
		G.after(0.95, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(car, "IN DISCESAAA!", Color3.fromRGB(255, 240, 200), 0.7)
			local s0 = s
			local seen, last = {}, nil
			S.anim(0.3, function(a)
				s = s0 + (L / 2 - 1 - s0) * a * a
				local p = place()
				S.show("sparkle", p, { c = Color3.fromRGB(255, 200, 90), n = 1 })
				if last and a > 0.5 then
					S.sweep(me, last, p, 2, 6 * k, { knock = 30, fx = item.fx, bag = rec }, seen)
				end
				last = p
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "CAPOLINEA!", c = item.colors[1] or c, size = 1.1 })
				S.fx("crater", { pos = P, r = 3.5 })
				S.shake(P, 1.2)
				S.hit(me, P, 3.8, 10 * k, { knock = 40, up = 18, skip = seen, fx = item.fx, bag = rec })
			end)
		end, "funicolare discesa")
		G.after(1.8, function()
			for i = 1, 3 do
				if rails[i].Parent then
					S.fade(rails[i], 0.4)
				end
			end
			if pivot.Parent then
				S.fade(pivot, 0.4)
			end
			if car.Parent then
				S.fx("poof", { c = Color3.new(1, 1, 1), pos = S.cf(car).Position, r = 3 })
				S.fade(car, 0.4)
			end
			me.funiBusy = nil
		end, "funicolare fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.2,
				next = G.now() + 0.3,
				fn = function(me, t)
					return ride(me, t, rec)
				end,
			}
		end,
	}
end
