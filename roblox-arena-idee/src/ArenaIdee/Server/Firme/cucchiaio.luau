-- CUCCHIAIO (stella J, shoot): la catapulta di piselli resta. Al primo tiro e poi ogni quinto ti spunta
-- accanto un cucchiaio gigante pieno di pappa verde che fa il gioco dell'aeroplanino: "ARRIVA L'AEREO...
-- BRRRR!". Fa due giri della morte in aria rombando come un motore, poi punta il nemico (cerchio
-- d'avviso) e gli atterra dritto in faccia: "AM!". La pappa gli resta appiccicata e lo rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local MUSH = Color3.fromRGB(140, 200, 70)

	local function plane(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cS = item.colors[1] or SILVER
		local c = G.fxColor(item.fx, MUSH)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.4
		local handle = S.part({ size = Vector3.new(0.35, 0.18, 3.2), color = cS, mat = "Metal", life = L })
		local bowl = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.5, 2), color = cS, mat = "Metal", life = L })
		local mush = S.part({ shape = "Ball", size = Vector3.new(1.3, 0.8, 1.5), color = c, life = L })
		local st = { pos = u.root.Position + side * 2.5 + UP * 2, tan = d, mode = "loop", P = nil }
		local start = st.pos
		S.loop(function(dt, t)
			if not handle.Parent then
				return false
			end
			if st.mode == "loop" then
				local a = math.min(1, t / 0.9)
				local ang = a * math.pi * 4
				local center = start + d * (6 * a) + UP * (1.5 * a)
				st.pos = center + d * (math.sin(ang) * 2.5) + UP * ((1 - math.cos(ang)) * 2.5)
				st.tan = d * (math.cos(ang) + 0.1) + side * 0.05 + UP * math.sin(ang)
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.tan) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.3)
			bowl.CFrame = cf * CFrame.new(0, 0, -1.6)
			handle.CFrame = cf * CFrame.new(0, 0.1, 0.6)
			if mush.Parent and not st.eaten then
				mush.CFrame = cf * CFrame.new(0, 0.3, -1.6)
			end
			return true
		end, L)
		S.say(bowl, "ARRIVA L'AEREO...", cS, 0.8)
		S.seq({
			{ 0.45, function()
				if bowl.Parent then
					S.say(bowl, "BRRRR!", c, 0.6)
				end
				if e.alive then
					st.P = S.ground(G.pos(e))
					S.warn(st.P, 3, 1.05, c)
				end
			end },
			{ 0.9, function()
				if not (u.alive and st.P and handle.Parent) then
					return
				end
				st.mode = "dive"
				local from = st.pos
				local to = st.P + UP * 2.6
				S.anim(0.6, function(a)
					local p = from:Lerp(to, S.ease.inOut(a)) + UP * (3 * a * (1 - a))
					local dv = p - st.pos
					if dv.Magnitude > 0.01 then
						st.tan = dv.Unit
					end
					st.pos = p
				end, function()
					if not u.alive then
						return
					end
					st.eaten = true
					S.show("label", st.P + UP * 6, { tx = "AM!", c = c, size = 1.5 })
					S.fx("pop", { c = c, pos = st.P + UP * 2.5, r = 2.5 })
					S.hit(u, st.P, 3, 8 * k, { knock = 8, slow = 2, stun = 0.4, fx = item.fx, bag = w })
					local splat = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3.5, 3.5), color = c, life = 1.6,
						cf = CFrame.new(st.P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
					S.fade(splat, 1.4)
					S.fade(mush, 0.2)
					S.say(st.P + UP * 4, "GNAM?", MUSH, 0.6)
				end)
			end },
			{ 1.8, function()
				S.fade(handle, 0.4)
				S.fade(bowl, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.aereoBusy or 0) then
				return
			end
			w.aereoBusy = G.now() + 2.2
			plane(ps, item, w)
		end,
	}
end
