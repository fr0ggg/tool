-- AUTO VOLANTE (stella D, cavalcatura): la macchina vola gia'. Ogni tanto sotto di lei le quattro ruote si
-- girano in orizzontale e diventano eliche luminose che frullano ("RUOTE... ELICHE!"): sale, fa un giro
-- stretto sopra il nemico (cerchio blu sotto) e scende in picchiata, "TUMP!". Le eliche si spengono, le
-- ruote tornano giu' ("RUOTE GIU'!") e la macchina sgomma via a terra lungo la corsia segnata, lasciando
-- sbuffi di fumo e travolgendo chi trova. Poi torna a volare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NEON = Color3.fromRGB(60, 200, 255)
	local SMOKE = Color3.fromRGB(200, 200, 205)

	local function swoop(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[2] or NEON
		local fxc = G.fxColor(item.fx, c)
		local R = math.clamp(6 * (item.size or 1), 5, 9)
		local h0 = me.hover or 0
		S.hold(me, 3.3)
		local okB, _, bsize = pcall(function()
			return model:GetBoundingBox()
		end)
		if not (okB and typeof(bsize) == "Vector3") then
			bsize = Vector3.new(4, 2, 8)
		end
		-- le eliche al posto delle ruote
		local props = {}
		local offs = {}
		for i = 1, 4 do
			props[i] = S.part({ size = Vector3.new(0.15, 2.4, 2.4), shape = "Cylinder", color = c, neon = true, transp = 0.3, life = 3.4 })
			offs[i] = Vector3.new(((i % 2 == 0) and 1 or -1) * bsize.X * 0.45, -bsize.Y * 0.35, ((i <= 2) and 1 or -1) * bsize.Z * 0.35)
		end
		local spin, on = 0, true
		S.loop(function(dt)
			if not (model.Parent and props[1].Parent and on) then
				return false
			end
			spin = spin + dt * 30
			local cf = S.cf(model)
			for i = 1, 4 do
				props[i].CFrame = CFrame.new((cf * CFrame.new(offs[i])).Position) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(spin, 0, 0)
			end
			return true
		end, 3.4)
		S.say(model, "RUOTE... ELICHE!", c, 0.8)
		local tp = S.ground(G.pos(t))
		local start = me.pos
		S.warn(tp, R, 1.3, fxc)
		-- 1) giro stretto sopra il nemico, poi picchiata
		S.anim(1.5, function(a)
			if not me.alive then
				return
			end
			if a < 0.8 then
				local b = a / 0.8
				local ang = b * math.pi * 2
				local ring = tp + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 6
				me.pos = S.ground(start:Lerp(ring, math.min(1, b * 3)))
				me.hover = h0 + 4 * math.min(1, b * 3)
				me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			else
				local b = (a - 0.8) / 0.2
				me.pos = S.ground(me.pos:Lerp(tp, b))
				me.hover = (h0 + 4) * (1 - b)
			end
		end, function()
			on = false
			for i = 1, 4 do
				S.fade(props[i], 0.3)
			end
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", tp + UP * 5, { tx = "TUMP!", c = c, size = 1.3 })
			S.shake(tp, 1)
			S.hit(me, tp, R, 8 * k, { knock = 40, stun = 0.4, fx = item.fx, bag = rec })
			-- 2) ruote giu' e sgommata
			S.say(model, "RUOTE GIU'!", c, 0.6)
			local dir = G.flatDir(start, tp)
			local goal = S.ground(tp + dir * 16)
			S.warn(S.ground(tp + dir * 6), 3, 0.6, fxc)
			S.warn(S.ground(tp + dir * 12), 3, 0.6, fxc)
			G.after(0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local seen, prev, puff = {}, tp, 0
				S.anim(0.5, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(tp:Lerp(goal, a))
					me.pos = p
					me.hover = 0
					me.facing = dir
					S.sweep(me, prev + UP, p + UP, 2.5, 5 * k, { knock = 50, fx = item.fx, bag = rec }, seen)
					prev = p
					if a > puff then
						puff = a + 0.2
						S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), pos = p + UP * 0.5 - dir * 2, color = SMOKE, transp = 0.4, life = 0.6 })
					end
				end, function()
					S.show("label", goal + UP * 4, { tx = "SGOMMATA!", c = SMOKE })
				end)
			end, "sgommata")
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 28,
				pause = 3.3,
				fn = function(me, t)
					return swoop(me, t, rec)
				end,
			}
		end,
	}
end
