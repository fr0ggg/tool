-- CHITARRA IMMAGINARIA (stella P, aura): la chitarra che non c'e' ma da' la scossa vera resta. In piu' per
-- terra si disegna a puntini il CAVO immaginario, da te fino a un AMPLI immaginario dietro al nemico (solo
-- i contorni luminosi): "ATTENTO AL CAVO!" (la riga di puntini e il cerchio sono l'avviso). Tu fai il
-- grande salto da rockstar, "SALTO!", il cavo si tende di colpo e il nemico ci inciampa: "INCIAMPATO!".
-- Mentre e' per aria l'ampli che non c'e' suona l'accordo finale verso di te: "WAAANG!", e lo travolge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NEON = Color3.fromRGB(255, 240, 70)
	local ND = 10

	local function air(ps, item)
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
		local cN = item.colors[1] or NEON
		local c = G.fxColor(item.fx, cN)
		local me = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local amp = P + d * 4.5
		local L = 3.1
		-- il cavo a puntini
		local dots = {}
		local span = (amp - me).Magnitude
		for i = 1, ND do
			local q = me:Lerp(amp, i / (ND + 1)) + UP * 0.15
			dots[i] = { p = S.part({ size = Vector3.new(0.3, 0.2, 0.9), color = cN, neon = true, transp = 1, life = L, cf = CFrame.lookAt(q, q + d) }), q = q }
		end
		-- l'ampli immaginario: solo quattro spigoli
		local edges = {}
		local ac = CFrame.lookAt(amp + UP * 2.5, amp + UP * 2.5 - d)
		local spec = { { 0, 2.4, 0, 4, 0.2 }, { 0, -2.4, 0, 4, 0.2 }, { 2, 0, 0, 0.2, 5 }, { -2, 0, 0, 0.2, 5 } }
		for i = 1, 4 do
			local s = spec[i]
			edges[i] = S.part({ size = Vector3.new(s[4], s[5], 0.2), color = cN, neon = true, transp = 1, life = L, cf = ac * CFrame.new(s[1], s[2], s[3]) })
		end
		local cone = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6, 2.6), color = cN, neon = true, transp = 1, life = L, cf = ac * CFrame.Angles(0, math.pi / 2, 0) })
		S.say(u.model, "CHITARRA? QUALE CHITARRA?", cN, 0.8)
		S.show("glyphs", G.pos(u) + UP * 3, { tx = "~", c = cN, mode = "spin", n = 4 })
		for i = 1, ND do
			G.after(0.05 * i, function()
				if dots[i].p.Parent then
					dots[i].p.Transparency = 0.2
				end
			end, "chitarra puntini")
		end
		G.after(0.35, function()
			for i = 1, 4 do
				edges[i].Transparency = 0.3
			end
			cone.Transparency = 0.5
			S.say(P + UP * 8, "ATTENTO AL CAVO!", cN, 0.8)
			S.warn(P, 4, 0.9, c)
		end, "chitarra ampli")
		G.after(0.9, function()
			if not u.alive then
				return
			end
			S.say(u.model, "SALTO!", cN, 0.5)
			S.fx("jump", { c = cN, pos = G.pos(u) })
		end, "chitarra salto")
		-- il cavo si tende: inciampa!
		G.after(1.28, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				for i = 1, ND do
					local q = dots[i].q
					local lift = 1.6 * math.sin(i / (ND + 1) * math.pi) * a
					if dots[i].p.Parent then
						dots[i].p.CFrame = CFrame.lookAt(q + UP * lift, q + UP * lift + d)
					end
				end
			end)
			S.show("label", P + UP * 6, { tx = "INCIAMPATO!", c = cN, size = 1.1 })
			S.hit(u, P, 4, 6 * k, { knock = 6, up = 15, fx = item.fx, bag = bag })
			S.warn(amp - d * 5, 5, 0.7, c)
			for i = 1, 4 do
				edges[i].Transparency = 0
			end
			cone.Transparency = 0.1
		end, "chitarra inciampo")
		-- l'ampli che non c'e' suona l'accordo finale
		G.after(2, function()
			if not u.alive then
				return
			end
			S.show("label", amp + UP * 7, { tx = "WAAANG!", c = c, size = 1.5 })
			S.show("ring", amp + UP * 2.5, { c = c, n = 3 })
			S.fx("cone", { c = c, dir = -d, from = amp + UP * 2, range = 11 })
			S.cone(u, amp, -d, 11, 70, 7 * k, { knock = 34, up = 4, fx = item.fx, bag = bag })
			S.anim(0.4, function(a)
				for i = 1, 4 do
					local s = spec[i]
					edges[i].CFrame = ac * CFrame.new(s[1] * (1 + 0.2 * math.sin(a * 20)), s[2] * (1 + 0.2 * math.sin(a * 20)), s[3])
				end
			end)
		end, "chitarra accordo")
		G.after(2.7, function()
			for i = 1, ND do
				S.fade(dots[i].p, 0.3)
			end
			for i = 1, 4 do
				S.fade(edges[i], 0.3)
			end
			S.fade(cone, 0.3)
		end, "chitarra via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				air(ps, item)
			end, "chitarra")
		end,
	}
end
