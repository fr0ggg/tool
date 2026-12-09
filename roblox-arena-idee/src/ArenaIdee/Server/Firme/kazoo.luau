-- KAZOO (stella H, shoot): le note ronzanti normali restano. Al primo colpo e poi ogni quattro dal kazoo
-- esce una NOTA-MOSCERINO con le alucce: vola attorno alla testa del nemico ronzando "ZZZ...", fastidiosa.
-- Quando sotto di lui si accende il cerchio giallo si butta in picchiata: "BZZT!" (due volte), poi scoppia
-- in coriandoli con una pernacchia, "PRRRT!", che lo fa girare dalla parte sbagliata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(30, 25, 35)
	local WING = Color3.fromRGB(220, 240, 255)

	local function buzz(ps, item, w)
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
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 220, 40))
		local R = 3.5 * sz
		local headP = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2) * sz, color = INK, life = 3 })
		local stem = S.part({ size = Vector3.new(0.25, 1.8, 0.25) * sz, color = INK, life = 3 })
		local flag = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.9, 0.7) * sz, color = c, life = 3 })
		local wingL = S.part({ size = Vector3.new(1.2, 0.08, 0.6) * sz, color = WING, neon = true, transp = 0.4, life = 3 })
		local wingR = S.part({ size = Vector3.new(1.2, 0.08, 0.6) * sz, color = WING, neon = true, transp = 0.4, life = 3 })
		local st = { pos = u.root.Position + UP * 1.5, mode = "fly", ang = 0, dive = 0 }
		S.loop(function(dt, t)
			if not headP.Parent then
				return false
			end
			local cen = (e.alive and G.pos(e) or st.lock or st.pos) + UP * 3
			st.ang = st.ang + dt * 7
			local goal
			if st.mode == "dive" and st.lock then
				goal = (cen + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * 3):Lerp(st.lock + UP * 0.8, st.dive)
			else
				goal = cen + Vector3.new(math.cos(st.ang) * 3, math.sin(t * 9) * 0.5, math.sin(st.ang) * 3)
			end
			st.pos = st.pos:Lerp(goal, math.min(1, dt * 12))
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, -st.ang, 0)
			headP.CFrame = cf
			stem.CFrame = cf * CFrame.new(0.5 * sz, 0.9 * sz, 0)
			flag.CFrame = cf * CFrame.new(0.75 * sz, 1.5 * sz, 0.2 * sz)
			local flap = math.sin(t * 60) * 0.6
			wingL.CFrame = cf * CFrame.new(-0.2, 0.8 * sz, 0.6) * CFrame.Angles(0, 0, flap) * CFrame.new(-0.6 * sz, 0, 0)
			wingR.CFrame = cf * CFrame.new(-0.2, 0.8 * sz, -0.6) * CFrame.Angles(0, 0, flap) * CFrame.new(-0.6 * sz, 0, 0)
			return t < 2.9
		end, 3)
		S.say(headP, "ZZZ...", c, 0.8)
		-- due picchiate, ognuna con il suo cerchio
		local function dive(t0, n)
			G.after(t0, function()
				if not (u.alive and headP.Parent and e.alive) then
					return
				end
				st.lock = S.ground(G.pos(e))
				S.warn(st.lock, R, (n == 2) and 0.9 or 0.6, c)
				S.say(headP, "ZZZZZ!", c, 0.5)
			end, "kazoo mira")
			G.after(t0 + 0.4, function()
				if not (st.lock and headP.Parent) then
					return
				end
				st.mode = "dive"
				S.anim(0.2, function(a)
					st.dive = a
				end)
			end, "kazoo picchiata")
			G.after(t0 + 0.6, function()
				if not (st.lock and u.alive and headP.Parent) then
					return
				end
				S.show("label", st.lock + UP * 4, { tx = "BZZT!", c = c, size = 0.8 + n * 0.15 })
				S.hit(u, st.lock, R, (4 + n) * k, { knock = 8, up = 8, fx = item.fx, bag = w })
				st.mode = "fly"
				st.dive = 0
			end, "kazoo colpo")
		end
		dive(0.6, 1)
		dive(1.4, 2)
		G.after(2.3, function()
			if not (u.alive and headP.Parent) then
				return
			end
			S.show("label", st.pos + UP * 2, { tx = "PRRRT!", c = c, size = 1.3 })
			S.show("confetti", st.pos, { c = c, c2 = INK, n = 14 })
			local _, list = S.hit(u, st.lock or st.pos, R, 2 * k, { knock = 0, fx = item.fx, bag = w })
			for j = 1, #list do
				S.status(list[j].u, "confuse", 1.6)
			end
			for _, p in ipairs({ headP, stem, flag, wingL, wingR }) do
				S.remove(p)
			end
		end, "kazoo pernacchia")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			buzz(ps, item, w)
		end,
	}
end
