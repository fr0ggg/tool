-- SPECCHIO (stella C, potere): la bolla che rimanda i colpi resta. In piu' uno specchio alto spunta
-- da terra davanti a te e si gira verso il nemico: "GUARDATI!". Nel vetro cresce un riflesso
-- bruttissimo (testone verde bitorzoluto, occhi storti, linguaccia) che tremola... "BLEAH!": chi e'
-- nel cerchio davanti scappa via urlando, rallentato. Poi lo specchio si inclina e cattura il sole:
-- una riga sottile si posa sul nemico (avviso) e parte il riflesso accecante, due volte.
-- Alla fine lo specchio fa una giravolta e sprofonda: "CLING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 240, 150)
	local UGLY = Color3.fromRGB(120, 170, 60)

	local function mirror(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local glass = item.colors[1] or Color3.fromRGB(200, 230, 255)
		local glint = G.fxColor(item.fx, SUN)
		local h = 6 * math.clamp(item.size or 1, 0.8, 1.5)
		local dir = S.dir(u, ps.aim)
		local base = S.ground(G.pos(u) + dir * 5)
		local first = S.enemy(u, 40)
		local fdir = first and G.flatDir(base, G.pos(first)) or dir
		local m = S.prop("portal", "mirror", { item.colors[2] or Color3.fromRGB(190, 190, 200), glass }, h)
		S.remove(m, 7)
		local st = { y = -h, tilt = 0, turn = 0, alive = true }
		S.loop(function()
			if not (st.alive and m.Parent and u.alive) then
				if m.Parent then
					S.remove(m)
				end
				return false
			end
			S.place(m, S.face(base + UP * st.y, fdir) * CFrame.Angles(st.tilt, st.turn, 0))
			return true
		end, 7)
		S.anim(0.5, function(a)
			st.y = -h + h * S.ease.back(a)
		end)
		S.fx("uproot", { pos = base, r = 3 })
		S.show("bubble", m, { tx = "GUARDATI!", c = glass })
		S.warn(S.ground(base + fdir * 7), 8, 0.9, UGLY)

		-- il riflesso brutto: testone, occhi storti, linguaccia
		local face = base + UP * (h * 0.55) + fdir * 0.6
		local side = Vector3.new(-fdir.Z, 0, fdir.X)
		local ugly = {
			{ S.part({ size = Vector3.new(2.6, 2.6, 2.6), shape = "Ball", color = UGLY, mat = "Slate", life = 3 }), Vector3.new(0, 0, 0) },
			{ S.part({ size = Vector3.new(0.9, 0.9, 0.9), shape = "Ball", color = Color3.new(1, 1, 1), life = 3 }), side * 0.6 + UP * 0.5 + fdir * 1.1 },
			{ S.part({ size = Vector3.new(0.4, 0.4, 0.4), shape = "Ball", color = Color3.new(1, 1, 0.8), life = 3 }), -side * 0.6 + UP * 0.2 + fdir * 1.2 },
			{ S.part({ size = Vector3.new(1.3, 0.3, 0.4), color = Color3.fromRGB(60, 20, 30), life = 3 }), -UP * 0.6 + fdir * 1.15 },
			{ S.part({ size = Vector3.new(0.5, 0.15, 0.8), color = Color3.fromRGB(255, 110, 150), life = 3 }), -UP * 0.85 + fdir * 1.4 },
			{ S.part({ size = Vector3.new(0.7, 0.7, 0.7), shape = "Ball", color = UGLY, mat = "Slate", life = 3 }), side * 1.1 + UP * 1 },
		}
		S.anim(2.2, function(a)
			local g = math.min(1, a * 3) * (1 + math.sin(a * 40) * 0.08)
			local wob = CFrame.Angles(0, 0, math.sin(a * 23) * 0.25)
			for i = 1, #ugly do
				local p = ugly[i][1]
				if p.Parent then
					p.CFrame = CFrame.new(face) * wob * CFrame.new(ugly[i][2] * g)
				end
			end
		end, function()
			S.fx("poof", { pos = face, r = 3, c = UGLY })
			for i = 1, #ugly do
				S.remove(ugly[i][1])
			end
		end)

		-- il raggio di sole riflesso: riga sottile (avviso) e poi il lampo
		local function sunbeam(word)
			if not (u.alive and m.Parent) then
				return
			end
			local e = S.enemy(u, 45)
			if not e then
				return
			end
			local from = base + UP * (h * 0.6)
			local to = S.ground(G.pos(e)) + UP * 1.5
			fdir = G.flatDir(base, to)
			local line = S.part({ size = Vector3.new(0.12, 0.12, (to - from).Magnitude), cf = CFrame.lookAt((from + to) / 2, to), color = glint, neon = true, transp = 0.4, life = 0.75 })
			S.warn(S.ground(to), 3, 0.7, glint)
			S.show("sparkle", from, { c = glint, n = 8 })
			G.after(0.7, function()
				S.remove(line)
				if not (u.alive and m.Parent) then
					return
				end
				local beam = S.part({ size = Vector3.new(1.4, 1.4, (to - from).Magnitude), cf = CFrame.lookAt((from + to) / 2, to), color = glint, neon = true, transp = 0.1, life = 0.5 })
				S.fade(beam, 0.4)
				S.fx("beamhit", { pos = to, c = glint })
				S.show("flash", to, { c = glint, r = 14 })
				S.say(to + UP * 2, word, glint, 0.6)
				S.line(u, from, to, 2, 9 * k, { knock = 35, stun = 0.5, fx = item.fx, bag = bag })
			end, "riflesso")
		end

		S.seq({
			{ 1.3, function()
				if not (u.alive and m.Parent) then
					return
				end
				S.show("label", face + UP * 2.5, { tx = "BLEAH!", c = UGLY })
				local center = S.ground(base + fdir * 7)
				local list = G.targets(u.team, center, 8)
				for i = 1, math.min(#list, 4) do
					local o = list[i].u
					S.say(G.pos(o) + UP * 3, "AAAH!", Color3.fromRGB(255, 230, 230), 0.9)
					S.hitOne(u, o, 5 * k, { knock = 90, slow = 2, bag = bag })
				end
			end },
			{ 2.4, function()
				if u.alive and m.Parent then
					S.say(m, "UN RAGGIO DI SOLE...", glint, 0.8)
					S.anim(0.4, function(a)
						st.tilt = -0.35 * a
					end)
					sunbeam("ZAC!")
				end
			end },
			{ 3.7, function()
				sunbeam("ZAAAC!")
			end },
			{ 5.0, function()
				if not m.Parent then
					return
				end
				S.say(m, "CLING!", glass, 0.6)
				S.anim(0.6, function(a)
					st.turn = a * math.pi * 2
					st.y = -h * a * a
				end, function()
					st.alive = false
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			mirror(ps, item)
		end,
	}
end
