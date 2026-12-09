-- STEGOSAURO (stella D, evocazione): lo stegosauro normale cammina e picchia. Ogni tanto si pianta,
-- frusta l'aria con la coda chiodata ("SWISH! SWISH!") e tre placche della schiena si accendono di arancione.
-- Sotto il nemico compaiono tre cerchi: le placche partono come dischi che rotolano nell'aria ("ZAC!").
-- Poi le placche ricrescono sulla schiena una alla volta: "PLINK... PLINK... PLINK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(255, 150, 40)
	local BONE = Color3.fromRGB(235, 220, 180)

	local function volley(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GLOW)
		local plateC = item.colors[2] or BONE
		local h = math.clamp(me.height or 5, 3, 12)
		local face = me.facing or G.flatDir(me.pos, G.pos(t))
		local function back(i)
			-- punto sulla schiena (i = -1, 0, 1 dalla testa alla coda)
			return me.pos + UP * (h * 0.78) - face * (i * h * 0.22)
		end
		me.busy = true
		S.hold(me, 3.4)
		S.say(model, "SWISH! SWISH!", c, 0.9)
		for i = 0, 3 do
			S.seq({ { i * 0.17, function()
				if model.Parent then
					S.pose(model, "Tail", CFrame.Angles(0, (i % 2 == 0) and 0.8 or -0.8, 0), 0.15)
				end
			end } })
		end
		-- tre placche che si accendono (dischi a forma di ruota)
		local d = h * 0.38
		local plates = {}
		for i = 1, 3 do
			plates[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, d, d), color = c, neon = true, transp = 1, life = 3,
				cf = S.face(back(i - 2), face) })
		end
		S.anim(0.5, function(a)
			for i = 1, 3 do
				if plates[i].Parent then
					plates[i].Transparency = 1 - a * 0.9
				end
			end
		end)
		-- la mira si blocca subito: tre cerchi intorno al nemico
		local tp = S.ground(G.pos(t))
		local side = Vector3.new(-face.Z, 0, face.X)
		local lands = { tp - side * 3, tp, tp + side * 3 }
		for i = 1, 3 do
			S.warn(lands[i], 2.6, 0.75 + i * 0.12, c)
		end
		for i = 1, 3 do
			S.seq({ { 0.55 + i * 0.12, function()
				local p = plates[i]
				if not (p.Parent and S.alive(rec) and me.alive) then
					return
				end
				S.fly(p, p.Position, lands[i] + UP * 1.2, 0.3, 3, function()
					S.remove(p)
					S.show("props", lands[i], { mode = "wedge", c = plateC, n = 5, r = 3, size = 0.4 })
					local n = S.hit(me, lands[i], 2.6, 6 * k, { knock = 22, fx = item.fx, bag = rec })
					if n > 0 then
						S.show("label", lands[i] + UP * 3, { tx = "ZAC!", c = c })
					end
				end, 2)
			end } })
		end
		-- le placche ricrescono una alla volta
		local regrow = {}
		for i = 1, 3 do
			S.seq({ { 1.5 + i * 0.4, function()
				if not (model.Parent and me.alive) then
					return
				end
				local p = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.2, 0.2), color = plateC, life = 2.4,
					cf = S.face(back(i - 2), me.facing or face) })
				regrow[i] = p
				S.anim(0.3, function(a)
					if p.Parent then
						local s = math.max(0.2, d * 0.8 * S.ease.back(a))
						p.Size = Vector3.new(0.3, s, s)
					end
				end)
				S.show("label", back(i - 2) + UP * 1.5, { tx = (i == 3) and "PLINK!" or "PLINK...", c = plateC, size = 0.7 })
			end } })
		end
		S.seq({ { 3.3, function()
			me.busy = nil
			S.release(me)
			if model.Parent then
				S.pose(model, "Tail", CFrame.new(), 0.3)
			end
			for i = 1, 3 do
				if regrow[i] and regrow[i].Parent then
					S.fade(regrow[i], 0.4)
				end
			end
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 30, pause = 1.2, fn = function(me, target)
				return volley(me, target, rec)
			end }
		end,
	}
end
