-- MANTICE (stella Q, force): il soffio "Fffuuu!" che spazza via resta. Al primo uso e poi ogni tre, accanto
-- a te compare un grosso mantice di legno e cuoio con un tubo che corre per terra fino al nemico, dove c'e'
-- un GUANTO DI GOMMA tutto sgonfio. A ogni pompata, "FFF!", "FFFF!", "FFFFFF!!", lo sbuffo d'aria corre nel
-- tubo e il guanto si gonfia sempre di piu' (il cerchio e' l'avviso). Quando e' pieno: "PIENO!", la manona
-- di gomma fa una schicchera enorme, "BOING!", poi si sgonfia sventolando: "PFFFFF...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local LEATHER = Color3.fromRGB(110, 70, 40)
	local RUBBER = Color3.fromRGB(255, 200, 60)
	local AIR = Color3.fromRGB(235, 245, 255)

	local function pump(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.manticeT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cL = item.colors[2] or LEATHER
		local c = G.fxColor(item.fx, AIR)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = O + side * 3 + UP * 1.6
		local nozzle = B + d * 2.2
		local GP = P - d * 3 + side * 1.5
		local L = 3.2
		local boardT = S.part({ size = Vector3.new(1.8, 0.25, 2.6), color = cW, mat = "Wood", life = L })
		local boardB = S.part({ size = Vector3.new(1.8, 0.25, 2.6), color = cW, mat = "Wood", life = L })
		local skin = S.part({ size = Vector3.new(1.6, 1, 2.2), color = cL, mat = "Fabric", life = L })
		local tip = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.4, 0.4), color = Color3.fromRGB(180, 140, 60), mat = "Metal", life = L })
		local A0 = S.ground(nozzle) + UP * 0.2
		local A1 = S.ground(GP) + UP * 0.2
		S.part({ size = Vector3.new(0.35, 0.35, (A1 - A0).Magnitude), cf = CFrame.lookAt((A0 + A1) / 2, A1), color = Color3.fromRGB(60, 60, 65), life = L })
		local palm = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = RUBBER, life = L })
		local fing = {}
		for i = 1, 5 do
			fing[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5), color = RUBBER, life = L })
		end
		-- gap = apertura del mantice; inf = gonfiaggio del guanto; flick = schicchera (0..1)
		local st = { gap = 1, inf = 0, flick = 0 }
		S.loop(function(dt, t)
			if not palm.Parent then
				return false
			end
			local hc = CFrame.lookAt(B, B + d)
			local ang = 0.12 + 0.35 * st.gap
			boardT.CFrame = hc * CFrame.new(0, 0, 1.1) * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0, -1.3)
			boardB.CFrame = hc * CFrame.new(0, 0, 1.1) * CFrame.Angles(-ang, 0, 0) * CFrame.new(0, 0, -1.3)
			skin.Size = Vector3.new(1.6, 0.3 + 1.1 * st.gap, 2.2)
			skin.CFrame = hc * CFrame.new(0, 0, -0.1)
			tip.CFrame = hc * CFrame.new(0, 0, -1.9) * CFrame.Angles(0, math.pi / 2, 0)
			local s = 0.3 + 1.7 * st.inf
			local gc = CFrame.lookAt(GP + UP * (0.3 + s * 0.9), GP + UP * (0.3 + s * 0.9) + d) * CFrame.Angles(-st.flick * 1.2, 0, 0)
			palm.Size = Vector3.new(2.2 * s, 2 * s, 1.1 * s + 0.2)
			palm.CFrame = gc
			for i = 1, 4 do
				local len = 1.6 * s + 0.3
				fing[i].Size = Vector3.new(len, 0.6 * s + 0.15, 0.6 * s + 0.15)
				fing[i].CFrame = gc * CFrame.new((i - 2.5) * 0.55 * s, 0, -s * 0.7 - len / 2) * CFrame.Angles(0, math.pi / 2, 0)
			end
			fing[5].Size = Vector3.new(1.1 * s + 0.3, 0.65 * s + 0.15, 0.65 * s + 0.15)
			fing[5].CFrame = gc * CFrame.new(-1.3 * s, 0, -0.2 * s) * CFrame.Angles(0, 0.9, 0)
			return u.alive
		end, L)
		S.say(skin, "POMPA D'ARIA!", cW, 0.6)
		local words = { "FFF!", "FFFF!", "FFFFFF!!" }
		for i = 1, 3 do
			G.after(0.2 + (i - 1) * 0.42, function()
				if not palm.Parent then
					return
				end
				S.anim(0.18, function(a)
					st.gap = 1 - a
				end, function()
					S.anim(0.2, function(a)
						st.gap = a
					end)
				end)
				S.say(skin, words[i], AIR, 0.4)
				local puff = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = AIR, transp = 0.3, life = 0.6 })
				S.fly(puff, A0 + UP * 0.3, A1 + UP * 0.3, 0.3, 0, function()
					S.remove(puff)
					local from = st.inf
					S.anim(0.15, function(a)
						st.inf = from + (i / 3 - from) * S.ease.back(a)
					end)
				end)
				if i == 1 then
					S.warn(P, 3.6, 1.45, c)
				end
			end, "mantice pompa")
		end
		G.after(1.5, function()
			S.say(palm, "PIENO!", RUBBER, 0.4)
		end, "mantice pieno")
		G.after(1.6, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				st.flick = a
			end)
			S.show("label", P + UP * 6, { tx = "BOING!", c = RUBBER, size = 1.4 })
			S.fx("cone", { c = AIR, dir = d, from = GP + UP * 2, range = 8 })
			S.hit(u, P, 3.6, 9 * k, { knock = 40, up = 12, fx = item.fx, bag = bag })
		end, "mantice schicchera")
		G.after(2.1, function()
			S.say(palm, "PFFFFF...", AIR, 0.6)
			S.show("smoke", GP + UP * 2, { c = AIR, n = 5 })
			S.anim(0.6, function(a)
				st.inf = 1 - a
				st.flick = math.sin(a * 20) * (1 - a) * 0.5
			end)
		end, "mantice sgonfia")
		G.after(2.8, function()
			for _, p in ipairs({ boardT, boardB, skin, tip, palm, fing[1], fing[2], fing[3], fing[4], fing[5] }) do
				S.fade(p, 0.3)
			end
		end, "mantice via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.manticeT or 0) then
				return
			end
			pump(ps, item, w)
		end,
	}
end
