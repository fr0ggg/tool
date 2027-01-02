-- INDOVINO MECCANICO (stella O, buff): la vittoria predetta a te e ai tuoi amici resta. In piu' accanto a te
-- spunta la cabina dell'automa di latta (senza monete: basta la leva). "TIRA LA LEVA!": la testa gira, gli
-- occhi lampeggiano, "BZZ... CLIC CLIC..." ed esce un bigliettino con una previsione buffa, sempre una di
-- tre: una pentola, un'anguria o uno scarpone IN TESTA al nemico. E si avvera subito (il cerchio e'
-- l'avviso): "SI E' AVVERATO!". Il secondo biglietto e' per te: "TU STARAI BENISSIMO!" e ti senti meglio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(235, 190, 60)
	local GLASS = Color3.fromRGB(200, 230, 255)
	local PAPER = Color3.fromRGB(250, 245, 225)
	local FATES = {
		{ "PREVEDO: UNA PENTOLA IN TESTA!", Vector3.new(2.6, 2.2, 2.2), Color3.fromRGB(120, 125, 135), "Cylinder", "DONG!" },
		{ "PREVEDO: UN'ANGURIA DAL CIELO!", Vector3.new(3, 2.4, 2.4), Color3.fromRGB(40, 150, 60), "Ball", "SPLOF!" },
		{ "PREVEDO: UNO SCARPONE VOLANTE!", Vector3.new(1.6, 1.6, 3.2), Color3.fromRGB(120, 75, 40), nil, "PESTONE!" },
	}
	local turn = 0

	local function fortune(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		turn = turn % #FATES + 1
		local f = FATES[turn]
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or Color3.fromRGB(130, 60, 190)
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local look = S.dir(u)
		local side = Vector3.new(-look.Z, 0, look.X)
		local B = S.ground(G.pos(u) + side * 4.5)
		local L = 3.4
		local box = S.part({ size = Vector3.new(3, 4, 3), color = cP, cf = S.face(B + UP * 2, look), life = L })
		local glass = S.part({ size = Vector3.new(2.8, 2.8, 2.8), color = GLASS, mat = "Glass", transp = 0.6, cf = S.face(B + UP * 5.4, look), life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = cG, mat = "Metal", life = L })
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = c, neon = true, life = L })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = c, neon = true, life = L })
		local lever = S.part({ size = Vector3.new(0.3, 2, 0.3), color = cG, mat = "Metal", life = L })
		local ticket = S.part({ size = Vector3.new(1.2, 0.08, 0.2), color = PAPER, life = L })
		local st = { yaw = 0, lev = 0, tk = 0, blink = false }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local hc = S.face(B + UP * 5.3, look) * CFrame.Angles(0, st.yaw, 0)
			head.CFrame = hc
			local on = not (st.blink and math.floor(t * 10) % 2 == 0)
			eyeL.Transparency = on and 0 or 1
			eyeR.Transparency = on and 0 or 1
			eyeL.CFrame = hc * CFrame.new(-0.35, 0.2, -0.75)
			eyeR.CFrame = hc * CFrame.new(0.35, 0.2, -0.75)
			lever.CFrame = S.face(B + UP * 3.2, look) * CFrame.new(1.7, 0, 0) * CFrame.Angles(-st.lev, 0, 0) * CFrame.new(0, 0.9, 0)
			ticket.Size = Vector3.new(1.2, 0.08, 0.2 + st.tk * 1.8)
			ticket.CFrame = S.face(B + UP * 2.6, look) * CFrame.new(0, 0, -1.5 - st.tk * 0.9)
			return true
		end, L)
		S.fx("spawn", { c = cG, pos = B, r = 2.5 })
		S.say(head, "TIRA LA LEVA! E' GRATIS!", cG, 0.6)
		local P
		S.seq({
			{ 0.3, function()
				S.anim(0.25, function(a)
					st.lev = 1.1 * math.sin(a * math.pi)
				end)
			end },
			{ 0.5, function()
				st.blink = true
				S.show("label", B + UP * 8, { tx = "BZZ... CLIC CLIC...", c = cP, size = 0.7 })
				S.anim(0.6, function(a)
					st.yaw = math.sin(a * math.pi * 3) * 0.8
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				st.blink = false
				S.anim(0.3, function(a)
					st.tk = a
				end)
				S.say(ticket, f[1], cP, 0.9)
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				S.warn(P, 3.4, 1.0, c)
			end },
			{ 1.75, function()
				if not P then
					return
				end
				local thing = S.part({ shape = f[4], size = f[2], color = f[3], mat = "SmoothPlastic", life = 1.4 })
				S.fly(thing, P + UP * 16, P + UP * 2, 0.25, 0, nil, 1)
				G.after(0.9, function()
					S.fade(thing, 0.3)
				end, "indovino oggetto via")
			end },
			{ 2.0, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 6, { tx = f[5], c = f[3], size = 1.2 })
				S.fx("thud", { pos = P, r = 3.4 })
				S.hit(u, P, 3.4, 9 * k, { knock = 8, stun = 0.9, fx = item.fx, bag = bag })
				S.say(P + UP * 8, "SI E' AVVERATO!", cG, 0.7)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				st.tk = 0
				S.anim(0.25, function(a)
					st.tk = a
				end)
				S.say(ticket, "TU STARAI BENISSIMO!", cG, 0.7)
				S.show("sparkle", u.model, { c = cG, n = 8 })
				G.heal(u, 5 * k)
			end },
			{ 3.0, function()
				S.fx("poof", { c = cP, pos = B + UP * 2, r = 2.5 })
				S.fade(box, 0.3)
				S.fade(glass, 0.3)
				S.fade(head, 0.3)
				S.fade(lever, 0.3)
				S.fade(ticket, 0.3)
				S.remove(eyeL, 0.1)
				S.remove(eyeR, 0.1)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				fortune(ps, item)
			end, "indovino_meccanico")
		end,
	}
end
