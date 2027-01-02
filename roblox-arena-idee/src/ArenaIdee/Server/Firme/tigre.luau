-- TIGRE (stella B): si acquatta fra ciuffi d'erba alta che spuntano attorno a lei e diventa quasi
-- invisibile ("GRRR..."). Una scia di puntini arancioni disegna l'arco del balzo e un cerchio segna
-- dove atterrera': balza lontanissimo e sferra un triplo graffio di luce. Poi scatta subito, piu'
-- veloce, verso il prossimo bersaglio ("IL PROSSIMO!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAW = Color3.fromRGB(255, 150, 40)
	local GRASS = Color3.fromRGB(70, 150, 50)
	local GRASS2 = Color3.fromRGB(40, 100, 35)

	local function alpha(model, a)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				local b = d:GetAttribute("TigA0")
				if b == nil then
					b = d.Transparency
					d:SetAttribute("TigA0", b)
				end
				d.Transparency = b + (1 - b) * a
			end
		end
	end

	local function pounce(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, CLAW)
		local h = math.clamp(me.height or 3, 1.5, 10)
		me.tigerBase = me.tigerBase or me.speed
		me.speed = me.tigerBase
		S.hold(me, 2.9)

		-- 1) si acquatta fra l'erba alta e quasi sparisce
		S.pose(model, "Head", CFrame.Angles(math.rad(15), 0, 0), 0.25)
		S.say(model, "GRRR...", CLAW, 0.8)
		me.hover = -h * 0.2
		local blades = {}
		for i = 1, 6 do
			local ang = i / 6 * math.pi * 2
			local p = me.pos + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (h * 0.7)
			local b = S.part({ size = Vector3.new(0.3, h * 1.1, 0.9), shape = "Wedge", color = (i % 2 == 0) and GRASS or GRASS2, life = 2.5 })
			blades[i] = { part = b, base = p, ang = ang }
		end
		S.anim(1.5, function(a)
			for i = 1, #blades do
				local bl = blades[i]
				if bl.part.Parent then
					local grow = math.min(1, a * 4)
					local sway = math.sin(a * 12 + i) * 0.15
					bl.part.Size = Vector3.new(0.3, math.max(0.1, h * 1.1 * grow), 0.9)
					bl.part.CFrame = CFrame.new(bl.base + UP * (h * 0.55 * grow)) * CFrame.Angles(0, bl.ang, sway)
				end
			end
			if model.Parent then
				alpha(model, 0.75 * math.min(1, a * 3))
			end
		end)

		-- 2) arco tratteggiato e cerchio d'arrivo
		local P, from
		S.seq({
			{ 0.8, function()
				if not (me.alive and t.alive) then
					return
				end
				from = me.pos
				P = S.ground(G.pos(t))
				S.warn(P, 4.5, 0.7, c)
				for i = 1, 6 do
					local a = i / 7
					local p = from:Lerp(P, a) + UP * (9 * 4 * a * (1 - a) + 1)
					S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = c, neon = true, pos = p, life = 0.75 })
				end
			end },
			-- 3) il balzo
			{ 1.5, function()
				for i = 1, #blades do
					if blades[i].part.Parent then
						S.fade(blades[i].part, 0.3)
					end
				end
				if model.Parent then
					alpha(model, 0)
				end
				if not (me.alive and P) then
					return
				end
				S.pose(model, "Head", CFrame.new(), 0.1)
				S.say(model, "RAAAWR!", CLAW, 0.8)
				S.anim(0.45, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(P, a))
						me.hover = 9 * 4 * a * (1 - a)
						me.facing = G.flatDir(from, P)
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					me.hover = 0
					S.fx("thud", { pos = P, r = 3 })
					-- triplo graffio di luce
					local look = G.flatDir(from, P)
					for i = 0, 2 do
						S.seq({
							{ i * 0.12, function()
								if not (me.alive and S.alive(rec)) then
									return
								end
								local slash = S.part({ size = Vector3.new(0.3, 6, 0.3), color = c, neon = true, life = 0.5 })
								slash.CFrame = S.face(P + UP * 2.5 + Vector3.new(-look.Z, 0, look.X) * ((i - 1) * 0.9), look) * CFrame.Angles(0, 0, math.rad(35))
								S.fade(slash, 0.35)
								S.hit(me, P, 4, 4 * k, { knock = (i == 2) and 45 or 10, fx = item.fx, bag = rec })
							end },
						})
					end
					S.show("label", P + UP * 5, { tx = "ZAC ZAC ZAC!", c = c })
				end)
			end },
			-- 4) scatta verso il prossimo bersaglio, piu' veloce
			{ 2.95, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local list = G.targets(me.team, me.pos, 35)
				local nxt = nil
				for i = 1, #list do
					if list[i].u ~= t then
						nxt = list[i].u
						break
					end
				end
				nxt = nxt or (t.alive and t) or nil
				if nxt then
					me.target = nxt
					me.goal = G.pos(nxt)
					S.say(model, "IL PROSSIMO!", CLAW, 0.8)
				end
				if not me.heldBy then
					me.speed = me.tigerBase * 1.6
				end
				S.fx("dash", { model = model, c = c })
				S.seq({
					{ 2, function()
						if me.alive and not me.heldBy then
							me.speed = me.tigerBase
						end
					end },
				})
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 38,
				pause = 2.8,
				fn = function(me, t)
					return pounce(me, t, rec)
				end,
			}
		end,
	}
end
