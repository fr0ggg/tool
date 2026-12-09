-- LAMPADA DA CAMPEGGIO (stella P, build): la lanterna piantata a terra che rallenta chi si avvicina resta.
-- In piu' accanto al nemico spunta una seconda lanterna con la pompetta sul fianco: "PIU' LUCE!". La
-- pompetta va su e giu', "PUMP! PUMP! PUMP!", e il vetro si gonfia come un palloncino, sempre piu' tondo e
-- luminoso (il cerchio che si allarga e' l'avviso). Al massimo "TROPPA LUCE!": un lampo bianco abbaglia
-- e spinge via chi e' vicino. Poi "CLIC": la lanterna si sgonfia e augura "BUONANOTTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 240, 170)
	local METAL = Color3.fromRGB(70, 75, 80)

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
			local k = S.mul(item)
			local cG = item.colors[1] or Color3.fromRGB(60, 140, 70)
			local cL = item.colors[2] or LIGHT
			local c = G.fxColor(item.fx, cL)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = S.ground(P - side * 3.5)
				local L = 3.9
				local foot = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.4, 2.4), color = cG, life = L })
				local globe = S.part({ shape = "Ball", size = Vector3.new(1.6, 2, 1.6), color = cL, neon = true, transp = 0.2, life = L })
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2, 2), color = cG, life = L })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = METAL, mat = "Metal", life = L })
				local rod = S.part({ size = Vector3.new(0.2, 0.2, 1.4), color = METAL, mat = "Metal", life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(220, 60, 50), life = L })
				local st = { g = 1, pump = 0, y = -3 }
				S.loop(function(dt, t)
					if not foot.Parent then
						return false
					end
					local g = st.g
					local base = B + UP * st.y
					local f = S.face(base, -side)
					foot.CFrame = f * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
					globe.Size = Vector3.new(1.6 * g, 2 * g, 1.6 * g)
					globe.CFrame = f * CFrame.new(0, 0.8 + g, 0)
					cap.CFrame = f * CFrame.new(0, 1.1 + 2 * g, 0) * CFrame.Angles(0, 0, math.pi / 2)
					ring.CFrame = f * CFrame.new(0, 1.7 + 2 * g + math.sin(t * 3) * 0.05, 0) * CFrame.Angles(0, 0, math.pi / 2)
					rod.CFrame = f * CFrame.new(0, 0.5, 1.2 + st.pump)
					knob.CFrame = f * CFrame.new(0, 0.5, 1.9 + st.pump)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -3 + 3 * S.ease.back(a)
				end)
				S.say(B + UP * 4, "PIU' LUCE!", cL, 0.6)
				-- tre pompate: il vetro si gonfia, l'ultima e' il lampo
				for i = 1, 3 do
					local t0 = 0.3 + (i - 1) * 0.55
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.4, function(a)
							st.pump = math.sin(a * math.pi) * 0.9
						end)
						local g0 = st.g
						S.anim(0.4, function(a)
							st.g = g0 + 0.55 * S.ease.out(a)
						end)
						S.show("label", B + UP * (3 + i), { tx = "PUMP!", c = cG, size = 0.7 + i * 0.1 })
						S.warn(P, 2.5 + i * 1.2, (i == 3) and 1 or 0.55, c)
					end, "lampada pompa")
				end
				S.seq({
					{ 0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("ring", B + UP * 2, { c = cL, r = 4, n = 1 })
						S.hit(u, P, 3.7, 3 * k, { knock = 6, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", B + UP * 7, { tx = "TROPPA LUCE!", c = cL, size = 1.3 })
						S.show("flash", P, { c = Color3.new(1, 1, 1), r = 14 })
						S.show("spot", B, { c = cL })
						local _, list = S.hit(u, P, 6.1, 10 * k, { knock = 24, slow = 1.5, fx = item.fx, bag = rec })
						for n = 1, #list do
							S.status(list[n].u, "stun", 0.6)
						end
					end },
					{ 2.7, function()
						S.say(B + UP * 4, "CLIC", METAL, 0.4)
						globe.Transparency = 0.6
						local g0 = st.g
						S.anim(0.4, function(a)
							st.g = g0 + (1 - g0) * S.ease.bounce(a)
						end)
					end },
					{ 3.1, function()
						S.say(B + UP * 4, "BUONANOTTE!", cL, 0.6)
						S.show("glyphs", B + UP * 3, { tx = "Zz", c = cL, mode = "rise", n = 4 })
					end },
					{ 3.5, function()
						for _, p in ipairs({ foot, globe, cap, ring, rod, knob }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "lampada_campeggio")
		end,
	}
end
