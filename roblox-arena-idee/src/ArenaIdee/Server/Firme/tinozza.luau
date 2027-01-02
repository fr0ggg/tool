-- TINOZZA (stella R, trap): la tinozza d'acqua nascosta in cui si resta a mollo c'e' come sempre. In piu'
-- una seconda tinozza di legno arriva scivolando per terra fino al nemico (il cerchio avvisa) e lo raccoglie
-- al volo: "PLUF! A MOLLO!". Poi parte la giostra del bucato: la tinozza gira e gira su se stessa con lui
-- dentro, "GIRA... GIRA...", tra gli spruzzi. Alla fine si ribalta di lato e lo rovescia fuori: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 115, 65)
	local IRON = Color3.fromRGB(85, 85, 95)
	local WATER = Color3.fromRGB(110, 185, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WOOD
				local cI = item.colors[2] or IRON
				local cA = G.fxColor(item.fx, WATER)
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local V = CFrame.Angles(0, 0, math.pi / 2)
				local tub = S.part({ shape = "Cylinder", size = Vector3.new(3, 6, 6), color = cW, mat = "Wood", life = L })
				local hoop1 = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6.3, 6.3), color = cI, mat = "Metal", life = L })
				local hoop2 = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6.3, 6.3), color = cI, mat = "Metal", life = L })
				local water = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 5.4, 5.4), color = cA, mat = "Glass", transp = 0.3, life = L })
				local handle = S.part({ size = Vector3.new(0.6, 0.8, 1.6), color = cW, mat = "Wood", life = L })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.2, 0.2), color = cA, mat = "Glass", transp = 1, life = L })
				-- st.pos: centro in basso della tinozza; st.spin: giro della giostra; st.tip: ribaltata di lato
				local st = { pos = P - d * 14 - side * 4, spin = 0, spd = 0, tip = 0, follow = false }
				S.loop(function(dt, t)
					if not tub.Parent then
						return false
					end
					if st.follow and e.alive then
						st.pos = S.ground(G.pos(e))
					end
					st.spin = st.spin + st.spd * dt
					local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0) * CFrame.new(0, 0, -3 * st.tip) * CFrame.Angles(-st.tip * 1.7, 0, 0)
					tub.CFrame = cf * CFrame.new(0, 1.5, 0) * V
					hoop1.CFrame = cf * CFrame.new(0, 0.6, 0) * V
					hoop2.CFrame = cf * CFrame.new(0, 2.4, 0) * V
					water.CFrame = cf * CFrame.new(0, 2.7, 0) * V
					handle.CFrame = cf * CFrame.new(3.2, 2.6, 0)
					return true
				end, L)
				S.say(P + UP * 7, "ARRIVA LA TINOZZA!", cW, 0.7)
				S.warn(P, 3.4, 0.8, cA)
				-- scivola fino al nemico e lo raccoglie
				local from = st.pos
				S.anim(0.8, function(a)
					st.pos = from:Lerp(P, S.ease.inOut(a))
					st.spin = a * 4
				end, function()
					st.follow = true
					S.show("label", P + UP * 6, { tx = "PLUF! A MOLLO!", c = cA, size = 1 })
					S.show("props", P + UP * 3, { c = cA, n = 5, mode = "ball" })
					local n, list = S.hit(u, P, 3.4, 5 * k, { knock = 0, stun = 1.7, fx = item.fx, bag = rec })
					if n == 0 then
						st.follow = false
					end
				end)
				-- la giostra del bucato
				S.seq({
					{ 0.9, function()
						S.anim(0.4, function(a)
							st.spd = 14 * a
						end)
						S.say(P + UP * 8, "GIRA... GIRA...", cW, 0.9)
					end },
					{ 1.4, function()
						if S.alive(rec) and u.alive then
							S.show("smoke", st.pos + UP * 2, { c = cA, n = 4 })
							S.hit(u, st.pos, 3, 2 * k, { knock = 0, fx = item.fx, bag = rec })
						end
					end },
					{ 1.9, function()
						if S.alive(rec) and u.alive then
							S.show("smoke", st.pos + UP * 2, { c = cA, n = 4 })
							S.hit(u, st.pos, 3, 2 * k, { knock = 0, fx = item.fx, bag = rec })
							S.warn(st.pos, 3.4, 0.6, cA)
						end
					end },
					{ 2.5, function()
						st.follow = false
						st.spd = 0
						local Q = st.pos
						S.anim(0.25, function(a)
							st.tip = S.ease.out(a)
						end, function()
							pool.Transparency = 0.3
							pool.CFrame = CFrame.new(Q + UP * 0.1) * V
							S.anim(0.3, function(a)
								pool.Size = Vector3.new(0.15, 9 * a + 0.2, 9 * a + 0.2)
							end)
							water.Transparency = 1
							S.show("label", Q + UP * 6, { tx = "SPLASH!", c = cA, size = 1.4 })
							S.shake(Q, 0.25)
							if S.alive(rec) and u.alive then
								S.hit(u, Q, 3.6, 7 * k, { knock = 30, up = 12, slow = 1.5, fx = item.fx, bag = rec })
							end
						end)
					end },
					{ 3.3, function()
						for _, p in ipairs({ tub, hoop1, hoop2, water, handle, pool }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "tinozza")
		end,
	}
end
