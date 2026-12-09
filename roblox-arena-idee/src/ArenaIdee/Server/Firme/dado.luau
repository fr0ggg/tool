-- DADO (stella D): lanci un dado gigante che vola rotolando fra i nemici. Quando si ferma, sulla
-- faccia di sopra compaiono i puntini e il numero: il cerchio a terra e' grande quanto il numero.
-- 1 = un pizzicotto, ... 6 = MEGA esplosione. Poi il dado rimbalza da solo per un secondo tiro:
-- se esce di nuovo lo stesso numero grida "ANCORA!" e si rilancia (al massimo 4 tiri).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PIP = Color3.fromRGB(20, 20, 25)
	local GOLD = Color3.fromRGB(255, 215, 70)
	local RED = Color3.fromRGB(255, 60, 50)
	local NAMES = { "PIZZICO!", "DOPPIETTA!", "TRIS!", "POKER!", "CINQUINA!", "MEGA SEI!" }
	local LAY = {
		{ { 0, 0 } },
		{ { -1, -1 }, { 1, 1 } },
		{ { -1, -1 }, { 0, 0 }, { 1, 1 } },
		{ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } },
		{ { -1, -1 }, { 1, -1 }, { 0, 0 }, { -1, 1 }, { 1, 1 } },
		{ { -1, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 1, 1 } },
	}

	local function landing(u, around)
		local e = S.enemy(u, 45)
		local p = e and G.pos(e) or around
		return S.ground(p + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 2)
	end

	local function roll(rec, die, h, from, at, last, count)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local n = math.random(1, 6)
		S.fly(die, from, at, 0.7, 5, function()
			if not (S.alive(rec) and die.Parent and u.alive) then
				return
			end
			S.place(die, CFrame.new(at) * CFrame.Angles(0, math.random() * 6, 0))
			S.fx("thud", { pos = at, r = 2 })
			local cf = S.cf(die)
			local dots = {}
			for i, o in ipairs(LAY[n]) do
				dots[i] = S.part({ size = Vector3.new(0.1, h * 0.17, h * 0.17), shape = "Cylinder", color = PIP, life = 1.5,
					cf = cf * CFrame.new(o[1] * h * 0.27, h + 0.04, o[2] * h * 0.27) * CFrame.Angles(0, 0, math.pi / 2) })
			end
			S.show("label", at + UP * (h + 2), { tx = tostring(n), c = (n == 6) and RED or GOLD })
			S.say(die, NAMES[n], (n == 6) and RED or GOLD, 0.9)
			local R = 2.5 + n * 1.5
			S.warn(at, R, 0.7, (n == 6) and RED or GOLD)
			S.seq({ { 0.7, function()
				for i = 1, #dots do
					S.remove(dots[i])
				end
				if not (S.alive(rec) and die.Parent and u.alive) then
					return
				end
				local dmg = (2 + n * 2.5) * k
				if n == 6 then
					S.boom(u, at, R, dmg, { knock = 70, fx = item.fx, bag = rec })
					S.show("firework", at, { c = RED, c2 = GOLD, n = 4 })
					S.shake(at, 3)
				else
					S.hit(u, at, R, dmg, { knock = 10 + n * 8, stun = (n > 1) and 0.4 or nil, fx = item.fx, bag = rec })
					S.fx("pulse", { pos = at, r = R, c = GOLD })
				end
				-- secondo tiro sempre; dopo, solo se il numero si ripete
				if count < 2 or (n == last and count < 4) then
					if count >= 2 then
						S.say(die, "ANCORA!", GOLD, 0.8)
					end
					roll(rec, die, h, at + UP, landing(u, at + G.flatDir(G.pos(u), at) * 6), n, count + 1)
				else
					S.say(die, "FINE!", Color3.new(1, 1, 1), 0.6)
					S.fade(die, 0.6)
				end
			end } })
		end, 2)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 9
			rec.expires = G.now() + 9
			local u = S.owner(rec)
			local item = rec.item
			local h = math.clamp(2.2 * (item.size or 1), 1.6, 4)
			local die = S.model(item, { height = h })
			rec.die = die
			local hand = G.pos(u) + UP * 2
			S.place(die, CFrame.new(hand))
			S.say(u.model, "TIRO!", GOLD, 0.6)
			S.seq({ { 0.2, function()
				if S.alive(rec) and u.alive and die.Parent then
					roll(rec, die, h, hand, landing(u, spot), nil, 1)
				end
			end } })
		end,
		onEnd = function(rec)
			if rec.die then
				S.remove(rec.die, 0.6)
			end
		end,
	}
end
