-- ACQUA FRIZZANTE (stella R, bomb): la bottiglia agitata che fa POP e scaraventa tutti resta. In piu' una
-- BOTTIGLIA gigante fa la sfida del lancio: vola sopra il nemico facendo le capriole, "FLIP! FLIP!", e
-- atterra dritta in piedi proprio su di lui (il cerchio e' l'avviso): "IN PIEDI!". Ma tutti quei giri l'hanno
-- agitata: "BLUB... BLUB...", il tappo salta, "STAPP!", e le bollicine giganti escono dal collo, prendono
-- chi c'e' vicino e lo portano su in alto, chiuso in una bolla, finche' "PLOP!" scoppia e lui ricade.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local BLUE = Color3.fromRGB(70, 150, 255)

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
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cG = item.colors[1] or GLASS
				local cB = item.colors[2] or BLUE
				local c = G.fxColor(item.fx, cB)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = G.pos(u) + UP * 3
				local L = 3.9
				local body = S.part({ shape = "Cylinder", size = Vector3.new(5, 2.8, 2.8), color = cG, mat = "Glass", transp = 0.35, life = L })
				local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.3, 1.3), color = cG, mat = "Glass", transp = 0.35, life = L })
				local label = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.9, 2.9), color = cB, life = L })
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.4, 1.4), color = cB, life = L })
				-- at = centro della bottiglia, flip = angolo della capriola, shake = tremolio
				local st = { at = O, flip = 0, shake = 0, capOn = true }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local jig = Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * st.shake
					local cf = CFrame.new(st.at + jig) * CFrame.Angles(st.flip, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
					body.CFrame = cf
					label.CFrame = cf * CFrame.new(-0.4, 0, 0)
					neck.CFrame = cf * CFrame.new(3.2, 0, 0)
					if st.capOn then
						cap.CFrame = cf * CFrame.new(4.2, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3.6, 1.0, c)
				S.anim(0.95, function(a)
					st.at = O:Lerp(P + UP * 2.5, a) + UP * 12 * math.sin(a * math.pi)
					st.flip = a * math.pi * 4
				end)
				S.seq({
					{ 0.3, function()
						S.show("label", st.at + UP * 4, { tx = "FLIP!", c = cB, size = 0.9 })
					end },
					{ 0.62, function()
						S.show("label", st.at + UP * 4, { tx = "FLIP!", c = cB, size = 1 })
					end },
					{ 0.95, function()
						st.flip = 0
						S.shake(P, 0.8)
						S.say(P + UP * 8, "IN PIEDI!", cB, 0.8)
						S.fx("thud", { pos = P, r = 4 })
						if u.alive and S.alive(rec) then
							S.hit(u, P, 3.6, 8 * k, { knock = 12, stun = 0.5, fx = item.fx, bag = rec })
						end
						S.warn(P, 6.5, 0.85, c)
						S.say(P + UP * 6, "BLUB... BLUB...", cG, 0.7)
						S.anim(0.8, function(a)
							st.shake = 0.3 * a
						end)
					end },
					{ 1.8, function()
						st.shake = 0
						st.capOn = false
						S.show("label", P + UP * 9, { tx = "STAPP!", c = cB, size = 1.3 })
						S.fly(cap, cap.Position, P + UP * 22 + Vector3.new(2, 0, 1), 0.6, 2, function()
							S.fade(cap, 0.2)
						end, 3)
						S.show("ring", P + UP * 5, { c = cG, n = 3, r = 6 })
						if not (u.alive and S.alive(rec)) then
							return
						end
						local _, list = S.hit(u, P, 6.5, 5 * k, { knock = 3, up = 32, fx = item.fx, bag = rec })
						for j = 1, math.min(#list, 3) do
							local t = list[j].u
							S.status(t, "lift", 1.1, 1, u)
							local b = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6), color = cG, mat = "Glass", transp = 0.6, life = 1.3 })
							S.loop(function()
								if not (b.Parent and t.alive) then
									return false
								end
								b.CFrame = CFrame.new(G.pos(t))
								return true
							end, 1.15)
							G.after(1.15, function()
								S.show("label", b.Position + UP * 4, { tx = "PLOP!", c = cG, size = 1 })
								S.fx("pop", { c = cG, pos = b.Position, r = 3 })
								S.remove(b)
							end, "acqua_frizzante bolla")
						end
					end },
					{ 3.2, function()
						for _, p in ipairs({ body, neck, label }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "acqua_frizzante")
		end,
	}
end
