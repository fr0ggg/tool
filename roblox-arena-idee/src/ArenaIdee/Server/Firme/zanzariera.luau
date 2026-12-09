-- ZANZARIERA (stella K, trap): la retina stesa a terra che impiglia resta. In piu' sopra il nemico scende
-- dal cielo una zanzariera a cupola appesa al suo filo (cerchio d'avviso): "PRESO!", lui resta dentro e le
-- zanzare restano fuori, sbattono sulla rete "TOC! TOC!" e brontolano. La rete si stringe come un sacchetto,
-- "PACCHETTINO!", sale in aria col nemico dentro e lo lascia cadere: "PLOF!". Le zanzare se ne vanno: "UFFA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NET = Color3.fromRGB(240, 250, 240)
	local GREEN = Color3.fromRGB(170, 230, 170)
	local BUG = Color3.fromRGB(40, 35, 35)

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
			local cN = item.colors[1] or NET
			local cG = item.colors[2] or GREEN
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 15))
				local life = 3.4
				local dome = S.part({ shape = "Ball", size = Vector3.new(7, 7, 7), color = cN, mat = "Fabric", transp = 0.55, life = life })
				local hoop = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 7.2, 7.2), color = cG, transp = 0.3, life = life })
				local cord = S.part({ size = Vector3.new(0.1, 30, 0.1), color = cN, life = life })
				local bugs = {}
				for i = 1, 3 do
					bugs[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.35, 0.7), color = BUG, life = life })
				end
				local st = { y = 16, w = 7, h = 7, buzz = 4.6 }
				S.loop(function(dt, t)
					if not dome.Parent then
						return false
					end
					local base = P + UP * st.y
					dome.Size = Vector3.new(st.w, st.h, st.w)
					dome.CFrame = CFrame.new(base + UP * (st.h * 0.15))
					hoop.Size = Vector3.new(0.2, st.w + 0.2, st.w + 0.2)
					hoop.CFrame = CFrame.new(base + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
					cord.CFrame = CFrame.new(base + UP * (st.h * 0.65 + 15))
					for i = 1, #bugs do
						local a = t * (5 + i) + i * 2.1
						local r = st.buzz + math.sin(t * 13 + i) * 0.4
						if bugs[i].Parent then
							bugs[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a) * r, 2.5 + i * 0.8 + math.sin(t * 9 + i) * 0.5, math.sin(a) * r))
						end
					end
					return S.alive(rec) or t < life
				end, life)
				S.show("glyphs", P + UP * 4, { tx = "Z", c = BUG, n = 6, mode = "spin", dur = 1 })
				S.warn(P, 3.5, 0.9, c)
				S.anim(0.85, function(a)
					st.y = 16 * (1 - S.ease.out(a))
				end)
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PRESO!", c = cG, size = 1 })
						S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 2, stun = 0.6, fx = item.fx, bag = rec })
					end },
					-- le zanzare sbattono sulla rete
					{ 1.1, function()
						st.buzz = 3.8
						S.say(bugs[1], "ZZZ... TOC! TOC!", BUG, 0.7)
					end },
					{ 1.5, function()
						S.say(bugs[2], "NON SI ENTRA?!", BUG, 0.6)
						S.warn(P, 3, 0.6, c)
						S.anim(0.4, function(a)
							st.w = 7 - 4 * a
							st.h = 7 + 1.5 * a
						end)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "PACCHETTINO!", c = cN, size = 1 })
						S.hit(u, P, 3, 2 * k, { knock = 0, up = 26, fx = item.fx, bag = rec })
						S.anim(0.35, function(a)
							st.y = 6 * S.ease.out(a)
						end)
						S.warn(P, 3.5, 0.6, c)
					end },
					{ 2.6, function()
						S.anim(0.12, function(a)
							st.y = 6 * (1 - a)
						end)
					end },
					{ 2.72, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PLOF!", c = cG, size = 1.4 })
						S.shake(P, 0.6)
						S.hit(u, P, 3.5, 7 * k, { knock = 22, up = 6, slow = 1.5, fx = item.fx, bag = rec })
						S.fade(dome, 0.4)
						S.fade(hoop, 0.4)
						S.fade(cord, 0.3)
						S.say(bugs[3], "UFFA!", BUG, 0.5)
						st.buzz = 12
						for i = 1, #bugs do
							S.fade(bugs[i], 0.5)
						end
					end },
				})
			end, "zanzariera")
		end,
	}
end
