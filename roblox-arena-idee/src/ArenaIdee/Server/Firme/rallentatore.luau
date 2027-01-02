-- RALLENTATORE (stella D, potere): oltre all'aura che rallenta, sopra di te appare una clessidra e per
-- terra un quadrante d'orologio con la lancetta che gira piano. I nemici dentro restano al rallentatore
-- con la voce lunga "NOOOOOO...". Intanto tu sei "troppo veloce": attorno a ognuno compaiono le tue scie
-- (ogni scia = un colpo messo da parte, il contatore sale). La clessidra si gira, cerchio d'avviso, e
-- "TIC!" il tempo riparte di colpo: tutti i colpi accumulati arrivano insieme.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 80)
	local SAND = Color3.fromRGB(230, 200, 140)
	local VIOLET = Color3.fromRGB(170, 120, 255)

	local function slowmo(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, (item.colors and item.colors[1]) or GOLD)
		local r = 18 * math.clamp(item.size or 1, 0.8, 1.5)
		local glass = S.prop("clock", "hourglass", { GOLD, SAND }, 2.4)
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.15, r * 2, r * 2), color = c, transp = 0.75, life = 2.8 })
		local hand = S.part({ size = Vector3.new(0.5, 0.2, r * 0.85), color = c, neon = true, life = 2.8 })
		local flip = 0
		S.anim(2.5, function(a)
			if not (u.alive and u.root) then
				return
			end
			local p = G.pos(u)
			local g = S.ground(p)
			if dial.Parent then
				dial.CFrame = CFrame.new(g + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			end
			if hand.Parent then
				local ang = -a * math.pi * 1.5
				local hd = Vector3.new(math.sin(ang), 0, math.cos(ang))
				hand.CFrame = CFrame.lookAt(g + UP * 0.2 + hd * r * 0.42, g + UP * 0.2 + hd * r)
			end
			if glass.Parent then
				S.place(glass, CFrame.new(p + UP * 5) * CFrame.Angles(0, a * 2, flip * math.pi))
			end
		end, function()
			S.remove(dial)
			S.remove(hand)
			if glass.Parent then
				S.fade(glass, 0.3)
			end
		end)
		S.say(u.model, "RALLENTA...", c, 1)
		S.show("ring", S.ground(G.pos(u)), { c = c, r = r, n = 2 })

		-- i nemici dentro: rallentati, voce lunga
		local caught = {}
		local marks = {}
		local spots = {}
		S.seq({ { 0.2, function()
			if not u.alive then
				return
			end
			local list = G.targets(u.team, G.pos(u), r)
			for i = 1, math.min(#list, 3) do
				local o = list[i].u
				caught[#caught + 1] = o
				marks[o] = 0
				S.status(o, "slow", 2.4, 1, u)
				S.say(G.pos(o) + UP * 3, "NOOOOOOOO...", VIOLET, 1.9)
				S.show("tint", o, { c = VIOLET, dur = 2 })
			end
		end } })
		-- le scie: ogni 0,35 s una tua copia trasparente accanto a ogni nemico (un colpo da parte)
		for tick = 1, 4 do
			S.seq({ { 0.2 + tick * 0.35, function()
				if not u.alive then
					return
				end
				for i = 1, #caught do
					local o = caught[i]
					if o.alive and (G.pos(o) - G.pos(u)).Magnitude < r + 8 then
						marks[o] = marks[o] + 1
						local ang = tick * 1.6 + i
						local at = G.pos(o) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.6
						local ghost = S.part({ size = Vector3.new(1.8, 4.5, 1), cf = CFrame.lookAt(at, G.pos(o)), color = ps.color or c, neon = true, transp = 0.55, life = 1.4 })
						S.fade(ghost, 1.3)
						S.show("label", o, { tx = "x" .. marks[o], c = c, size = 0.6 })
					end
				end
			end } })
		end
		-- la clessidra si gira: avviso e poi il tempo riparte
		S.seq({
			{ 1.6, function()
				S.anim(0.3, function(a)
					flip = a
				end)
				for i = 1, #caught do
					local o = caught[i]
					if o.alive then
						spots[o] = S.ground(G.pos(o))
						S.warn(spots[o], 3, 0.6, c)
					end
				end
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.say(u.model, "TIC!", GOLD, 0.8)
				S.show("flash", G.pos(u), { c = c, r = r })
				for i = 1, #caught do
					local o = caught[i]
					local at = spots[o]
					if o.alive and at and (Vector3.new(G.pos(o).X - at.X, 0, G.pos(o).Z - at.Z)).Magnitude <= 5 then
						S.hitOne(u, o, (3 + 3 * marks[o]) * k, { knock = 55, up = 30, fx = item.fx, bag = bag })
						S.show("label", o, { tx = "TAC TAC TAC!", c = GOLD })
						S.fx("hit", { pos = G.pos(o), c = c })
					end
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
			slowmo(ps, item)
		end,
	}
end
