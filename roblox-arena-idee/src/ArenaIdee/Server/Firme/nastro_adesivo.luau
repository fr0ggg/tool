-- NASTRO ADESIVO (stella E, lancio): lanci il rotolo che si srotola in volo con uno "STRRRAP!",
-- lasciando dietro di se' una striscia grigia appiccicosa. Il primo nemico (cerchio sotto di lui)
-- resta incollato a terra, impacchettato da tre giri di nastro. Il rotolo non si ferma: rimbalza giu',
-- rotola verso un secondo nemico e lega anche lui; se non c'e' nessun altro torna sul primo e fa il
-- "DOPPIO GIRO!". Alla fine il nastro si stacca con un sonoro "SCRITCH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 155)

	-- tre giri di nastro attorno a un bersaglio (anelli che si stringono)
	local function wrap(u, t, c)
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 4.5, 4.5), color = c, mat = "Fabric", life = 1.8 })
		end
		S.anim(1.6, function(a)
			if not t.alive then
				return
			end
			local p = G.pos(t)
			local s = 4.5 - 2 * math.min(1, a * 4)
			for i = 1, 3 do
				local r = rings[i]
				if r.Parent then
					r.Size = Vector3.new(0.6, s, s)
					r.CFrame = CFrame.new(p + UP * (i - 2) * 1.1) * CFrame.Angles(0, a * 8 + i, math.pi / 2)
				end
			end
		end, function()
			for i = 1, 3 do
				S.remove(rings[i])
			end
			if t.alive then
				S.show("label", G.pos(t) + UP * 3, { tx = "SCRITCH!", c = c, size = 0.8 })
			end
		end)
		S.status(t, "glue", 1.2, 1, u)
		S.say(t.model or G.pos(t), "SONO INCOLLATO!", c, 1)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or GREY)
			local roll = S.model(item, { height = 1.4 * math.clamp(item.size or 1, 0.8, 1.6) })
			S.remove(roll, 5)
			local hand = G.pos(u) + UP * 2
			S.place(roll, CFrame.new(hand))
			-- la striscia di nastro che si srotola dietro al rotolo
			local strip = S.part({ size = Vector3.new(0.9, 0.06, 0.1), color = c, mat = "Fabric", life = 5 })
			local anchor = hand
			local function stretch()
				if strip.Parent and roll.Parent then
					local p = S.cf(roll).Position
					local len = math.max(0.1, (p - anchor).Magnitude)
					strip.Size = Vector3.new(0.9, 0.06, len)
					strip.CFrame = CFrame.lookAt((p + anchor) / 2, p)
				end
			end
			S.loop(function()
				if not (S.alive(rec) and roll.Parent) then
					return false
				end
				stretch()
				return true
			end, 5)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive and roll.Parent) then
					return
				end
				local t1 = S.enemy(u, 40)
				local at1 = S.ground(t1 and G.pos(t1) or (G.pos(u) + (dir or S.dir(u)) * 15))
				S.warn(at1, 3, 0.6, c)
				S.say(roll, "STRRRAP!", c, 0.8)
				S.fly(roll, hand, at1 + UP * 1.5, 0.6, 3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.hit(u, at1, 3, 6 * k, { knock = 5, fx = item.fx, bag = rec })
					if t1 and t1.alive and (G.pos(t1) - at1).Magnitude < 6 then
						wrap(u, t1, c)
					end
					anchor = at1 + UP * 0.1
					-- secondo nemico (o di nuovo il primo): il rotolo rotola per terra
					local t2 = nil
					local list = S.targets(u.team, at1, 22)
					for i = 1, #list do
						if list[i].u ~= t1 then
							t2 = list[i].u
						end
					end
					local again = t2 == nil
					t2 = t2 or t1
					if not (t2 and t2.alive) then
						S.fade(roll, 0.5)
						return
					end
					local at2 = S.ground(G.pos(t2))
					S.warn(at2, 3, 0.7, c)
					S.fly(roll, at1 + UP * 0.7, at2 + UP * 0.7, 0.7, again and 3 or 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at2 + UP * 5, { tx = again and "DOPPIO GIRO!" or "E UNO!", c = c })
						local n, l2 = S.hit(u, at2, 3, 4 * k, { knock = 5, fx = item.fx, bag = rec })
						if n > 0 and l2[1] then
							wrap(u, l2[1].u, c)
						end
						S.fade(roll, 1)
					end, 4)
				end, 4)
			end, "nastro")
		end,
	}
end
