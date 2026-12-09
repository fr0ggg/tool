-- WIFI GRATIS (stella G, buff): la corsa veloce per te e gli amici resta. In piu' davanti al nemico cade un
-- ROUTER ESCA con le antennine e il cartello "WIFI GRATIS!": nessuno resiste, chi e' vicino viene
-- trascinato verso di lui. Intanto le tacche del segnale si riempiono una alla volta (il cerchio avvisa)
-- e a piena connessione "DOWNLOAD 100%!": il router spara una raffica di pacchetti di dati e scoppia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOX = Color3.fromRGB(235, 240, 245)
	local SIGNAL = Color3.fromRGB(60, 220, 120)

	local function hotspot(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or SIGNAL)
		local e = S.enemy(u, 55)
		local P = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
		local R = S.ground(P + G.flatDir(P, G.pos(u)) * 3)
		local RAD = 7
		local box = S.part({ size = Vector3.new(2.6, 0.8, 1.8), color = item.colors[2] or BOX, life = 2.6 })
		local ants, bars = {}, {}
		for i = 1, 2 do
			ants[i] = S.part({ size = Vector3.new(0.2, 1.8, 0.2), color = Color3.fromRGB(40, 40, 45), life = 2.6 })
		end
		for i = 1, 3 do
			bars[i] = S.part({ size = Vector3.new(0.35, 0.4 * i, 0.15), color = Color3.fromRGB(70, 70, 75), life = 2.6 })
		end
		local st = { y = 18 }
		local function put()
			if not box.Parent then
				return
			end
			box.CFrame = CFrame.new(R + UP * (0.4 + st.y))
			for i = 1, 2 do
				ants[i].CFrame = box.CFrame * CFrame.new((i == 1) and -1 or 1, 1.2, 0.5) * CFrame.Angles(0, 0, (i == 1) and 0.25 or -0.25)
			end
			for i = 1, 3 do
				bars[i].CFrame = box.CFrame * CFrame.new(-0.5 + i * 0.4, 0.6 + 0.2 * i, -0.95)
			end
		end
		put()
		S.anim(0.3, function(a)
			st.y = 18 * (1 - a)
			put()
		end, function()
			S.fx("thud", { pos = R, r = 2 })
			S.say(box, "WIFI GRATIS!", c, 1.3)
		end)
		-- tutti vogliono la rete: chi e' vicino viene tirato verso il router
		S.loop(function(dt, t)
			if not (u.alive and box.Parent) or t > 1.5 then
				return false
			end
			if t > 0.3 then
				local list = S.targets(u.team, R, RAD * 2)
				for i = 1, #list do
					local v = list[i].u
					local off = R - G.pos(v)
					local fl = Vector3.new(off.X, 0, off.Z)
					if fl.Magnitude > 2 then
						G.pull(v, fl.Unit * math.min(fl.Magnitude - 2, 9 * dt))
					end
				end
			end
			return true
		end, 1.6)
		S.warn(R, RAD, 1.4, c)
		for i = 1, 3 do
			G.after(0.3 + i * 0.3, function()
				if bars[i].Parent then
					bars[i].Color = c
					bars[i].Material = Enum.Material.Neon
					S.show("ring", R + UP * 1, { c = c, r = 2 + i * 2 })
				end
			end, "wifi_gratis")
		end
		G.after(1.4, function()
			if not (u.alive and box.Parent) then
				return
			end
			S.show("label", R + UP * 5, { tx = "DOWNLOAD 100%!", c = c, size = 1.2 })
			S.show("props", R + UP * 2, { mode = "cube", c = c, n = 12, size = 0.5 })
			S.show("glitch", R, { c = c, r = RAD })
			S.fx("nova", { c = c, pos = R, r = RAD })
			S.hit(u, R, RAD, 9 * k, { knock = 45, up = 25, fx = item.fx, bag = bag })
			S.fx("poof", { c = BOX, pos = R, r = 2 })
			S.remove(box)
			for i = 1, 3 do
				S.remove(bars[i])
			end
			for i = 1, 2 do
				S.remove(ants[i])
			end
		end, "wifi_gratis")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			hotspot(ps, item)
		end,
	}
end
