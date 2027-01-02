-- CAPPELLO DA MAGO (stella H, summon): i cappelli saltellano all'attacco come sempre. Ogni tanto uno fa
-- "ABRA..." e sputa un cappellino gemello che vola sopra il nemico, si capovolge con la punta in giu' e
-- gira come una trivella, sprofondando nel cerchio blu. "...CADABRA!": la terra scoppia, chi e' sopra
-- vola in aria e dal buco salta fuori un coniglietto bianco che saluta con le orecchie: "SORPRESA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(30, 40, 110)
	local GOLD = Color3.fromRGB(240, 200, 70)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local PINK = Color3.fromRGB(255, 170, 190)

	local function bunny(P, rec)
		local body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = WHITE, life = 1.4 })
		local head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = WHITE, life = 1.4 })
		local e1 = S.part({ size = Vector3.new(0.3, 1.2, 0.15), color = PINK, life = 1.4 })
		local e2 = S.part({ size = Vector3.new(0.3, 1.2, 0.15), color = PINK, life = 1.4 })
		S.anim(1.1, function(a)
			if not body.Parent then
				return
			end
			local h = 6 * 4 * a * (1 - a)
			local b = P + UP * (h + 0.7)
			local wave = math.sin(a * 30) * 0.4
			body.CFrame = CFrame.new(b)
			head.CFrame = CFrame.new(b + UP * 1)
			e1.CFrame = CFrame.new(b + UP * 1.9 + Vector3.new(0.25, 0, 0)) * CFrame.Angles(0, 0, -wave)
			e2.CFrame = CFrame.new(b + UP * 1.9 + Vector3.new(-0.25, 0, 0)) * CFrame.Angles(0, 0, wave)
		end, function()
			S.fx("poof", { c = WHITE, pos = P + UP, r = 1.5 })
			S.remove(body)
			S.remove(head)
			S.remove(e1)
			S.remove(e2)
		end)
		S.show("label", P + UP * 6, { tx = "SORPRESA!", c = GOLD, size = 1 })
	end

	local function drill(me, t, rec)
		if me.drilling or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		me.drilling = true
		S.hold(me, 1)
		local P = S.ground(G.pos(t))
		local R = 3.5
		S.say(me.model, "ABRA...", c, 0.8)
		S.show("sparkle", me, { c = c, n = 6 })
		local hat = S.prop("hat", "wizard", { item.colors[1] or NIGHT, c, item.colors[3] or WHITE }, 2.4)
		local from = G.pos(me) + UP * 2
		S.warn(P, R, 1.3, c)
		local spin = 0
		S.anim(1.3, function(a, dt)
			if not hat.Parent then
				return
			end
			spin = spin + dt * (6 + a * 30)
			local pos
			if a < 0.4 then
				local b = a / 0.4
				pos = from:Lerp(P + UP * 6, b) + UP * (4 * 4 * b * (1 - b))
				S.place(hat, CFrame.new(pos) * CFrame.Angles(math.pi * b, spin, 0))
			else
				local b = (a - 0.4) / 0.6
				pos = P + UP * (6 - 7 * b * b)
				S.place(hat, CFrame.new(pos) * CFrame.Angles(math.pi, spin, 0))
				if math.random() < 0.25 then
					S.fx("drop", { c = c, pos = P })
				end
			end
		end, function()
			S.remove(hat)
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.say(P + UP * 2, "...CADABRA!", c, 0.8)
			S.fx("geyser", { c = c, pos = P, r = R })
			S.hit(me, P, R, 6 * k, { knock = 10, up = 45, fx = item.fx, bag = rec })
			bunny(P, rec)
		end)
		G.after(1.8, function()
			me.drilling = nil
		end, "cappello")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 1, next = G.now() + 0.4 + math.random() * 1.2, fn = function(me, t)
				return drill(me, t, rec)
			end }
		end,
	}
end
