-- RISUCCHIO D'ANIMA (stella J, beam): il raggio che ruba vita resta. Al primo colpo e poi ogni terzo, sotto il
-- nemico si accende un cerchio azzurro e "PLOP!": gli salta fuori l'anima a forma di AQUILONE, con la codina di
-- fiocchetti, e lui resta fiacco e rallentato. L'aquilone sale sul suo filo e tu lo tiri a te a strattoni, "TIRA!
-- TIRA!", e lo assorbi (ti cura). Poi ti viene il singhiozzo: "HIC!", e un fantasmino buffo vola sul nemico: "BU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(110, 240, 255)
	local PALE = Color3.fromRGB(200, 250, 255)
	local WHITE = Color3.fromRGB(245, 250, 255)
	local EYE = Color3.fromRGB(20, 20, 30)

	local function kite(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.kiteBusy = G.now() + 2.6
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CYAN)
		local c2 = item.colors[2] or PALE
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local sail = S.part({ size = Vector3.new(2.2, 2.2, 0.15), color = c, neon = true, transp = 0.25, life = 2 })
		local thread = S.part({ size = Vector3.new(0.08, 0.08, 1), color = c2, neon = true, transp = 1, life = 2 })
		local bows = {}
		for i = 1, 3 do
			bows[i] = S.part({ size = Vector3.new(0.6, 0.3, 0.1), color = (i % 2 == 0) and c or c2, neon = true, life = 2 })
		end
		-- kp: dove sta l'aquilone; out: e' uscito; pull: quanto e' stato tirato verso di te
		local st = { kp = P + UP * 1.5, out = false }
		S.loop(function(dt, t)
			if not sail.Parent then
				return false
			end
			local hand = (u.root and u.root.Position or P) + UP * 2
			local kp = st.kp
			sail.CFrame = CFrame.lookAt(kp, hand) * CFrame.Angles(0, 0, math.pi / 4 + math.sin(t * 9) * 0.25)
			for i = 1, 3 do
				bows[i].CFrame = CFrame.new(kp - UP * (0.9 + 0.7 * i) + side * math.sin(t * 7 + i) * 0.5) * CFrame.Angles(0, 0, math.sin(t * 9 + i))
			end
			if st.out then
				local len = (kp - hand).Magnitude
				thread.Transparency = 0.2
				thread.Size = Vector3.new(0.08, 0.08, math.max(0.1, len))
				thread.CFrame = CFrame.lookAt((kp + hand) / 2, kp)
			end
			return true
		end, 2)
		S.warn(P, 3, 0.6, c)
		S.say(P + UP * 5, "TIRA...", c, 0.5)
		S.seq({
			-- PLOP! l'anima-aquilone salta fuori
			{ 0.6, function()
				if not u.alive then
					return
				end
				st.out = true
				S.show("label", P + UP * 6, { tx = "PLOP!", c = c, size = 1.1 })
				S.hit(u, P, 3, 6 * k, { knock = 4, slow = 2.5, fx = item.fx, bag = w })
				local from = st.kp
				S.anim(0.3, function(a)
					st.kp = from:Lerp(P + UP * 7, S.ease.out(a))
				end)
			end },
			-- tre strattoni: l'aquilone arriva da te
			{ 0.95, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "TIRA! TIRA!", c, 0.6)
				for i = 1, 3 do
					G.after((i - 1) * 0.22, function()
						if not (u.alive and u.root and sail.Parent) then
							return
						end
						local from = st.kp
						local to = (u.root.Position + UP * 4):Lerp(P + UP * 7, 1 - i / 3)
						S.anim(0.15, function(a)
							st.kp = from:Lerp(to, S.ease.out(a))
						end)
					end, "risucchio tira")
				end
			end },
			{ 1.65, function()
				for i = 1, 3 do
					S.fade(bows[i], 0.2)
				end
				S.fade(thread, 0.2)
				S.fade(sail, 0.2)
				if u.alive then
					G.heal(u, 5 * k, u)
					S.show("sparkle", u.model, { c = c, n = 6 })
				end
			end },
			-- HIC! il fantasmino del singhiozzo
			{ 1.75, function()
				if not (u.alive and u.root) then
					return
				end
				local en = S.enemy(u, 45)
				local Q = S.ground(en and G.pos(en) or P)
				S.show("label", u.root.Position + UP * 4, { tx = "HIC!", c = WHITE, size = 0.9 })
				S.warn(Q, 2.8, 0.6, c)
				local ghost = {
					S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = WHITE, neon = true, transp = 0.2, life = 1.4 }),
					S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = EYE, life = 1.4 }),
					S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = EYE, life = 1.4 }),
				}
				local from = u.root.Position + UP * 2.5
				local to = Q + UP * 2.5
				local dd = G.flatDir(from, to)
				if dd.Magnitude < 0.1 then
					dd = d
				end
				S.anim(0.6, function(a)
					local p = from:Lerp(to, a) + UP * math.sin(a * math.pi * 3) * 0.6
					local cf = S.face(p, dd)
					ghost[1].CFrame = cf
					ghost[2].CFrame = cf * CFrame.new(-0.3, 0.2, -0.6)
					ghost[3].CFrame = cf * CFrame.new(0.3, 0.2, -0.6)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 5, { tx = "BU!", c = WHITE, size = 1.2 })
					local _, list = S.hit(u, Q, 2.8, 4 * k, { knock = 14, fx = item.fx, bag = w })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 1, 1, u)
					end
					S.fx("poof", { c = WHITE, pos = to, r = 2 })
					for i = 1, 3 do
						S.fade(ghost[i], 0.25)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.kiteBusy or 0) then
				return
			end
			kite(ps, item, w)
		end,
	}
end
