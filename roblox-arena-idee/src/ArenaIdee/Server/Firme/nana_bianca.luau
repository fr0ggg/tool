-- NANA BIANCA (stella L, throw): la stellina pesantissima parte come sempre. In piu' dal cielo ne cade
-- un'altra, piccola come una biglia, proprio sotto il nemico: "TIC." ...e il terreno si piega come un
-- telo elastico! Gli anelli e le righe della griglia sprofondano a imbuto (il cerchio e' l'avviso),
-- chi c'e' sopra scivola giu' verso la biglia, "PESO: UNA MONTAGNA!". Poi il telo rimbalza su di
-- colpo, "SBOOING!", e lancia in aria chi e' finito in fondo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local GRID = Color3.fromRGB(120, 170, 255)
	local R = 6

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
			local k = S.mul(item)
			local cS = item.colors[1] or WHITE
			local c = G.fxColor(item.fx, item.colors[2] or GRID)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				S.warn(P, R, 1.3, c)
				local L = 2.6
				local discs, lines = {}, {}
				for i = 1, 3 do
					discs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2 * (4 - i) / 3, R * 2 * (4 - i) / 3), color = c, neon = true, transp = 0.55 + i * 0.1, life = L })
				end
				for i = 1, 8 do
					lines[i] = S.part({ size = Vector3.new(0.12, 0.12, R), color = c, neon = true, transp = 0.3, life = L })
				end
				local star = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cS, neon = true, life = L })
				local st = { D = 0, sy = 30 }
				S.loop(function()
					if not star.Parent then
						return false
					end
					for i = 1, 3 do
						discs[i].CFrame = CFrame.new(P + UP * (0.08 - st.D * i / 3)) * CFrame.Angles(0, 0, math.pi / 2)
					end
					local bottom = P - UP * st.D
					for i = 1, 8 do
						local a = i * math.pi / 4
						local rim = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 0.1
						local mid = (rim + bottom) / 2
						lines[i].Size = Vector3.new(0.12, 0.12, (rim - bottom).Magnitude)
						lines[i].CFrame = CFrame.lookAt(mid, bottom)
					end
					star.CFrame = CFrame.new(bottom + UP * (0.4 + st.sy))
					return S.alive(rec)
				end, L)
				-- la biglia cade dal cielo
				S.anim(0.35, function(a)
					st.sy = 30 * (1 - a * a)
				end, function()
					S.show("label", P + UP * 3, { tx = "TIC.", c = cS, size = 0.6 })
					S.say(P + UP * 5, "PESO: UNA MONTAGNA!", c, 1.1)
					S.anim(0.5, function(a)
						st.D = 2.6 * S.ease.out(a)
					end)
				end)
				-- chi sta sul telo scivola verso il fondo
				for n = 1, 4 do
					G.after(0.45 + n * 0.17, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local list = S.targets(u.team, P, R + 1)
						for i = 1, #list do
							local t = list[i].u
							if t and t.alive then
								G.knock(t, G.flatDir(G.pos(t), P) * 14)
							end
						end
					end, "nana_bianca")
				end
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "SBOOING!", c = c, size = 1.4 })
					S.show("ring", P + UP, { c = c, r = R, dur = 0.4 })
					S.shake(P, 0.6)
					local _, list = S.hit(u, P, 3, 10 * k, { knock = 6, up = 30, stun = 0.5, fx = item.fx, bag = rec })
					local skip = {}
					for i = 1, #(list or {}) do
						skip[list[i].u] = true
					end
					S.hit(u, P, R, 4 * k, { knock = 22, up = 10, fx = item.fx, bag = rec, skip = skip })
					S.anim(0.5, function(a)
						st.D = 2.6 * (1 - a) - 1.5 * math.sin(a * math.pi)
						st.sy = 6 * math.sin(a * math.pi)
					end, function()
						S.show("sparkle", P + UP * 2, { c = cS, n = 10 })
						S.remove(star)
						for i = 1, 3 do
							S.fade(discs[i], 0.3)
						end
						for i = 1, 8 do
							S.fade(lines[i], 0.3)
						end
					end)
				end, "nana_bianca")
			end, "nana_bianca")
		end,
	}
end
