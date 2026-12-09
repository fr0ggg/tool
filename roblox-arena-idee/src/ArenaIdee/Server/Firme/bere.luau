-- BERE (stella T, buff): glu glu, bevi, ti rigeneri piano piano e corri meglio, come sempre. In piu' ai due
-- lati del nemico arrivano saltellando due BICCHIERONI di succo d'arancia con la cannuccia e gli occhietti:
-- "SALUTE!". Si sporgono per il brindisi proprio sopra la sua testa (il cerchio e' l'avviso): "CIN!"... e
-- ancora "CIN CIN!", e lui sta nel mezzo. Poi bevono tutti e due d'un fiato, "GLU GLU GLU", il succo scende
-- fino in fondo, e sospirano soddisfatti: "AAAH!", una ventata fresca che lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 150, 30)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local BLACK = Color3.fromRGB(25, 25, 30)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cJ = item.colors[1] or ORANGE
		local cS = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cJ)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.5
		local cups = {}
		for i = 1, 2 do
			cups[i] = {
				s = (i == 1) and 1 or -1,
				body = S.part({ shape = "Cylinder", size = Vector3.new(4, 2.6, 2.6), color = GLASS, mat = "Glass", transp = 0.55, life = L }),
				juice = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 2.3, 2.3), color = cJ, life = L }),
				straw = S.part({ size = Vector3.new(0.3, 2.6, 0.3), color = cS, life = L }),
				eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = BLACK, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = BLACK, life = L }),
				},
			}
		end
		-- hop: saltelli d'entrata; lean: brindisi (0..1); lvl: livello del succo
		local st = { hop = 0, lean = 0, lvl = 1, enter = 0 }
		S.loop(function(dt, t)
			if not cups[1].body.Parent then
				return false
			end
			for i = 1, 2 do
				local g = cups[i]
				local s = g.s
				local dist = 3.6 + (1 - st.enter) * 6
				local F = S.face(P + sd * s * dist, d) * CFrame.Angles(0, 0, s * st.lean * 0.65)
				local B = F * CFrame.new(0, math.abs(math.sin(t * 9)) * st.hop, 0)
				g.body.CFrame = B * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				local h = 0.1 + 3.5 * st.lvl
				g.juice.Size = Vector3.new(h, 2.3, 2.3)
				g.juice.CFrame = B * CFrame.new(0, 0.2 + h / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				g.straw.CFrame = B * CFrame.new(-s * 0.5, 4, 0) * CFrame.Angles(0, 0, s * 0.35)
				g.eyes[1].CFrame = B * CFrame.new(-0.5, 2.6, 1.25)
				g.eyes[2].CFrame = B * CFrame.new(0.5, 2.6, 1.25)
			end
			return u.alive
		end, L)
		st.hop = 0.9
		S.anim(0.45, function(a)
			st.enter = S.ease.out(a)
		end)
		S.say(cups[1].body, "SALUTE!", cJ, 0.8)
		S.warn(P, 3.5, 0.75, c)
		local function clink(t0, tx)
			S.seq({
				{ t0 - 0.15, function()
					S.anim(0.15, function(a)
						st.lean = a
					end)
				end },
				{ t0, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6.5, { tx = tx, c = cS, size = 1.1 })
					S.show("sparkle", P + UP * 4.5, { c = cS, n = 6 })
					S.hit(u, P, 3.5, 4 * k, { knock = 4, stun = 0.3, fx = item.fx, bag = bag })
					S.anim(0.2, function(a)
						st.lean = 1 - a
					end)
				end },
			})
		end
		S.seq({
			{ 0.45, function()
				st.hop = 0
			end },
		})
		clink(0.8, "CIN!")
		S.seq({
			{ 0.95, function()
				S.warn(P, 3.5, 0.55, c)
			end },
		})
		clink(1.5, "CIN CIN!")
		S.seq({
			{ 1.75, function()
				S.say(P + UP * 6, "GLU GLU GLU", cJ, 0.7)
				S.anim(0.6, function(a)
					st.lvl = 1 - a
				end)
				if e.alive and (G.pos(e) - P).Magnitude < 10 then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 5, 0.65, c)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "AAAH!", c = cJ, size = 1.3 })
				S.show("ring", P + UP * 2, { c = GLASS, r = 6 })
				S.hit(u, P - d * 2.5, 5.5, 7 * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				for i = 1, 2 do
					local g = cups[i]
					for _, p in ipairs({ g.body, g.juice, g.straw, g.eyes[1], g.eyes[2] }) do
						S.fade(p, 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "bere")
		end,
	}
end
