-- LADRO (stella D): il ladro velocissimo ruba monete e vita come sempre. In piu' ogni tanto diventa
-- quasi trasparente e sguscia in punta di piedi ("SHHH...") fino al nemico (cerchio = avviso): gli
-- sfila le cose di tasca, che volano nel suo sacco ("PRESO!") e il sacco si gonfia. Scappa ridendo,
-- si gira, apre il sacco ("TENETE!") e gli rilancia tutto addosso, un oggetto dopo l'altro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SACK = Color3.fromRGB(150, 110, 70)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local LOOT = { { "sword", "" }, { "coin", "coin" }, { "shoe", "" } }

	local function near(o, p, r)
		local q = G.pos(o)
		return Vector3.new(q.X - p.X, 0, q.Z - p.Z).Magnitude <= r + (o.radius or 1)
	end

	local function ghost(model, on)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				if on then
					if d.Transparency < 1 then
						d:SetAttribute("LadroT", d.Transparency)
						d.Transparency = 0.65
					end
				elseif d:GetAttribute("LadroT") ~= nil then
					d.Transparency = d:GetAttribute("LadroT")
					d:SetAttribute("LadroT", nil)
				end
			end
		end
	end

	local function heist(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 4.2)
		ghost(model, true)
		S.say(model, "SHHH...", Color3.fromRGB(200, 200, 220), 0.9)
		local h = math.clamp(me.height or 5, 3, 10)
		local sack = S.prop("container", "bag", { SACK, SACK }, 1.6)
		S.remove(sack, 4.6)
		local loot = {}
		local inSack = {}
		local stuck = S.anim(4.2, function()
			if sack.Parent and me.alive then
				local sp = me.pos + UP * (h * 0.55 + (me.hover or 0)) - me.facing * 1.2
				S.place(sack, S.face(sp, me.facing))
				-- il bottino spunta dalla bocca del sacco
				for i = 1, #loot do
					if inSack[i] and loot[i].Parent then
						S.place(loot[i], CFrame.new(sp + UP * 1.4 + Vector3.new(i - 2, 0, 0) * 0.4))
					end
				end
			end
		end)
		local a0 = me.pos
		local spot = S.ground(G.pos(t))
		local goal = S.ground(spot - G.flatDir(a0, spot) * 2.5)
		S.warn(spot, 3.5, 0.8, c)
		-- in punta di piedi
		S.anim(0.8, function(a)
			if me.alive then
				me.pos = a0:Lerp(goal, a)
				me.facing = G.flatDir(a0, spot)
				me.hover = math.abs(math.sin(a * math.pi * 4)) * 0.4
			end
		end, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			if t.alive and near(t, spot, 3.5) then
				S.hitOne(me, t, 4 * k, { knock = 0, fx = item.fx, bag = rec })
			end
			S.say(model, "PRESO!", c, 0.7)
			for i = 1, #LOOT do
				local thing = S.prop(LOOT[i][1], LOOT[i][2], { c, Color3.fromRGB(180, 180, 190) }, 1.2)
				S.remove(thing, 4)
				loot[i] = thing
				S.fly(thing, spot + UP * 2, me.pos + UP * h, 0.35 + i * 0.1, 3, function()
					inSack[i] = true
				end)
			end
			S.grow(sack, 1, 1.4, 0.5)
			-- scappa ridendo
			local b0 = me.pos
			local away = S.ground(b0 - G.flatDir(b0, spot) * 11)
			S.seq({ { 0.5, function()
				if not me.alive then
					return
				end
				ghost(model, false)
				S.say(model, "EH EH EH!", c, 0.9)
				S.anim(0.7, function(a)
					if me.alive then
						me.pos = b0:Lerp(away, S.ease.out(a))
						me.facing = G.flatDir(spot, away)
						me.hover = math.abs(math.sin(a * math.pi * 3)) * 0.8
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					-- si gira e rilancia tutto
					me.facing = G.flatDir(me.pos, t.alive and G.pos(t) or spot)
					S.say(model, "TENETE!", c, 0.9)
					S.show("props", me.pos + UP * h, { c = c, n = 5, mode = "ball" })
					for i = 1, #loot do
						S.seq({ { (i - 1) * 0.3, function()
							local thing = loot[i]
							inSack[i] = false
							if not (thing.Parent and me.alive and S.alive(rec)) then
								return
							end
							local at = S.ground(t.alive and G.pos(t) or spot)
							S.warn(at, 3, 0.6, c)
							S.fly(thing, me.pos + UP * h, at + UP, 0.6, 5, function()
								S.fx("pop", { pos = at + UP, r = 2, c = c })
								if t.alive and near(t, at, 3) then
									S.hitOne(me, t, 5 * k, { knock = 20, fx = item.fx, bag = rec })
									S.show("label", t, { tx = "TOC!", c = c })
								end
								S.fade(thing, 0.4)
							end, 2)
						end } })
					end
				end)
			end } })
		end)
		S.seq({ { 4.1, function()
			stuck:stop()
			if model.Parent then
				ghost(model, false)
			end
			if sack.Parent then
				S.fade(sack, 0.4)
			end
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 26,
				pause = 4,
				next = G.now() + 0.8,
				fn = function(me, t)
					return heist(me, t, rec)
				end,
			}
		end,
	}
end
