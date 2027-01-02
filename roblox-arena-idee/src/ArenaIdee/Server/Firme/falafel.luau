-- FALAFEL (stella G, sparo): le polpette normali restano. Al primo colpo e poi ogni 5 lanci, tra te e il
-- nemico compare un mucchietto di SESAMO e un falafel gigante ci rotola dentro: "SESAMO!". Ne esce tutto
-- irto di semini dritti come un riccio e continua a rotolare fino al nemico (a terra il cerchio: l'avviso),
-- PUNG!, lo urta e si pianta li'. Trema, "BRRR...", i semini vibrano... e "SPARASEMI!": partono tutti
-- insieme in un anello che fa tremare il terreno e lo scaraventa via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEED = Color3.fromRGB(245, 230, 190)
	local NSP = 8

	local function hedgehog(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 3.5 * sz
		local ball = item.colors[1] or Color3.fromRGB(140, 90, 50)
		local c = G.fxColor(item.fx, ball)
		local e = S.enemy(u, 45)
		local at = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 35))
		local d = G.flatDir(G.pos(u), at)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local from = S.ground(G.pos(u) + d * 2)
		local mid = from:Lerp(at, 0.4)
		local rad = 1.2 * sz
		local L = 2.8
		local heap = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.2, 3.2), color = SEED, mat = "Sand", cf = CFrame.new(mid + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2), life = 1.2 })
		local fal = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * rad, color = ball, mat = "Sand", life = L })
		local spikes = {}
		local dirs = {}
		for i = 1, NSP do
			local a = i * math.pi * 2 / NSP
			local b = (i % 2 == 0) and 0.5 or -0.5
			dirs[i] = Vector3.new(math.cos(a) * math.cos(b), math.sin(b), math.sin(a) * math.cos(b))
			spikes[i] = S.part({ size = Vector3.new(0.25, 0.25, 1.2), color = SEED, transp = 1, life = L })
		end
		local st = { pos = from + UP * rad, roll = 0, shake = 0, spiky = false }
		S.loop(function(dt, t)
			if not fal.Parent then
				return false
			end
			local cf = CFrame.new(st.pos + Vector3.new(math.sin(t * 60), 0, math.cos(t * 55)) * 0.15 * st.shake) * CFrame.fromAxisAngle(Vector3.new(-d.Z, 0, d.X), -st.roll)
			fal.CFrame = cf
			for i = 1, NSP do
				local p = cf.Position + cf:VectorToWorldSpace(dirs[i]) * (rad + 0.4)
				spikes[i].Transparency = st.spiky and 0 or 1
				spikes[i].CFrame = CFrame.lookAt(p, p + (p - cf.Position))
			end
			return u.alive
		end, L)
		S.warn(at, R, 1.2, c)
		S.anim(0.45, function(a)
			st.pos = from:Lerp(mid, a) + UP * rad
			st.roll = a * 4
		end, function()
			st.spiky = true
			S.show("label", mid + UP * 4, { tx = "SESAMO!", c = SEED, size = 1 })
			S.show("props", mid + UP, { c = SEED, n = 8, mode = "cube", size = 0.2 })
			S.fade(heap, 0.3)
			S.anim(0.55, function(a)
				st.pos = mid:Lerp(at - d * (rad * 0.5), a) + UP * rad
				st.roll = 4 + a * 6
			end, function()
				if not u.alive then
					return
				end
				S.show("label", at + UP * 4, { tx = "PUNG!", c = c, size = 0.9 })
				S.hit(u, at, R, 4 * k, { knock = 6, fx = item.fx, bag = w })
				st.shake = 1
				S.say(fal, "BRRR...", SEED, 0.5)
				S.warn(at, R + 1.5, 0.65, c)
			end)
		end)
		G.after(1.75, function()
			if not (u.alive and fal.Parent) then
				return
			end
			st.shake = 0
			st.spiky = false
			local center = fal.Position
			for i = 1, NSP do
				local sp = S.part({ size = Vector3.new(0.25, 0.25, 1.2), color = SEED, life = 0.6 })
				local v = Vector3.new(dirs[i].X, 0.15, dirs[i].Z).Unit
				local p0 = center + v * (rad + 0.4)
				sp.CFrame = CFrame.lookAt(p0, p0 + v)
				S.fly(sp, p0, p0 + v * (R + 3), 0.3, 0.5, function()
					S.remove(sp)
				end)
			end
			S.show("label", at + UP * 6, { tx = "SPARASEMI!", c = SEED, size = 1.2 })
			S.fx("quake", { pos = at, r = R + 1.5 })
			S.shake(at, 0.6)
			S.hit(u, at, R + 1.5, 7 * k, { knock = 30, up = 10, fx = item.fx, bag = w })
			S.fade(fal, 0.5)
		end, "falafel")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 5 == 1 then
				hedgehog(ps, item, w)
			end
		end,
	}
end
