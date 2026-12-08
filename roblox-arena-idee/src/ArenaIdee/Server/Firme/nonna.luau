-- NONNA (stella B): arriva in una nuvola di farina con la pentola fumante: "CHI HA FAME?".
-- In battaglia alterna due mosse, e dopo ognuna ti manda un piatto di pasta che vola fino a te e ti
-- cura ("MANGIA CHE TI FA BENE!"):
--  - POLPETTE: alza la pentola, il coperchio salta e tre polpette fumanti volano ad arco sui nemici
--    (cerchio arancione che le segue e poi si ferma): scottano.
--  - MESTOLO: tira fuori il mestolo di legno, trotterella dietro al nemico ("VIENI QUI!") e quando lo
--    raggiunge (cerchio 0,6 s) gli da' una mestolata in testa: "BONK!" e vede le stelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local MEAT = Color3.fromRGB(120, 60, 35)
	local POT = Color3.fromRGB(70, 70, 80)
	local SAUCE = Color3.fromRGB(230, 90, 40)
	local LILAC = Color3.fromRGB(200, 160, 230)
	local PASTA = Color3.fromRGB(250, 215, 110)

	local function hand(me)
		local h = math.clamp(me.height or 5, 3, 10)
		return G.pos(me) + UP * (h * 0.25) + me.facing * 1.4
	end

	-- piatto di pasta che vola fino a chi ha creato l'idea e lo cura
	local function pasta(me, rec)
		local u = S.owner(rec)
		if not (u and u.alive and me.alive and me.model) then
			return
		end
		S.say(me.model, "MANGIA CHE TI FA BENE!", LILAC, 1.4)
		local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2, 2), color = Color3.new(1, 1, 1), life = 2 })
		local food = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.7, 1.4), color = PASTA, life = 2 })
		local from = hand(me)
		S.anim(0.8, function(a)
			if not u.alive then
				return
			end
			local to = G.pos(u) + UP * 1.5
			local p = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
			plate.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 8, math.pi / 2)
			food.CFrame = CFrame.new(p + UP * 0.3)
		end, function()
			S.remove(plate)
			S.remove(food)
			if u.alive then
				G.heal(u, 8, u)
				S.fx("heal", { amt = 8, pos = G.pos(u) + UP * 3 })
				S.show("sparkle", G.pos(u), { c = PASTA, n = 8 })
			end
		end)
	end

	local function meatballs(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		S.hold(me, 2)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(150), 0, 0), 0.3)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(150), 0, 0), 0.3)
		S.say(model, "POLPETTE CALDE!", SAUCE, 1)
		local pot = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2.2, 2.2), color = POT, mat = "Metal", life = 2.2 })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.3, 2.3), color = POT, mat = "Metal", life = 2.2 })
		local lidUp = 0
		S.loop(function(dt, tt)
			if not (pot.Parent and me.alive) then
				S.remove(pot)
				S.remove(lid)
				return false
			end
			local h = math.clamp(me.height or 5, 3, 10)
			local top = G.pos(me) + UP * (h * 0.55 + 1.2)
			pot.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
			lid.CFrame = CFrame.new(top + UP * (0.8 + lidUp)) * CFrame.Angles(lidUp * 2, 0, math.pi / 2)
			return true
		end, 2.2)
		S.seq({
			{ 0.35, function()
				S.anim(0.3, function(a)
					lidUp = 3 * math.sin(a * math.pi)
				end)
				S.show("smoke", G.pos(me) + UP * 6, { c = Color3.new(1, 1, 1), n = 4 })
			end },
		})
		local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
		for i = 1, 3 do
			S.seq({
				{ 0.45 + (i - 1) * 0.2, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					local off = (i == 2) and 0 or (i == 1 and -4 or 4)
					local function spotNow()
						return S.ground((t.alive and G.pos(t) or G.pos(me) + me.facing * 10) + side * off)
					end
					local land = spotNow()
					local locked = false
					S.warn(land, 3.5, 0.5, SAUCE)
					local b = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = MEAT, mat = "Sand", life = 1.6 })
					local from = G.pos(me) + UP * 6
					S.anim(1.05, function(a)
						if not locked then
							land = spotNow()
							if a >= 0.45 then
								locked = true
								S.warn(land, 3.5, 0.58, SAUCE)
							end
						end
						if b.Parent then
							b.CFrame = CFrame.new(from:Lerp(land + UP * 0.5, a) + UP * (8 * 4 * a * (1 - a))) * CFrame.Angles(a * 9, 0, 0)
						end
					end, function()
						S.remove(b)
						if not S.alive(rec) then
							return
						end
						S.fx("poof", { pos = land, r = 3, c = SAUCE })
						local n = S.hit(me, land, 3.5, 5 * k, { knock = 12, burn = 1.5, fx = item.fx, bag = rec })
						if n > 0 then
							S.show("label", land + UP * 3, { tx = "SCOTTA!", c = SAUCE })
						end
					end)
				end },
			})
		end
		S.seq({
			{ 1.7, function()
				if model.Parent then
					S.pose(model, "ArmL", CFrame.new(), 0.3)
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
				pasta(me, rec)
			end },
		})
		return true
	end

	local function ladle(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		S.hold(me, 2.4)
		S.say(model, "VIENI QUI, BRICCONE!", LILAC, 1)
		local stick = S.part({ size = Vector3.new(0.3, 0.3, 3.2), color = WOOD, mat = "Wood", life = 2.6 })
		local bowl = S.part({ shape = "Ball", size = Vector3.new(1, 0.5, 1), color = WOOD, mat = "Wood", life = 2.6 })
		local swing = { a = -0.3 }
		S.loop(function()
			if not (stick.Parent and me.alive) then
				S.remove(stick)
				S.remove(bowl)
				return false
			end
			local base = CFrame.lookAt(hand(me), hand(me) + me.facing) * CFrame.Angles(swing.a, 0, 0)
			stick.CFrame = base * CFrame.new(0, 0, -1.6)
			bowl.CFrame = base * CFrame.new(0, 0, -3.3)
			return true
		end, 2.6)
		-- trotterella dietro al nemico (0,7 s), poi si ferma e alza il mestolo
		local p0 = me.pos
		S.anim(0.7, function(a)
			if not (me.alive and t.alive) then
				return
			end
			local tp = G.pos(t)
			local d = G.flatDir(me.pos, tp)
			me.facing = d
			local goal = S.ground(tp - d * 3)
			me.pos = S.ground(p0:Lerp(goal, S.ease.inOut(a)))
		end, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local at = S.ground(me.pos + me.facing * 3)
			S.warn(at, 3.5, 0.6, WOOD)
			S.pose(model, "ArmR", CFrame.Angles(math.rad(170), 0, 0), 0.3)
			S.anim(0.5, function(a)
				swing.a = -0.3 + 1.9 * S.ease.out(a)
			end)
			S.seq({
				{ 0.6, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.anim(0.12, function(a)
						swing.a = 1.6 - 2.4 * a
					end)
					S.pose(model, "ArmR", CFrame.Angles(math.rad(-20), 0, 0), 0.1)
					local n = S.hit(me, at, 3.5, 8 * k, { knock = 30, stun = 0.8, fx = item.fx, bag = rec })
					S.show("label", at + UP * 4, { tx = n > 0 and "BONK!" or "MANNAGGIA!", c = WOOD })
					if n > 0 then
						S.show("glyphs", at + UP * 3, { tx = "*", c = Color3.fromRGB(255, 240, 90), mode = "orbit", n = 5 })
					end
					S.fx("thud", { pos = at, r = 3 })
				end },
				{ 1.1, function()
					if model.Parent then
						S.pose(model, "ArmR", CFrame.new(), 0.3)
					end
					pasta(me, rec)
				end },
			})
		end)
		return true
	end

	return {
		spec = { atk = "bite", speed = 13 },
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					local g = me.pos
					S.fx("poof", { pos = g + UP * 2, r = 5, c = Color3.fromRGB(255, 252, 240) })
					S.show("smoke", g + UP * 3, { c = Color3.fromRGB(255, 250, 235), n = 6 })
					S.say(me.model, "CHI HA FAME?", LILAC, 1.4)
					S.pose(me.model, "ArmR", CFrame.Angles(math.rad(90), 0, math.rad(20)), 0.3)
					G.after(0.9, function()
						if me.model and me.model.Parent then
							S.pose(me.model, "ArmR", CFrame.new(), 0.3)
						end
					end, "nonna saluto")
				end
			end
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 4.5,
				range = 28,
				pause = 1.5,
				next = G.now() + 1.2,
				fn = function(me, t)
					if me.busy or not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					me.busy = true
					G.after(2.4, function()
						me.busy = nil
					end, "nonna")
					n = n + 1
					if n % 2 == 1 then
						return meatballs(me, t, rec)
					end
					return ladle(me, t, rec)
				end,
			}
		end,
	}
end
