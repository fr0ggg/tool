-- DANZA CLASSICA (stella P, buff): i salti leggeri e la corsa in punta di piedi restano. In piu' attorno al
-- nemico spunta da terra la SBARRA della scuola di danza e una voce conta "E UNO... E DUE...". "PLIE'!": la
-- sbarra si piega giu' e lo schiaccia piano; "RELEVE'!": si rialza e lo tira su in punta di piedi. Poi da
-- dietro la sbarra sale una gamba gigante con la scarpetta rosa: "GRAN BATTEMENT!", un calcio altissimo ad
-- arco (il cerchio e' l'avviso) che lo spedisce in aria. Alla fine la sbarra fa l'inchino: "RIVERENZA".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(205, 160, 105)
	local PINK = Color3.fromRGB(255, 185, 205)
	local TIGHTS = Color3.fromRGB(250, 245, 245)

	local function barre(ps, item)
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
		local cP = item.colors[1] or PINK
		local cT = item.colors[2] or TIGHTS
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local posts = {}
		for i = 1, 2 do
			posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.5, 0.5), color = WOOD, mat = "Wood", life = L })
		end
		local rail = S.part({ shape = "Cylinder", size = Vector3.new(8, 0.45, 0.45), color = WOOD, mat = "Wood", life = L })
		local leg = S.part({ shape = "Cylinder", size = Vector3.new(7, 1.1, 1.1), color = cT, mat = "Fabric", transp = 1, life = L })
		local shoe = S.part({ size = Vector3.new(1.3, 1.1, 2.2), color = cP, mat = "Fabric", transp = 1, life = L })
		-- st.rise = quanto e' uscita da terra, st.dip = piega della sbarra, st.kick = angolo della gamba
		local st = { rise = 0, dip = 0, bow = 0, kick = -1 }
		local hip = P + d * 3.5
		S.loop(function(dt, t)
			if not rail.Parent then
				return false
			end
			local y = -4 + 4 * st.rise
			for i = 1, 2 do
				local s = (i == 1) and 4 or -4
				posts[i].CFrame = CFrame.new(P + side * s + UP * (y + 2)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local railH = y + 3.6 - st.dip
			rail.CFrame = CFrame.lookAt(P + UP * railH, P + UP * railH + side) * CFrame.Angles(st.bow, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			if st.kick >= 0 then
				-- la gamba ruota attorno all'anca (dietro il nemico) e calcia verso l'alto passando su di lui
				local ang = -math.pi / 2 + st.kick * math.pi * 0.9
				local dirL = (-d * math.cos(ang) + UP * math.sin(ang))
				local mid = hip + dirL * 3.5
				leg.CFrame = CFrame.lookAt(mid, mid + dirL) * CFrame.Angles(0, math.pi / 2, 0)
				shoe.CFrame = CFrame.lookAt(hip + dirL * 7.4, hip + dirL * 9)
			end
			return true
		end, L)
		S.warn(P, 4, 0.8, c)
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(P + UP * 8, "E UNO... E DUE...", cP, 0.7)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PLIE'!", c = cP, size = 1 })
				S.anim(0.2, function(a)
					st.dip = 2.2 * a
				end)
				S.hit(u, P, 4, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "RELEVE'!", c = cT, size = 1 })
				S.anim(0.2, function(a)
					st.dip = 2.2 * (1 - a) - 1.2 * a
				end)
				S.hit(u, P, 4, 0, { knock = 0, up = 10, bag = bag })
				S.warn(P, 4, 0.8, c)
				st.kick = 0
				leg.Transparency = 0
				shoe.Transparency = 0
				S.show("smoke", hip, { c = cT, n = 3 })
			end },
			{ 1.6, function()
				S.say(P + UP * 9, "GRAN BATTEMENT!", cP, 0.7)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				local done = false
				S.anim(0.3, function(a)
					st.kick = a
					if a > 0.45 and not done then
						done = true
						S.show("label", P + UP * 6, { tx = "HOPLA'!", c = cP, size = 1.3 })
						S.show("ring", P, { c = cP, r = 7 })
						S.show("confetti", P + UP * 4, { c = cP, c2 = cT, n = 12 })
						S.hit(u, P, 4, 9 * k, { knock = 14, up = 16, fx = item.fx, bag = bag })
					end
				end)
			end },
			{ 2.55, function()
				S.say(P + UP * 6, "RIVERENZA", cT, 0.6)
				S.anim(0.3, function(a)
					st.bow = 0.6 * a
					st.dip = -1.2 + 2 * a
				end)
				S.fade(leg, 0.3)
				S.fade(shoe, 0.3)
			end },
			{ 2.9, function()
				S.fade(rail, 0.3)
				for i = 1, 2 do
					S.fade(posts[i], 0.3)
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
			barre(ps, item)
		end,
	}
end
