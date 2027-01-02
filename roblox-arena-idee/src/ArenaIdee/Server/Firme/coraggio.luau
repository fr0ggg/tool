-- CORAGGIO (stella G, potere): l'armatura normale resta. In piu' dal tuo petto esce la tua PAURA: un
-- fantasmino grigio e tremolante con gli occhioni ("IIH!"). Tu lo scacci ("VIA, PAURA!") e lui vola dritto
-- dal nemico piu' vicino, gli gira attorno alla testa e lo spaventa (rallenta; sotto si accende il cerchio
-- dorato). Poi ti accendi d'oro e scatti su di lui: "SENZA PAURA!", una spallata che lo butta via e fa
-- scoppiare il fantasmino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local FEAR = Color3.fromRGB(150, 150, 165)

	local function brave(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local gold = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, gold)
		local R = 5
		-- il fantasmino della paura: corpo, coda, due occhi
		local body = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = FEAR, transp = 0.35, mat = "Glass", life = 2.6 })
		local tail = S.part({ size = Vector3.new(0.9, 1.2, 0.9), color = FEAR, transp = 0.5, mat = "Glass", life = 2.6 })
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.55, 0.3), color = Color3.new(0.05, 0.05, 0.08), life = 2.6 })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.55, 0.3), color = Color3.new(0.05, 0.05, 0.08), life = 2.6 })
		local gpos = G.pos(u) + UP * 1 + S.dir(u) * 1.5
		local look = S.dir(u)
		local e, lock = nil, nil
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local wob = Vector3.new(math.sin(t * 25) * 0.15, math.sin(t * 7) * 0.3, 0)
			local cf = CFrame.lookAt(gpos + wob, gpos + wob + look)
			body.CFrame = cf
			tail.CFrame = cf * CFrame.new(0, -1, 0.2) * CFrame.Angles(math.sin(t * 12) * 0.4, 0, 0)
			eyeL.CFrame = cf * CFrame.new(-0.35, 0.2, -0.7)
			eyeR.CFrame = cf * CFrame.new(0.35, 0.2, -0.7)
			return t < 2.6
		end, 2.7)
		S.say(body, "IIH!", FEAR, 0.6)
		S.show("smoke", G.pos(u) + UP, { c = FEAR, n = 4 })
		S.seq({
			{ 0.45, function()
				if not u.alive then
					return
				end
				S.say(u.model, "VIA, PAURA!", gold, 0.8)
				e = S.enemy(u, 45)
				local from = gpos
				local to = e and (G.pos(e) + UP * 3) or (gpos + look * 20 + UP * 6)
				look = G.flatDir(from, to)
				S.anim(0.45, function(a)
					gpos = from:Lerp(to, S.ease.out(a))
				end)
			end },
			{ 0.9, function()
				if not (u.alive and e and e.alive) then
					S.fade(body, 0.3)
					S.fade(tail, 0.3)
					return
				end
				-- gira attorno alla testa e spaventa: e' l'avviso
				lock = S.ground(G.pos(e))
				S.warn(lock, R, 0.8, c)
				S.show("bubble", e, { tx = "BUH!", c = FEAR })
				S.status(e, "slow", 1.2, 0.5, u)
				S.fx("aura", { c = c, model = u.model, r = 4, time = 1.4 })
				S.anim(0.8, function(a)
					local ang = a * math.pi * 4
					gpos = lock + UP * 4.5 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2
					look = Vector3.new(-math.sin(ang), 0, math.cos(ang))
				end)
			end },
			{ 1.5, function()
				if not (u.alive and u.root and lock) then
					return
				end
				local from = S.ground(G.pos(u))
				local d = G.flatDir(from, lock)
				local goal = lock - d * 2.5
				if (goal - from).Magnitude > 1 then
					G.motion(u, "dash", (goal - from) / 0.2, 0.2)
				end
				S.fx("dash", { c = c, model = u.model })
			end },
			{ 1.7, function()
				if not (u.alive and lock) then
					return
				end
				S.show("label", lock + UP * 6, { tx = "SENZA PAURA!", c = gold, size = 1.2 })
				S.fx("nova", { c = c, pos = lock, r = R })
				S.hit(u, lock, R, 12 * k, { knock = 40, up = 10, stun = 0.5, fx = item.fx, bag = { item = item } })
				S.say(body, "AAAH!", FEAR, 0.5)
				S.fx("poof", { c = FEAR, pos = gpos, r = 2 })
				S.remove(body, 0.3)
				S.remove(tail, 0.3)
				S.remove(eyeL, 0.3)
				S.remove(eyeR, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			brave(ps, item)
		end,
	}
end
