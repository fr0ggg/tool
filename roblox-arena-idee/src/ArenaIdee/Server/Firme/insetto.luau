-- INSETTO (stella D): le bestioline corrono a sciame come sempre, ma una di loro ogni tanto si ferma,
-- vibra le antenne ("BZZZT!") e CRESCE fino a diventare enorme. A terra si accende la sua corsia: la
-- bestiona ci passa sopra a zampe frenetiche travolgendo chi trova; poi torna minuscola in un attimo,
-- squittisce "IIIH!" e scappa indietro come se niente fosse.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ANT = Color3.fromRGB(60, 45, 30)
	local LEGS = { "LegFL", "LegFR", "LegBL", "LegBR" }

	local function giant(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(90, 200, 80))
		local BIG = 3.2
		local h = math.clamp(me.height or 1.5, 0.8, 4)
		S.hold(me, 3.4)
		me.facing = G.flatDir(me.pos, G.pos(t))
		S.show("label", me.pos + UP * (h + 2), { tx = "BZZZT!", c = c })
		local okS, s0 = pcall(function()
			return model:GetScale()
		end)
		if not okS or type(s0) ~= "number" then
			s0 = 1
		end
		S.grow(model, s0, s0 * BIG, 0.8)
		S.fx("spawn", { pos = me.pos, r = 3, c = c })
		-- antenne che vibrano sopra la testa
		local ants = {}
		for i = 1, 2 do
			ants[i] = S.part({ size = Vector3.new(0.15, 0.15, 2.2), color = ANT, life = 3.2 })
		end
		local scale = 1
		S.loop(function(dt, tt)
			if not (me.alive and model.Parent and ants[1].Parent) then
				return false
			end
			local f = me.facing
			local sd = Vector3.new(-f.Z, 0, f.X)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local base = me.pos + UP * (h * scale * 0.9) + f * (h * scale * 0.5) + sd * (s * 0.3 * scale)
				local tip = base + (f + UP * 0.9 + sd * s * 0.4 + UP * math.sin(tt * 40 + i) * 0.25).Unit * (1.2 * scale)
				ants[i].Size = Vector3.new(0.15 * scale, 0.15 * scale, (tip - base).Magnitude)
				ants[i].CFrame = CFrame.lookAt((base + tip) / 2, tip)
			end
			return true
		end, 3.2)
		S.anim(0.8, function(a)
			scale = 1 + (BIG - 1) * a
		end)
		-- mira bloccata: la corsia si accende 0,6 s prima della corsa
		local dir, from, len
		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				from = me.pos
				dir = t.alive and G.flatDir(from, G.pos(t)) or me.facing
				len = 20
				me.facing = dir
				for i = 1, 3 do
					S.warn(S.ground(from + dir * (i * 6)), 3.5, 0.6, c)
				end
			end },
			{ 1.4, function()
				if not (me.alive and S.alive(rec) and dir) then
					return
				end
				local seen, last, step = {}, from, 0
				S.anim(0.7, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(from + dir * (len * a))
					me.pos = p
					-- zampe frenetiche
					local n = math.floor(a * 14)
					if n ~= step then
						step = n
						for i = 1, 4 do
							local up = ((i + n) % 2 == 0) and 35 or -35
							S.pose(model, LEGS[i], CFrame.Angles(math.rad(up), 0, 0), 0.05)
						end
					end
					S.sweep(me, last, p, 3.5, 8 * k, { knock = 55, up = 25, fx = item.fx, bag = rec }, seen)
					last = p
				end, function()
					S.shake(me.pos, 0.6)
				end)
			end },
			{ 2.2, function()
				for i = 1, 4 do
					S.pose(model, LEGS[i], CFrame.new(), 0.1)
				end
				if not (me.alive and model.Parent) then
					return
				end
				S.grow(model, s0 * BIG, s0, 0.35)
				S.anim(0.35, function(a)
					scale = BIG - (BIG - 1) * a
				end)
				S.fx("poof", { pos = me.pos, r = 3, c = c })
				S.say(model, "IIIH!", Color3.new(1, 1, 1), 0.8)
			end },
			{ 2.6, function()
				if me.alive and dir then
					local p0 = me.pos
					me.facing = -dir
					S.anim(0.6, function(a)
						if me.alive then
							me.pos = S.ground(p0 - dir * (8 * a))
						end
					end)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- solo una bestiolina dello sciame diventa gigante
			if rec.gigante then
				return
			end
			rec.gigante = u
			u.special = {
				every = 9,
				range = 24,
				pause = 3.4,
				next = G.now() + 1,
				fn = function(me, t)
					return giant(me, t, rec)
				end,
			}
		end,
	}
end
