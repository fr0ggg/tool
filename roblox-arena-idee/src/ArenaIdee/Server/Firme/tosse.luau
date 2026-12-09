-- TOSSE (stella K, strike): il "coff coff" che spinge via e frastorna resta. In piu' sopra il nemico compare
-- una NUVOLETTA buffa con due occhietti e ai suoi lati spuntano due pareti di roccia (cerchio = avviso).
-- "EHM EHM...": il colpetto di tosse rimbalza tra le rocce come un'ECO, "coff... coff... coff...", e il
-- nemico viene sballottato di qua e di la'. Poi il colpone "COFFFF!" lo spinge via e le rocce tornano giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(215, 220, 215)
	local MINT = Color3.fromRGB(170, 230, 180)
	local EYE = Color3.fromRGB(30, 30, 35)
	local ROCK = Color3.fromRGB(140, 130, 120)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREY
			local c = G.fxColor(item.fx, item.colors[2] or MINT)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local look = G.flatDir(P, G.pos(u))
				if look.Magnitude < 0.1 then
					look = -dir
				end
				local side = Vector3.new(-look.Z, 0, look.X)
				local L = 2.9
				local puffs = {
					S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.2), color = cG, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(1.8, 1.6, 1.6), color = cG, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(1.8, 1.6, 1.6), color = c, life = L }),
				}
				local eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = EYE, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = EYE, life = L }),
				}
				local rocks = {}
				for i = 1, 2 do
					rocks[i] = {
						S.part({ size = Vector3.new(1.6, 7, 4), color = ROCK, mat = "Slate", life = L }),
						S.part({ size = Vector3.new(1.2, 3, 2.6), color = ROCK, mat = "Slate", life = L }),
					}
				end
				local st = { pos = P + UP * 7, s = 0.2, rise = 0 }
				local OFF = { Vector3.new(0, 0, 0), Vector3.new(-1.4, -0.3, 0.2), Vector3.new(1.4, -0.2, -0.2) }
				S.loop(function(dt, t)
					if not puffs[1].Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos + look)
					for i = 1, 3 do
						puffs[i].CFrame = cf * CFrame.new(OFF[i] * st.s)
					end
					eyes[1].CFrame = cf * CFrame.new(Vector3.new(-0.5, 0.2, -1.05) * st.s)
					eyes[2].CFrame = cf * CFrame.new(Vector3.new(0.5, 0.2, -1.05) * st.s)
					for i = 1, 2 do
						local sgn = (i == 1) and 1 or -1
						local g = P + side * sgn * 6 + UP * (7 * st.rise - 7)
						local rc = CFrame.lookAt(g + UP * 3.5, g + UP * 3.5 - side * sgn)
						rocks[i][1].CFrame = rc * CFrame.Angles(0, math.pi / 2, 0)
						rocks[i][2].CFrame = rc * CFrame.new(0, 3.5, 0.3) * CFrame.Angles(0.3, math.pi / 2, 0.2)
					end
					return true
				end, L)
				S.anim(0.3, function(a)
					st.s = 0.2 + 0.8 * S.ease.back(a)
					st.rise = S.ease.out(a)
				end)
				S.warn(P, 4, 1.35, c)
				S.say(st.pos + UP * 2, "EHM EHM...", cG, 0.6)
				-- l'eco: ogni colpetto parte da una roccia e spinge verso l'altra
				local ECHO = { { 0.6, "coff...", 1 }, { 0.9, "coff..", -1 }, { 1.2, "coff.", 1 } }
				for i = 1, 3 do
					G.after(ECHO[i][1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local sgn = ECHO[i][3]
						local from = P + side * sgn * 5
						S.show("label", from + UP * (4 - i * 0.4), { tx = ECHO[i][2], c = c, size = 1.1 - i * 0.2 })
						S.show("ring", from + UP * 2, { c = cG, r = 3 })
						S.fx("line", { c = cG, from = from + UP * 2, to = P - side * sgn * 5 + UP * 2, w = 0.6 })
						S.sweep(u, from + UP * 2, P - side * sgn * 5 + UP * 2, 2.5, 2 * k, { knock = 12, fx = item.fx, bag = rec }, {})
						local s0 = st.s
						S.anim(0.15, function(a)
							st.s = s0 + 0.15 * a
						end)
					end, "tosse eco")
				end
				G.after(1.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "COFFFF!", c = c, size = 1.5 })
					S.fx("poof", { c = cG, pos = P + UP * 2, r = 4.5 })
					local _, list = S.hit(u, P, 4, 9 * k, { knock = 20, up = 6, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.5, 1, u)
					end
					S.anim(0.6, function(a)
						st.rise = 1 - a
						st.s = 1.45 - 1.2 * a
					end, function()
						S.say(st.pos, "...SCUSATE!", cG, 0.6)
						S.show("sparkle", st.pos, { c = c, n = 6 })
						for i = 1, 3 do
							S.fade(puffs[i], 0.3)
						end
						S.fade(eyes[1], 0.2)
						S.fade(eyes[2], 0.2)
					end)
				end, "tosse")
			end, "tosse")
		end,
	}
end
