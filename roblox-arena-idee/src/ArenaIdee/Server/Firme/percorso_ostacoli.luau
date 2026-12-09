-- PERCORSO A OSTACOLI (stella M, trap): i quattro ostacoli sparsi che fanno inciampare restano. In piu'
-- tra te e il nemico spuntano in fila tre OSTACOLI da atletica a strisce e sopra di lui un cronometro
-- gigante: "PRONTI... VIA!". Ma stavolta sono gli ostacoli a fare la gara: saltellano uno dietro l'altro
-- verso di lui, "HOP! HOP!", e gli atterrano addosso uno alla volta (il cerchio sotto di lui e' l'avviso).
-- All'ultimo il cronometro si ferma: "RECORD!", e scoppiano i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 50)
	local CLOCK = Color3.fromRGB(240, 240, 235)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(255, 140, 30)
			local cB = item.colors[2] or Color3.new(1, 1, 1)
			local c = G.fxColor(item.fx, cA)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				local L = 3.9
				local all = {}
				-- tre ostacoli: due gambe e la sbarra a strisce
				local hs = {}
				for i = 1, 3 do
					local h = { pos = S.ground(P - d * (5 + i * 3)), legs = {} }
					for s = 1, 2 do
						h.legs[s] = S.part({ size = Vector3.new(0.3, 2.4, 0.3), color = cB, mat = "Metal", life = L })
						all[#all + 1] = h.legs[s]
					end
					h.bar = S.part({ size = Vector3.new(4, 0.5, 0.25), color = cB, life = L })
					h.mid = S.part({ size = Vector3.new(1.4, 0.52, 0.27), color = (i == 3) and RED or cA, life = L })
					all[#all + 1] = h.bar
					all[#all + 1] = h.mid
					h.grow = 0
					hs[i] = h
				end
				local face = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4, 4), color = CLOCK, life = L, cf = CFrame.lookAt(P + UP * 9, P + UP * 9 - d) * CFrame.Angles(0, math.pi / 2, 0) })
				local hand = S.part({ size = Vector3.new(0.25, 1.7, 0.2), color = RED, neon = true, life = L })
				local knob = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.9, 0.9), color = cA, life = L, cf = CFrame.new(P + UP * 11.3) * CFrame.Angles(0, 0, math.pi / 2) })
				all[#all + 1] = face
				all[#all + 1] = hand
				all[#all + 1] = knob
				local st = { run = false, ang = 0 }
				S.loop(function(dt, t)
					if not (S.alive(rec) and face.Parent) then
						return false
					end
					for i = 1, 3 do
						local h = hs[i]
						local cf = S.face(h.pos + UP * (2.4 * (h.grow - 1)), d)
						h.legs[1].CFrame = cf * CFrame.new(-1.8, 1.2, 0)
						h.legs[2].CFrame = cf * CFrame.new(1.8, 1.2, 0)
						h.bar.CFrame = cf * CFrame.new(0, 2.4, 0)
						h.mid.CFrame = cf * CFrame.new(0, 2.4, 0)
					end
					if st.run then
						st.ang = st.ang + dt * 6
					end
					hand.CFrame = CFrame.lookAt(P + UP * 9, P + UP * 9 - d) * CFrame.Angles(0, 0, -st.ang) * CFrame.new(0, 0.75, -0.3)
					return true
				end, L)
				for i = 1, 3 do
					local h = hs[i]
					G.after(0.05 * i, function()
						S.anim(0.25, function(a)
							h.grow = S.ease.back(a)
						end)
					end, "ostacolo spunta")
				end
				S.say(P + UP * 12.5, "PRONTI...", CLOCK, 0.6)
				S.warn(P, 3.8, 1.75, c)
				G.after(0.6, function()
					st.run = true
					S.show("label", P + UP * 13, { tx = "VIA!", c = RED, size = 1.2 })
				end, "ostacoli via")
				-- ogni ostacolo: due saltelli, l'ultimo finisce sul nemico
				for i = 1, 3 do
					local h = hs[i]
					local t0 = 0.6 + (i - 1) * 0.45
					local mid = S.ground(P - d * (1.5 + i * 1.5))
					local land = P
					G.after(t0, function()
						if not S.alive(rec) then
							return
						end
						local a0 = h.pos
						S.say(h.bar, "HOP!", cA, 0.4)
						S.anim(0.3, function(a)
							h.pos = a0:Lerp(mid, a) + UP * 3 * math.sin(a * math.pi)
						end, function()
							S.anim(0.35, function(a)
								h.pos = mid:Lerp(land, a) + UP * 4 * math.sin(a * math.pi)
							end)
						end)
					end, "ostacolo salta")
					if i == 3 then
						G.after(t0 + 0.05, function()
							if S.alive(rec) then
								S.warn(P, 4.2, 0.6, RED)
							end
						end, "ostacoli avviso")
					end
					G.after(t0 + 0.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("thud", { pos = P, r = 3 })
						if i < 3 then
							S.show("label", P + UP * (4 + i), { tx = "TONK!", c = cB, size = 0.8 })
							S.hit(u, P, 3.8, 4 * k, { knock = 4, slow = 1.2, fx = item.fx, bag = rec })
						else
							st.run = false
							S.show("label", P + UP * 7, { tx = "RECORD!", c = RED, size = 1.5 })
							S.show("confetti", P + UP * 4, { c = cA, c2 = cB, n = 18 })
							S.shake(P, 0.8)
							S.hit(u, P, 4.2, 7 * k, { knock = 16, up = 14, stun = 0.5, fx = item.fx, bag = rec })
						end
					end, "ostacolo colpo")
				end
				G.after(3.3, function()
					for i = 1, #all do
						if all[i].Parent then
							S.fade(all[i], 0.4)
						end
					end
				end, "ostacoli via")
			end, "percorso_ostacoli")
		end,
	}
end
