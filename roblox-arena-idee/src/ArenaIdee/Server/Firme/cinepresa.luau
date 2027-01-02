-- CINEPRESA (stella I, beam): la ripresa al rallentatore resta. Al primo raggio e poi ogni secondo sopra
-- di te si accende "REC" e dalla cinepresa schizza fuori la PELLICOLA: otto fotogrammi volano attorno al
-- nemico e gli girano intorno come una giostra (il cerchio e' l'avviso), "CLIC! CLIC! CLIC!" e si
-- illuminano uno dopo l'altro. Poi "MONTAGGIO!": la bobina si riavvolge e la pellicola lo stringe e lo blocca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FILM = Color3.fromRGB(25, 22, 20)
	local AMBER = Color3.fromRGB(255, 190, 90)
	local N = 8

	local function reel(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, AMBER)
		local P = S.ground(G.pos(e))
		local R0 = 4.5
		local st = { r = R0, spin = 0, lit = 0, go = false }
		local frames, pics = {}, {}
		local from = u.root.Position + UP * 1.5
		S.show("label", u.model, { tx = "REC", c = Color3.fromRGB(255, 50, 50), size = 0.8 })
		S.warn(P, R0, 1.5, c)
		local function slot(i)
			local a = st.spin + i * math.pi * 2 / N
			local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (2.4 + math.sin(a * 2) * 0.3)
			return CFrame.lookAt(p, Vector3.new(P.X, p.Y, P.Z))
		end
		for i = 1, N do
			frames[i] = S.part({ size = Vector3.new(1.9, 1.6, 0.12), color = FILM, life = 2.4, cf = CFrame.new(from) })
			pics[i] = S.part({ size = Vector3.new(1.3, 1, 0.16), color = Color3.fromRGB(90, 80, 70), transp = 0.3, life = 2.4, cf = CFrame.new(from) })
			G.after((i - 1) * 0.04, function()
				if frames[i].Parent then
					S.fly(frames[i], from, slot(i).Position, 0.3, 2)
					S.fly(pics[i], from, slot(i).Position, 0.3, 2)
				end
			end, "cinepresa")
		end
		G.after(0.65, function()
			st.go = true
		end, "cinepresa")
		S.loop(function(dt)
			if not frames[1].Parent then
				return false
			end
			if not st.go then
				return true
			end
			st.spin = st.spin + dt * 2.5
			for i = 1, N do
				if frames[i].Parent then
					local cf = slot(i)
					frames[i].CFrame = cf
					pics[i].CFrame = cf
					if i <= st.lit then
						pics[i].Color = Color3.new(1, 1, 1)
						pics[i].Material = Enum.Material.Neon
					end
				end
			end
			return true
		end, 2.4)
		for n = 1, 3 do
			G.after(0.6 + n * 0.25, function()
				if u.alive then
					st.lit = math.floor(n * N / 3)
					S.say(P + UP * 5, "CLIC!", c, 0.3)
				end
			end, "cinepresa")
		end
		G.after(1.5, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "MONTAGGIO!", c = c, size = 1.2 })
			S.anim(0.2, function(a)
				st.r = R0 * (1 - 0.8 * a)
			end, function()
				if not u.alive then
					return
				end
				S.fx("pulse", { c = c, pos = P + UP, r = 3 })
				S.hit(u, P, R0, 9 * k, { knock = 0, freeze = 0.6, slow = 2, fx = item.fx, bag = w })
				G.after(0.35, function()
					S.show("props", P + UP * 2, { c = FILM, c2 = c, n = 8, mode = "cube", size = 0.5 })
					S.say(P + UP * 4, "FINE", Color3.new(1, 1, 1), 0.6)
					for i = 1, N do
						S.remove(frames[i])
						S.remove(pics[i])
					end
				end, "cinepresa")
			end)
		end, "cinepresa")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() < (w.reelBusy or 0) then
				return
			end
			w.reelBusy = G.now() + 2.4
			reel(ps, item, w)
		end,
	}
end
