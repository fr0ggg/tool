-- VERTIGINI (stella K, aura): giri giri giri, chi ti sta vicino ha le vertigini e tu corri, come sempre.
-- In piu' attorno al nemico si monta la BOTTE DEL LUNA PARK: un grande tubo a strisce lilla e gialle
-- sdraiato per terra (cerchio = avviso) che comincia a rotolare su se stesso, sempre piu' veloce.
-- "OPLA'!" "UOOO!": lui fa le capriole dentro. Poi la botte si apre a fiore e lo sputa fuori: "CHE GIRO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(190, 150, 255)
	local YELLOW = Color3.fromRGB(255, 220, 80)
	local NS = 8

	local function barrel(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or LILAC
		local c2 = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local C = P + UP * 3.2
		local axis = CFrame.lookAt(C, C + Vector3.new(-d.Z, 0, d.X))
		local slats = {}
		for i = 1, NS do
			slats[i] = S.part({ size = Vector3.new(2.5, 0.3, 6), color = (i % 2 == 0) and c1 or c2, life = 3.4 })
		end
		local st = { r = 0.3, rot = 0, spd = 0.5, open = 0 }
		S.loop(function(dt, t)
			if not slats[1].Parent then
				return false
			end
			st.rot = st.rot + st.spd * (dt or 0.03)
			for i = 1, NS do
				local a = st.rot + i * math.pi * 2 / NS
				slats[i].CFrame = axis * CFrame.Angles(0, 0, a) * CFrame.new(0, st.r + st.open * 6, 0) * CFrame.Angles(st.open * 1.2, 0, 0)
			end
			return true
		end, 3.4)
		S.anim(0.4, function(a)
			st.r = 0.3 + 3.2 * S.ease.back(a)
		end)
		S.warn(P, 4, 1.0, c)
		S.say(C + UP * 4, "GIRA... GIRA...", c, 0.8)
		S.anim(1.2, function(a)
			st.spd = 0.5 + 9 * a
		end)
		local flips = { { 1.0, "OPLA'!" }, { 1.5, "UOOO!" }, { 1.95, "UOOOOO!" } }
		for i = 1, #flips do
			G.after(flips[i][1], function()
				if not u.alive then
					return
				end
				S.show("label", C + UP * (3 + i), { tx = flips[i][2], c = (i % 2 == 0) and c2 or c1, size = 0.8 + 0.1 * i })
				local _, list = S.hit(u, P, 4, 3 * k, { knock = 0, up = 14, fx = item.fx, bag = bag })
				for j = 1, #list do
					G.knock(list[j].u, Vector3.new(-d.Z, 0, d.X) * ((i % 2 == 0) and -8 or 8))
				end
			end, "vertigini")
		end
		G.after(2.5, function()
			S.warn(P, 4.5, 0.5, c2)
		end, "vertigini")
		G.after(3.0, function()
			S.anim(0.35, function(a)
				st.open = S.ease.out(a)
			end)
			for i = 1, NS do
				S.fade(slats[i], 0.4)
			end
			if not u.alive then
				return
			end
			S.show("label", C + UP * 5, { tx = "CHE GIRO!", c = c2, size = 1.4 })
			S.show("glyphs", P + UP * 3, { tx = "@*", c = c1, n = 10 })
			local _, list = S.hit(u, P, 4.5, 8 * k, { knock = 24, up = 10, fx = item.fx, bag = bag })
			for j = 1, #list do
				S.status(list[j].u, "confuse", 2, 1, u)
			end
		end, "vertigini")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				barrel(ps, item)
			end, "vertigini")
		end,
	}
end
