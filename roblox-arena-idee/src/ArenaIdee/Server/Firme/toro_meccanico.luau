-- TORO MECCANICO (stella R, mount): il toro del rodeo impazzito che scalcia e travolge resta. Ogni tanto pero'
-- sulla sua groppa compare un PUPAZZO DI PEZZA col cappellone, tutto contento: "IIIH-HAA!". Il toro parte col
-- rodeo sul posto: tre sgroppate sempre piu' alte girando su se stesso, e il pupazzo traballa ("OH-OH!",
-- "AIUTOOO!"). Sotto il nemico si accende il cerchio... alla quarta il toro scalcia con le zampe dietro e il
-- pupazzo vola via ad arco e gli atterra addosso: "PATAPUF!", tra una nuvola di paglia. Il cappello resta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(70, 110, 190)
	local STRAW = Color3.fromRGB(235, 200, 90)
	local HAT = Color3.fromRGB(150, 95, 50)

	local function rodeo(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, STRAW)
		S.hold(me, 3.2)
		local P = S.ground(G.pos(t))
		local h = S.height(model)
		local body = S.part({ size = Vector3.new(1.4, 1.8, 0.9), color = CLOTH, mat = "Fabric", life = 3.2 })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = STRAW, mat = "Fabric", life = 3.2 })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.4, 2.4), color = HAT, mat = "Fabric", life = 3.2 })
		local crown = S.part({ size = Vector3.new(0.9, 0.7, 0.9), color = HAT, mat = "Fabric", life = 3.2 })
		local st = { free = false, wob = 0 }
		local function dress(cf)
			body.CFrame = cf
			head.CFrame = cf * CFrame.new(0, 1.5, 0)
			brim.CFrame = cf * CFrame.new(0, 2.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
			crown.CFrame = cf * CFrame.new(0, 2.5, 0)
		end
		S.loop(function()
			if not (body.Parent and S.alive(rec)) then
				return false
			end
			if st.free then
				dress(body.CFrame)
			elseif model.Parent then
				local base = S.face(me.pos + UP * (me.hover + h * 0.95 + 0.9), me.facing or Vector3.new(0, 0, -1))
				dress(base * CFrame.Angles(0, 0, math.sin(st.wob) * 0.5))
			end
			return true
		end, 3.2)
		S.say(body, "IIIH-HAA!", STRAW, 0.6)
		local cries = { "OH-OH!", "AIUTOOO!", "MAMMAAA!" }
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local f0 = me.facing or Vector3.new(0, 0, -1)
				local a0 = math.atan2(f0.Z, f0.X)
				S.anim(0.45, function(a)
					if me.alive then
						me.hover = math.sin(a * math.pi) * (1 + i * 0.9)
						local ang = a0 + a * 2.1
						me.facing = Vector3.new(math.cos(ang), 0, math.sin(ang))
						st.wob = a * math.pi * 2 * (i % 2 == 0 and -1 or 1)
					end
				end, function()
					S.show("smoke", me.pos, { c = STRAW, n = 3 })
				end)
				S.say(body, cries[i], Color3.new(1, 1, 1), 0.45)
			end, "toro_meccanico sgroppata")
		end
		S.seq({
			{ 1.0, function()
				if t.alive then
					P = S.ground(G.pos(t))
				end
				S.warn(P, 4, 1.15, c)
			end },
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.hover = 0
				me.facing = G.flatDir(P, me.pos)
				S.pose(model, "LegBL", CFrame.Angles(math.rad(-70), 0, 0), 0.12)
				S.pose(model, "LegBR", CFrame.Angles(math.rad(-70), 0, 0), 0.12)
				S.show("label", me.pos + UP * (h + 4), { tx = "SCALCIATA!", c = c, size = 1.1 })
				st.free = true
				local from = body.Position
				S.fly(body, from, P + UP * 1.2, 0.55, 9, function()
					if not S.alive(rec) then
						return
					end
					S.show("label", P + UP * 6, { tx = "PATAPUF!", c = STRAW, size = 1.3 })
					S.show("props", P + UP, { mode = "wedge", c = STRAW, c2 = HAT, n = 10, size = 0.4 })
					S.hit(me, P, 4, 11 * k, { knock = 14, up = 8, fx = item.fx, bag = rec })
				end, 1)
			end },
			{ 2.0, function()
				if model.Parent then
					S.pose(model, "LegBL", CFrame.new(), 0.25)
					S.pose(model, "LegBR", CFrame.new(), 0.25)
				end
			end },
			{ 2.5, function()
				S.fade(body, 0.5)
				S.fade(head, 0.5)
				S.fade(brim, 0.5)
				S.fade(crown, 0.5)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 30, pause = 3.2, next = G.now() + 0.4, fn = function(me, t)
				return rodeo(me, t, rec)
			end }
		end,
	}
end
