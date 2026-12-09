-- LUPO CATTIVO (stella D, lupo delle fiabe): davanti al nemico spunta dal terreno una porticina di legno.
-- Il lupo ci va davanti, alza la zampa e bussa: "TOC TOC, POSSO ENTRARE?". Nessuno apre... "NO? ALLORA..."
-- prende fiato (cono d'avviso) e SOFFIA: la porta vola via girando, i nemici volano con foglie e cappelli.
-- Chi resta vicino se lo ritrova travestito da nonnina, con cuffietta e occhialini: "CIAO CARO..." e poi "BU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 90, 50)
	local LEAF = { Color3.fromRGB(110, 170, 60), Color3.fromRGB(230, 140, 40), Color3.fromRGB(200, 70, 40) }
	local BONNET = Color3.fromRGB(250, 235, 240)
	local WIND = Color3.fromRGB(220, 240, 255)

	local function knock(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WIND)
		local h = math.clamp(me.height or 4, 2.5, 9)
		S.hold(me, 4)
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, tp)
		local doorAt = tp - dir * 3
		-- la porticina sale dal terreno, girata verso il lupo
		local door = S.part({ size = Vector3.new(3.4, 6, 0.4), color = WOOD, mat = "Wood", life = 4 })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = Color3.fromRGB(230, 190, 60), mat = "Metal", life = 4 })
		local doorCF = S.face(doorAt + UP * 3, -dir)
		S.anim(0.4, function(a)
			if door.Parent then
				door.CFrame = doorCF * CFrame.new(0, -6 * (1 - S.ease.back(a)), 0)
				knob.CFrame = door.CFrame * CFrame.new(1.1, -0.3, 0.3)
			end
		end)
		local a0 = me.pos
		local stand = S.ground(doorAt - dir * (h * 0.6 + 1.5))
		S.anim(0.45, function(a)
			if me.alive then
				me.pos = a0:Lerp(stand, a)
				me.facing = dir
			end
		end)
		S.seq({
			{ 0.5, function()
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-70), 0, 0), 0.12)
				S.say(model, "TOC TOC!", Color3.new(1, 1, 1), 0.7)
			end },
			{ 0.65, function()
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-40), 0, 0), 0.1)
			end },
			{ 0.8, function()
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-70), 0, 0), 0.1)
				S.say(model, "POSSO ENTRARE?", Color3.new(1, 1, 1), 0.9)
			end },
			{ 1.4, function()
				S.pose(model, "LegFR", CFrame.new(), 0.15)
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "NO? ALLORA... HHHH", c, 0.8)
				S.show("ring", me.pos + UP * h, { c = c, r = 4 })
				for i = 1, 3 do
					S.warn(S.ground(stand + dir * (2 + i * 5)), 2.5 + i * 1.2, 0.8, c)
				end
			end },
			{ 2.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				S.show("label", from + UP * (h + 2), { tx = "FFFFUUU!", c = c })
				S.fx("cone", { c = c, dir = dir, from = from + UP * 1.5, range = 20 })
				S.cone(me, from, dir, 20, 60, 7 * k, { knock = 85, up = 25, fx = item.fx, bag = rec })
				if door.Parent then
					S.fly(door, door.Position, S.ground(door.Position + dir * 18), 0.8, 6, function()
						S.remove(door)
					end, 2)
					S.remove(knob)
				end
				local side = Vector3.new(-dir.Z, 0, dir.X)
				for i = 1, 7 do
					local isHat = i > 5
					local bit = S.part({ shape = isHat and "Cylinder" or "Wedge", size = isHat and Vector3.new(0.6, 1.4, 1.4) or Vector3.new(0.1, 0.6, 0.9),
						color = isHat and Color3.fromRGB(60, 50, 70) or LEAF[(i % 3) + 1], life = 1.2 })
					local p = from + UP * 1.5 + dir * 3 + side * ((i - 4) * 0.8)
					S.fly(bit, p, p + dir * (14 + i) + side * ((i - 4) * 2) + UP * 2, 1, 4, function()
						S.remove(bit)
					end, 2)
				end
			end },
			{ 2.7, function()
				if not (me.alive and S.alive(rec) and model.Parent) then
					return
				end
				-- travestimento da nonnina
				local cf0 = S.cf(model)
				local bon = S.part({ shape = "Ball", size = Vector3.new(h * 0.45, h * 0.3, h * 0.45), color = BONNET, mat = "Fabric", life = 1.6 })
				local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, h * 0.6, h * 0.6), color = BONNET, mat = "Fabric", life = 1.6 })
				local gl = S.part({ size = Vector3.new(h * 0.35, 0.12, 0.12), color = Color3.fromRGB(200, 170, 60), mat = "Metal", life = 1.6 })
				local headCF = cf0 * CFrame.new(0, h * 0.85, -h * 0.55)
				bon.CFrame = headCF * CFrame.new(0, h * 0.1, 0.1)
				brim.CFrame = headCF * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, math.pi / 2, math.rad(70))
				gl.CFrame = headCF * CFrame.new(0, -h * 0.08, -h * 0.2)
				S.show("tint", model, { c = BONNET, dur = 1.2 })
				local o = S.enemy(me, 10)
				if o then
					S.say(model, "CIAO CARO...", BONNET, 0.6)
					S.warn(S.ground(G.pos(o)), 3, 0.6, c)
					S.seq({ { 0.6, function()
						if me.alive and S.alive(rec) and o.alive and (G.pos(o) - me.pos).Magnitude < 13 then
							S.show("label", G.pos(o) + UP * 4, { tx = "BU!", c = Color3.fromRGB(255, 80, 80) })
							S.hitOne(me, o, 5 * k, { knock = 30, stun = 1, fx = item.fx, bag = rec })
						end
					end } })
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 24,
				pause = 3.8,
				next = G.now() + 0.5,
				fn = function(me, t)
					return knock(me, t, rec)
				end,
			}
		end,
	}
end
