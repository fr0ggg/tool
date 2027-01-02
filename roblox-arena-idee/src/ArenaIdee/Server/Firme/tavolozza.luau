-- TAVOLOZZA (stella L, shoot): gli schizzi di colore in tutte le direzioni restano. Al primo colpo e poi ogni
-- cinque accanto al nemico si alza una tavolozza gigante col buco per il pollice e tre macchie di colore. Un
-- pennellone intinge e lo colora: "ROSSO!", "GIALLO!", "BLU!". Poi prova a fare un colore nuovo, mescola
-- tutto... "...MARRONE?!". Deluso, gli tira addosso tutta la poltiglia: "SPLOF!", che rallenta e confonde.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(225, 190, 140)
	local MUD = Color3.fromRGB(120, 85, 50)
	local NAMES = { "ROSSO!", "GIALLO!", "BLU!" }

	local function paint(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.tavBusy = G.now() + 3.1
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[2] or Color3.fromRGB(230, 40, 40), Color3.fromRGB(250, 215, 40), item.colors[3] or Color3.fromRGB(40, 90, 230) }
		local cW = item.colors[1] or WOOD
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local C = P + side * 6 + UP * 5
		local pcf = CFrame.lookAt(C, C - d) * CFrame.Angles(0, 0, 0.3)
		-- tavolozza: disco ovale messo di taglio, col buco per il pollice
		S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6, 8), color = cW, mat = "Wood", life = L, cf = pcf * CFrame.Angles(0, math.pi / 2, 0) })
		S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.2, 1.2), color = Color3.fromRGB(40, 30, 20), life = L, cf = pcf * CFrame.new(-2.3, -1.4, -0.05) * CFrame.Angles(0, math.pi / 2, 0) })
		local blobs = {}
		local spots = { Vector3.new(1.8, 1.6, -0.3), Vector3.new(2.6, -0.6, -0.3), Vector3.new(0.6, -2.1, -0.3) }
		for i = 1, 3 do
			blobs[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 0.8), color = cols[i], life = L, cf = pcf * CFrame.new(spots[i]) })
		end
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.4, 0.4), color = Color3.fromRGB(200, 60, 50), life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1, 1.6, 1), color = Color3.fromRGB(240, 235, 220), life = L })
		local st = { at = C + UP * 4 }
		S.loop(function(dt, t)
			if not tip.Parent then
				return false
			end
			local p = st.at
			tip.CFrame = CFrame.new(p)
			handle.CFrame = CFrame.lookAt(p + UP * 3.2 + side * 0.6, p) * CFrame.Angles(0, math.pi / 2, 0)
			return t < L
		end, L)
		S.say(C + UP * 5, "UN PO' DI COLORE!", cols[1], 0.7)
		S.warn(P, 3.5, 1.8, cols[2])
		local function move(to, tm, done)
			local from = st.at
			S.anim(tm, function(a)
				st.at = from:Lerp(to, S.ease.inOut(a))
			end, done)
		end
		for i = 1, 3 do
			local t0 = 0.3 + (i - 1) * 0.42
			G.after(t0, function()
				move((pcf * CFrame.new(spots[i] + Vector3.new(0, 0.8, -0.6))).Position, 0.18, function()
					tip.Color = cols[i]
					move(P + UP * 3.5, 0.2, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = NAMES[i], c = cols[i], size = 1 })
						S.show("smoke", P + UP * 2, { c = cols[i], n = 4 })
						S.hit(u, P, 3.5, 2.5 * k, { knock = 4, fx = item.fx, bag = bag })
					end)
				end)
			end, "tavolozza")
		end
		S.seq({
			{ 1.6, function()
				move(C + pcf.LookVector * -0.6, 0.2)
				S.anim(0.4, function(a)
					for i = 1, 3 do
						if blobs[i].Parent then
							blobs[i].Color = cols[i]:Lerp(MUD, a)
							blobs[i].CFrame = pcf * CFrame.new(spots[i]:Lerp(Vector3.new(1.6, -0.3, -0.3), a))
						end
					end
					tip.Color = MUD
				end)
			end },
			{ 2.0, function()
				S.say(C + UP * 5, "...MARRONE?!", MUD, 0.6)
				S.warn(P, 4.5, 0.6, MUD)
				for i = 2, 3 do
					S.fade(blobs[i], 0.2)
				end
				blobs[1].Size = Vector3.new(2.6, 2.6, 2.6)
			end },
			{ 2.4, function()
				S.fly(blobs[1], blobs[1].Position, P + UP, 0.2, 3)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.remove(blobs[1])
				S.show("label", P + UP * 6, { tx = "SPLOF!", c = MUD, size = 1.4 })
				S.part({ shape = "Cylinder", size = Vector3.new(0.2, 8, 8), color = MUD, life = 1.6, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				local _, list = S.hit(u, P, 4.5, 8 * k, { knock = 10, slow = 2, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.8)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.tavBusy or 0) then
				return
			end
			G.after(0.15, function()
				paint(ps, item, w)
			end, "tavolozza")
		end,
	}
end
