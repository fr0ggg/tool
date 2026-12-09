-- SCIMMIA COI PIATTI (stella M, build): la scimmietta che sbatte i piatti resta. In piu' ne arriva una
-- seconda con una grossa CHIAVE A CARICA sulla schiena: "CRIC CRIC CRIC!", gira la chiave e lei saltella
-- verso il nemico. "CIAK!" (primo colpo attorno a lei), poi lancia i due piatti come frisbee: girano
-- attorno al nemico in una spirale sempre piu' stretta e si chiudono su di lui, "CIAAANG!". Poi la molla
-- si scarica: la chiave rallenta, "...CLIC." e la scimmietta si siede contenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(250, 205, 60)
	local KEY = Color3.fromRGB(190, 190, 200)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(140, 90, 50)
			local c = G.fxColor(item.fx, GOLD)
			local L = 4.2
			local O = S.ground(G.pos(u) + dir * 4 + Vector3.new(-dir.Z, 0, dir.X) * 3)
			local ok, mk = pcall(S.model, item, { height = 3 })
			if not ok or not mk then
				mk = S.part({ size = Vector3.new(1.6, 3, 1.2), color = c1 })
			end
			S.remove(mk, L)
			local st = { pos = O, d = dir, key = 14, hop = 0 }
			local key = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = KEY, mat = "Metal", life = L })
			local bow = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.2, 1.2), color = KEY, mat = "Metal", life = L })
			local disc = {}
			for i = 1, 2 do
				disc[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = c, mat = "Metal", life = L })
			end
			local fl = { on = false, P = O, a = 0, r = 7, y = 2 }
			local spin = 0
			S.loop(function(dt)
				if not mk.Parent then
					return false
				end
				spin = spin + st.key * dt
				local base = S.face(st.pos + UP * (1.5 + st.hop), st.d)
				S.place(mk, base)
				key.CFrame = base * CFrame.new(0, 0.6, 1.1) * CFrame.Angles(math.pi / 2, 0, 0)
				bow.CFrame = base * CFrame.new(0, 0.6, 1.9) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(spin, 0, 0)
				for i = 1, 2 do
					local sg = (i == 1) and 1 or -1
					if fl.on then
						local a = fl.a + (i - 1) * math.pi
						local p = fl.P + Vector3.new(math.cos(a), 0, math.sin(a)) * fl.r + UP * fl.y
						disc[i].CFrame = CFrame.new(p) * CFrame.Angles(0, -a, 0)
					else
						local clap = math.abs(math.sin(spin * 0.5)) * 0.9
						disc[i].CFrame = base * CFrame.new(sg * (0.4 + clap), 0.4, -0.6)
					end
				end
				return S.alive(rec)
			end, L)
			S.say(mk, "CRIC CRIC CRIC!", KEY, 0.7)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (O + dir * 12))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				st.d = d
				local T = P - d * 5
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(T, a)
					st.hop = math.abs(math.sin(a * math.pi * 2)) * 1.5
				end)
				S.warn(T, 9, 0.8, c)
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(mk, "CIAK!", c, 0.5)
						S.show("ring", T + UP, { c = c, r = 9, n = 2 })
						S.hit(u, T, 9, 5 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = rec })
						-- i piatti partono come frisbee: la spirale stringe sul nemico
						fl.on = true
						fl.P = P
						S.warn(P, 3.5, 1.1, c)
						S.show("glyphs", P + UP * 4, { tx = "!", c = c, n = 3 })
						S.anim(1.1, function(a)
							fl.a = a * math.pi * 5
							fl.r = 7 * (1 - a) + 0.6
							fl.y = 2 + a * 1.2
						end)
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "CIAAANG!", c = c, size = 1.4 })
						S.show("glyphs", P + UP * 5, { tx = "~@~", c = c, n = 5, mode = "spin" })
						S.flash(P + UP * 3, c, 6)
						S.hit(u, P, 3.5, 9 * k, { knock = 6, up = 6, stun = 1, fx = item.fx, bag = rec })
					end },
					{ 2.3, function()
						fl.on = false
						S.anim(0.9, function(a)
							st.key = 14 * (1 - a)
						end)
					end },
					{ 3.2, function()
						if mk.Parent then
							S.say(mk, "...CLIC.", KEY, 0.7)
							st.hop = -0.5
						end
					end },
					{ 3.8, function()
						S.fx("poof", { c = c1, pos = st.pos + UP, r = 2 })
						S.fade(key, 0.3)
						S.fade(bow, 0.3)
						S.fade(disc[1], 0.3)
						S.fade(disc[2], 0.3)
					end },
				})
			end, "scimmia piatti")
		end,
	}
end
