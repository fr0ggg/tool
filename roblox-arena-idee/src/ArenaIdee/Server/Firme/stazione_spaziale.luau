-- STAZIONE SPAZIALE (stella E, costruzione): la stazione scende piano dal cielo e resta sospesa sopra il
-- campo; quattro pannelli solari si aprono a croce. Uno alla volta ogni pannello gira verso un nemico e si
-- accende d'arancione (un cerchio a terra segna il punto), poi gli spara un raggio. Due giri di pannelli,
-- poi "MISSIONE COMPIUTA": i pannelli si richiudono e la stazione risale nel cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PANEL = Color3.fromRGB(40, 90, 200)
	local HOT = Color3.fromRGB(255, 150, 40)
	local WHITE = Color3.fromRGB(235, 235, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local hot = G.fxColor(item.fx, HOT)
			rec.life = 8
			rec.expires = G.now() + 8
			local ground = S.ground(spot)
			local hover = ground + UP * 11
			local st = S.model(item, { height = 6 })
			S.place(st, S.face(hover + UP * 40, dir))
			S.remove(st, 8)
			S.warn(ground, 4, 0.9, cols[1] or WHITE)
			S.anim(0.9, function(a)
				if st.Parent then
					S.place(st, S.face(hover + UP * 40 * (1 - S.ease.out(a)), dir))
				end
			end)
			S.say(hover, "ATTRACCO...", WHITE, 0.9)
			-- quattro pannelli a croce: si aprono, poi ognuno gira verso il suo bersaglio
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local arms = { side, -side, dir, -dir }
			local panels = {}
			for i = 1, 4 do
				panels[i] = { p = S.part({ size = Vector3.new(0.2, 0.2, 0.2), color = PANEL, mat = "Glass", life = 8 }), aim = nil, ext = 0 }
			end
			local function placePanel(i)
				local pn = panels[i]
				if not pn.p.Parent then
					return
				end
				local c = hover + arms[i] * (2 + 2.5 * pn.ext)
				local look = pn.aim and (pn.aim - c) or (arms[i] + UP * 0.01)
				pn.p.Size = Vector3.new(3.2 * pn.ext + 0.2, 0.15, 2.4 * pn.ext + 0.2)
				pn.p.CFrame = CFrame.lookAt(c, c + look) * CFrame.Angles(math.pi / 2, 0, 0)
			end
			S.loop(function()
				if not (S.alive(rec) and st.Parent) then
					for i = 1, 4 do
						S.remove(panels[i].p)
					end
					return false
				end
				for i = 1, 4 do
					placePanel(i)
				end
				return true
			end, 8)
			S.seq({ { 0.9, function()
				S.anim(0.4, function(a)
					for i = 1, 4 do
						panels[i].ext = S.ease.back(a)
					end
				end)
				S.show("sparkle", hover, { c = PANEL, n = 8 })
			end } })
			local function fire(i)
				if not (u and u.alive and S.alive(rec) and st.Parent) then
					return
				end
				local pn = panels[i]
				local e = S.enemy(u, 45)
				local tp = e and S.ground(G.pos(e)) or S.ground(ground + arms[i] * 8)
				pn.aim = tp
				pn.p.Color = hot
				pn.p.Material = Enum.Material.Neon
				S.warn(tp, 3, 0.65, hot)
				G.after(0.65, function()
					if not (u.alive and pn.p.Parent) then
						return
					end
					S.fx("line", { big = true, c = hot, from = pn.p.Position, to = tp + UP, w = 0.5 })
					S.fx("beamhit", { c = hot, pos = tp })
					S.hit(u, tp, 3, 5 * k, { knock = 15, fx = item.fx, bag = rec })
					pn.p.Color = PANEL
					pn.p.Material = Enum.Material.Glass
				end, "firma stazione")
			end
			local steps = {}
			for r = 0, 1 do
				for i = 1, 4 do
					local idx = i
					steps[#steps + 1] = { 1.4 + r * 2.6 + (i - 1) * 0.5, function() fire(idx) end }
				end
			end
			steps[#steps + 1] = { 6.4, function()
				if not st.Parent then
					return
				end
				S.say(hover, "MISSIONE COMPIUTA", WHITE, 1.2)
				S.anim(0.4, function(a)
					for i = 1, 4 do
						panels[i].ext = 1 - a
						panels[i].aim = nil
					end
				end)
				S.anim(1.2, function(a)
					if st.Parent then
						S.place(st, S.face(hover + UP * 45 * a * a, dir))
					end
				end)
				rec.expires = G.now() + 1.4
			end }
			S.seq(steps)
		end,
	}
end
