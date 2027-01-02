-- SORTILEGIO (stella J, strike): la fattura che rimpicciolisce colpisce come sempre. In piu' "ABRA-CRA-
-- DABRA!": sotto il nemico si apre uno STAGNO MAGICO verde e sopra galleggia la stella dell'incantesimo.
-- Le onde vanno al contrario: tre cerchi d'acqua partono dalla riva e si stringono verso di lui, "CRA!",
-- "CRA!", "CRAAA!", e ogni volta lui diventa piu' piccolo. Alla fine la stella cade nello stagno, "PLIC!",
-- e uno spruzzo tondo spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POND = Color3.fromRGB(60, 150, 110)
	local LIME = Color3.fromRGB(170, 255, 90)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)
	local NR = 10
	local R = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or POND
			local c = G.fxColor(item.fx, item.colors[2] or LIME)
			S.say(u.model, "ABRA-CRA-DABRA!", c, 0.8)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = cP, transp = 0.25, life = 3.4, cf = CFrame.new(P + UP * 0.05) * FLAT })
				local star = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, neon = true, life = 3.4 })
				local drops = {}
				for i = 1, NR do
					drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.35, 0.7), color = Color3.fromRGB(200, 255, 230), neon = true, transp = 1, life = 3.4 })
				end
				-- r = raggio del cerchio d'onda (0 = spento), sy = altezza della stella
				local st = { r = 0, sy = 9 }
				S.loop(function(dt, t)
					if not star.Parent then
						return false
					end
					star.CFrame = CFrame.new(P + UP * (st.sy + math.sin(t * 4) * 0.3)) * CFrame.Angles(0, t * 3, 0)
					for i = 1, NR do
						local a = i / NR * math.pi * 2
						drops[i].Transparency = st.r > 0.3 and 0.1 or 1
						drops[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * 0.25)
					end
					return S.alive(rec)
				end, 3.4)
				S.anim(0.3, function(a)
					local d = 0.5 + R * 2 * S.ease.out(a)
					pond.Size = Vector3.new(0.1, d, d)
				end)
				local words = { "CRA!", "CRA!", "CRAAA!" }
				for i = 1, 3 do
					local t0 = 0.3 + (i - 1) * 0.6
					S.seq({
						{ t0, function()
							if not S.alive(rec) then
								return
							end
							S.warn(P, 3, 0.6, c)
							S.anim(0.6, function(a)
								st.r = R * (1 - a)
							end)
						end },
						{ t0 + 0.6, function()
							st.r = 0
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = words[i], c = c, size = 0.8 + i * 0.2 })
							S.fx("pop", { c = cP, pos = P + UP * 0.5, r = 2 })
							local _, list = S.hit(u, P, 3, (i == 3 and 5 or 3) * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
							for j = 1, #(list or {}) do
								S.status(list[j].u, "shrink", 1.2 + i * 0.4, 1, u)
							end
						end },
					})
				end
				-- la stella cade nello stagno: spruzzo verso fuori
				S.seq({
					{ 2.1, function()
						S.warn(P, 5, 0.6, c)
						local y0 = st.sy
						S.anim(0.55, function(a)
							st.sy = y0 * (1 - a * a)
						end)
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PLIC!", c = c, size = 1.2 })
						S.show("ring", P + UP * 0.3, { c = cP, r = 5 })
						S.show("props", P + UP, { mode = "ball", c = cP, c2 = c, n = 10, size = 0.4 })
						S.hit(u, P, 5, 6 * k, { knock = 22, up = 10, fx = item.fx, bag = rec })
						S.remove(star)
					end },
					{ 3.0, function()
						S.fade(pond, 0.4)
						for i = 1, NR do
							S.remove(drops[i])
						end
					end },
				})
			end, "sortilegio")
		end,
	}
end
