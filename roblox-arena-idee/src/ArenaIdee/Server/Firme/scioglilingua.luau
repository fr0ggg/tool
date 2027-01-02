-- SCIOGLILINGUA (stella I, strike): le tre parole storte cadono come sempre. In piu' attorno al nemico gira
-- un nastro di lettere viola e gialle che si avvolge a spirale sempre piu' stretto ("TRENTATRE
-- TRENTINI..."): quando il nodo si chiude, "NODO ALLA LINGUA!", chi c'e' dentro si confonde. Poi il nodo
-- trema, gira come una trottola e si scioglie di colpo: "SCIOLTO!", le lettere schizzano via a raggiera.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(150, 70, 220)
			local cB = item.colors[2] or Color3.fromRGB(255, 210, 50)
			local c = G.fxColor(item.fx, cA)
			local st = { rad = 6.5, spd = 2.5, free = false }
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 15))
					st.P = P
					S.warn(P, 6, 1, c)
					S.show("bubble", P + UP * 8, { tx = "TRENTATRE TRENTINI...", c = cB })
					local tiles = {}
					for i = 1, N do
						tiles[i] = S.part({ size = Vector3.new(1, 1.3, 0.3), color = (i % 2 == 0) and cB or cA, neon = (i % 3 == 0), life = 2.9 })
					end
					st.tiles = tiles
					local ang = 0
					S.loop(function(dt, t)
						if st.free or not tiles[1].Parent then
							return false
						end
						ang = ang + dt * st.spd
						for i = 1, N do
							local a = ang + i * math.pi * 2 / N
							local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.rad + UP * (1 + i * 0.35 + math.sin(t * 6 + i) * 0.3)
							tiles[i].CFrame = CFrame.lookAt(p, P + UP * p.Y - UP * P.Y) * CFrame.Angles(0, 0, math.sin(t * 9 + i) * 0.4)
						end
						return true
					end, 2.4)
					S.anim(1, function(a)
						st.rad = 6.5 - 5 * a
						st.spd = 2.5 + 4 * a
					end)
				end },
				{ 1.2, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", st.P + UP * 7, { tx = "NODO ALLA LINGUA!", c = cB, size = 1.1 })
					S.show("glyphs", st.P + UP * 3, { tx = "?!", c = cA, n = 8 })
					local _, list = S.hit(u, st.P, 4, 4 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.5, 1, u)
					end
					-- il nodo trema e gira come una trottola
					S.warn(st.P, 7, 0.75, cB)
					S.say(st.P + UP * 6, "TRE TIGRI CONTRO TRE TIGRI...", cA, 0.7)
					S.anim(0.7, function(a)
						st.spd = 6.5 + 14 * a
						st.rad = 1.5 + math.sin(a * 40) * 0.3
					end)
				end },
				{ 1.95, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					st.free = true
					local P = st.P
					for i = 1, N do
						local t = st.tiles[i]
						if t and t.Parent then
							local a = i * math.pi * 2 / N
							local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 8) + UP * 0.6
							S.fly(t, t.Position, to, 0.35, 3, function()
								S.fade(t, 0.4)
							end, 2)
						end
					end
					S.show("label", P + UP * 8, { tx = "SCIOLTO!", c = cA, size = 1.4 })
					S.show("ring", P, { c = cB, r = 7 })
					S.fx("pop", { c = cB, pos = P + UP * 2, r = 4 })
					S.hit(u, P, 7, 7 * k, { knock = 28, up = 10, fx = item.fx, bag = rec })
				end },
			})
		end,
	}
end
