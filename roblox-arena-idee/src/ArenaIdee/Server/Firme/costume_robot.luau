-- COSTUME DA ROBOT (stella N, buff): la corazza fatta in casa ti protegge come sempre. In piu' ti ritrovi
-- davvero dentro lo scatolone, con il colapasta in testa e l'antenna di cannuccia: "BIP BOP! SONO UN
-- ROBOT!". Accendi la torcia attaccata col nastro, "PIU! PIU!"... ma non succede niente. Allora parte il
-- conto alla rovescia: "AUTODISTRUZIONE IN 3... 2... 1..." (il cerchio e' l'avviso) e lo scatolone trema
-- tutto... "SCHERZONE!": le alette si spalancano verso il nemico e sparano un cannone di CORIANDOLI.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(195, 150, 95)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local LIGHT = Color3.fromRGB(255, 240, 150)
	local PINK = Color3.fromRGB(255, 120, 160)
	local CONF = { Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 220, 60), Color3.fromRGB(90, 200, 255), Color3.fromRGB(120, 230, 120) }

	local function suit(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local cC = item.colors[1] or CARD
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, PINK)
		local L = 3.4
		local bag = { item = item }
		local box = S.part({ size = Vector3.new(3, 2.6, 2.2), color = cC, mat = "Cardboard", life = L })
		local flapL = S.part({ size = Vector3.new(1.5, 0.08, 2.2), color = cC, mat = "Cardboard", life = L })
		local flapR = S.part({ size = Vector3.new(1.5, 0.08, 2.2), color = cC, mat = "Cardboard", life = L })
		local hat = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.3, 2.2), color = cS, mat = "Metal", life = L })
		local stick = S.part({ size = Vector3.new(0.12, 1.2, 0.12), color = PINK, life = L })
		local bob = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = PINK, neon = true, life = L })
		local torch = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.45, 0.45), color = LIGHT, neon = true, life = L })
		-- d: dove guarda lo scatolone; flap: apertura alette; shake: tremarella; bow: inchino in avanti
		local st = { d = nil, flap = 0, shake = 0, bow = 0 }
		S.loop(function(dt, t)
			if not (box.Parent and u.alive and u.root) then
				return false
			end
			local me = u.root.CFrame
			if st.d then
				me = S.face(u.root.Position, st.d)
			end
			local head = me * CFrame.new(0, 2.6, 0)
			hat.CFrame = head
			stick.CFrame = head * CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, math.sin(t * 8) * (0.25 + st.shake))
			bob.CFrame = stick.CFrame * CFrame.new(0, 0.7, 0)
			local bcf = me * CFrame.new(math.sin(t * 40) * 0.15 * st.shake, 0.2, 0) * CFrame.Angles(-st.bow, 0, 0)
			box.CFrame = bcf
			local top = bcf * CFrame.new(0, 1.3, 0)
			flapL.CFrame = top * CFrame.new(-1.5, 0, 0) * CFrame.Angles(0, 0, -st.flap) * CFrame.new(0.75, 0, 0)
			flapR.CFrame = top * CFrame.new(1.5, 0, 0) * CFrame.Angles(0, 0, st.flap) * CFrame.new(-0.75, 0, 0)
			torch.CFrame = bcf * CFrame.new(0.6, 0.6, -1.3) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, L)
		S.say(hat, "BIP BOP! SONO UN ROBOT!", cS, 0.9)
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		S.seq({
			{ 0.5, function()
				if e and e.alive then
					P = S.ground(G.pos(e))
				end
				S.show("label", P + UP * 5, { tx = "PIU! PIU!", c = LIGHT, size = 0.9 })
			end },
			{ 0.85, function()
				S.say(hat, "...NON FUNZIONA?", cS, 0.5)
				S.fade(torch, 0.3)
			end },
			{ 1.1, function()
				if not (u.alive and u.root) then
					return
				end
				if e and e.alive then
					P = S.ground(G.pos(e))
				end
				st.d = G.flatDir(u.root.Position, P)
				if st.d.Magnitude < 0.1 then
					st.d = S.dir(u, nil)
				end
				S.say(box, "AUTODISTRUZIONE!", Color3.fromRGB(255, 80, 60), 0.6)
				S.show("count", box, { n = 3, dur = 1.1, tx = "SCHERZONE!", c = Color3.fromRGB(255, 80, 60), c2 = PINK })
				S.warn(P, 4.5, 1.1, c)
				S.anim(1.0, function(a)
					st.shake = a
				end)
			end },
			{ 2.15, function()
				st.shake = 0
				if not (u.alive and u.root) then
					return
				end
				S.anim(0.15, function(a)
					st.flap = a * 2.4
					st.bow = a * 0.5
				end)
				local from = box.Position + UP * 1.4
				for i = 1, 8 do
					local sq = S.part({ size = Vector3.new(0.5, 0.06, 0.5), color = CONF[(i - 1) % 4 + 1], neon = true, life = 1.2 })
					local a = i * 0.8
					S.fly(sq, from, P + Vector3.new(math.cos(a) * 2.5, 2 + (i % 3), math.sin(a) * 2.5), 0.3, 2, function()
						S.fade(sq, 0.5)
					end, 3)
				end
				S.show("confetti", P + UP * 3, { c = cC, c2 = PINK, n = 22 })
				S.show("label", P + UP * 6, { tx = "CORIANDOLI!", c = PINK, size = 1.3 })
				S.shake(P, 0.3)
				S.cone(u, u.root.Position, st.d, 24, 40, 9 * k, { knock = 20, up = 6, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				S.anim(0.3, function(a)
					st.bow = 0.5 * (1 - a)
				end)
				S.say(hat, "BIP! FUNZIONA!", cS, 0.5)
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
