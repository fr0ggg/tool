-- ARANCIA (stella E, lancio): lanci un'arancia ad arco verso il nemico; in volo gira e si sbuccia a
-- spirale, e la buccia cade a terra lungo la traiettoria come un nastro arancione. Dove atterra (cerchio
-- d'avviso) fa "SPLOF!" e si apre in cinque spicchi che saltano intorno. Il nastro di buccia fa
-- scivolare chi lo pesta ("SCIVOLA!"); gli spicchi curano te e i tuoi amici se li raccogliete, e
-- quelli rimasti alla fine saltano da te da soli ("SPREMUTA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 20)
	local PULP = Color3.fromRGB(255, 190, 70)

	local function launch(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ORANGE)
		local e = G.nearestEnemy(u.team, S.aim(u, rec.ps.aim, 50), 16) or S.enemy(u, 40)
		local at = e and S.ground(G.pos(e)) or S.front(u, 16, rec.ps.aim)
		local from = G.pos(u) + UP * 2 + G.flatDir(G.pos(u), at) * 1.5
		local R = math.clamp(4 * (item.size or 1), 3.5, 7)
		S.say(u.model, "VITAMINA!", ORANGE, 0.8)
		S.warn(at, R, 0.9, c)
		local fruit = S.model(item, { height = 1.6 * math.clamp(item.size or 1, 0.7, 2) })
		S.remove(fruit, 2)
		-- la buccia: pezzi di nastro che cadono lungo il volo
		local peel = {}
		S.fly(fruit, from, at + UP * 1, 0.9, 7, nil, 3)
		for i = 1, 6 do
			S.seq({
				{ i * 0.13, function()
					local p = S.ground(from:Lerp(at, i / 7))
					local seg = S.part({ size = Vector3.new(1.4, 0.12, (at - from).Magnitude / 6.5), cf = S.face(p + UP * 0.07, at - from) * CFrame.Angles(0, (i % 2) * 0.5 - 0.25, 0), color = item.colors[1] or ORANGE, life = 6.5 })
					peel[#peel + 1] = { part = seg, pos = p }
				end },
			})
		end
		S.seq({
			{ 0.9, function()
				S.remove(fruit)
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.fx("pop", { pos = at + UP, r = R, c = PULP })
				S.show("label", at + UP * 4, { tx = "SPLOF!", c = ORANGE })
				S.show("props", at + UP, { c = PULP, n = 8, mode = "wedge" })
				S.hit(u, at, R, 12 * k, { knock = 25, fx = item.fx, bag = rec })
				-- cinque spicchi che saltano intorno
				local wedges = {}
				for i = 1, 5 do
					local a = i * math.pi * 2 / 5
					local p = S.ground(at + Vector3.new(math.cos(a), 0, math.sin(a)) * 4)
					local wd = S.part({ shape = "Wedge", size = Vector3.new(0.8, 0.8, 1.4), color = PULP, life = 6 })
					S.fly(wd, at + UP * 2, p + UP * 0.4, 0.45, 3, nil, 1)
					wedges[i] = { part = wd, pos = p }
				end
				local slipped = {}
				S.loop(function(dt, t)
					if not (u.alive and S.alive(rec)) or t > 5 then
						return false
					end
					-- nastro scivoloso (attivo dopo 0,5 s, quando e' gia' ben visibile a terra)
					for i = 1, #peel do
						local list = (t > 0.5) and S.targets(u.team, peel[i].pos, 1.6) or {}
						for j = 1, #list do
							local o = list[j].u
							if not slipped[o] then
								slipped[o] = true
								S.hitOne(u, o, 3 * k, { knock = 10, up = 14, fx = item.fx, bag = rec })
								S.status(o, "confuse", 1, 1, u)
								S.show("label", o, { tx = "SCIVOLA!", c = ORANGE })
							end
						end
					end
					-- spicchi da raccogliere (tu o i tuoi amici)
					for i = 1, #wedges do
						local wd = wedges[i]
						if wd.part.Parent and t > 0.5 then
							local mate
							local near = G.allies(u.team, wd.pos, 3)
							for j = 1, #near do
								if near[j].u.isFighter then
									mate = near[j].u
								end
							end
							if mate then
								G.heal(mate, 5 * k, u)
								S.fx("pop", { pos = wd.pos, r = 1.5, c = PULP })
								S.remove(wd.part)
							end
						end
					end
					return true
				end, 6)
				-- alla fine gli spicchi rimasti saltano da te
				S.seq({
					{ 3.5, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						local n = 0
						for i = 1, #wedges do
							local wd = wedges[i].part
							if wd.Parent then
								n = n + 1
								S.fly(wd, wedges[i].pos, G.pos(u) + UP, 0.4, 4, function()
									S.remove(wd)
								end, 1)
							end
						end
						if n > 0 then
							S.say(u.model, "SPREMUTA!", ORANGE, 1)
							G.heal(u, 3 * n * k, u)
						end
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			S.seq({ { 0.2, function()
				launch(rec, dir)
			end } })
		end,
	}
end
