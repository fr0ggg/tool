-- FILO A PIOMBO (stella T, strike): il piombino che cade perfettamente in verticale resta. In piu' sopra il
-- nemico compare un ROCCHETTO in cielo con un PIOMBINO gigante: "QUANTO E' PROFONDO?". Cade dritto su di lui
-- (il cerchio avvisa), "TUNF!", e continua a scendere sottoterra: il filo si srotola e il rocchetto conta
-- "10 METRI...", "100 METRI...", "1000 METRI!". Da laggiu' arriva un "TOC! IL FONDO!"... allora "RIAVVOLGO!":
-- il rocchetto gira a tutta e il piombino schizza fuori dal buco proprio sotto i suoi piedi, lanciandolo su.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 165, 70)
	local LINE = Color3.fromRGB(240, 235, 215)
	local REEL = Color3.fromRGB(150, 100, 60)
	local H = 16

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BRASS
				local cL = item.colors[2] or LINE
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
				local e = S.enemy(u, 55)
				local P = S.ground(e and e.alive and G.pos(e) or spot)
				local L = 3.5
				local top = P + UP * H
				local reel = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.6, 2.6), color = REEL, mat = "Wood", life = L, cf = CFrame.new(top) })
				local bob = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cB, mat = "Metal", life = L })
				local tip = S.part({ shape = "Wedge", size = Vector3.new(1, 1.2, 1), color = cB, mat = "Metal", life = L })
				local rope = S.part({ size = Vector3.new(0.14, 0.14, 1), color = cL, mat = "Fabric", life = L })
				-- len = filo srotolato (oltre H il piombino e' sottoterra); spin = giri del rocchetto
				local st = { len = 3, spin = 0 }
				S.loop(function(dt, t)
					if not bob.Parent then
						return false
					end
					reel.CFrame = CFrame.new(top) * CFrame.Angles(st.spin, 0, 0)
					local p = top - UP * (st.len + 1.3)
					local under = st.len > H - 1
					bob.CFrame = CFrame.new(p)
					tip.CFrame = CFrame.new(p - UP * 1.2) * CFrame.Angles(math.pi, 0, 0)
					bob.Transparency = under and 1 or 0
					tip.Transparency = under and 1 or 0
					local vis = math.min(st.len, H - 0.2)
					rope.Size = Vector3.new(0.14, 0.14, math.max(0.2, vis))
					rope.CFrame = CFrame.new(top - UP * (vis / 2)) * CFrame.Angles(math.pi / 2, 0, 0)
					return S.alive(rec)
				end, L)
				S.say(top + UP * 2, "QUANTO E' PROFONDO?", cB, 0.8)
				S.warn(P, 3, 0.65, c)
				S.seq({
					{ 0.65, function()
						-- giu' a picco sul nemico
						S.anim(0.15, function(a)
							st.len = 3 + (H - 3.3) * a * a
							st.spin = st.spin - 0.6
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "TUNF!", c = cB, size = 1 })
							S.fx("pit", { pos = P, r = 2 })
							S.hit(u, P, 3, 5 * k, { knock = 2, stun = 1.1, fx = item.fx, bag = rec })
							S.anim(0.75, function(a)
								st.len = (H - 3.3) + 9 * a
								st.spin = st.spin - 0.5
							end)
						end)
					end },
					{ 1.0, function()
						S.show("label", top + UP * 3, { tx = "10 METRI...", c = cL, size = 0.8 })
						S.warn(P, 3.5, 1.15, c)
					end },
					{ 1.3, function()
						S.show("label", top + UP * 3.5, { tx = "100 METRI...", c = cL, size = 0.95 })
						S.shake(P, 0.2)
					end },
					{ 1.6, function()
						S.show("label", top + UP * 4, { tx = "1000 METRI!", c = cL, size = 1.1 })
						S.shake(P, 0.3)
					end },
					{ 1.85, function()
						S.say(P + UP * 2, "TOC! IL FONDO!", cB, 0.5)
					end },
					{ 2.05, function()
						S.say(reel, "RIAVVOLGO!", cB, 0.5)
						local from = st.len
						S.anim(0.25, function(a)
							st.len = from - (from - 5) * a
							st.spin = st.spin + 1.4
						end)
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- il piombino esce dal buco sotto i suoi piedi
						S.show("label", P + UP * 6, { tx = "SU!", c = c, size = 1.4 })
						S.fx("uproot", { pos = P, r = 3 })
						S.shake(P, 0.6)
						S.hit(u, P, 3.5, 11 * k, { knock = 6, up = 30, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.fade(bob, 0.3)
						S.fade(tip, 0.3)
						S.fade(rope, 0.3)
						S.fade(reel, 0.3)
					end },
				})
			end, "filo a piombo")
		end,
	}
end
