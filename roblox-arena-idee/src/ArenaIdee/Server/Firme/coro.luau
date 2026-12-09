-- CORO (stella K, summon): i tre cantori arrivano e curano te e gli amici come sempre. Ogni tanto uno fa
-- cenno agli altri, "TUTTI INSIEME...": ognuno alza le braccia e canta la sua nota, "DO...", "MI...", "SOL...",
-- e ogni nota vola via come una sfera di luce che si posa sopra il nemico, una sopra l'altra (il cerchio
-- dorato avvisa). Quando l'ACCORDO e' completo le tre sfere scendono girando e si fondono in un anello di
-- suono che spinge via il nemico, mentre a te e ai cantori arriva un'onda di cura.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SYL = { "DO...", "MI...", "SOL..." }
	local COL = { Color3.fromRGB(255, 200, 90), Color3.fromRGB(250, 250, 240), Color3.fromRGB(150, 210, 255) }

	local function chord(me, t, rec)
		if rec.coroBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, COL[1])
		rec.coroBusy = true
		S.hold(me, 2.2)
		local singers = {}
		for i = 1, #(rec.units or {}) do
			local sg = rec.units[i]
			if #singers < 3 and sg.alive and sg.model and sg.model.Parent then
				singers[#singers + 1] = sg
			end
		end
		if #singers == 0 then
			singers[1] = me
		end
		local P = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos or G.pos(me), P)
		S.warn(P, 4.2, 1.6, c)
		S.say(me.model, "TUTTI INSIEME...", c, 0.7)
		local orbs = {}
		for i = 1, 3 do
			local sg = singers[((i - 1) % #singers) + 1]
			G.after(0.15 + (i - 1) * 0.25, function()
				if not (S.alive(rec) and sg.model and sg.model.Parent) then
					return
				end
				S.pose(sg.model, "ArmL", CFrame.Angles(math.rad(150), 0, math.rad(-20)), 0.3)
				S.pose(sg.model, "ArmR", CFrame.Angles(math.rad(150), 0, math.rad(20)), 0.3)
				S.say(sg.model, SYL[i], COL[i], 0.8)
				local from = G.pos(sg) + UP * 4
				local orb = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = COL[i], neon = true, transp = 0.1, life = 2.2, cf = CFrame.new(from) })
				orbs[i] = orb
				S.fly(orb, from, P + UP * (2.5 + i * 1.6), 0.5, 3)
			end, "coro nota")
		end
		S.seq({
			{ 1.05, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 9, { tx = "ACCORDO!", c = c, size = 1.2 })
				S.show("spot", P, { c = COL[2], r = 3 })
				S.anim(0.4, function(a)
					for i = 1, 3 do
						local o = orbs[i]
						if o and o.Parent then
							local ang = i * math.pi * 2 / 3 + a * math.pi * 3
							local r = 3 * a
							o.CFrame = CFrame.new(P + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r) + UP * ((2.5 + i * 1.6) * (1 - a) + 1))
						end
					end
				end)
			end },
			{ 1.5, function()
				for i = 1, 3 do
					if orbs[i] then
						S.fade(orbs[i], 0.25)
					end
				end
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("ring", P + UP * 0.5, { c = COL[1], r = 5, dur = 0.4 })
				S.fx("nova", { c = COL[2], pos = P + UP, r = 4.5 })
				S.hit(me, P, 4.2, 6 * k, { knock = 22, up = 8, stun = 0.4, fx = item.fx, bag = rec })
				local owner = S.owner(rec)
				if owner and owner.alive then
					G.heal(owner, 10, me)
					S.fx("heal", { amt = 10, pos = G.pos(owner) })
				end
				for i = 1, #singers do
					if singers[i].alive then
						G.heal(singers[i], 8, me)
					end
				end
			end },
			{ 2.2, function()
				rec.coroBusy = nil
				for i = 1, #singers do
					local m = singers[i].model
					if m and m.Parent then
						S.pose(m, "ArmL", CFrame.new(), 0.3)
						S.pose(m, "ArmR", CFrame.new(), 0.3)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.coroN = (rec.coroN or 0) + 1
			u.special = {
				every = 7,
				range = 30,
				pause = 2.2,
				next = G.now() + 0.5 + (rec.coroN - 1) * 2.5,
				fn = function(me, t)
					return chord(me, t, rec)
				end,
			}
		end,
	}
end
