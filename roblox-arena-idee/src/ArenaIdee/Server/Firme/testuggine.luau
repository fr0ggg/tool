-- TESTUGGINE (stella H, potere): ti chiudi nel guscio come sempre. In piu' davanti a te salgono dal
-- terreno cinque grandi piastre di guscio che si stringono in un muro, con la testuggine al centro che
-- comanda: "PASSO! PASSO! PASSO!". Il muro avanza a scatti lungo la striscia accesa (l'avviso) e spinge
-- chi trova; all'ultimo passo "SPINTA!" da' una botta che butta lontano. Poi le piastre ricadono giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(80, 110, 50)
	local RIM = Color3.fromRGB(150, 110, 60)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
		local sc = item.colors[1] or SHELL
		local e = S.enemy(u, 45)
		local O = S.ground(G.pos(u))
		local d = e and G.flatDir(O, G.pos(e)) or S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { y = -5, fwd = 4 }
		local plates = {}
		for i = 1, 5 do
			plates[i] = S.part({ size = Vector3.new(2.2, 4.5, 0.6), color = (i % 2 == 0) and RIM or sc, mat = "Slate", life = 3.6 })
		end
		local boss = S.model(item, { height = 1.6 })
		S.remove(boss, 3.6)
		local function put()
			local base = O + d * st.fwd
			for i = 1, 5 do
				local p = plates[i]
				if p.Parent then
					local x = (i - 3) * 2.1
					local bend = math.abs(i - 3) * 0.5
					p.CFrame = S.face(base + side * x - d * bend + UP * (st.y + 2.25), d) * CFrame.Angles(math.rad(-8), 0, 0)
				end
			end
			if boss.Parent then
				S.place(boss, S.face(base + d * 1.2 + UP * math.max(0, st.y + 0.2), d))
			end
			return base
		end
		put()
		S.anim(0.4, function(a)
			st.y = -5 + 5 * S.ease.back(a)
			put()
		end)
		S.fx("uproot", { pos = O + d * 4, r = 5 })
		-- la striscia d'avviso: dove passera' il muro
		S.part({ size = Vector3.new(11, 0.1, 14), color = c, neon = true, transp = 0.6, life = 2.6,
			cf = S.face(O + d * 11 + UP * 0.06, d) })
		S.say(boss, "TESTUGGINE!", c, 0.6)
		local function push(dmg, knock, up, tag)
			local front = O + d * (st.fwd + 1.5)
			local L, R = front - side * 5.5, front + side * 5.5
			local list = S.targets(u.team, front, 7)
			for i = 1, #list do
				local t = list[i].u
				if G.hitDist(t, L + UP * 2, R + UP * 2) <= 2.5 + (t.radius or 1) then
					S.hitOne(u, t, dmg, { knock = knock, up = up, fx = item.fx, bag = bag })
				end
			end
			S.show("label", front + UP * 6, { tx = tag, c = c, size = 0.9 })
			S.shake(front, 0.6)
		end
		local steps = { 0.7, 1.1, 1.5 }
		for i = 1, 3 do
			G.after(steps[i], function()
				if not u.alive then
					return
				end
				local f0 = st.fwd
				S.anim(0.18, function(a)
					st.fwd = f0 + 3 * S.ease.out(a)
					put()
				end, function()
					push(2.5 * k, 18, 0, "PASSO!")
				end)
			end, "testuggine")
		end
		S.seq({
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.say(boss, "SPINTA!", c, 0.6)
				local f0 = st.fwd
				S.anim(0.15, function(a)
					st.fwd = f0 + 2.5 * a
					put()
				end, function()
					push(8 * k, 50, 14, "SPINTA!")
					S.show("props", O + d * (st.fwd + 1.5) + UP * 2, { mode = "cube", c = sc, n = 6, size = 0.5 })
				end)
			end },
			-- le piastre ricadono
			{ 2.5, function()
				S.anim(0.4, function(a)
					st.y = -5 * a
					put()
				end)
				for i = 1, 5 do
					S.fade(plates[i], 0.5)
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
			run(ps, item)
		end,
	}
end
