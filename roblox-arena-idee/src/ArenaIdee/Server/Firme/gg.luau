-- GG (stella D, potere): oltre ai fuochi di festa che curano, sopra di te si apre un fumetto gigante
-- "GG". Un anello d'oro (avviso) richiama i nemici vicini per sportivita': vengono tirati verso di te
-- ("GG!"). Poi stringi la mano a uno alla volta: un braccio dorato si allunga (cerchio d'avviso sotto
-- di lui, 0,6 s), la stretta e' elettrica "BZZT!" e lo fa volare via. Finale: fuochi d'artificio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local SKIN = Color3.fromRGB(255, 205, 160)

	local function shake(u, item, t, idx, bag, k, c)
		local lock = S.ground(G.pos(t))
		S.warn(lock, 3.5, 0.6, c)
		S.show("label", t, { tx = "STRETTA DI MANO?", c = GOLD })
		local arm = S.part({ size = Vector3.new(0.6, 0.6, 0.2), color = SKIN, life = 1.4 })
		local hand = S.part({ size = Vector3.new(1.2, 1.2, 1.2), color = SKIN, life = 1.4 })
		S.anim(0.6, function(a)
			if not (u.alive and u.root and arm.Parent) then
				return
			end
			local from = u.root.Position + UP * 0.5
			local to = from:Lerp(lock + UP * 2.5, S.ease.out(a))
			local len = math.max(0.2, (to - from).Magnitude)
			arm.Size = Vector3.new(0.6, 0.6, len)
			arm.CFrame = CFrame.lookAt((from + to) / 2, to)
			hand.CFrame = CFrame.lookAt(to, to + (to - from)) * CFrame.Angles(0, 0, a * 2)
		end, function()
			if not u.alive then
				return
			end
			S.fx("bolt", { from = u.root.Position + UP, to = lock + UP * 2, c = c })
			S.say(lock + UP * 3, "BZZT!", c, 0.7)
			S.hit(u, lock, 3.5, (8 + idx) * k, { knock = 80, up = 50, fx = item.fx, bag = bag })
			S.fade(arm, 0.3)
			S.fade(hand, 0.3)
		end)
	end

	local function gg(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 220, 255))
		local R = 16 * math.clamp(item.size or 1, 0.8, 1.4)
		S.show("bubble", u, { tx = "GG", c = GOLD })
		S.say(u.model, "GG!", GOLD, 1.2)
		S.warn(S.ground(G.pos(u)), R, 0.8, GOLD)
		S.show("ring", u, { c = GOLD, r = R })
		local list = {}
		S.seq({
			-- tutti vengono a darti la mano
			{ 0.8, function()
				if not (u.alive and u.root) then
					return
				end
				list = G.targets(u.team, G.pos(u), R)
				for i = 1, #list do
					local t = list[i].u
					local d = G.flatDir(G.pos(t), G.pos(u))
					G.knock(t, d * math.min(35, list[i].d * 2) + UP * 8)
					S.show("label", t, { tx = "GG!", c = GOLD })
				end
			end },
		})
		for i = 1, 3 do
			S.seq({
				{ 1.3 + (i - 1) * 0.8, function()
					if not (u.alive and u.root) then
						return
					end
					local t = list[i] and list[i].u
					if not (t and t.alive) then
						t = (i == 1 or #list == 0) and S.enemy(u, R + 6) or nil
					end
					if t and t.alive then
						shake(u, item, t, i, bag, k, c)
					end
				end },
			})
		end
		S.seq({
			{ 3.9, function()
				if u.alive then
					S.show("firework", u, { c = GOLD, c2 = Color3.fromRGB(255, 80, 200), n = 5 })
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
			gg(ps, item)
		end,
	}
end
