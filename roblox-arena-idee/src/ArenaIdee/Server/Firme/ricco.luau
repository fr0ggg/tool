-- RICCO (stella G, sparo): le manciate di monete partono come sempre. Al primo colpo e poi ogni tre
-- "LO COMPRO!": sopra il nemico piu' vicino dondola un cartellino del prezzo e parte l'asta, con le cifre
-- che salgono "100!... 10.000!... UN MILIONE!" (cerchio d'oro a terra). "COMPRATO!": dal cielo gli
-- piomba addosso un pacco regalo d'oro col fiocco verde, che poi scoppia in una pioggia di banconote.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 50)
	local GREEN = Color3.fromRGB(60, 170, 80)
	local PAPER = Color3.fromRGB(250, 245, 225)
	local BIDS = { "100!", "10.000!", "UN MILIONE!" }

	local function buy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local c2 = item.colors[2] or GREEN
		local P = S.ground(G.pos(e))
		S.say(u.model, "LO COMPRO!", c, 0.8)
		-- il cartellino che dondola sopra il nemico
		local tag = S.part({ size = Vector3.new(2.6, 1.4, 0.2), color = PAPER, life = 1.6 })
		local hole = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = c, neon = true, life = 1.6 })
		local str = S.part({ size = Vector3.new(0.08, 2, 0.08), color = c, life = 1.6 })
		local anchor = P + UP * 10
		S.anim(1.3, function(a)
			if not tag.Parent then
				return
			end
			local sw = math.sin(a * 18) * 0.5
			local cf = CFrame.new(anchor) * CFrame.Angles(0, a * 6, sw)
			str.CFrame = cf * CFrame.new(0, -1, 0)
			tag.CFrame = cf * CFrame.new(0, -2.6, 0) * CFrame.Angles(0, 0, math.rad(20))
			hole.CFrame = cf * CFrame.new(0, -2, 0)
		end, function()
			S.remove(tag)
			S.remove(hole)
			S.remove(str)
		end)
		S.warn(P, 4, 1.35, c)
		for i = 1, 3 do
			G.after(0.1 + (i - 1) * 0.4, function()
				S.say(anchor + UP * 1, BIDS[i], c, 0.45)
			end, "asta")
		end
		-- il pacco d'oro cade dal cielo
		G.after(1.0, function()
			if not u.alive then
				return
			end
			local box = S.part({ size = Vector3.new(5, 5, 5), color = c, mat = "Metal", life = 2.4 })
			local r1 = S.part({ size = Vector3.new(5.2, 5.2, 1), color = c2, life = 2.4 })
			local r2 = S.part({ size = Vector3.new(1, 5.2, 5.2), color = c2, life = 2.4 })
			local bow = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.2, 2.2), color = c2, life = 2.4 })
			local all = { box, r1, r2, bow }
			S.anim(0.35, function(a)
				local p = P + UP * (2.5 + 22 * (1 - a * a))
				for i = 1, 3 do
					if all[i].Parent then
						all[i].CFrame = CFrame.new(p)
					end
				end
				if bow.Parent then
					bow.CFrame = CFrame.new(p + UP * 3)
				end
			end, function()
				S.show("label", P + UP * 8, { tx = "COMPRATO!", c = c, size = 1.5 })
				S.shake(P, 1)
				S.hit(u, P, 4, 10 * k, { knock = 10, stun = 1.1, fx = item.fx, bag = bag })
				S.warn(P, 5, 0.7, c2)
			end)
			-- scoppia in banconote
			G.after(1.05, function()
				for i = 1, #all do
					S.remove(all[i])
				end
				if not u.alive then
					return
				end
				S.fx("pop", { c = c2, pos = P + UP * 2.5, r = 5 })
				S.show("confetti", P + UP * 3, { c = c2, c2 = PAPER, n = 30, r = 6 })
				S.fx("coins", { pos = P + UP * 2 })
				S.say(P + UP * 4, "CHE AFFARE!", c, 0.8)
				S.hit(u, P, 5, 4 * k, { knock = 45, up = 20, fx = item.fx, bag = bag })
			end, "pacco")
		end, "pacco cade")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			buy(ps, item)
		end,
	}
end
