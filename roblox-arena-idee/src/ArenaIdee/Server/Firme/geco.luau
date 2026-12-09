-- GECO (stella F, movimento): il rampino adesivo normale resta. In piu' sopra il nemico compare un vetro
-- di finestra con una lampadina accesa e una falena che le svolazza attorno. Un geco corre sul vetro a
-- testa in giu', si lecca l'occhio ("SLURP!"), punta la falena che scende sul nemico (cerchio d'avviso)
-- e si lascia cadere: "PLOF!" gli atterra in faccia, resta appiccicato e lo fa girare a vuoto. "GEK-KO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local LAMP = Color3.fromRGB(255, 230, 120)
	local MOTH = Color3.fromRGB(205, 185, 150)

	local function hunt(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local col = item.colors[1] or Color3.fromRGB(150, 220, 90)
		local c = G.fxColor(item.fx, col)
		local bag = { item = item }
		local t = S.enemy(u, 60)
		local at = t and S.ground(G.pos(t)) or S.front(u, 14, ps.aim)
		local top = at + UP * 11
		local pane = S.part({ size = Vector3.new(8, 0.3, 8), cf = CFrame.new(top), color = GLASS, mat = "Glass", transp = 0.6, life = 3.2 })
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), cf = CFrame.new(top + Vector3.new(3, -0.9, 3)), color = LAMP, neon = true, life = 3.2 })
		local moth = S.part({ size = Vector3.new(0.9, 0.1, 0.6), cf = CFrame.new(bulb.Position), color = MOTH, life = 2.4 })
		local gecko = S.model(item, { height = 1.6 })
		S.remove(gecko, 3.6)
		S.fx("spawn", { pos = top, r = 4, c = GLASS })
		-- il geco a testa in giu' sotto il vetro
		local gpos = top + Vector3.new(-3.4, -0.2, -3.4)
		local gface = Vector3.new(1, 0, 1).Unit
		local stuck = nil
		local mothAt = nil
		local function drawGecko(p, f)
			if gecko.Parent then
				S.place(gecko, CFrame.lookAt(p, p + f) * CFrame.Angles(0, 0, math.pi))
			end
		end
		drawGecko(gpos, gface)
		S.loop(function(dt, tt)
			if not moth.Parent then
				return false
			end
			local base = mothAt or bulb.Position
			moth.CFrame = CFrame.new(base + Vector3.new(math.cos(tt * 9) * 1.4, -1 + math.sin(tt * 13) * 0.4, math.sin(tt * 9) * 1.4))
				* CFrame.Angles(0, tt * 9, math.sin(tt * 40) * 0.7)
			return true
		end, 3)
		-- corre fino al centro del vetro
		local g0 = gpos
		S.anim(0.6, function(a)
			gpos = g0:Lerp(top + Vector3.new(0, -0.2, 0), a)
			drawGecko(gpos + Vector3.new(0, 0, math.sin(a * 30) * 0.15), gface)
		end)
		S.say(pane, "?", col, 0.6)
		S.seq({
			{ 0.65, function()
				S.say(pane, "SLURP!", Color3.fromRGB(255, 120, 160), 0.7)
				local tip = gpos + gface * 0.9 - UP * 0.3
				S.part({ size = Vector3.new(0.15, 0.15, 0.9), cf = CFrame.lookAt(tip, tip + gface - UP * 0.6), color = Color3.fromRGB(255, 110, 150), life = 0.3 })
			end },
			-- la falena scende sul nemico: il punto si blocca qui
			{ 0.8, function()
				if t and t.alive then
					at = S.ground(G.pos(t))
				end
				mothAt = at + UP * 5
				S.warn(at, 4, 0.7, c)
				S.show("glyphs", at + UP * 6, { tx = "!", c = col, mode = "rise", dur = 0.6 })
			end },
			{ 1.5, function()
				if not (u.alive and gecko.Parent) then
					return
				end
				S.fly(gecko, gpos, at + UP * 4.5, 0.25, 0, function()
					S.remove(moth)
					if not u.alive then
						return
					end
					S.show("label", at + UP * 6, { tx = "PLOF!", c = col })
					local _, list = S.hit(u, at, 4, 8 * k, { knock = 6, fx = item.fx, bag = bag })
					if list and list[1] then
						stuck = list[1].u
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.4, 1, u)
							S.show("glyphs", list[i].u, { tx = "?", c = col, mode = "spin", dur = 1.3 })
						end
					end
				end)
			end },
			-- resta appiccicato in faccia al nemico che si dimena
			{ 1.8, function()
				S.anim(1, function(a)
					if not gecko.Parent then
						return
					end
					local p = at + UP * 4.5
					if stuck and stuck.alive then
						p = G.pos(stuck) + UP * 1.5
					end
					drawGecko(p, Vector3.new(math.cos(a * 25), 0, math.sin(a * 25)))
				end)
			end },
			{ 2.85, function()
				if gecko.Parent then
					S.say(gecko, "GEK-KO!", col, 0.8)
					local from = S.cf(gecko).Position
					S.fly(gecko, from, S.ground(from + gface * 5) + UP * 0.3, 0.4, 3, function()
						S.fade(gecko, 0.3)
					end, 1)
				end
				if pane.Parent then
					S.fade(pane, 0.3)
					S.fade(bulb, 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item)
			S.seq({ { 0.2, function()
				hunt(ps, item)
			end } })
		end,
	}
end
