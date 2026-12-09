-- PROCIONE (stella E, creatura): il procione morde come sempre, ma ha la mascherina da ladro. Ogni tanto
-- sgattaiola alle spalle del nemico "SSST...", gli fruga in tasca ("FRUGA FRUGA", cerchio d'avviso) e con
-- uno strattone gli sfila una moneta luccicante. Poi scappa verso di te con la moneta sulla schiena: se il
-- nemico lo raggiunge se la riprende ("RIDAMMELA!"), altrimenti te la porta e ti cura: "TUA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local MASK = Color3.fromRGB(25, 25, 30)

	local function steal(me, t, rec)
		local model = me.model
		local u = S.owner(rec)
		if not (model and model.Parent and t and t.alive and u and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local h = S.height(model)
		S.hold(me, 3.2)
		local tp = S.ground(G.pos(t))
		local from = me.pos
		local behind = S.ground(tp + G.flatDir(from, tp) * 2.2)
		S.say(model, "SSST...", Color3.fromRGB(200, 200, 210), 0.6)
		S.anim(0.45, function(a)
			if me.alive then
				me.pos = from:Lerp(behind, S.ease.inOut(a))
			end
		end)
		local coin = nil
		S.seq({
			{ 0.45, function()
				S.say(G.pos(t) + UP * 3, "FRUGA FRUGA", c, 0.6)
				S.warn(behind, 3.5, 0.6, c)
			end },
			{ 1.05, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local _, list = S.hit(me, behind, 3.5, 6 * k, { knock = 12, fx = item.fx, bag = rec })
				if not (list and list[1]) then
					S.say(model, "UFFA!", c, 0.6)
					return
				end
				local victim = list[1].u
				coin = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.2, 1.2), color = c, mat = "Metal", life = 2.6 })
				S.show("sparkle", G.pos(victim), { c = c, n = 8 })
				S.say(model, "PRESA!", c, 0.6)
				-- la fuga verso il padrone
				local start = me.pos
				local goal = S.ground(G.pos(u) - G.flatDir(start, G.pos(u)) * 3)
				local lost = false
				S.anim(1.2, function(a)
					if not (me.alive and coin.Parent) or lost then
						return
					end
					me.pos = start:Lerp(goal, a)
					me.facing = G.flatDir(start, goal)
					coin.CFrame = CFrame.new(me.pos + UP * (h + 0.6)) * CFrame.Angles(0, a * 12, math.pi / 2)
					if a > 0.25 and victim.alive and (G.pos(victim) - me.pos).Magnitude < 3 then
						lost = true
						S.say(victim.model or G.pos(victim), "RIDAMMELA!", Color3.new(1, 1, 1), 0.8)
						S.fly(coin, coin.Position, G.pos(victim) + UP * 2, 0.3, 2, function()
							S.remove(coin)
						end)
					end
				end, function()
					if lost or not coin.Parent then
						return
					end
					S.fly(coin, coin.Position, G.pos(u) + UP * 2, 0.3, 3, function()
						S.remove(coin)
						if u.alive then
							S.fx("coins", { pos = G.pos(u) })
							S.say(u.model, "TUA!", c, 0.7)
							G.heal(u, 6 * k, u)
						end
					end)
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			local model = u.model
			if not model then
				return
			end
			-- la mascherina da ladro, davanti alla testa
			local h = S.height(model)
			local mask = S.part({ size = Vector3.new(h * 0.7, h * 0.18, 0.12), color = MASK })
			S.loop(function()
				if not (u.alive and model.Parent and S.alive(rec)) then
					S.remove(mask)
					return false
				end
				mask.CFrame = S.face(u.pos, u.facing or Vector3.new(0, 0, -1)) * CFrame.new(0, h * 0.75, -h * 0.75)
				return true
			end, 30)
			u.special = {
				every = 7,
				range = 26,
				pause = 3.2,
				next = G.now() + 0.3,
				fn = function(me, t)
					return steal(me, t, rec)
				end,
			}
		end,
	}
end
