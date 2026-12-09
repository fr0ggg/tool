-- COLLA PER PARATI (stella Q, trap): il lago di colla bianca resta. In piu' accanto al nemico atterra il
-- SECCHIO della colla con il suo bastone che gira da solo: "MESCOLA... MESCOLA...". Ma la pasta fa i grumi:
-- "GRUMI!", tre palle bianche che saltano fuori e gli piovono addosso, "PLOF! PLOF! PLOF!" (il cerchio e'
-- l'avviso). Poi il secchio fa un salto, si gira a testa in giu' e gli cade in testa come un cappello:
-- "CLONK!", tutto appiccicoso. Quando si stacca resta un filo di colla lunghissimo: "SPLOCK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAIL = Color3.fromRGB(160, 165, 175)
	local PASTE = Color3.fromRGB(250, 250, 240)
	local STICK = Color3.fromRGB(190, 150, 100)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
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
				local k = S.mul(item)
				local cW = item.colors[1] or PASTE
				local cP = item.colors[2] or PAIL
				local c = G.fxColor(item.fx, cW)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B0 = S.ground(P - d * 3 + side * 4)
				local L = 4
				local pail = S.part({ shape = "Cylinder", size = Vector3.new(3, 3.4, 3.4), color = cP, mat = "Metal", life = L })
				local top = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.1, 3.1), color = cW, life = L })
				local handle = S.part({ size = Vector3.new(3.8, 0.2, 0.2), color = Color3.fromRGB(90, 90, 95), mat = "Metal", life = L })
				local stick = S.part({ size = Vector3.new(0.35, 4, 0.35), color = STICK, mat = "Wood", life = L })
				local thread = S.part({ size = Vector3.new(0.3, 1, 0.3), color = cW, transp = 1, life = L })
				local lumps = {}
				for i = 1, 3 do
					lumps[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = cW, transp = 1, life = L })
				end
				-- st.pos: fondo del secchio; st.flip: 0 dritto, 1 a testa in giu'; st.stir: il bastone gira
				local st = { pos = B0 + UP * 14, flip = 0, stir = 0, spin = 0 }
				S.loop(function(dt, t)
					if not pail.Parent then
						return false
					end
					st.spin = st.spin + st.stir * dt
					local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, st.flip * math.pi)
					pail.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					top.CFrame = cf * CFrame.new(0, 1.35, 0) * CFrame.Angles(0, 0, math.pi / 2)
					handle.CFrame = cf * CFrame.new(0, 1.9, 0)
					stick.CFrame = cf * CFrame.new(math.cos(st.spin) * 0.8, 2.6, math.sin(st.spin) * 0.8) * CFrame.Angles(math.sin(st.spin) * 0.3, 0, -math.cos(st.spin) * 0.3)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.pos = B0 + UP * (14 * (1 - a))
				end, function()
					S.fx("thud", { pos = B0, r = 2 })
					S.show("label", B0 + UP * 5, { tx = "TUNK!", c = cP, size = 0.8 })
				end)
				S.seq({
					{ 0.35, function()
						st.stir = 9
						S.say(B0 + UP * 6, "MESCOLA... MESCOLA...", cW, 0.6)
					end },
					{ 0.75, function()
						S.say(B0 + UP * 6, "GRUMI!", c, 0.5)
						S.warn(P, 3.3, 1.4, c)
					end },
				})
				for i = 1, 3 do
					local lp = lumps[i]
					S.seq({
						{ 0.75 + i * 0.12, function()
							lp.Transparency = 0
							lp.Size = Vector3.new(1.3, 1.3, 1.3)
							lp.CFrame = CFrame.new(B0 + UP * 3.4 + side * ((i - 2) * 0.7))
						end },
						{ 1.3 + i * 0.2, function()
							local from = lp.Position
							local to = P + UP * 1 + side * ((i - 2) * 0.8)
							S.fly(lp, from, to, 0.3, 4)
						end },
						{ 1.6 + i * 0.2, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (5 + i * 0.4), { tx = "PLOF!", c = cW, size = 0.7 })
							S.hit(u, P, 3.3, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
							lp.Size = Vector3.new(2.2, 0.4, 2.2)
							S.fade(lp, 0.6)
						end },
					})
				end
				S.seq({
					{ 2.0, function()
						st.stir = 0
						S.say(B0 + UP * 6, "HOP!", cP, 0.4)
						S.warn(P, 3, 0.75, c)
						local from = st.pos
						local to = P + UP * 6.2
						S.anim(0.6, function(a)
							st.pos = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
							st.flip = S.ease.inOut(a)
						end)
					end },
					{ 2.6, function()
						S.anim(0.15, function(a)
							st.pos = P + UP * (6.2 - 2.7 * a)
						end)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "CLONK!", c = cP, size = 1.3 })
						S.fx("thud", { pos = P, r = 3 })
						local n, list = S.hit(u, P, 3, 6 * k, { knock = 2, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "glue", 1.2)
						end
						S.say(P + UP * 8, "APPICCICATO!", cW, 0.6)
					end },
					{ 3.25, function()
						thread.Transparency = 0
						S.anim(0.4, function(a)
							st.pos = P + UP * (3.5 + 6 * a)
							local h = 6 * a + 0.3
							thread.Size = Vector3.new(0.3, h, 0.3)
							thread.CFrame = CFrame.new(P + UP * (3 + h / 2))
						end)
						S.show("label", P + UP * 9, { tx = "SPLOCK!", c = cW, size = 1 })
					end },
					{ 3.65, function()
						for _, p in ipairs({ pail, top, handle, stick, thread }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "colla_parati")
		end,
	}
end
