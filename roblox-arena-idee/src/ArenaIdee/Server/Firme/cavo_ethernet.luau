-- CAVO DI RETE (stella O, move): ti agganci lontano e il cavo ti tira dall'altra parte, come sempre. Ma il
-- cavo resta steso per terra fino al nemico, come sotto ogni scrivania: "CAVO PER TERRA!" (la striscia si
-- accende). Poi si tende di colpo, "INCIAMPO!", e lo fa ruzzolare. La spina torna indietro a frustata, il
-- famoso gancetto di plastica si spezza, "CRAC! IL GANCETTO!", e vola dritto in testa al nemico: "TIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 200, 80)
	local PLASTIC = Color3.fromRGB(225, 235, 240)

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cC = item.colors[1] or Color3.fromRGB(90, 180, 240)
			local c = G.fxColor(item.fx, cC)
			local L = 3
			local cable = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.35, 0.35), color = cC, life = L })
			local plug = S.part({ size = Vector3.new(0.9, 0.7, 1.4), color = PLASTIC, mat = "Glass", transp = 0.3, life = L })
			local pins = S.part({ size = Vector3.new(0.7, 0.15, 0.3), color = GOLD, mat = "Metal", life = L })
			local clip = S.part({ shape = "Wedge", size = Vector3.new(0.5, 0.35, 0.9), color = PLASTIC, life = L })
			local st = { a = nil, b = nil, h = 0.2, wave = 0, clipOn = true }
			S.loop(function(dt, t)
				if not (cable.Parent and u.alive) then
					return false
				end
				if not st.a then
					return true
				end
				local a = st.a + UP * st.h
				local b = st.b + UP * st.h
				local mid = (a + b) / 2 + UP * math.sin(t * 25) * st.wave
				local len = math.max(0.3, (b - a).Magnitude)
				cable.Size = Vector3.new(len, 0.35, 0.35)
				cable.CFrame = CFrame.lookAt(mid, b) * CFrame.Angles(0, math.pi / 2, 0)
				local pc = CFrame.lookAt(b, b + (b - a).Unit)
				plug.CFrame = pc * CFrame.new(0, 0, -0.7)
				pins.CFrame = pc * CFrame.new(0, 0.2, -1.35)
				if st.clipOn then
					clip.CFrame = pc * CFrame.new(0, 0.5, -0.6)
				end
				return true
			end, L)
			local P, d
			-- breve intro: si sceglie il nemico, il cavo si stende per terra fino a dietro di lui
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				local A = S.ground(G.pos(u))
				d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				st.a = A - d * 2
				st.b = P + d * 6
				S.warn(P, 3.5, 0.75, c)
				S.say(P + UP * 5, "CAVO PER TERRA!", cC, 0.7)
			end, "cavo stendi")
			G.after(0.95, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.15, function(a)
					st.h = 0.2 + 1.3 * a
					st.wave = 0.6 * (1 - a)
				end)
				S.show("label", P + UP * 5, { tx = "INCIAMPO!", c = cC, size = 1.2 })
				S.line(u, st.a, st.b, 1.8, 7 * k, { knock = 6, up = 16, stun = 0.5, fx = item.fx, bag = bag })
			end, "cavo inciampo")
			-- la spina torna a frustata e il gancetto si spezza
			local Q
			G.after(1.25, function()
				if not (u.alive and P) then
					return
				end
				local b0 = st.b
				S.anim(0.3, function(a)
					st.b = b0:Lerp(P - d * 1.5, a)
					st.wave = 0.8 * (1 - a)
				end)
				Q = P
				S.warn(Q, 2.8, 0.6, GOLD)
				S.say(plug, "CRAC! IL GANCETTO!", PLASTIC, 0.6)
			end, "cavo frusta")
			G.after(1.55, function()
				if not (u.alive and Q and clip.Parent) then
					return
				end
				st.clipOn = false
				S.fly(clip, clip.Position, Q + UP * 2.5, 0.3, 6, nil, 3)
			end, "cavo gancetto")
			G.after(1.85, function()
				if not (u.alive and Q) then
					return
				end
				S.show("label", Q + UP * 5, { tx = "TIC!", c = GOLD, size = 1 })
				S.show("sparkle", Q + UP * 2.5, { c = GOLD, n = 8 })
				S.hit(u, Q, 2.8, 5 * k, { knock = 4, fx = item.fx, bag = bag })
				local _, list = S.hit(u, Q, 2.8, 0, { bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1)
				end
				S.fade(clip, 0.4)
			end, "cavo tic")
			G.after(2.3, function()
				if plug.Parent then
					S.say(plug, "NON FA PIU' CLIC...", PLASTIC, 0.6)
				end
				S.anim(0.5, function(a)
					st.h = 1.5 - 1.3 * a
				end, function()
					S.fade(cable, 0.2)
					S.fade(plug, 0.2)
					S.fade(pins, 0.2)
				end)
			end, "cavo fine")
		end,
	}
end
