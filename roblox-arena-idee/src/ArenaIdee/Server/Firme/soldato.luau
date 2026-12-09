-- SOLDATO (stella D): i soldati sparano come sempre. Ogni tanto uno marcia sul posto ("UNO, DUE! UNO,
-- DUE!"), si butta a terra dietro un muretto di sacchi di sabbia ("AL RIPARO!") e spara in cielo un razzo
-- di segnalazione rosso. Sotto il nemico si accende il cerchio: dal cielo scende col paracadute una CASSA
-- DI RIFORNIMENTI che gli piomba addosso ("CONSEGNA!"); si apre e la crocetta verde vola dal padrone e
-- lo cura.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(200, 175, 120)
	local FLARE = Color3.fromRGB(255, 60, 40)
	local CRATE = Color3.fromRGB(120, 95, 55)
	local CLOTH = Color3.fromRGB(235, 235, 225)
	local MED = Color3.fromRGB(80, 220, 100)

	local function supply(me, target, rec)
		local model = me.model
		if not (model and model.Parent and target and target.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FLARE)
		S.hold(me, 3.6)
		local home = me.pos or G.pos(me)
		local fwd = G.flatDir(home, G.pos(target))
		me.facing = fwd
		-- 1) marcia sul posto: gambe e braccia alternate
		for i = 0, 3 do
			G.after(i * 0.25, function()
				if not model.Parent then
					return
				end
				local s = (i % 2 == 0) and 1 or -1
				S.pose(model, "LegL", CFrame.Angles(math.rad(-40 * s), 0, 0), 0.1)
				S.pose(model, "LegR", CFrame.Angles(math.rad(40 * s), 0, 0), 0.1)
				S.pose(model, "ArmL", CFrame.Angles(math.rad(35 * s), 0, 0), 0.1)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-35 * s), 0, 0), 0.1)
				if i % 2 == 0 then
					S.say(model, "UNO, DUE!", SAND, 0.45)
				end
			end, "soldato")
		end
		local bags = {}
		S.seq({
			-- 2) a terra dietro i sacchi di sabbia
			{ 1.0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local side = Vector3.new(-fwd.Z, 0, fwd.X)
				local base = S.ground(G.pos(me) + fwd * 2.2)
				for j = 1, 3 do
					local p = base + side * ((j - 2) * 1.3) + UP * 0.45
					bags[j] = S.part({ size = Vector3.new(1.3, 0.9, 0.9), shape = "Cylinder", cf = S.face(p, side), color = SAND, mat = "Fabric", life = 3 })
				end
				S.pose(model, "LegL", CFrame.Angles(math.rad(-80), 0, 0), 0.15)
				S.pose(model, "LegR", CFrame.Angles(math.rad(-80), 0, 0), 0.15)
				S.pose(model, "ArmL", CFrame.new(), 0.15)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.15)
				S.say(model, "AL RIPARO!", SAND, 0.7)
			end },
			-- 3) razzo di segnalazione e cassa col paracadute sul nemico (mira bloccata qui)
			{ 1.4, function()
				if not (me.alive and target.alive and S.alive(rec)) then
					return
				end
				local flare = S.part({ size = Vector3.new(0.6, 0.6, 0.6), shape = "Ball", color = c, neon = true, life = 1.2 })
				S.fly(flare, G.pos(me) + UP * 2, G.pos(me) + UP * 26, 0.7, 0, function()
					S.flash(flare.Position, c, 4)
					S.remove(flare)
				end)
				S.show("smoke", G.pos(me) + UP * 3, { c = c, n = 3 })
				local spot = S.ground(G.pos(target))
				local r = 4.5
				S.warn(spot, r, 1.4, c)
				S.say(spot + UP * 5, "RIFORNIMENTI!", c, 1)
				local box = S.part({ size = Vector3.new(2.4, 2.4, 2.4), color = CRATE, mat = "WoodPlanks", life = 3 })
				local chute = S.part({ size = Vector3.new(5, 2.2, 5), shape = "Ball", color = CLOTH, mat = "Fabric", life = 2 })
				S.anim(1.4, function(a)
					local p = spot + UP * (1.2 + 28 * (1 - a))
					box.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 2, math.sin(a * 9) * 0.1)
					chute.CFrame = CFrame.new(p + UP * 4.5)
				end, function()
					S.remove(chute)
					if not S.alive(rec) then
						S.remove(box)
						return
					end
					S.hit(me, spot, r, 9 * k, { knock = 35, fx = item.fx, bag = rec })
					S.fx("thud", { pos = spot, r = r })
					S.show("label", spot + UP * 4, { tx = "CONSEGNA!", c = SAND })
					S.show("props", spot + UP, { c = CRATE, n = 6, mode = "cube" })
					S.fade(box, 0.6)
					-- la crocetta verde vola dal padrone
					local owner = S.owner(rec)
					if owner and owner.alive then
						local cross = S.part({ size = Vector3.new(1.4, 1.4, 0.3), color = MED, neon = true, life = 1.5 })
						S.fly(cross, spot + UP * 2, G.pos(owner) + UP * 2, 0.6, 4, function()
							S.remove(cross)
							if owner.alive then
								G.heal(owner, 10)
							end
						end)
					end
				end)
			end },
			{ 3.4, function()
				for j = 1, #bags do
					if bags[j].Parent then
						S.fade(bags[j], 0.4)
					end
				end
				if model.Parent then
					for _, j in ipairs({ "LegL", "LegR", "ArmL", "ArmR" }) do
						S.pose(model, j, CFrame.new(), 0.25)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 35,
				pause = 3.2,
				fn = function(me, t)
					return supply(me, t, rec)
				end,
			}
		end,
	}
end
