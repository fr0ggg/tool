-- DRAGO DELLE TEMPESTE (stella M, summon): il drago di nuvole nere sputa fulmini dall'alto come sempre.
-- Ogni tanto pero' si ferma in aria e "COVO!": depone tre UOVA DI NUVOLA che planano attorno al nemico.
-- Le uova tremano (i cerchietti sono l'avviso) e "CRIC, CRAC!": ne escono tre NUVOLETTE CUCCIOLE con gli
-- occhioni, che provano a fare il loro primo fulmine, "pzz! pzz! pzz!". Poi la mamma ruggisce "COSI',
-- PICCOLI!" e scarica il fulmine vero, e le nuvolette volano da lei: "MAMMA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(70, 75, 95)
	local YEL = Color3.fromRGB(255, 235, 80)
	local WHITE = Color3.new(1, 1, 1)

	local function brood(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cC = item.colors[1] or CLOUD
		local c = G.fxColor(item.fx, item.colors[2] or YEL)
		local P = S.ground(G.pos(target))
		local L = 2.9
		S.hold(me, 2.5)
		S.say(me.model, "COVO!", c, 0.7)
		S.pose(me.model, "Jaw", CFrame.Angles(0.4, 0, 0), 0.2)
		local kids = {}
		for i = 1, 3 do
			local a = i * math.pi * 2 / 3
			local spot = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.4)
			local kid = {
				spot = spot,
				pos = me.pos + UP * 2,
				body = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.5, 1.2), color = cC, mat = "SmoothPlastic", life = L }),
				eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = WHITE, transp = 1, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = WHITE, transp = 1, life = L }),
				},
				size = 1,
				shake = 0,
			}
			kids[i] = kid
			local from = kid.pos
			S.anim(0.45, function(t)
				kid.pos = from:Lerp(spot + UP * 1, t) + UP * math.sin(t * math.pi) * 3
			end)
			S.warn(spot, 2.2, 1.3, c)
		end
		S.warn(P, 3.5, 1.3, c)
		S.loop(function(dt, t)
			if not kids[1].body.Parent then
				return false
			end
			for i = 1, 3 do
				local kd = kids[i]
				local wob = math.sin(t * 40 + i) * 0.2 * kd.shake
				local cf = CFrame.lookAt(kd.pos, P + UP * kd.pos.Y - UP * P.Y) * CFrame.Angles(0, 0, wob)
				local s = kd.size
				kd.body.Size = (kd.size > 1.2) and Vector3.new(2.2, 1.5, 1.8) * (s / 1.6) or Vector3.new(1.2, 1.5, 1.2) * s
				kd.body.CFrame = cf
				kd.eyes[1].CFrame = cf * CFrame.new(-0.35 * s, 0.2 * s, -0.75 * s)
				kd.eyes[2].CFrame = cf * CFrame.new(0.35 * s, 0.2 * s, -0.75 * s)
			end
			return S.alive(rec)
		end, L)
		S.seq({
			{ 0.5, function()
				for i = 1, 3 do
					kids[i].shake = 1
				end
				S.show("glyphs", P + UP * 3, { tx = "!", c = c, n = 3 })
			end },
			{ 0.95, function()
				S.show("label", P + UP * 6, { tx = "CRIC, CRAC!", c = WHITE, size = 1 })
				for i = 1, 3 do
					local kd = kids[i]
					kd.shake = 0
					S.show("props", kd.spot + UP, { mode = "wedge", c = cC, n = 4, size = 0.3 })
					kd.eyes[1].Transparency = 0
					kd.eyes[2].Transparency = 0
					S.anim(0.25, function(a)
						kd.size = 1 + 0.6 * S.ease.back(a)
						kd.pos = kd.spot + UP * (1 + 2.5 * a)
					end)
				end
			end },
		})
		for i = 1, 3 do
			S.seq({ { 1.15 + i * 0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local kd = kids[i]
				S.say(kd.body, "pzz!", c, 0.4)
				S.fx("bolt", { c = c, from = kd.pos, to = P })
				S.hit(u, P, 3.5, 3 * k, { knock = 4, fx = item.fx, bag = rec })
			end } })
		end
		S.seq({
			{ 1.5, function()
				S.warn(P, 4.5, 0.6, c)
				if me.alive and me.model then
					S.say(me.model, "COSI', PICCOLI!", c, 0.8)
				end
			end },
			{ 2.1, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local top = (me.alive and me.pos or P + UP * 14) + UP * 1
				S.fx("bolt", { big = true, c = c, from = top, to = P })
				S.show("flash", P, { c = c, r = 10 })
				S.shake(P, 0.6)
				S.hit(u, P, 4.5, 8 * k, { knock = 16, up = 10, stun = 0.6, fx = item.fx, bag = rec })
				S.pose(me.model, "Jaw", CFrame.new(), 0.2)
			end },
			{ 2.3, function()
				for i = 1, 3 do
					local kd = kids[i]
					local from = kd.pos
					S.say(kd.body, "MAMMA!", WHITE, 0.5)
					S.anim(0.5, function(a)
						local home = me.alive and me.pos or from
						kd.pos = from:Lerp(home, a)
						kd.size = 1.6 * (1 - 0.7 * a)
					end, function()
						S.remove(kd.body)
						S.remove(kd.eyes[1])
						S.remove(kd.eyes[2])
					end)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 42,
				pause = 2.5,
				next = G.now() + 0.6,
				fn = function(me, t)
					return brood(me, t, rec)
				end,
			}
		end,
	}
end
