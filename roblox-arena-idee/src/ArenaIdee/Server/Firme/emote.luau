-- EMOTE (stella E, potere): l'esultanza normale resta. In piu' alzi il pugno al cielo tre volte
-- ("SIII!") e tutt'attorno, sul bordo di un cerchio, spunta dal terreno un pubblico di omini che fa
-- LA OLA: si alzano a braccia in su uno dopo l'altro, in giro tondo, col coro "OHHH!". Quando l'onda
-- chiude il cerchio esplodono i coriandoli: chi e' dentro si innervosisce e sbaglia la mira per 3 s,
-- e tu ti ricarichi un po' di vita a ogni nemico "zittito".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 220, 60)
	local FANS = { Color3.fromRGB(255, 90, 160), Color3.fromRGB(90, 200, 255), Color3.fromRGB(140, 230, 90), Color3.fromRGB(255, 170, 60) }
	local N = 10

	local function cheer(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local r = ((item.p and item.p.radius) or 12) * math.max(1, math.sqrt(item.size or 1))
		local at = S.ground(G.pos(u))
		-- il pugno al cielo (tre volte)
		local fist = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, neon = true, life = 1.6 })
		S.anim(1.3, function(a)
			if fist.Parent and u.root then
				fist.CFrame = CFrame.new(G.pos(u) + UP * (3.5 + math.abs(math.sin(a * math.pi * 3)) * 2.5))
			end
		end, function()
			S.remove(fist)
		end)
		S.say(u.model, "SIII!", c, 1)
		-- il pubblico sul bordo del cerchio
		local fans = {}
		for i = 1, N do
			local a = (i / N) * math.pi * 2
			local p = S.ground(at + Vector3.new(math.cos(a), 0, math.sin(a)) * r)
			local col = FANS[(i % 4) + 1]
			fans[i] = {
				p = p,
				head = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = Color3.fromRGB(255, 220, 180), life = 2.6 }),
				body = S.part({ size = Vector3.new(1.3, 1.6, 0.8), color = col, life = 2.6 }),
				arms = S.part({ size = Vector3.new(2.4, 0.35, 0.35), color = col, life = 2.6 }),
				up = 0,
			}
		end
		S.warn(at, r, 1.2, c)
		local t0 = G.now()
		S.loop(function(dt, t)
			if t > 2.4 or not u.alive then
				for i = 1, N do
					S.fade(fans[i].head, 0.3)
					S.fade(fans[i].body, 0.3)
					S.fade(fans[i].arms, 0.3)
				end
				return false
			end
			local rise = math.min(1, t * 3) * (t > 2 and math.max(0, 1 - (t - 2) * 3) or 1)
			for i = 1, N do
				local f = fans[i]
				-- l'onda passa: ogni omino salta quando e' il suo turno
				local wave = math.max(0, 1 - math.abs(t - 0.2 - (i / N)) * 6)
				local y = -2 + rise * 2 + wave * 1.5
				f.body.CFrame = CFrame.new(f.p + UP * (y + 0.8))
				f.head.CFrame = CFrame.new(f.p + UP * (y + 2.2))
				f.arms.CFrame = CFrame.new(f.p + UP * (y + 1.4 + wave * 1.4)) * CFrame.Angles(0, 0, wave * 0.3)
				if wave > 0.9 and f.up == 0 then
					f.up = 1
					if i % 3 == 0 then
						S.show("label", f.p + UP * 5, { tx = "OHHH!", c = FANS[(i % 4) + 1], size = 0.8 })
					end
				end
			end
			return true
		end, 3)
		-- l'onda chiude il cerchio
		G.after(1.25, function()
			if not (u.alive and G.now() - t0 < 3) then
				return
			end
			S.show("confetti", at + UP * 3, { c = c, c2 = FANS[1], n = 30 })
			S.show("label", at + UP * 7, { tx = "OHHHHH!", c = c, size = 1.4 })
			local n, list = S.hit(u, at, r, 3 * k, { knock = 20, fx = item.fx, bag = bag })
			for i = 1, #list do
				local o = list[i].u
				S.status(o, "confuse", 3, 1, u)
				S.show("glitch", o, { c = c, dur = 1 })
			end
			G.heal(u, 5 + 3 * n, u)
		end, "emote")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cheer(ps, item)
		end,
	}
end
