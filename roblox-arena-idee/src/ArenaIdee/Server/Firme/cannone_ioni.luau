-- CANNONE A IONI (stella L, shoot): il colpo che manda in corto circuito resta. Al primo colpo e poi ogni
-- quattro il cannone CARICA il nemico di ioni: attorno a lui girano tanti "+" azzurri e scoppiettano
-- scintille, "CRRR...". Davanti a lui sale da terra una PORTA con una grossa maniglia d'ottone che si allunga
-- piano verso di lui (il cerchio avvisa): "NON TOCCARE LA MANIGLIA!". Troppo tardi: "ZAP!", la scossa
-- elettrostatica lo sbalza via, e la porta sbatte offesa: "SBAM!" prima di sparire sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ION = Color3.fromRGB(90, 200, 255)
	local DOOR = Color3.fromRGB(150, 95, 60)
	local BRASS = Color3.fromRGB(230, 185, 70)

	local function charge(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		w.ioniT = G.now() + 3.6
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or ION)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local D = P - d * 4.2
		local door = S.part({ size = Vector3.new(4, 7, 0.4), color = DOOR, mat = "WoodPlanks", life = L })
		local frame = S.part({ size = Vector3.new(4.8, 0.6, 0.7), color = item.colors[2] or Color3.fromRGB(200, 205, 215), mat = "Metal", life = L })
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.35, 0.35), color = BRASS, mat = "Metal", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = BRASS, mat = "Metal", life = L })
		-- rise = la porta sale, reach = quanto si allunga la maniglia, swing = la porta che sbatte
		local st = { rise = 0, reach = 0.4, swing = 0 }
		local function knobPos()
			local cf = S.face(D + UP * (3.5 - 7 * (1 - st.rise)), d)
			return cf * CFrame.new(1.3, -0.6, -0.2 - st.reach)
		end
		S.loop(function()
			if not door.Parent then
				return false
			end
			local cf = S.face(D + UP * (3.5 - 7 * (1 - st.rise)), d)
			local hinge = cf * CFrame.new(-2, 0, 0) * CFrame.Angles(0, st.swing, 0) * CFrame.new(2, 0, 0)
			door.CFrame = hinge
			frame.CFrame = cf * CFrame.new(0, 3.8, 0)
			local kp = knobPos()
			stem.CFrame = hinge * CFrame.new(1.3, -0.6, -0.2 - st.reach / 2) * CFrame.Angles(0, math.pi / 2, 0)
			stem.Size = Vector3.new(math.max(0.2, st.reach), 0.35, 0.35)
			knob.CFrame = hinge * CFrame.new(1.3, -0.6, -0.2 - st.reach)
			return kp ~= nil
		end, L)
		S.show("glyphs", e, { tx = "+", c = c, n = 8, mode = "swirl" })
		S.say(P + UP * 7, "CRRR...", c, 0.8)
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
		end)
		S.warn(P, 3.5, 0.75, c)
		local function crackle(dmg)
			if not u.alive then
				return
			end
			local q = P + side * (math.random() * 4 - 2) + UP * 5
			S.fx("bolt", { c = c, from = q, to = P + UP * 1.5 })
			if dmg then
				S.hit(u, P, 3.5, dmg * k, { knock = 0, fx = item.fx, bag = w })
			end
		end
		S.seq({
			{ 0.75, function()
				crackle(2)
				S.say(knob, "NON TOCCARE LA MANIGLIA!", BRASS, 1.1)
				S.anim(1.0, function(a)
					st.reach = 0.4 + 2.6 * a
				end)
				S.warn(P, 3.5, 1.0, c)
			end },
			{ 1.1, function()
				crackle(nil)
			end },
			{ 1.4, function()
				crackle(nil)
				S.show("glyphs", P + UP * 3, { tx = "+", c = c, n = 6, mode = "burst" })
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				local kp = knobPos().Position
				S.fx("bolt", { big = true, c = c, from = kp, to = P + UP * 2 })
				S.flash(P + UP * 2, c, 8)
				S.show("label", P + UP * 7, { tx = "ZAP!", c = c, size = 1.3 })
				S.hit(u, P, 3.8, 9 * k, { knock = 35, up = 10, stun = 0.6, fx = item.fx, bag = w })
				S.anim(0.25, function(a)
					st.reach = 3 - 2.6 * a
				end)
			end },
			{ 2.2, function()
				S.anim(0.3, function(a)
					st.swing = -1.6 * math.sin(a * math.pi)
				end)
			end },
			{ 2.5, function()
				S.show("label", D + UP * 8, { tx = "SBAM!", c = BRASS, size = 1 })
				S.shake(D, 0.4)
			end },
			{ 2.7, function()
				S.anim(0.5, function(a)
					st.rise = 1 - a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.ioniT or 0) then
				return
			end
			charge(ps, item, w)
		end,
	}
end
