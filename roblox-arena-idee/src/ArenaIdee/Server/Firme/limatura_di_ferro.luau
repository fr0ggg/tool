-- LIMATURA DI FERRO (stella M, shoot): il ventaglio di schegge di metallo resta. Al primo colpo e poi ogni
-- tre la limatura non cade: si appiccica al nemico e gli gira attorno, "CLING CLING!". Sopra di lui arriva
-- una nuvoletta grigia che pioviggina (il cerchio e' l'avviso): la limatura diventa arancione,
-- "RUGGINE!", e lui cigola tutto e rallenta: "CRIII... CRIII...". Allora arriva un'oliera gigante che gli
-- spruzza l'olio sui piedi, "SQUIRT!", per terra si allarga la pozza gialla e... "SCIVOLA!", via di lungo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(70, 70, 80)
	local RUST = Color3.fromRGB(200, 100, 40)
	local CLOUD = Color3.fromRGB(150, 155, 170)
	local OIL = Color3.fromRGB(240, 200, 40)
	local CAN = Color3.fromRGB(200, 60, 50)

	local function rusty(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or IRON)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- la limatura vola e si appiccica
		local bits = {}
		local from = u.root.Position + UP
		for i = 1, 6 do
			bits[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = c, mat = "Metal", life = 2.8, cf = CFrame.new(from) })
		end
		local st = { stuck = 0, col = 0 }
		S.loop(function(dt, t)
			if not bits[1].Parent then
				return false
			end
			local ep = e.alive and G.pos(e) or P + UP * 3
			for i = 1, 6 do
				local a = t * 5 + i * math.pi / 3
				local target = ep + Vector3.new(math.cos(a) * 1.6, (i % 3) * 0.8 - 0.8, math.sin(a) * 1.6)
				local p = from:Lerp(target, math.min(1, t / 0.3))
				bits[i].CFrame = CFrame.new(p)
				bits[i].Color = c:Lerp(RUST, st.col)
			end
			return true
		end, 2.8)
		S.show("label", P + UP * 5, { tx = "CLING CLING!", c = c, size = 0.8 })
		local cloud = S.part({ shape = "Ball", size = Vector3.new(4, 2, 3), color = CLOUD, transp = 0.2, life = 1.6, cf = CFrame.new(P + UP * 9) })
		S.say(cloud, "PIOVE...", CLOUD, 0.8)
		S.warn(P, 3.4, 0.8, CLOUD)
		S.fx("cloud", { c = CLOUD, pos = P + UP * 8, r = 3, time = 1 })
		S.anim(0.7, function(a)
			st.col = a
		end)
		S.seq({
			{ 0.8, function()
				if not (u.alive and e.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "RUGGINE!", c = RUST, size = 1.1 })
				S.say(G.pos(e) + UP * 3, "CRIII... CRIII...", RUST, 1)
				S.hitOne(u, e, 4 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = w })
				S.fade(cloud, 0.4)
			end },
			-- l'oliera
			{ 0.9, function()
				local spout = P + side * 4 + UP * 4
				local can = S.part({ shape = "Cylinder", size = Vector3.new(2, 2.4, 2.4), color = CAN, mat = "Metal", life = 1.6 })
				local nose = S.part({ size = Vector3.new(0.35, 0.35, 2.6), color = Color3.fromRGB(180, 180, 190), mat = "Metal", life = 1.6 })
				S.anim(0.35, function(a)
					local cf = CFrame.lookAt(spout, P) * CFrame.Angles(-0.6 * a, 0, 0)
					can.CFrame = cf * CFrame.new(0, 0, 1.2) * CFrame.Angles(0, math.pi / 2, 0)
					nose.CFrame = cf * CFrame.new(0, 0.4, -1)
				end)
				S.warn(P, 4, 0.8, OIL)
				S.say(can, "UN PO' D'OLIO?", OIL, 0.7)
			end },
			{ 1.3, function()
				S.show("label", P + side * 3 + UP * 6, { tx = "SQUIRT!", c = OIL, size = 1 })
				local jet = S.part({ size = Vector3.new(0.3, 0.3, 4), cf = CFrame.lookAt(P + side * 2.8 + UP * 3, P + UP * 0.3) * CFrame.new(0, 0, -2), color = OIL, neon = true, life = 0.4 })
				S.fade(jet, 0.4)
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = OIL, transp = 0.2, life = 1.6 })
				S.anim(0.4, function(a)
					if pool.Parent then
						local r = 1 + 7 * a
						pool.Size = Vector3.new(0.1, r, r)
						pool.CFrame = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.fade(pool, 1)
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCIVOLA!", c = OIL, size = 1.3 })
				S.hit(u, P - d * 2, 4, 8 * k, { knock = 45, up = 6, stun = 0.5, fx = item.fx, bag = w })
				for i = 1, 6 do
					if bits[i].Parent then
						S.fade(bits[i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			rusty(ps, item, w)
		end,
	}
end
