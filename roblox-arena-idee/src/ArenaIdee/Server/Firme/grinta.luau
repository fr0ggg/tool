-- GRINTA (stella O, buff): tiri fuori la grinta e la passi a tutta la squadra, come sempre. In piu' sopra
-- il nemico arrivano da quattro lati quattro MANONE col polsino, come prima di una partita: si impilano
-- una sull'altra, "UNO! DUE! TRE! QUATTRO!", mentre sotto di lui si accende il cerchio. "SQUADRA...":
-- la pila scende e lo schiaccia. Poi "GRINTAAA!": tutte le mani schizzano verso il cielo insieme e lo
-- portano su con loro, tra le scintille.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local RED = Color3.fromRGB(220, 50, 40)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local CALLS = { "UNO!", "DUE!", "TRE!", "QUATTRO!" }

	local function huddle(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or ORANGE
		local c2 = item.colors[2] or RED
		local c = G.fxColor(item.fx, c1)
		local L = 3.3
		local P = S.ground(G.pos(e))
		local hands = {}
		for i = 1, 4 do
			local col = (i % 2 == 1) and c1 or c2
			local a = i * math.pi / 2 + math.pi / 4
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			hands[i] = {
				out = out, r = 10, h = 7 + i * 0.75, lift = 0,
				palm = S.part({ size = Vector3.new(2.6, 0.7, 3), color = col, mat = "Fabric", life = L }),
				thumb = S.part({ size = Vector3.new(0.7, 0.6, 1.4), color = col, mat = "Fabric", life = L }),
				cuff = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.5, 1.5), color = WHITE, mat = "Fabric", life = L }),
			}
		end
		local st = { drop = 0, fly = 0 }
		S.loop(function(dt, t)
			if not hands[1].palm.Parent then
				return false
			end
			for i = 1, 4 do
				local o = hands[i]
				local c0 = P + o.out * o.r + UP * (o.h - st.drop + st.fly * (1 + i * 0.3))
				local cf = CFrame.lookAt(c0, c0 - o.out) * CFrame.Angles(0, 0, math.sin(t * 8 + i) * 0.05)
				local spread = o.out * st.fly * 2
				cf = cf + spread
				o.palm.CFrame = cf * CFrame.new(0, 0, -1.5)
				o.thumb.CFrame = cf * CFrame.new(1.5, 0.1, -1) * CFrame.Angles(0, 0.4, 0)
				o.cuff.CFrame = cf * CFrame.new(0, 0, 0.6) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, L)
		S.say(u.model, "TUTTI INSIEME!", c1, 0.7)
		-- le mani arrivano una alla volta e si impilano
		for i = 1, 4 do
			G.after(0.1 + (i - 1) * 0.3, function()
				if not u.alive then
					return
				end
				local o = hands[i]
				S.anim(0.22, function(a)
					o.r = 10 * (1 - S.ease.out(a)) + 1.4
				end, function()
					S.show("label", P + UP * (o.h + 2.5), { tx = CALLS[i], c = (i % 2 == 1) and c1 or c2, size = 0.7 })
					S.fx("pop", { c = c, pos = P + UP * o.h, r = 1.5 })
				end)
				if i == 1 then
					S.warn(P, 4, 1.4, c)
				end
			end, "grinta mano")
		end
		-- SQUADRA: la pila scende
		G.after(1.3, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 12, "SQUADRA...", c2, 0.5)
			S.anim(0.2, function(a)
				st.drop = 4.6 * a * a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PAT!", c = c1, size = 1 })
				S.shake(P, 0.4)
				S.hit(u, P, 4, 6 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.75, c2)
			end)
		end, "grinta squadra")
		-- GRINTA: tutte su
		G.after(2.3, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 8, { tx = "GRINTAAA!", c = c, size = 1.4 })
			S.show("firework", P + UP * 3, { c = c1, c2 = c2, n = 4 })
			S.show("sparkle", P + UP * 2, { c = c1, n = 12 })
			S.fx("nova", { c = c, pos = P + UP, r = 4.5 })
			S.hit(u, P, 4.5, 8 * k, { knock = 10, up = 45, fx = item.fx, bag = bag })
			S.anim(0.8, function(a)
				st.fly = 18 * S.ease.out(a)
			end)
		end, "grinta su")
		G.after(2.9, function()
			for i = 1, 4 do
				local o = hands[i]
				S.fade(o.palm, 0.3)
				S.fade(o.thumb, 0.3)
				S.fade(o.cuff, 0.3)
			end
		end, "grinta via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				huddle(ps, item)
			end, "grinta")
		end,
	}
end
