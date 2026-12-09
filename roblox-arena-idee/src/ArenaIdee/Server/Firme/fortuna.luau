-- FORTUNA (stella E, potere): l'aura normale resta. In piu' sopra la tua testa gira un quadrifoglio e
-- tutto attorno piove: dove sta per cadere qualcosa si accende un cerchietto. Le MONETE d'oro cadono
-- verso i nemici e restano per terra luccicanti: chi le pesta fa uno SCIVOLONE e vola via. Le STELLINE
-- cadono vicino a te e ti vengono incontro: ognuna che tocchi ti ridà un po' di vita ("+").
-- Alla fine il quadrifoglio gira fortissimo: "JACKPOT!" e una moneta gigante cade sul nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 50)
	local STAR = Color3.fromRGB(255, 250, 150)

	local function luck(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, GOLD)
		local clover = S.model(item, { height = 1.8 })
		S.remove(clover, 4.6)
		local spinV = 2
		local coins, stars = {}, {}
		S.say(u.model, "OGGI MI SENTO FORTUNATO!", c, 1.2)
		S.loop(function(dt, t)
			if not (u.alive and u.root and clover.Parent) or t > 4.4 then
				return false
			end
			local me = G.pos(u)
			S.place(clover, CFrame.new(me + UP * (4.5 + math.sin(t * 3) * 0.2)) * CFrame.Angles(0, t * spinV, 0))
			for i = #coins, 1, -1 do
				local cn = coins[i]
				if not cn.Parent then
					table.remove(coins, i)
				else
					local n, list = S.hit(u, cn.Position, 2.2, 4 * k, { knock = 10, up = 25, stun = 0.4, fx = item.fx, bag = bag })
					if n > 0 then
						for j = 1, #list do
							local o = list[j].u
							local ang = math.random() * math.pi * 2
							G.knock(o, Vector3.new(math.cos(ang), 0, math.sin(ang)) * 35)
							S.say(G.pos(o) + UP * 3, "SCIVOLONE!", c, 0.8)
						end
						S.remove(cn)
						table.remove(coins, i)
					end
				end
			end
			for i = #stars, 1, -1 do
				local st = stars[i]
				if not st.Parent then
					table.remove(stars, i)
				else
					local d = me - st.Position
					d = Vector3.new(d.X, 0, d.Z)
					if d.Magnitude < 2.2 then
						G.heal(u, 4, u)
						S.show("glyphs", u, { tx = "+", c = STAR, n = 3, mode = "rise" })
						S.remove(st)
						table.remove(stars, i)
					else
						st.CFrame = CFrame.new(st.Position + d.Unit * math.min(d.Magnitude, 6 * dt)) * CFrame.Angles(0, t * 4, 0)
					end
				end
			end
			return true
		end, 4.5)
		-- la pioggia: dispari = moneta sul nemico, pari = stellina vicino a te
		for i = 1, 10 do
			G.after(0.2 + i * 0.25, function()
				if not (u.alive and u.root) then
					return
				end
				local me = G.pos(u)
				local isCoin = i % 2 == 1
				local e = isCoin and S.enemy(u, 22)
				local pos
				if e then
					pos = S.ground(G.pos(e) + Vector3.new(math.random(-20, 20) / 10, 0, math.random(-20, 20) / 10))
				else
					local a = math.random() * math.pi * 2
					local r = isCoin and 6 + math.random() * 5 or 2.5 + math.random() * 3
					pos = S.ground(me + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r))
				end
				S.warn(pos, 1.8, 0.6, isCoin and c or STAR)
				local p = S.part({ size = isCoin and Vector3.new(0.25, 1.4, 1.4) or Vector3.new(0.9, 0.9, 0.9), shape = isCoin and "Cylinder" or "Ball", color = isCoin and c or STAR, neon = not isCoin, mat = isCoin and "Metal" or nil, life = 4 })
				S.fly(p, pos + UP * 14, pos + UP * 0.3, 0.6, 0, function()
					if not p.Parent then
						return
					end
					p.CFrame = CFrame.new(pos + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
					if isCoin then
						coins[#coins + 1] = p
						S.show("sparkle", pos, { c = c, n = 4, r = 1 })
					else
						stars[#stars + 1] = p
					end
				end, isCoin and 2 or 0)
			end, "pioggia fortuna")
		end
		-- JACKPOT
		G.after(3, function()
			if not (u.alive and clover.Parent) then
				return
			end
			spinV = 18
			local e = S.enemy(u, 25)
			local pos = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + S.dir(u, ps.aim) * 8)
			S.warn(pos, 4, 0.8, c)
			S.show("label", G.pos(u) + UP * 7, { tx = "JACKPOT!", c = c })
			local big = S.part({ size = Vector3.new(0.6, 5, 5), shape = "Cylinder", color = c, mat = "Metal", life = 2.2 })
			S.fly(big, pos + UP * 22, pos + UP * 2.5, 0.8, 0, function()
				if not u.alive then
					return
				end
				S.hit(u, pos, 4, 8 * k, { knock = 40, up = 30, fx = item.fx, bag = bag })
				S.show("confetti", pos + UP * 3, { c = c, c2 = STAR, n = 20 })
				S.shake(pos, 1)
				S.fade(big, 0.8)
			end, 3)
		end, "jackpot")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			luck(ps, item)
		end,
	}
end
