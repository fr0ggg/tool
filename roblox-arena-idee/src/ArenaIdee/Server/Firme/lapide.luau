-- LAPIDE (stella H, strike): una lapide cade dal cielo dietro al nemico (cerchio d'avviso) e si pianta a terra:
-- "TUMP!". Sopra compare l'epitaffio buffo "QUI GIACE... LA TUA DIFESA" e spuntano tre fiorellini. Poi da
-- SOTTO TERRA, proprio sotto i piedi del nemico, qualcuno bussa: "TOC!... TOC!... TOC!" e il terreno sobbalza.
-- Sopra di lui spunta la domanda "CHI E'?"... e un fantasmino schizza fuori da terra attraverso di lui,
-- "BUU!", lo lancia in aria, fa una giravolta e si rintana nella sua lapide, che sprofonda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(110, 110, 120)
	local MOSS = Color3.fromRGB(90, 122, 58)
	local GHOST = Color3.fromRGB(240, 245, 255)
	local FLOWERS = { Color3.fromRGB(255, 90, 120), Color3.fromRGB(255, 220, 70), Color3.fromRGB(150, 120, 255) }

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
			local k = S.mul(item)
			local stone = item.colors[2] or STONE
			local moss = item.colors[3] or MOSS
			local c = G.fxColor(item.fx, moss)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local H, W = 5 * sz, 3.2 * sz
			local slab = S.part({ size = Vector3.new(W, H - W / 2, 0.8), color = stone, mat = "Slate", life = 4.4 })
			local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.8, W, W), color = stone, mat = "Slate", life = 4.4 })
			local cross = S.part({ size = Vector3.new(0.3, 1.4, 0.2), color = moss, life = 4.4 })
			local bar = S.part({ size = Vector3.new(1, 0.3, 0.2), color = moss, life = 4.4 })
			local all = { slab, cap, cross, bar }
			local st = { L = S.ground(G.pos(u) + dir * 18), d = dir, y = 30 }
			local function put()
				local F = CFrame.lookAt(st.L, st.L - st.d) * CFrame.new(0, st.y, 0)
				local sh = H - W / 2
				slab.CFrame = F * CFrame.new(0, sh / 2, 0)
				cap.CFrame = F * CFrame.new(0, sh, 0) * CFrame.Angles(0, math.pi / 2, 0)
				cross.CFrame = F * CFrame.new(0, sh - 0.4, -0.45)
				bar.CFrame = F * CFrame.new(0, sh - 0.2, -0.5)
			end
			put()
			local P
			S.seq({
				-- cade dal cielo dietro al nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local E = S.enemy(u, 55)
					P = S.ground(E and G.pos(E) or (G.pos(u) + dir * 16))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.d = d
					st.L = S.ground(P + d * 3.5)
					S.warn(st.L, 3, 0.7, c)
					S.anim(0.7, function(a)
						st.y = 30 * (1 - a * a)
						put()
					end, function()
						if not u.alive then
							return
						end
						S.fx("thud", { pos = st.L, r = 3 })
						S.show("label", st.L + UP * (H + 2), { tx = "TUMP!", c = stone, size = 0.9 })
						S.hit(u, st.L, 3, 4 * k, { knock = 15, fx = item.fx, bag = rec })
					end)
				end },
				-- epitaffio e fiorellini
				{ 1.0, function()
					if not (S.alive(rec) and slab.Parent) then
						return
					end
					S.say(slab, "QUI GIACE... LA TUA DIFESA", Color3.fromRGB(230, 230, 240), 1.2)
					for i = 1, 3 do
						local q = st.L - st.d * 1 + Vector3.new(-st.d.Z, 0, st.d.X) * (i - 2) * 1 + UP * 0.3
						local f = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = FLOWERS[i], cf = CFrame.new(q), neon = true, life = 3.2 })
						all[#all + 1] = f
					end
				end },
				-- bussano da sotto terra, proprio sotto il nemico
				{ 1.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local E = S.enemy(u, 55)
					if E then
						P = S.ground(G.pos(E))
					end
					S.warn(P, 3.5, 1.4, GHOST)
					for n = 0, 2 do
						G.after(n * 0.38, function()
							if S.alive(rec) then
								S.show("label", P + UP * (1.5 + n * 0.6), { tx = "TOC!", c = stone, size = 0.6 + n * 0.15 })
								S.fx("thud", { pos = P, r = 1.5 + n * 0.5 })
								S.shake(P, 0.3 + n * 0.15)
							end
						end, "lapide toc")
					end
				end },
				{ 2.2, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local list = S.targets(u.team, P, 3.5)
					if #list > 0 then
						for i = 1, #list do
							S.show("bubble", list[i].u, { tx = "CHI E'?", c = GHOST })
						end
					else
						S.say(P + UP * 5, "CHI E'?", GHOST, 0.6)
					end
				end },
				{ 2.75, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local gh = S.part({ shape = "Ball", size = Vector3.new(1.8, 2.3, 1.8), color = GHOST, transp = 0.3, cf = CFrame.new(P - UP), life = 1.6 })
					local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = Color3.fromRGB(30, 30, 40), life = 1.6 })
					local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = Color3.fromRGB(30, 30, 40), life = 1.6 })
					S.say(gh, "BUU!", Color3.fromRGB(200, 220, 255), 0.8)
					S.show("label", P + UP * 6, { tx = "BUU!", c = GHOST, size = 1.4 })
					S.show("smoke", P, { c = moss, n = 3 })
					S.hit(u, P, 3.5, 9 * k, { knock = 6, up = 16, stun = 0.8, fx = item.fx, bag = rec })
					local home = st.L + UP * 2
					S.anim(1.1, function(a)
						local up = P - UP + UP * 9 * math.sin(math.min(a * 1.6, 1) * math.pi * 0.5)
						local p = up:Lerp(home, math.max(0, a - 0.45) / 0.55)
						local sp = a * math.pi * 4
						p = p + Vector3.new(math.cos(sp), 0, math.sin(sp)) * 1.2 * (1 - a)
						if gh.Parent then
							gh.CFrame = CFrame.new(p)
							eyeL.CFrame = CFrame.new(p) * CFrame.new(-0.35, 0.3, -0.8)
							eyeR.CFrame = CFrame.new(p) * CFrame.new(0.35, 0.3, -0.8)
						end
					end, function()
						S.remove(gh)
						S.remove(eyeL)
						S.remove(eyeR)
					end)
				end },
				{ 3.85, function()
					S.anim(0.4, function(a)
						st.y = -H * a
						put()
					end)
					for i = 5, #all do
						if all[i].Parent then
							S.fade(all[i], 0.3)
						end
					end
				end },
			})
		end,
	}
end
