-- MASCHERA DA SUPEREROE (stella Q, buff): con la mascherina corri e salti agile come sempre. In piu'
-- l'identita' segreta va protetta: attorno al nemico spuntano da terra quattro SAGOME DI CARTONE di eroi
-- mascherati, tutte uguali: "CHI E' QUELLO VERO?". Marciano in parata attorno a lui saltellando a tempo,
-- "UNO-DUE! UNO-DUE!" (il cerchio e' l'avviso), poi "ALT!": si fermano di colpo e cadono in avanti una dopo
-- l'altra, di faccia su di lui: "PLAF! PLAF! PLAF! PLAF!". Si rialzano, si inchinano e spariscono: "IDENTITA' SALVA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(205, 170, 120)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local GOLD = Color3.fromRGB(245, 200, 60)
	local H = 5
	local R = 5

	local function act(ps, item)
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
		local cBody = item.colors[2] or Color3.fromRGB(210, 50, 50)
		local cMask = item.colors[1] or BLACK
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local cuts = {}
		for i = 1, 4 do
			cuts[i] = {
				body = S.part({ size = Vector3.new(1.8, H - 1.4, 0.2), color = cBody, mat = "Cardboard", life = L }),
				head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = CARD, mat = "Cardboard", life = L }),
				mask = S.part({ size = Vector3.new(1.5, 0.38, 1.5), color = cMask, life = L }),
				badge = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.8, 0.8), color = GOLD, mat = "Metal", life = L }),
				tilt = 0,
			}
		end
		local st = { ang = 0, spd = 0, y = -H, bow = 0, march = 0 }
		S.loop(function(dt, t)
			if not cuts[1].body.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			for i = 1, 4 do
				local cu = cuts[i]
				local a = st.ang + (i - 1) * math.pi / 2
				-- passo di marcia: saltello a tempo e dondolio a destra e sinistra
				local step = math.abs(math.sin(t * 9)) * 0.6 * st.march
				local base = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * (st.y + step)
				local look = Vector3.new(P.X, base.Y, P.Z)
				local wob = math.sin(t * 9) * 0.18 * st.march
				local cf = CFrame.lookAt(base, look) * CFrame.Angles(-(cu.tilt + st.bow), 0, wob)
				cu.body.CFrame = cf * CFrame.new(0, (H - 1.4) / 2, 0)
				cu.head.CFrame = cf * CFrame.new(0, H - 0.7, 0)
				cu.mask.CFrame = cf * CFrame.new(0, H - 0.55, 0)
				cu.badge.CFrame = cf * CFrame.new(0, H - 2.4, 0) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = -H * (1 - S.ease.out(a))
		end)
		S.say(P + UP * 7, "CHI E' QUELLO VERO?", GOLD, 0.9)
		S.warn(P, R + 0.5, 1.3, c)
		st.spd = 2.2
		st.march = 1
		G.after(0.5, function()
			S.show("label", P + UP * 8, { tx = "UNO-DUE! UNO-DUE!", c = cBody, size = 0.9 })
		end, "maschera marcia")
		G.after(1.45, function()
			st.spd = 0
			st.march = 0
			S.show("label", P + UP * 8, { tx = "ALT!", c = GOLD, size = 1.1 })
		end, "maschera alt")
		-- cadono di faccia, una dopo l'altra
		for i = 1, 4 do
			G.after(1.6 + (i - 1) * 0.12, function()
				if not u.alive then
					return
				end
				S.anim(0.22, function(a)
					cuts[i].tilt = (math.pi / 2 - 0.1) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (5 + i * 0.6), { tx = "PLAF!", c = cBody, size = 0.8 + i * 0.1 })
					S.fx("poof", { c = CARD, pos = P + UP, r = 1.5 })
					S.hit(u, P, 3.2, 3 * k, { knock = (i == 4) and 14 or 2, stun = (i == 4) and 0.6 or nil, fx = item.fx, bag = bag })
				end)
			end, "maschera sagoma")
		end
		G.after(2.5, function()
			S.anim(0.3, function(a)
				for i = 1, 4 do
					cuts[i].tilt = (math.pi / 2 - 0.1) * (1 - a)
				end
			end, function()
				S.say(P + UP * 7, "IDENTITA' SALVA!", GOLD, 0.8)
				S.anim(0.3, function(a)
					st.bow = math.sin(a * math.pi) * 0.5
				end)
				for i = 1, 4 do
					for _, p in ipairs({ cuts[i].body, cuts[i].head, cuts[i].mask, cuts[i].badge }) do
						S.fade(p, 0.5)
					end
				end
			end)
		end, "maschera inchino")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				act(ps, item)
			end, "maschera_eroe")
		end,
	}
end
