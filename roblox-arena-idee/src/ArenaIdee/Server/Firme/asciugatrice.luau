-- ASCIUGATRICE (stella J, force): il soffio di aria calda resta. Al primo uso e poi ogni secondo, dietro al
-- nemico si apre l'OBLO' di un'asciugatrice gigante: "ASCIUGATURA FORTE!". Ne escono calzini e una maglietta
-- che gli girano attorno nel vortice caldo ("CALDO CALDO!"), sempre piu' veloci. Alla fine gli si appiccicano
-- tutti addosso e succede quello che succede sempre col bucato troppo caldo: "RISTRETTO!", diventa piccolo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(215, 220, 225)
	local HOT = Color3.fromRGB(255, 160, 80)
	local SOCKS = { Color3.fromRGB(240, 80, 80), Color3.fromRGB(80, 160, 255), Color3.fromRGB(250, 220, 70) }

	local function dryer(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local R = 4 * sz
		local c = G.fxColor(item.fx, HOT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- l'oblo': cornice e vetro, girati verso di te
		local D = P + d * 6 + UP * 4
		local face = CFrame.lookAt(D, D - d) * CFrame.Angles(0, math.pi / 2, 0)
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 7, 7), color = item.colors[1] or FRAME, mat = "Metal", cf = face, life = 3.2 })
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 5.6, 5.6), color = Color3.fromRGB(160, 200, 230), transp = 0.5, mat = "Glass", life = 3.2 })
		local side = Vector3.new(-d.Z, 0, d.X)
		local hinge = D + side * 2.8
		local laundry = {}
		for i = 1, 3 do
			laundry[i] = S.part({ size = Vector3.new(0.8, 2.2, 0.8), color = SOCKS[i], mat = "Fabric", life = 3.2 })
		end
		local shirt = S.prop("clothes", "shirt", { item.colors[2] or Color3.fromRGB(120, 220, 160) }, 2.2)
		S.remove(shirt, 3.2)
		laundry[4] = shirt
		-- st.door = apertura (0..1), st.r = raggio dell'orbita, st.out = 0 nel cestello / 1 in orbita
		local st = { door = 0, r = R, out = 0, spin = 0, rate = 3 }
		S.loop(function(dt, t)
			if not ring.Parent then
				return false
			end
			glass.CFrame = CFrame.new(hinge) * CFrame.fromAxisAngle(UP, st.door * 1.6) * CFrame.new(-side * 2.8) * (face - face.Position)
			st.spin = st.spin + dt * st.rate
			for i = 1, 4 do
				local a = st.spin + i * math.pi / 2
				local orbit = P + Vector3.new(math.cos(a) * st.r, 1.5 + i * 0.6 + math.sin(t * 5 + i) * 0.5, math.sin(a) * st.r)
				local p = D:Lerp(orbit, st.out)
				local cf = CFrame.new(p) * CFrame.Angles(t * 6 + i, a, t * 4)
				local obj = laundry[i]
				if obj and obj.Parent then
					S.place(obj, cf)
				end
			end
			return t < 3.2
		end, 3.2)
		S.say(ring, "ASCIUGATURA FORTE!", c, 1)
		S.warn(P, R, 0.9, c)
		S.anim(0.3, function(a)
			st.door = S.ease.back(a)
		end, function()
			S.anim(0.5, function(a)
				st.out = a
			end)
		end)
		S.seq({
			{ 0.9, function()
				st.rate = 7
				S.fx("vortex", { c = c, pos = P, r = R, time = 1.4 })
				S.show("label", P + UP * 7, { tx = "CALDO CALDO!", c = c, size = 1 })
				if u.alive then
					S.hit(u, P, R, 3 * k, { knock = 0, fx = item.fx, bag = w })
				end
			end },
			{ 1.5, function()
				st.rate = 12
				S.warn(P, R + 0.5, 0.8, c)
				if u.alive then
					S.hit(u, P, R, 3 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = w })
				end
			end },
			{ 2.0, function()
				S.anim(0.3, function(a)
					st.r = R - a * (R - 0.9)
				end)
			end },
			{ 2.3, function()
				S.say(ring, "DIN!", Color3.new(1, 1, 1), 0.6)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "RISTRETTO!", c = c, size = 1.4 })
				S.show("ring", P + UP * 1, { c = c, r = R + 0.5, dur = 0.4 })
				local _, list = S.hit(u, P, R + 0.5, 6 * k, { knock = 30, up = 12, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "shrink", 2.5, 0.6, u)
				end
			end },
			{ 2.6, function()
				S.fade(ring, 0.4)
				S.fade(glass, 0.4)
				for i = 1, 4 do
					local obj = laundry[i]
					if obj and obj.Parent then
						S.fade(obj, 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return
			end
			dryer(ps, item, w)
		end,
	}
end
