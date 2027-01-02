-- MOKA (stella H, buff): il caffe' ti fa correre come sempre. In piu' sotto i piedi del nemico si accende
-- un fornello: un anello di fiammelle blu (l'avviso) con la moka in mezzo che borbotta "BLUB... BLUB..."
-- mentre la barra CAFFE' si riempie. Poi "FFFSSST!": il coperchio salta, le fiamme divampano e la moka
-- sbuffa un geyser di caffe' bollente che lancia in aria chi e' sopra. Resta una pozza scura e appiccicosa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(70, 140, 255)
	local COFFEE = Color3.fromRGB(90, 50, 25)
	local NF = 8

	local function brew(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = G.fxColor(item.fx, BLUE)
		local e = S.enemy(u, 50)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local R = 3.6
		-- il fornello: la griglia scura e le fiammelle
		local grate = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2 + 1, R * 2 + 1), cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(40, 40, 45), mat = "Metal", transp = 0.3, life = 3 })
		local flames = {}
		for i = 1, NF do
			flames[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.9, 0.5), color = cB, neon = true, life = 3 })
		end
		local moka = S.model(item, { height = 2.6 })
		S.remove(moka, 3)
		local lid = S.lid(moka, { size = Vector3.new(1.2, 0.2, 1.2), pos = Vector3.new(0, S.height(moka), 0), hinge = Vector3.new(0, 0, 0.6), color = item.colors[1] or Color3.fromRGB(190, 190, 200), mat = "Metal" })
		local st = { flare = 1, rattle = 0 }
		S.loop(function(dt, t)
			if not grate.Parent then
				return false
			end
			for i = 1, NF do
				local a = i * math.pi * 2 / NF
				local h = st.flare * (0.9 + math.sin(t * 25 + i * 1.7) * 0.25)
				flames[i].Size = Vector3.new(0.5 * st.flare, h, 0.5 * st.flare)
				flames[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * (0.2 + h / 2))
			end
			if moka.Parent then
				S.place(moka, CFrame.new(P + UP * 0.25) * CFrame.Angles(math.sin(t * 45) * 0.08 * st.rattle, t * st.rattle, 0))
			end
			return true
		end, 3)
		S.fx("poof", { pos = P + UP, r = 2, c = cB })
		S.warn(P, R + 0.4, 1.3, cB)
		S.show("meter", P + UP * 6, { tx = "CAFFE'", c = COFFEE, dur = 1.2 })
		S.seq({
			{ 0.3, function()
				st.rattle = 1
				S.say(moka, "BLUB... BLUB...", Color3.fromRGB(230, 200, 160), 1)
				S.show("smoke", P + UP * 3, { c = Color3.fromRGB(230, 230, 230), n = 3 })
			end },
			{ 1.3, function()
				lid:open(0.15, 120)
				st.flare = 2.4
				st.rattle = 2
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "FFFSSST!", c = COFFEE, size = 1.2 })
				S.fx("geyser", { c = COFFEE, pos = P, r = 3 })
				local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.4, 2.4), color = COFFEE, mat = "Glass", life = 1.2 })
				S.anim(0.25, function(a)
					if col.Parent then
						local h = 1 + 15 * S.ease.out(a)
						col.Size = Vector3.new(h, 2.4, 2.4)
						col.CFrame = CFrame.new(P + UP * (2.5 + h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.fade(col, 0.5)
				end)
				S.hit(u, P, R + 0.4, 10 * k, { knock = 10, up = 30, burn = 1.2, fx = item.fx, bag = bag })
				S.warn(P, R + 1, 0.7, COFFEE)
			end },
			-- la pozza di caffe' che ricade
			{ 2, function()
				st.flare = 0.4
				if not u.alive then
					return
				end
				S.say(grate, "TIC.", Color3.fromRGB(200, 200, 210), 0.5)
				S.show("props", P + UP * 10, { mode = "ball", c = COFFEE, n = 10, size = 0.4 })
				grate.Color = COFFEE
				S.hit(u, P, R + 1, 3 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				S.fade(moka, 0.3)
				S.fade(grate, 0.3)
				for i = 1, NF do
					S.remove(flames[i])
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				brew(ps, item)
			end, "moka")
		end,
	}
end
