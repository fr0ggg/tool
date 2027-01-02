-- CLESSIDRA (stella F, potere): oltre all'aura che rallenta, sopra la tua testa si capovolge una
-- clessidra gigante. Da ogni nemico vicino parte un filo di sabbia che sale dentro di lei: gli rubi i
-- secondi, lui va piu' piano e perde un pizzico di vita. Quando il fondo e' pieno, sotto il nemico si
-- accende il cerchio e "TEMPO SCADUTO!": tutta la sabbia gli crolla addosso in una colonna. E la tua
-- vita torna indietro a com'era quando l'hai girata: "RIAVVOLTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(230, 195, 120)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or SAND)
		local hp0 = G.getHp(u)
		local glass = S.model(item, { height = 3 })
		S.remove(glass, 3.2)
		local pile = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = c, mat = "Sand", life = 3 })
		local t0 = G.now()
		local function top()
			return G.pos(u) + UP * 5.5
		end
		S.loop(function()
			if not (u.alive and glass.Parent) then
				return false
			end
			local tt = G.now() - t0
			local flip = math.min(1, tt / 0.4)
			S.place(glass, CFrame.new(top()) * CFrame.Angles(0, tt, math.pi * S.ease.back(flip)) * CFrame.new(0, -1.5, 0))
			if pile.Parent then
				local s = math.min(2.4, 0.2 + tt * 1.3)
				pile.Size = Vector3.new(s, s * 0.6, s)
				pile.CFrame = CFrame.new(top() - UP * 1.2)
			end
			return true
		end, 3.3)
		S.say(u.model, "TIC... TAC...", c, 1)
		local list = S.targets(u.team, G.pos(u), 18)
		local threads = {}
		for i = 1, math.min(2, #list) do
			local v = list[i].u
			threads[i] = { v = v, p = S.part({ size = Vector3.new(0.3, 0.3, 1), color = c, mat = "Sand", life = 2.2 }) }
			S.status(v, "slow", 2, 0.5, u)
			S.show("glyphs", v, { tx = "-1s", c = c, n = 4, mode = "up", dur = 1.4 })
		end
		S.loop(function()
			local any = false
			for i = 1, #threads do
				local th = threads[i]
				if th.p.Parent and th.v.alive and u.alive then
					local a, b = G.pos(th.v), top() - UP * 1.2
					th.p.Size = Vector3.new(0.3, 0.3, (b - a).Magnitude)
					th.p.CFrame = CFrame.lookAt((a + b) / 2, b)
					any = true
				end
			end
			return any
		end, 2.2)
		for n = 1, 2 do
			S.seq({ { 0.4 + n * 0.5, function()
				for i = 1, #threads do
					if threads[i].p.Parent and u.alive then
						S.hitOne(u, threads[i].v, 2 * k, { knock = 0, fx = item.fx, bag = bag })
					end
				end
			end } })
		end
		local main = list[1] and list[1].u
		local spot
		S.seq({
			{ 1.4, function()
				if not u.alive then
					return
				end
				spot = (main and main.alive) and S.ground(G.pos(main)) or S.front(u, 10, ps.aim)
				S.warn(spot, 5, 0.7, c)
				S.say(spot + UP * 6, "TEMPO SCADUTO!", c, 1)
			end },
			{ 2.1, function()
				if not (u.alive and spot) then
					return
				end
				local col = S.part({ shape = "Cylinder", size = Vector3.new(10, 4, 4), color = c, mat = "Sand", life = 1.2 })
				S.anim(0.2, function(a)
					if col.Parent then
						col.CFrame = CFrame.new(spot + UP * (5 + 14 * (1 - a))) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.fade(col, 0.6)
					S.fx("crater", { pos = spot, r = 5 })
					S.show("smoke", spot, { c = c, n = 10 })
					S.hit(u, spot, 5, 11 * k, { knock = 30, stun = 0.8, fx = item.fx, bag = bag })
					local lost = hp0 - G.getHp(u)
					if u.alive and lost > 0 then
						G.heal(u, math.min(lost, 30), u)
						S.show("label", u, { tx = "RIAVVOLTO!", c = c })
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w or not ps then
				return
			end
			run(ps, item)
		end,
	}
end
