-- CATENA DI FULMINI (stella H, beam): il fulmine che salta resta. In piu' la scarica diventa una vera
-- CATENA di anelli elettrici che lega il nemico alla tua mano: "AL GUINZAGLIO ELETTRICO!". La catena ronza e lampeggia
-- (cerchio azzurro sotto di lui: l'avviso), poi dai lo STRATTONE: il nemico viene tirato verso di te e gli
-- anelli scoppiano uno dopo l'altro, dal suo lato fino alla tua mano: "ZAP! ZAP! ZAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VOLT = Color3.fromRGB(120, 200, 255)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local N = 7

	local function chain(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or VOLT)
		local links = {}
		for i = 1, N do
			links[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.5, 1.5), color = (i % 2 == 0) and WHITE or c, neon = true, life = 2 })
		end
		local st = { a = G.pos(u), b = G.pos(e), held = true }
		local function put(t)
			local d = st.b - st.a
			local side = Vector3.new(-d.Z, 0, d.X)
			side = side.Magnitude > 0.01 and side.Unit or Vector3.new(1, 0, 0)
			for i = 1, N do
				local l = links[i]
				if l.Parent then
					local f = (i - 0.5) / N
					local sag = math.sin(f * math.pi) * (1.2 + math.sin(t * 25 + i) * 0.4)
					local p = st.a:Lerp(st.b, f) - UP * sag + side * math.sin(t * 18 + i * 2) * 0.25
					local look = (d.Magnitude > 0.1) and CFrame.lookAt(p, p + d) or CFrame.new(p)
					l.CFrame = look * CFrame.Angles(0, (i % 2 == 0) and math.rad(90) or 0, (i % 2 == 0) and 0 or math.rad(90))
				end
			end
		end
		S.say(u.model, "AL GUINZAGLIO ELETTRICO!", c, 0.7)
		S.warn(S.ground(G.pos(e)), 3, 0.7, c)
		S.loop(function(dt, t)
			if not (u.alive and links[1].Parent) then
				return false
			end
			if st.held then
				st.a = u.root.Position + UP * 0.5
				if e.alive then
					st.b = G.pos(e) + UP * 0.5
				end
			end
			put(t)
			return st.held
		end, 0.8)
		G.after(0.7, function()
			st.held = false
			if not (u.alive and e.alive) or (G.pos(e) - G.pos(u)).Magnitude > 50 then
				for i = 1, N do
					S.fade(links[i], 0.3)
				end
				return
			end
			S.show("label", st.b + UP * 3, { tx = "STRATTONE!", c = c, size = 1.1 })
			S.hitOne(u, e, 4 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = w })
			local pull = G.flatDir(G.pos(e), G.pos(u))
			G.knock(e, pull * 55 + UP * 12)
			-- gli anelli scoppiano dal nemico verso di te
			for j = 1, N do
				local i = N - j + 1
				G.after(j * 0.07, function()
					local l = links[i]
					if not (u.alive and l.Parent) then
						return
					end
					S.fx("pop", { c = c, pos = l.Position, r = 1.6 })
					if j % 2 == 1 then
						S.show("label", l.Position + UP * 2, { tx = "ZAP!", c = WHITE, size = 0.6 })
					end
					S.hit(u, l.Position, 2.5, 2 * k, { knock = 4, fx = item.fx, bag = w })
					S.remove(l)
				end, "catena di fulmini")
			end
		end, "catena di fulmini")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			chain(ps, item, w)
		end,
	}
end
