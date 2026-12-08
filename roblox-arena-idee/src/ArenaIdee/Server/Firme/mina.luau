-- MINA (stella C): due mine cadono davanti a te e si scavano una buca da sole ("BIP!"). Poi viaggiano
-- SOTTOTERRA come talpe: si vede solo la montagnola di terra che avanza verso un nemico, e il "BIP"
-- diventa sempre piu' veloce man mano che si avvicina. Quando gli arriva sotto si ferma, la lucina
-- rossa lampeggia (cerchio d'avviso) e la mina salta fuori: chi c'e' sopra vola in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(120, 85, 50)
	local RED = Color3.fromRGB(255, 50, 40)

	local function mole(rec, start, target, idx)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local mine = S.model(item, { height = 1 })
		S.place(mine, CFrame.new(start + UP * 0.4))
		S.say(mine, "BIP!", RED, 0.6)
		-- si scava la buca
		S.anim(0.6, function(a)
			if mine.Parent then
				S.place(mine, CFrame.new(start + UP * (0.4 - 1.6 * a)) * CFrame.Angles(0, a * 8, 0))
			end
		end, function()
			S.remove(mine)
			S.fx("poof", { pos = start, r = 2, c = DIRT })
		end)
		local mound = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.2, 2.2), color = DIRT, mat = "Ground", life = 10 })
		local pos = start
		local nextBip = 0
		local armed = false
		S.loop(function(dt, t)
			if not (S.alive(rec) and u and u.alive) then
				S.remove(mound)
				return false
			end
			if t < 0.6 then
				mound.CFrame = CFrame.new(pos)
				return true
			end
			local tg = (target and target.alive) and target or S.enemy(u, 60)
			local goal = tg and G.pos(tg) or (start + S.dir(u) * 20)
			local flat = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
			local dist = flat.Magnitude
			if dist < 1.5 or t > 6.5 then
				armed = true
			end
			if not armed then
				pos = S.ground(pos + flat.Unit * math.min(dist, 11 * dt))
				mound.CFrame = CFrame.new(pos + UP * 0.1) * CFrame.Angles(0, t * 3, 0)
				if t >= nextBip then
					nextBip = t + math.clamp(dist / 25, 0.12, 0.7)
					S.say(pos + UP * 2, "bip", RED, 0.3)
					S.fx("poof", { pos = pos, r = 1, c = DIRT })
				end
				return true
			end
			-- arrivata: lampeggia e salta fuori
			S.warn(pos, 4, 0.6, c)
			S.say(pos + UP * 2.5, "BIP-BIP-BIP!", RED, 0.6)
			local light = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), cf = CFrame.new(pos + UP * 0.8), color = RED, neon = true, life = 0.6 })
			S.seq({
				{ 0.6, function()
					S.remove(mound)
					S.remove(light)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("uproot", { pos = pos, r = 3 })
					local list = G.targets(u.team, pos + UP * 1.5, 4.5)
					S.boom(u, pos + UP * 1.5, 4.5, (12 + idx) * k, { fx = item.fx, knock = 10, c = c, bag = rec })
					for i = 1, #list do
						G.knock(list[i].u, UP * 85 + G.flatDir(pos, G.pos(list[i].u)) * 10)
						S.show("label", list[i].u, { tx = "IN ARIA!", c = c })
					end
				end },
			})
			return false
		end, 9)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 9
			rec.expires = G.now() + 9
			dir = dir or S.dir(u)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local foes = G.targets(u.team, G.pos(u), 60)
			for i = 1, 2 do
				local start = S.ground(spot + side * ((i - 1.5) * 4))
				local t = foes[i] and foes[i].u or (foes[1] and foes[1].u)
				mole(rec, start, t, i)
			end
		end,
	}
end
