-- PIUMA DEL SOLLETICO (stella M, melee): le passate di piuma sotto il mento restano. Al primo colpo e poi
-- ogni quattro, una PIUMA GIGANTE si sdraia per terra accanto al nemico: "I PIEDINI!". Il cerchio avvisa,
-- poi la piuma fa il tergicristallo sotto i suoi piedi, avanti e indietro: a ogni passata lui saltella dal
-- solletico, "HI!", "HI HI!", "HIHIHI!". Per finire la piuma si arriccia all'indietro e fa una spazzata
-- enorme, "FRUSH!": il nemico rotola via ridendo, senza fiato ("BASTA! HIHI!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local PINK = Color3.fromRGB(255, 160, 200)

	local function tickle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.piumaBusy = G.now() + 2.8
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local pivot = P - side * 3.6
		local L = 2.7
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(7.5, 0.3, 0.3), color = cW, life = L })
		local vanes = {}
		for i = 1, 4 do
			vanes[i] = S.part({ shape = "Ball", size = Vector3.new(2.2 - i * 0.25, 0.3, 1.6), color = (i % 2 == 0) and cW or cP, mat = "Fabric", life = L })
		end
		local st = { sw = -0.7, lift = 0, curl = 0 }
		S.loop(function(dt, t)
			if not shaft.Parent then
				return false
			end
			local base = CFrame.lookAt(pivot + UP * (0.4 + st.lift), pivot + UP * (0.4 + st.lift) + side) * CFrame.Angles(0, st.sw, 0) * CFrame.Angles(st.curl, 0, 0)
			shaft.CFrame = base * CFrame.new(0, 0, -3.75) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 4 do
				local z = -2.6 - i * 1.15
				local flut = math.sin(t * 14 + i) * 0.15
				vanes[i].CFrame = base * CFrame.new(0, flut, z) * CFrame.Angles(0, (i % 2 == 0) and 0.5 or -0.5, 0)
			end
			return true
		end, L)
		S.say(G.pos(u) + UP * 6, "I PIEDINI!", cP, 0.8)
		S.warn(P, 3, 1.75, c)
		local words = { "HI!", "HI HI!", "HIHIHI!" }
		for n = 1, 3 do
			G.after(0.45 + 0.4 * (n - 1), function()
				local from = st.sw
				S.anim(0.3, function(a)
					st.sw = from + ((from < 0) and 1.4 or -1.4) * S.ease.inOut(a)
				end)
			end, "piuma passata")
			G.after(0.6 + 0.4 * (n - 1), function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (5 + n), { tx = words[n], c = cP, size = 0.7 + 0.15 * n })
				S.show("glyphs", P + UP * 3, { tx = "HA", c = cP, n = 2 + n })
				S.hit(u, P, 3, 2 * k, { knock = 0, up = 13, fx = item.fx, bag = w })
			end, "piuma hi")
		end
		G.after(1.5, function()
			if not u.alive then
				return
			end
			S.warn(P, 3.6, 0.65, c)
			S.anim(0.4, function(a)
				st.lift = 1.5 * a
				st.curl = 0.6 * a
				st.sw = -0.7 - 0.5 * a
			end)
		end, "piuma carica")
		G.after(2.15, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 8, { tx = "FRUSH!", c = cW, size = 1.3 })
			S.say(P + UP * 6, "BASTA! HIHI!", cP, 0.8)
			S.show("props", P + UP * 2, { c = cP, mode = "ball", n = 6 })
			S.hit(u, P, 3.6, 6 * k, { knock = 26, up = 8, stun = 0.8, fx = item.fx, bag = w })
			S.anim(0.2, function(a)
				st.sw = -1.2 + 2.6 * a
				st.lift = 1.5 * (1 - a)
				st.curl = 0.6 * (1 - a)
			end)
		end, "piuma frush")
		G.after(2.4, function()
			S.fade(shaft, 0.25)
			for i = 1, 4 do
				S.fade(vanes[i], 0.25)
			end
		end, "piuma via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.piumaBusy or 0) then
				return
			end
			tickle(ps, item, w)
		end,
	}
end
