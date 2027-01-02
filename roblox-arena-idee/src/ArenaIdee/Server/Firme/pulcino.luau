-- PULCINO (stella E, evocazione): all'inizio va avanti UN solo pulcino minuscolo che pigola contro il
-- nemico ("pio?"), mentre gli altri restano nascosti dietro, tremanti. Appena qualcuno colpisce il
-- piccolo (o dopo un attimo) lui strilla "PIIIOOO!!": un anello rosso si accende attorno al nemico e
-- gli altri pulcini arrivano di corsa da ogni lato, si chiudono in cerchio e lo beccano tutti insieme.
-- Poi tornano a beccare le caviglie come sempre.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 60)
	local ANGRY = Color3.fromRGB(255, 70, 50)

	return {
		onSpawn = function(rec)
			local units = rec.units or {}
			local lead = units[1]
			if not (lead and lead.model) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local yel = item.colors[1] or YELLOW
			local red = G.fxColor(item.fx, ANGRY)
			local hp0 = lead.hp or 0
			local others = {}
			for i = 2, #units do
				others[#others + 1] = units[i]
				S.hold(units[i], 4)
			end
			S.say(lead.model, "pio?", yel, 0.8)
			for i = 1, #others do
				if others[i].model then
					S.say(others[i].model, "...", yel, 0.8)
				end
			end
			local fired = false
			local function angry()
				fired = true
				local src = (lead.alive and lead) or S.owner(rec)
				if not (src and S.alive(rec)) then
					return
				end
				local e = S.enemy(src, 40)
				if not e then
					for i = 1, #others do
						S.release(others[i])
					end
					return
				end
				local tp = S.ground(G.pos(e))
				if lead.alive and lead.model then
					S.say(lead.model, "PIIIOOO!!", red, 1)
				end
				S.show("label", tp + UP * 5, { tx = "PIIIOOO!!", c = red })
				S.warn(tp, 5.5, 0.75, red)
				-- gli altri arrivano da ogni lato e si chiudono in cerchio
				local n = math.max(1, #others)
				for i = 1, #others do
					local o = others[i]
					if o.alive then
						local a = (i / n) * math.pi * 2
						local ring = tp + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.5
						local from = o.pos
						S.anim(0.65, function(x)
							if o.alive then
								o.pos = S.ground(from:Lerp(ring, S.ease.out(x)))
								o.hover = math.abs(math.sin(x * math.pi * 4)) * 1.2
								o.facing = G.flatDir(o.pos, tp)
							end
						end)
					end
				end
				S.seq({
					{ 0.75, function()
						if not S.alive(rec) then
							return
						end
						for i = 1, #others do
							local o = others[i]
							if o.alive and o.model then
								S.pose(o.model, "Head", CFrame.Angles(math.rad(-50), 0, 0), 0.08)
								o.pos = S.ground(o.pos:Lerp(tp, 0.4))
							end
						end
						S.show("props", tp + UP, { c = yel, n = 10, mode = "wedge" })
						S.show("label", tp + UP * 3, { tx = "BECCA BECCA!", c = yel })
						S.hit(src.alive and src or S.owner(rec), tp, 5.5, 7 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 1.05, function()
						if not S.alive(rec) then
							return
						end
						for i = 1, #others do
							local o = others[i]
							if o.alive and o.model then
								S.pose(o.model, "Head", CFrame.new(), 0.1)
							end
						end
						S.warn(tp, 3, 0.5, red)
					end },
					{ 1.55, function()
						if not S.alive(rec) then
							return
						end
						S.show("glyphs", tp + UP * 2, { tx = "!", c = red, n = 6, mode = "burst", dur = 0.5 })
						S.hit(src.alive and src or S.owner(rec), tp, 3, 4 * k, { knock = 25, up = 20, fx = item.fx, bag = rec })
						for i = 1, #others do
							S.release(others[i])
						end
					end },
				})
			end
			S.loop(function(dt, t)
				if fired or not S.alive(rec) then
					return false
				end
				local hurt = (not lead.alive) or ((lead.hp or hp0) < hp0)
				if t > 1.3 or hurt then
					angry()
					return false
				end
				-- gli altri tremano dietro
				for i = 1, #others do
					local o = others[i]
					if o.alive then
						o.hover = math.random() * 0.25
					end
				end
				return true
			end, 3)
		end,
	}
end
