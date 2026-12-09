-- COSTUME DA ROBOT (stella N, buff): la corazza fatta in casa ti protegge come sempre. In piu' ti ritrovi
-- davvero dentro lo scatolone, con il colapasta in testa e l'antenna di cannuccia: "BIP BOP! SONO UN
-- ROBOT!". Accendi la torcia attaccata col nastro, "PIU! PIU!"... ma non succede niente: "...NON FUNZIONA?".
-- Allora "MODALITA' RAZZO!": lo scatolone ti salta via di dosso, vola sul nemico (il cerchio e' l'avviso)
-- e gli cade in testa, "PRESO!", tenendolo chiuso dentro un attimo. Poi le alette si aprono: "TA-DAAN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(195, 150, 95)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local LIGHT = Color3.fromRGB(255, 240, 150)
	local PINK = Color3.fromRGB(255, 120, 160)

	local function suit(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local cC = item.colors[1] or CARD
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, LIGHT)
		local L = 3.6
		local bag = { item = item }
		local box = S.part({ size = Vector3.new(3, 2.6, 2.2), color = cC, mat = "Cardboard", life = L })
		local flapL = S.part({ size = Vector3.new(1.5, 0.08, 2.2), color = cC, mat = "Cardboard", life = L })
		local flapR = S.part({ size = Vector3.new(1.5, 0.08, 2.2), color = cC, mat = "Cardboard", life = L })
		local hat = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.3, 2.2), color = cS, mat = "Metal", life = L })
		local stick = S.part({ size = Vector3.new(0.12, 1.2, 0.12), color = PINK, life = L })
		local bob = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = PINK, neon = true, life = L })
		local torch = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.45, 0.45), color = LIGHT, neon = true, life = L })
		local st = { flying = false, cf = nil, flap = 0, shake = 0 }
		S.loop(function(dt, t)
			if not (box.Parent and u.alive and u.root) then
				return false
			end
			local me = u.root.CFrame
			local head = me * CFrame.new(0, 2.6, 0)
			hat.CFrame = head
			stick.CFrame = head * CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, math.sin(t * 8) * 0.25)
			bob.CFrame = stick.CFrame * CFrame.new(0, 0.7, 0)
			local bcf = st.cf or (me * CFrame.new(0, 0.2, 0))
			bcf = bcf * CFrame.new(math.sin(t * 40) * 0.12 * st.shake, 0, 0)
			box.CFrame = bcf
			local top = bcf * CFrame.new(0, 1.3, 0)
			flapL.CFrame = top * CFrame.new(-1.5, 0, 0) * CFrame.Angles(0, 0, -st.flap) * CFrame.new(0.75, 0, 0)
			flapR.CFrame = top * CFrame.new(1.5, 0, 0) * CFrame.Angles(0, 0, st.flap) * CFrame.new(-0.75, 0, 0)
			if not st.flying then
				torch.CFrame = bcf * CFrame.new(0.6, 0.6, -1.3) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, L)
		S.say(hat, "BIP BOP! SONO UN ROBOT!", cS, 0.9)
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				if e and e.alive then
					P = S.ground(G.pos(e))
				end
				S.fx("line", { c = LIGHT, from = torch.Position, to = P + UP * 2, w = 0.5 })
				S.show("label", P + UP * 5, { tx = "PIU! PIU!", c = LIGHT, size = 0.9 })
			end },
			{ 1.0, function()
				S.say(hat, "...NON FUNZIONA?", cS, 0.6)
				S.fade(torch, 0.3)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				if e and e.alive then
					P = S.ground(G.pos(e))
				end
				S.say(box, "MODALITA' RAZZO!", cC, 0.7)
				S.warn(P, 4, 1.0, c)
				st.shake = 1
			end },
			{ 1.6, function()
				st.shake = 0
				st.flying = true
				local from = box.CFrame
				local A = from.Position
				local B = P + UP * 1.3
				local d = G.flatDir(A, B)
				S.anim(0.7, function(a)
					local p = A:Lerp(B, a) + UP * math.sin(a * math.pi) * 8
					st.cf = CFrame.lookAt(p, p + d) * CFrame.Angles(-math.pi * 2 * a, 0, 0)
				end)
			end },
			{ 2.3, function()
				st.cf = CFrame.new(P + UP * 1.3)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PRESO!", c = cC, size = 1.3 })
				S.fx("poof", { c = cC, pos = P + UP, r = 3 })
				S.shake(P, 0.3)
				S.hit(u, P, 4, 8 * k, { knock = 6, stun = 1, fx = item.fx, bag = bag })
				st.shake = 0.6
			end },
			{ 3.0, function()
				st.shake = 0
				S.anim(0.3, function(a)
					st.flap = a * 2.2
				end)
				S.show("confetti", P + UP * 3, { c = cC, c2 = PINK, n = 14 })
				S.show("label", P + UP * 6, { tx = "TA-DAAN!", c = PINK, size = 1.1 })
				for _, p in ipairs({ box, flapL, flapR, hat, stick, bob }) do
					S.fade(p, 0.45)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				suit(ps, item)
			end, "costume robot")
		end,
	}
end
