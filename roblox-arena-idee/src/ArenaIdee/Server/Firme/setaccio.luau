-- SETACCIO (stella S, melee): le padellate col setaccio da cercatore restano. Al primo colpo e poi ogni quattro
-- sotto i piedi del nemico spunta un SETACCIO gigante con la cornice di legno: "SETACCIO TUTTO!". Si scuote a
-- destra e a sinistra, "SCIAC! SCIAC! SCIAC!", e la sabbia piove giu' dalla rete (il cerchio e' l'avviso). Sopra
-- restano solo i sassolini... e lui: "C'E' QUALCOSA DI GROSSO!". Allora il setaccio fa il giro del cercatore,
-- ondeggiando in tondo sempre piu' forte, e con l'ultima giravolta lo scodella via lontano: "FIUUU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 120, 70)
	local MESH = Color3.fromRGB(150, 150, 155)
	local SAND = Color3.fromRGB(230, 205, 140)
	local PEBBLE = Color3.fromRGB(130, 125, 120)
	local RAD = 3.6
	local NR = 8

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 32)
		if not e then
			return
		end
		w.setaccioT = G.now() + 3.2
		local k = S.mul(item)
		local cW = item.colors[2] or WOOD
		local cM = item.colors[1] or MESH
		local c = G.fxColor(item.fx, SAND)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.1
		local net = S.part({ shape = "Cylinder", size = Vector3.new(0.15, RAD * 2, RAD * 2), color = cM, mat = "DiamondPlate", transp = 0.3, life = L })
		local rim = {}
		for i = 1, NR do
			rim[i] = S.part({ size = Vector3.new(0.45, 0.8, RAD * 0.8), color = cW, mat = "Wood", life = L })
		end
		local grains = {}
		for i = 1, 6 do
			grains[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = SAND, mat = "Sand", transp = 1, life = L })
		end
		local pebbles = {}
		for i = 1, 4 do
			pebbles[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = PEBBLE, mat = "Slate", life = L })
		end
		-- y = quota, shake = spostamento di lato, tilt = inclinazione, tdir = verso dell'inclinazione (angolo)
		local st = { y = -1, shake = 0, tilt = 0, tdir = 0, rain = false, fly = 0 }
		S.loop(function(dt, t)
			if not net.Parent then
				return false
			end
			local axis = Vector3.new(math.cos(st.tdir), 0, math.sin(st.tdir))
			local fr = CFrame.new(P + UP * st.y + side * st.shake) * CFrame.fromAxisAngle(axis, st.tilt)
			net.CFrame = fr * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, NR do
				local a = i * math.pi * 2 / NR
				rim[i].CFrame = fr * CFrame.new(math.cos(a) * RAD, 0.3, math.sin(a) * RAD) * CFrame.Angles(0, -a, 0)
			end
			for i = 1, 6 do
				local ph = (t * 1.6 + i / 6) % 1
				local a = i * 1.7
				grains[i].CFrame = fr * CFrame.new(math.cos(a) * (0.6 + i * 0.4), -ph * 2.5, math.sin(a) * (0.6 + i * 0.4))
				grains[i].Transparency = st.rain and 0 or 1
			end
			for i = 1, 4 do
				local a = i * math.pi / 2 + 0.6
				local hop = st.rain and math.abs(math.sin(t * 13 + i)) * 0.6 or 0
				pebbles[i].CFrame = fr * CFrame.new(math.cos(a) * 2.2 * (1 + st.fly * 3), 0.4 + hop + st.fly * 4, math.sin(a) * 2.2 * (1 + st.fly * 3))
			end
			return u.alive
		end, L)
		S.anim(0.25, function(a)
			st.y = -1 + 1.3 * S.ease.back(a)
		end)
		S.say(P + UP * 7, "SETACCIO TUTTO!", cW, 0.6)
		S.warn(P, RAD, 1.45, c)
		local words = { "SCIAC!", "SCIAC!", "SCIAC!" }
		for i = 1, 3 do
			G.after(0.6 + (i - 1) * 0.33, function()
				st.rain = true
				local s = (i % 2 == 1) and 1 or -1
				S.anim(0.16, function(a)
					st.shake = s * 1.1 * math.sin(a * math.pi)
				end)
				if u.alive then
					S.show("label", P + UP * (4.5 + i * 0.5), { tx = words[i], c = SAND, size = 0.8 })
					S.hit(u, P, RAD, 2 * k, { knock = 2, slow = 0.6, fx = item.fx, bag = w })
				end
			end, "setaccio sciac")
		end
		S.seq({
			{ 1.5, function()
				st.rain = false
				S.say(P + UP * 7, "C'E' QUALCOSA DI GROSSO!", cW, 0.7)
				S.warn(P, RAD, 0.75, c)
				S.anim(0.75, function(a)
					st.tilt = 0.12 + 0.18 * a
					st.tdir = a * math.pi * 4
				end)
			end },
			{ 2.25, function()
				S.anim(0.15, function(a)
					st.tilt = 0.3 + 0.5 * a
					st.fly = a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FIUUU!", c = cW, size = 1.2 })
				S.show("props", P + UP * 1, { c = PEBBLE, n = 5, mode = "ball" })
				S.hit(u, P - d * 2, RAD + 2, 6 * k, { knock = 22, up = 12, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				S.fade(net, 0.35)
				for i = 1, NR do
					S.fade(rim[i], 0.35)
				end
				for i = 1, 4 do
					S.fade(pebbles[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.setaccioT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
