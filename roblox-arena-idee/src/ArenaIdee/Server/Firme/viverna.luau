-- VIVERNA (stella F, cavalcatura): carica e vola come sempre. Ogni tanto si alza strillando "KRRAAA!"
-- e gira in cerchio sopra il nemico: la punta della coda sgocciola otto sbuffi di veleno verde che
-- restano a terra in un anello (l'avviso). Poi gli sbuffi rotolano verso il centro, si fondono in una
-- grossa bolla che si gonfia e "BLOP!" scoppia avvelenando chi c'e' sotto; la viverna atterra accanto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VENOM = Color3.fromRGB(120, 230, 60)

	local function ring(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, VENOM)
		local center = S.ground(G.pos(t))
		local R = 8
		local N = 8
		S.hold(me, 3.2)
		S.say(model, "KRRAAA!", c, 0.9)
		local h0 = me.hover or 0
		local start = me.pos
		-- battito d'ali
		for i = 0, 5 do
			S.seq({ { i * 0.25, function()
				if model.Parent then
					local s = (i % 2 == 0) and 0.7 or -0.4
					S.pose(model, "WingL", CFrame.Angles(0, 0, s), 0.2)
					S.pose(model, "WingR", CFrame.Angles(0, 0, -s), 0.2)
				end
			end } })
		end
		S.anim(0.4, function(a)
			if me.alive then
				me.hover = h0 + (14 - h0) * S.ease.out(a)
				me.pos = start:Lerp(center + Vector3.new(R, 0, 0), a)
			end
		end)
		S.warn(center, 6, 1.8, c)
		local puffs = {}
		local dropped = 0
		S.seq({
			-- il giro in cerchio: la coda lascia cadere gli sbuffi
			{ 0.4, function()
				S.anim(1, function(a)
					if not me.alive then
						return
					end
					local ang = a * math.pi * 2
					me.pos = center + Vector3.new(math.cos(ang) * R, 0, math.sin(ang) * R)
					me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
					while dropped < math.floor(a * N) and dropped < N do
						dropped = dropped + 1
						local pa = (dropped / N) * math.pi * 2
						local land = S.ground(center + Vector3.new(math.cos(pa) * R, 0, math.sin(pa) * R)) + UP * 1
						local p = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), cf = CFrame.new(me.pos + UP * 12), color = c, neon = true, transp = 0.3, life = 2.4 })
						puffs[dropped] = { p = p, land = land }
						S.fly(p, p.Position, land, 0.25, 0)
					end
				end)
			end },
			-- rotolano verso il centro
			{ 1.5, function()
				S.say(center + UP * 3, "SSSS...", c, 0.6)
				for i = 1, #puffs do
					local p = puffs[i].p
					if p.Parent then
						S.fly(p, puffs[i].land, center + UP * 1.5, 0.4, 0.5)
					end
				end
			end },
			{ 1.9, function()
				for i = 1, #puffs do
					S.remove(puffs[i].p)
				end
				local bub = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), cf = CFrame.new(center + UP * 2), color = c, neon = true, transp = 0.35, life = 0.5 })
				S.anim(0.3, function(a)
					if bub.Parent then
						local s = 2 + 7 * a
						bub.Size = Vector3.new(s, s, s)
						bub.CFrame = CFrame.new(center + UP * (s * 0.4))
					end
				end)
			end },
			{ 2.2, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", center + UP * 6, { tx = "BLOP!", c = c })
				S.show("props", center + UP, { c = c, n = 10, mode = "ball" })
				S.fx("cloud", { pos = center, r = 6, c = c, time = 1.2 })
				S.hit(me, center, 6, 10 * k, { knock = 14, fx = item.fx, bag = rec })
				-- atterra accanto
				local side = center + G.flatDir(center, start) * 6
				local from = me.pos
				S.anim(0.3, function(a)
					if me.alive then
						me.hover = 14 * (1 - a) + h0 * a
						me.pos = from:Lerp(side, a)
					end
				end)
				if model.Parent then
					S.pose(model, "WingL", CFrame.new(), 0.3)
					S.pose(model, "WingR", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 3.2,
				fn = function(me, t)
					return ring(me, t, rec)
				end,
			}
		end,
	}
end
