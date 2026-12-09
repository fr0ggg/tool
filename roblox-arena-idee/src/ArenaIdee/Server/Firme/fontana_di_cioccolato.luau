-- FONTANA DI CIOCCOLATO (stella P, beam): il getto di cioccolato che incolla resta. Al primo colpo e poi ogni
-- quarto, sopra il nemico spunta una fontana a tre piani (il cerchio e' l'avviso): "CIOCCOLATO CALDO!", e una
-- tenda di cioccolato gli scende addosso tutta intorno. Il nemico resta RICOPERTO come una fragola: il guscio
-- marrone si indurisce, "SI INDURISCE...", lui non si muove piu'... finche' "CRACK!": il guscio scoppia in
-- scaglie di cioccolato che volano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHOC = Color3.fromRGB(95, 55, 30)
	local DARK = Color3.fromRGB(60, 32, 18)
	local SILVER = Color3.fromRGB(215, 215, 225)

	local function fountain(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		w.chocT = G.now() + 3.6
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CHOC
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local H = 11
		-- tre piatti d'argento sempre piu' piccoli verso l'alto, con la colonnina in mezzo
		local tiers = {}
		for i = 1, 3 do
			local r = 7 - i * 1.6
			tiers[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, r, r), color = SILVER, mat = "Metal", life = L })
		end
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = SILVER, mat = "Metal", life = L })
		local curtain = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 5.5, 5.5), color = cC, transp = 0.25, life = L })
		local shell = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cD, transp = 1, life = L })
		local st = { y = H + 8, flow = 0, shell = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and pole.Parent) then
				return false
			end
			local base = P + UP * st.y
			for i = 1, 3 do
				local wob = math.sin(t * 6 + i) * 0.05
				tiers[i].CFrame = CFrame.new(base + UP * (i * 1.3)) * CFrame.Angles(wob, t * 0.8, math.pi / 2)
			end
			pole.CFrame = CFrame.new(base + UP * 2.6) * CFrame.Angles(0, 0, math.pi / 2)
			-- la tenda scende dal piatto piu' basso fino a terra
			local len = math.max(0.1, (st.y + 1) * st.flow)
			curtain.Size = Vector3.new(len, 5.5, 5.5)
			curtain.CFrame = CFrame.new(base + UP * (1.3 - len / 2)) * CFrame.Angles(0, t * 3, math.pi / 2)
			if st.shell > 0 then
				local s = 5.2 * st.shell
				shell.Size = Vector3.new(s, s * 1.2, s)
				shell.Transparency = 0.05
				shell.CFrame = CFrame.new(P + UP * 2.8)
			end
			return u.alive
		end, L)
		S.anim(0.45, function(a)
			st.y = H + 8 * (1 - S.ease.back(a))
		end)
		S.warn(P, 3.2, 0.8, c)
		S.say(P + UP * (H + 6), "CIOCCOLATO CALDO!", cC, 0.8)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.flow = a
				end)
				S.show("label", P + UP * 8, { tx = "SPLOSH!", c = cC, size = 1.1 })
				S.hit(u, P, 3.2, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.anim(0.35, function(a)
					st.flow = 1 - a
				end)
				S.anim(0.3, function(a)
					st.shell = a
				end)
				S.say(P + UP * 7, "SI INDURISCE...", cD, 0.9)
				S.hit(u, P, 3.2, 2 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 1, c)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.fade(shell, 0.1)
				S.show("label", P + UP * 7, { tx = "CRACK!", c = cD, size = 1.5 })
				S.show("props", P + UP * 3, { mode = "wedge", c = cD, c2 = cC, n = 10, size = 0.8 })
				S.shake(P, 0.6)
				S.hit(u, P, 4.5, 8 * k, { knock = 14, up = 10, fx = item.fx, bag = bag })
				S.anim(0.5, function(a)
					st.y = H + 10 * a * a
				end)
			end },
			{ 2.9, function()
				for i = 1, 3 do
					S.fade(tiers[i], 0.3)
				end
				S.fade(pole, 0.3)
				S.fade(curtain, 0.3)
			end },
			{ 3.3, function()
				st.on = false
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.chocT or 0) then
				return
			end
			fountain(ps, item, w)
		end,
	}
end
