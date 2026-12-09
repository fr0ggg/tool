-- BANDIERA LUNARE (stella R, build): pianti la bandiera che fa tuo quel pezzo d'arena e ti cura, come
-- sempre. In piu' accanto al nemico si pianta una seconda bandiera, con lo stemma della squadra: un
-- pianetino giallo col suo anello. Il cartello dice "VENTO: ZERO" (sulla Luna non tira mai vento)...
-- eppure la stoffa comincia a sventolare, sempre di piu' (il cerchio e' l'avviso): "FLAP!". Poi
-- "C'E' VENTO SULLA LUNA?!": uno sventolone gigante schiocca sul nemico, "FLAPPP!", e lo spazza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(240, 240, 245)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local GREY = Color3.fromRGB(170, 175, 185)
	local N = 6
	local W = 7
	local TOP = 9.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[1] or CLOTH
			local cB = item.colors[3] or Color3.fromRGB(70, 110, 220)
			local c = G.fxColor(item.fx, cB)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = d:Cross(UP)
				local Q = P + side * 4
				local L = 3.8
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(TOP + 0.5, 0.35, 0.35), color = GREY, mat = "Metal", life = L })
				local bar = S.part({ shape = "Cylinder", size = Vector3.new(W, 0.25, 0.25), color = GREY, mat = "Metal", life = L })
				local strips = {}
				for i = 1, N do
					strips[i] = S.part({ size = Vector3.new(W / N + 0.05, 4, 0.2), color = (i % 2 == 0) and cC or cB, mat = "Fabric", life = L })
				end
				local planet = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = GOLD, neon = true, life = L })
				local ringP = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3, 3), color = GOLD, life = L })
				local sign = S.part({ size = Vector3.new(2.6, 1.4, 0.2), cf = S.face(Q - d * 1.5 + UP * 2, -d), color = Color3.fromRGB(60, 60, 70), life = L })
				-- drop = discesa dal cielo, amp/f = sventolio, len = lunghezza della stoffa, wob = l'asta vibra
				local st = { drop = 25, amp = 0, f = 4, len = 4, wob = 0 }
				S.loop(function(dt, t)
					if not pole.Parent then
						return false
					end
					local q = Q + UP * st.drop + side * st.wob * math.sin(t * 40)
					pole.CFrame = CFrame.new(q + UP * (TOP + 0.5) / 2) * CFrame.Angles(0, 0, math.pi / 2)
					local qt = q + UP * TOP
					bar.CFrame = CFrame.fromMatrix(qt - side * W / 2, side, UP)
					for i = 1, N do
						local Ti = qt - side * ((i - 0.5) / N * W)
						local phi = st.amp * math.sin(t * st.f - i * 0.9) * (0.3 + i / N)
						local dv = -UP * math.cos(phi) + d * math.sin(phi)
						local ctr = Ti + dv * st.len / 2
						strips[i].Size = Vector3.new(W / N + 0.05, st.len, 0.2)
						strips[i].CFrame = CFrame.fromMatrix(ctr, side, -dv)
						if i == 4 then
							local pc = Ti + side * (W / N / 2) + dv * math.min(2, st.len * 0.45)
							planet.CFrame = CFrame.new(pc)
							ringP.CFrame = CFrame.fromMatrix(pc, -dv, side) * CFrame.Angles(0.5, 0, 0)
						end
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.drop = 25 * (1 - a * a)
				end, function()
					S.show("label", Q + UP * 4, { tx = "TOC!", c = GREY, size = 1 })
					S.fx("thud", { pos = Q, r = 3 })
				end)
				S.seq({
					{ 0.45, function()
						S.say(sign, "VENTO: ZERO", Color3.fromRGB(120, 230, 255), 0.7)
					end },
					{ 0.85, function()
						S.say(sign, "...ZERO?", Color3.fromRGB(120, 230, 255), 0.6)
						S.anim(0.8, function(a)
							st.amp = 0.6 * a
							st.len = 4 + 2.5 * a
						end)
						S.warn(P, 4.5, 0.85, c)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "FLAP!", c = cC, size = 1.1 })
						S.hit(u, P, 4.5, 5 * k, { knock = 14, fx = item.fx, bag = rec })
					end },
					{ 1.85, function()
						S.say(Q + UP * (TOP + 2), "C'E' VENTO SULLA LUNA?!", cB, 0.9)
						S.anim(0.8, function(a)
							st.amp = 0.6 + 0.6 * a
							st.f = 4 + 6 * a
							st.len = 6.5 + 2.5 * a
						end)
						S.warn(P, 5.5, 0.9, c)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "FLAPPP!", c = cB, size = 1.5 })
						S.show("smoke", P + UP, { c = Color3.fromRGB(190, 190, 185), n = 8, r = 5 })
						S.shake(P, 0.5)
						S.hit(u, P, 5.5, 9 * k, { knock = 40, up = 12, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						S.say(pole, "TOIIING", GREY, 0.6)
						st.wob = 0.25
						S.anim(0.5, function(a)
							st.amp = 1.2 * (1 - a)
							st.len = 9 - 5 * a
							st.wob = 0.25 * (1 - a)
						end)
					end },
					{ 3.4, function()
						S.fade(pole, 0.3)
						S.fade(bar, 0.3)
						S.fade(planet, 0.3)
						S.fade(ringP, 0.3)
						S.fade(sign, 0.3)
						for i = 1, N do
							S.fade(strips[i], 0.3)
						end
					end },
				})
			end, "bandiera lunare")
		end,
	}
end
