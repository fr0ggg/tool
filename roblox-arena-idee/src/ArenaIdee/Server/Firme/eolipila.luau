-- EOLIPILA (stella L, shoot): gli spruzzi di vapore da tutte le parti restano. Al primo colpo e poi ogni
-- quattro, accanto al nemico atterra una EOLIPILA gigante sul suo pentolone col fuocherello sotto: "BLUB...
-- BLUB...", l'acqua bolle e a terra si accende l'anello dove arrivera' il vapore. Poi la sfera comincia a
-- girare come una trottola e i due beccucci sparano getti bollenti che spazzano tutto il giro, "FSSSSS!".
-- Alla fine la sfera si stacca dal pentolone, "PFIU!", vola sul nemico e scoppia in una nuvola di vapore.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRONZE = Color3.fromRGB(205, 140, 70)
	local STEAM = Color3.fromRGB(240, 245, 255)
	local FIRE = Color3.fromRGB(255, 130, 30)
	local DARK = Color3.fromRGB(60, 50, 45)

	local function engine(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.eoBusy = G.now() + 3
		local k = S.mul(item)
		local cB = item.colors[1] or BRONZE
		local c = G.fxColor(item.fx, STEAM)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local C = S.ground(P - d * 3)
		local R, JET = 1.6, 7
		local L = 2.9
		S.part({ shape = "Cylinder", size = Vector3.new(2, 2.6, 2.6), color = cB, mat = "Metal", life = L, cf = CFrame.new(C + UP * 1.1) * CFrame.Angles(0, 0, math.pi / 2) })
		local fire = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = FIRE, neon = true, transp = 0.2, life = L, cf = CFrame.new(C + UP * 0.2) })
		local ball = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = cB, mat = "Metal", life = L })
		local noz, jets = {}, {}
		for i = 1, 2 do
			noz[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.5, 0.5), color = item.colors[2] or DARK, mat = "Metal", life = L })
			jets[i] = S.part({ size = Vector3.new(0.9, 0.9, 1), color = c, transp = 1, neon = true, life = L })
		end
		local st = { pos = C + UP * (3.2 + R), spin = 0, speed = 1, on = false }
		S.loop(function(dt)
			if not ball.Parent then
				return false
			end
			st.spin = st.spin + dt * st.speed
			ball.CFrame = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
			for i = 1, 2 do
				local th = st.spin + (i - 1) * math.pi
				local out = Vector3.new(math.cos(th), 0, -math.sin(th))
				local tan = Vector3.new(-math.sin(th), 0, -math.cos(th))
				local np = st.pos + out * (R + 0.3)
				noz[i].CFrame = CFrame.lookAt(np, np + tan) * CFrame.Angles(0, math.pi / 2, 0)
				if st.on then
					local tip = np + tan * JET - UP * 2
					jets[i].Transparency = 0.35
					jets[i].Size = Vector3.new(0.9, 0.9, JET)
					jets[i].CFrame = CFrame.lookAt((np + tip) / 2, tip)
					st["tip" .. i] = { np, tip }
				else
					jets[i].Transparency = 1
				end
			end
			return u.alive
		end, L)
		S.say(C + UP * 7, "BLUB... BLUB...", cB, 0.8)
		S.warn(C, JET + 1, 0.9, c)
		S.show("smoke", C + UP * 3, { c = STEAM, n = 5 })
		S.anim(0.9, function(a)
			st.speed = 1 + 9 * a
		end)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				st.on = true
				st.speed = 11
				S.show("label", C + UP * 8, { tx = "FSSSSS!", c = c, size = 1.1 })
				local seen, rev = {}, 0
				S.anim(1.1, function(a)
					local r = math.floor(a * 2)
					if r ~= rev then
						rev = r
						seen = {}
					end
					if not u.alive then
						return
					end
					for i = 1, 2 do
						local seg = st["tip" .. i]
						if seg then
							S.sweep(u, seg[1], seg[2], 1, 3 * k, { knock = 10, fx = item.fx, bag = w }, seen)
						end
					end
				end, function()
					st.on = false
				end)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				local t2 = S.enemy(u, 45)
				local Q = S.ground(t2 and G.pos(t2) or P)
				S.warn(Q, 3.5, 0.6, c)
				S.seq({
					{ 0.3, function()
						S.show("label", st.pos + UP * 3, { tx = "PFIU!", c = cB, size = 0.9 })
						S.fade(fire, 0.3)
						local from, to = st.pos, Q + UP * R
						S.anim(0.3, function(a)
							st.pos = from:Lerp(to, a) + UP * 4 * math.sin(a * math.pi)
						end)
					end },
					{ 0.6, function()
						if not u.alive then
							return
						end
						S.fx("cloud", { c = STEAM, pos = Q, r = 4, time = 0.8 })
						S.show("label", Q + UP * 5, { tx = "PUFFF!", c = c, size = 1.3 })
						S.hit(u, Q, 3.5, 8 * k, { knock = 26, up = 10, fx = item.fx, bag = w })
						S.fade(ball, 0.3)
						for i = 1, 2 do
							S.fade(noz[i], 0.3)
						end
					end },
				})
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.eoBusy or 0) then
				return
			end
			engine(ps, item, w)
		end,
	}
end
