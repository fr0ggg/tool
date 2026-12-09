-- MATITA (stella D, arma): i lanci normali restano. Al primo lancio e poi ogni 4 compare una matita
-- gigante che disegna per terra un cerchio attorno al nemico (il tratto e' l'avviso). "E' VERO!": il
-- disegno diventa una buca vera, chi c'e' dentro ci cade e resta incastrato. Poi la matita si gira e
-- con la gomma lo cancella a meta': lui sfarfalla come uno schizzo confuso ("SCARABOCCHIO!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRAPHITE = Color3.fromRGB(60, 60, 70)
	local ERASER = Color3.fromRGB(255, 150, 170)
	local SEG = 12

	local function draw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GRAPHITE)
		item.ready = math.max(item.ready or 0, G.now() + 2)
		local e = S.enemy(u, 35)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local r = 3.5 * math.clamp(item.size or 1, 0.8, 1.5)
		local pencil = S.prop("art", "pencil", { item.colors[1] or Color3.fromRGB(255, 210, 60), item.colors[2] or ERASER }, 7)
		S.remove(pencil, 3.4)
		S.say(u.model, "DISEGNO!", c, 0.7)
		S.warn(P, r, 0.8, c)
		-- la matita traccia il cerchio, un trattino alla volta
		local segLen = 2 * math.pi * r / SEG + 0.2
		local segs = {}
		S.anim(0.8, function(a)
			local ang = a * math.pi * 2
			local tip = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r
			if pencil.Parent then
				S.place(pencil, CFrame.new(tip + UP * 0.2) * CFrame.Angles(0.35, ang, 0))
			end
			local want = math.floor(a * SEG + 0.001)
			while #segs < want do
				local i = #segs + 1
				local m = (i - 0.5) / SEG * math.pi * 2
				local p = P + Vector3.new(math.cos(m), 0, math.sin(m)) * r + UP * 0.08
				segs[i] = S.part({ size = Vector3.new(0.3, 0.1, segLen), color = c, cf = CFrame.lookAt(p, p + Vector3.new(-math.sin(m), 0, math.cos(m))), life = 3 })
			end
		end, function()
			if not u.alive then
				return
			end
			-- il disegno diventa vero: una buca
			S.say(P + UP * 5, "E' VERO!", c, 0.8)
			S.fx("pit", { pos = P, r = r })
			local pit = S.part({ shape = "Cylinder", size = Vector3.new(0.2, r * 2, r * 2), color = Color3.fromRGB(25, 25, 30),
				cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), life = 2.6 })
			local _, list = S.hit(u, P, r, 8 * k, { knock = 0, fx = item.fx, bag = w })
			for i = 1, #list do
				S.status(list[i].u, "glue", 1.2, 1, u)
			end
			-- la matita si gira: arriva la gomma
			if pencil.Parent then
				S.anim(0.4, function(a)
					if pencil.Parent then
						S.place(pencil, CFrame.new(P + UP * (3 + a * 3)) * CFrame.Angles(math.pi * a, 0, 0))
					end
				end)
			end
			S.warn(P, r, 0.7, ERASER)
			G.after(0.7, function()
				if not u.alive then
					return
				end
				-- la gomma strofina avanti e indietro
				S.anim(0.5, function(a)
					if pencil.Parent then
						local x = math.sin(a * math.pi * 6) * r * 0.6
						S.place(pencil, CFrame.new(P + Vector3.new(x, 4, 0)) * CFrame.Angles(math.pi, 0, 0))
					end
				end)
				S.show("props", P + UP * 2, { c = ERASER, n = 10, mode = "cube", size = 0.25 })
				local n2, list2 = S.hit(u, P, r, 6 * k, { knock = 8, bag = w })
				for i = 1, #list2 do
					local v = list2[i].u
					S.status(v, "confuse", 1.5, 1, u)
					S.show("glitch", v, { c = GRAPHITE, dur = 1.5 })
				end
				if n2 > 0 then
					S.show("label", P + UP * 5, { tx = "SCARABOCCHIO!", c = ERASER })
				end
				for i = 1, #segs do
					S.fade(segs[i], 0.4)
				end
				S.fade(pit, 0.6)
				if pencil.Parent then
					G.after(0.5, function()
						if pencil.Parent then
							S.fade(pencil, 0.3)
						end
					end, "matita via")
				end
			end, "gomma")
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return draw(ps, item, w)
		end,
	}
end
