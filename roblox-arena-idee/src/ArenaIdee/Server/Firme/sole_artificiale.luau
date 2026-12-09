-- SOLE ARTIFICIALE (stella L, build): il piccolo sole che arrostisce chi si avvicina si accende come sempre.
-- In piu' davanti a te compare un soletto da laboratorio chiuso in un anello di metallo che gira, con la
-- scritta "CONTENIMENTO 100%"... "60%"... "ERRORE!". Il sole sbuffa e dal fianco gli scappa una
-- PROTUBERANZA: un arco di fuoco che si allunga palla dopo palla fino al nemico (il cerchio e' l'avviso) e
-- lo frusta, "FRUSTATA SOLARE!". Poi l'arco rientra di corsa nel sole: "OPS... SCUSATE".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 200, 60)
	local FIRE = Color3.fromRGB(255, 110, 30)
	local STEEL = Color3.fromRGB(160, 165, 180)
	local N = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[2] or SUN
			local c = G.fxColor(item.fx, item.colors[1] or FIRE)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local d = e and G.flatDir(G.pos(u), G.pos(e)) or dir
				if d.Magnitude < 0.1 then
					d = dir
				end
				local C = S.ground(G.pos(u) + d * 5) + UP * 6
				local P = S.ground(e and G.pos(e) or (C + d * 14))
				local L = 3
				local sun = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cS, neon = true, life = L, cf = CFrame.new(C) })
				local ring = {}
				for i = 1, 8 do
					ring[i] = S.part({ size = Vector3.new(0.5, 0.5, 1.7), color = STEEL, mat = "Metal", life = L })
				end
				local st = { rot = 0, spd = 2, pulse = 0 }
				S.loop(function(dt, t)
					if not sun.Parent then
						return false
					end
					st.rot = st.rot + st.spd * (dt or 0.03)
					local g = 3 + st.pulse * math.abs(math.sin(t * 12))
					sun.Size = Vector3.new(g, g, g)
					for i = 1, 8 do
						local a = st.rot + i * math.pi / 4
						local p = C + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.6
						ring[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a))) * CFrame.Angles(0, 0, st.rot)
					end
					return S.alive(rec)
				end, L)
				S.say(sun, "CONTENIMENTO 100%", STEEL, 0.4)
				S.warn(P, 3.5, 1.3, c)
				G.after(0.4, function()
					st.spd = 9
					st.pulse = 0.6
					S.say(sun, "60%... ERRORE!", c, 0.5)
					S.show("glitch", sun, { c = c })
				end, "sole_artificiale")
				-- l'arco di fuoco si allunga palla dopo palla
				local balls = {}
				local top = 6 + (P - C).Magnitude * 0.25
				for i = 1, N do
					G.after(0.6 + i * 0.05, function()
						if not (S.alive(rec) and sun.Parent) then
							return
						end
						local a = i / N
						local p = C:Lerp(P + UP * 0.8, a) + UP * (top * 4 * a * (1 - a))
						balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = (i % 2 == 0) and cS or c, neon = true, life = L, cf = CFrame.new(p) })
					end, "sole_artificiale")
				end
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "FRUSTATA SOLARE!", c = c, size = 1.2 })
					S.fx("blast", { c = c, pos = P, r = 4 })
					S.hit(u, P, 3.5, 9 * k, { knock = 26, up = 12, burn = 2, fx = item.fx, bag = rec })
				end, "sole_artificiale")
				-- l'arco rientra nel sole
				for i = N, 1, -1 do
					G.after(1.5 + (N - i) * 0.04, function()
						local b = balls[i]
						if b and b.Parent then
							S.fly(b, b.Position, C, 0.15, 0, function()
								S.remove(b)
							end)
						end
					end, "sole_artificiale")
				end
				G.after(2.05, function()
					st.spd = 2
					st.pulse = 0
					S.say(sun, "OPS... SCUSATE", cS, 0.6)
				end, "sole_artificiale")
				G.after(2.5, function()
					S.fade(sun, 0.3)
					for i = 1, 8 do
						S.fade(ring[i], 0.3)
					end
				end, "sole_artificiale")
			end, "sole_artificiale")
		end,
	}
end
