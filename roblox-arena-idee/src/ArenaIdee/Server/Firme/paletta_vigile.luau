-- PALETTA DEL VIGILE (stella Q, aura): "ALT!" e chi ti sta attorno si ferma sull'attenti, come sempre. In piu'
-- accanto al nemico spunta una paletta gigante e il nemico diventa una ROTONDA: tre macchinine colorate gli
-- girano attorno suonando "BIP BIP!" (il cerchio e' l'avviso). Il vigile gira la paletta dal lato verde:
-- "AVANTI!", e le macchinine puntano tutte al centro insieme: "BIP-BONK!". Poi ripartono in tutte le direzioni.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local GREEN = Color3.fromRGB(60, 190, 80)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local CARS = { Color3.fromRGB(255, 205, 40), Color3.fromRGB(70, 140, 255), Color3.fromRGB(255, 120, 180) }

	local function round(ps, item)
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
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P - side * 6 - d * 2
		local L = 3.3
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.4, 0.4), color = WHITE, life = L })
		local front = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3.4, 3.4), color = cR, life = L })
		local back = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3.4, 3.4), color = GREEN, life = L })
		local band = S.part({ size = Vector3.new(3, 0.6, 0.36), color = WHITE, life = L })
		local cars = {}
		for i = 1, 3 do
			cars[i] = {
				body = S.part({ size = Vector3.new(1.6, 0.8, 2.6), color = CARS[i], life = L }),
				roof = S.part({ size = Vector3.new(1.3, 0.6, 1.3), color = WHITE, mat = "Glass", transp = 0.2, life = L }),
			}
		end
		local st = { h = -6, yaw = 0, r = 14, ang = 0, spd = 3, out = false }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local F = CFrame.lookAt(Q, Q - d) * CFrame.new(0, st.h, 0)
			pole.CFrame = F * CFrame.new(0, 3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local head = F * CFrame.new(0, 7.4, 0) * CFrame.Angles(0, st.yaw, 0)
			front.CFrame = head * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, math.pi / 2, 0)
			back.CFrame = head * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, math.pi / 2, 0)
			band.CFrame = head
			st.ang = st.ang + dt * st.spd
			for i = 1, 3 do
				local a = st.ang + i * math.pi * 2 / 3
				local o = Vector3.new(math.cos(a), 0, math.sin(a))
				local tang = st.out and o or Vector3.new(-math.sin(a), 0, math.cos(a))
				if st.r < 6.5 and not st.out then
					tang = tang:Lerp(-o, 1 - st.r / 6.5)
				end
				local cf = S.face(P + o * st.r + UP * 0.6, tang)
				cars[i].body.CFrame = cf
				cars[i].roof.CFrame = cf * CFrame.new(0, 0.7, 0.2)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.h = -6 + 6 * S.ease.back(a)
		end)
		S.say(Q + UP * 10, "ALT! ROTONDA!", cR, 0.8)
		S.anim(0.5, function(a)
			st.r = 14 - 8 * S.ease.out(a)
		end)
		S.seq({
			{ 0.55, function()
				S.say(P + UP * 5, "BIP BIP!", CARS[1], 0.6)
				S.warn(P, 4, 1.0, c)
				S.part({ shape = "Cylinder", size = Vector3.new(0.08, 13, 13), cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(90, 90, 100), transp = 0.3, life = 1.4 })
			end },
			{ 1.2, function()
				S.say(Q + UP * 10, "AVANTI!", GREEN, 0.6)
				S.anim(0.25, function(a)
					st.yaw = math.pi * a
				end)
			end },
			{ 1.35, function()
				st.spd = 0.5
				S.anim(0.25, function(a)
					st.r = 6 - 4.8 * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "BIP-BONK!", c = CARS[2], size = 1.3 })
					S.show("ring", P + UP * 0.5, { c = c, r = 5 })
					S.hit(u, P, 4, 8 * k, { knock = 10, up = 10, stun = 0.6, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.9, function()
				st.out = true
				st.spd = 0
				S.anim(0.6, function(a)
					st.r = 1.2 + 16 * a
				end)
				S.say(P + UP * 4, "BUONA STRADA!", CARS[3], 0.6)
			end },
			{ 2.6, function()
				for i = 1, 3 do
					S.fade(cars[i].body, 0.3)
					S.fade(cars[i].roof, 0.3)
				end
				S.anim(0.4, function(a)
					st.h = -7 * a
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
			G.after(0.2, function()
				round(ps, item)
			end, "paletta_vigile")
		end,
	}
end
