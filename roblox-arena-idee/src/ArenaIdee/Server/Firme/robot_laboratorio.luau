-- ROBOT DI LABORATORIO (stella O, summon): il robottino col camice ti segue e ti rattoppa come sempre. Ogni
-- tanto annuncia "ESPERIMENTO DI SCIENZE!" e lancia davanti al nemico un vulcanetto di cartapesta da fiera
-- della scuola. Ci versa l'"INGREDIENTE SEGRETO!", il vulcano brontola e fuma (il cerchio e' l'avviso)...
-- "ERUZIONE!": schiuma colorata che sbalza in aria il nemico. Il robot applaude e ti cura: "VOTO: DIECI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(150, 110, 75)
	local FOAM = Color3.fromRGB(255, 110, 70)
	local BLUE = Color3.fromRGB(90, 190, 255)

	local function volcano(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FOAM)
		local cB = item.colors[2] or BLUE
		local P = S.ground(G.pos(target))
		local L = 3
		S.hold(me, 2.8)
		S.say(me.model, "ESPERIMENTO DI SCIENZE!", cB, 0.8)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-120), 0, 0), 0.2)
		local cone = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 4.4, 4.4), color = PAPER, mat = "Sand", life = L })
		local tip = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.6, 2.6), color = PAPER, mat = "Sand", life = L })
		local crater = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = c, neon = true, life = L })
		local st = { pos = me.pos + UP * 3, rumble = 0 }
		S.loop(function(dt, t)
			if not cone.Parent then
				return false
			end
			local j = Vector3.new(math.sin(t * 47), 0, math.cos(t * 39)) * 0.15 * st.rumble
			local b = CFrame.new(st.pos + j)
			cone.CFrame = b * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			tip.CFrame = b * CFrame.new(0, 3.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			crater.CFrame = b * CFrame.new(0, 4.15, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return S.alive(rec)
		end, L)
		S.anim(0.45, function(a)
			st.pos = (me.pos + UP * 3):Lerp(P, a) + UP * math.sin(a * math.pi) * 5
		end, function()
			st.pos = P
			S.show("label", P + UP * 6, { tx = "TOC!", c = PAPER, size = 0.7 })
		end)
		G.after(0.55, function()
			if not (S.alive(rec) and me.alive and me.model) then
				return
			end
			S.say(me.model, "INGREDIENTE SEGRETO!", cB, 0.7)
			S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-70), 0, 0), 0.2)
			local spoon = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.new(1, 1, 1), life = 0.6 })
			S.fly(spoon, me.pos + UP * 4, P + UP * 4.5, 0.4, 3)
			S.warn(P, 4.2, 1.1, c)
			st.rumble = 1
			S.show("smoke", P + UP * 5, { c = Color3.fromRGB(220, 220, 220), n = 4 })
			S.say(P + UP * 7, "BRRR...", PAPER, 0.5)
		end, "robot lab polvere")
		G.after(1.15, function()
			st.rumble = 2.5
			S.shake(P, 1)
		end, "robot lab brontolio")
		G.after(1.7, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			st.rumble = 0
			S.show("label", P + UP * 9, { tx = "ERUZIONE!", c = c, size = 1.4 })
			S.fx("geyser", { c = c, pos = P, r = 3 })
			for i = 1, 7 do
				local a = i * 2 * math.pi / 7
				local blob = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = i % 2 == 0 and c or Color3.fromRGB(255, 240, 200), life = 1.1 })
				S.fly(blob, P + UP * 4.5, P + Vector3.new(math.cos(a) * 4, 0.4, math.sin(a) * 4), 0.6, 6, function()
					S.fade(blob, 0.4)
				end)
			end
			S.hit(u, P, 4.2, 9 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
		end, "robot lab eruzione")
		G.after(2.3, function()
			if me.alive and me.model then
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				S.say(me.model, "VOTO: DIECI!", cB, 0.8)
				S.show("confetti", me.pos + UP * 4, { c = cB, c2 = c, n = 10 })
			end
			if u.alive and S.alive(rec) then
				G.heal(u, 10, me)
			end
			S.fade(cone, 0.5)
			S.fade(tip, 0.5)
			S.fade(crater, 0.5)
		end, "robot lab voto")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return volcano(me, t, rec)
				end,
			}
		end,
	}
end
