-- POTATORE TELESCOPICO (stella Q, melee): i colpi lunghi da lontano restano. Al primo colpo e poi ogni
-- quarto accanto al nemico spunta un ALBERO SPETTINATO con un ramo lunghissimo che gli pende sopra la testa:
-- "CHE DISORDINE!". L'asta si allunga a scatti fino al ramo ("ALLUNGO..."), le cesoie in cima fanno "CRIC..."
-- (il cerchio e' l'avviso) e "CROC!": il ramo cade di piatto sul nemico in una pioggia di foglie, "TONF!".
-- L'albero, finalmente in ordine, ringrazia: "MI SENTO PIU' LEGGERO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local GREEN = Color3.fromRGB(60, 140, 60)
	local BARK = Color3.fromRGB(110, 75, 45)
	local LEAF = Color3.fromRGB(80, 175, 70)

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function prune(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.pruneT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, LEAF)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = P + side * 6
		local L = 3.1
		local trunk = S.part({ shape = "Cylinder", size = Vector3.new(10, 1.6, 1.6), color = BARK, mat = "Wood", life = L })
		local crown = S.part({ shape = "Ball", size = Vector3.new(7, 6, 7), color = LEAF, mat = "Grass", life = L })
		local branch = S.part({ size = Vector3.new(0.7, 0.7, 7), color = BARK, mat = "Wood", life = L })
		local tuft = S.part({ shape = "Ball", size = Vector3.new(4, 2.2, 4), color = LEAF, mat = "Grass", life = L })
		local pole = S.part({ size = Vector3.new(0.4, 0.4, 1), color = cG, mat = "Metal", life = L })
		local jawA = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.5, 1.2), color = cS, mat = "Metal", life = L })
		local jawB = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.5, 1.2), color = cS, mat = "Metal", life = L })
		local CUT = T + UP * 8 - side * 1
		-- st.rise: l'albero esce da terra; st.fall: il ramo ruota giu'; st.reach: quanto e' lunga l'asta
		local st = { rise = 0, fall = 0, reach = 0.1, jaw = 0.5, drop = 0 }
		S.loop(function()
			if not trunk.Parent then
				return false
			end
			local y = (st.rise - 1) * 10
			trunk.CFrame = CFrame.new(T + UP * (5 + y)) * CFrame.Angles(0, 0, math.pi / 2)
			crown.CFrame = CFrame.new(T + UP * (11 + y))
			local root = CUT + UP * (y - st.drop)
			local out = (-side) * math.cos(st.fall * 1.3) - UP * math.sin(st.fall * 1.3)
			local tip = root + out * 7
			if st.fall > 0.99 then
				tip = P + UP * 0.6 - side * 1
				root = tip + side * 7
			end
			bar(branch, root, tip, 0.7)
			tuft.CFrame = CFrame.new(tip:Lerp(root, 0.25) + UP * 0.6)
			local hand = G.pos(u) + UP * 1.5
			local goal = CUT + UP * y
			local head = hand:Lerp(goal, st.reach)
			bar(pole, hand, head, 0.4)
			local dirv = (goal - hand).Unit
			jawA.CFrame = CFrame.lookAt(head, head + dirv) * CFrame.Angles(st.jaw, 0, 0) * CFrame.new(0, 0, -0.5)
			jawB.CFrame = CFrame.lookAt(head, head + dirv) * CFrame.Angles(-st.jaw, 0, math.pi) * CFrame.new(0, 0, -0.5)
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(T + UP * 14, "CHE DISORDINE!", LEAF, 0.7)
		S.warn(P, 3.6, 1.55, c)
		G.after(0.35, function()
			if not u.alive then
				return
			end
			S.say(G.pos(u) + UP * 5, "ALLUNGO...", cS, 0.6)
			for i = 1, 3 do
				G.after((i - 1) * 0.18, function()
					local from = st.reach
					S.anim(0.1, function(a)
						st.reach = from + (i / 3 - from) * a
					end)
				end, "svettatoio scatto")
			end
		end, "svettatoio allunga")
		G.after(1.05, function()
			if not u.alive then
				return
			end
			S.show("label", CUT + UP * 2, { tx = "CRIC...", c = cS, size = 0.7 })
			S.anim(0.2, function(a)
				st.jaw = 0.5 * (1 - a)
			end)
			S.anim(0.4, function(a)
				st.fall = 0.06 * math.sin(a * 18)
			end)
		end, "svettatoio cric")
		G.after(1.55, function()
			if not u.alive then
				return
			end
			S.show("label", CUT + UP * 3, { tx = "CROC!", c = cS, size = 1 })
			S.anim(0.25, function(a)
				st.fall = a * a * 0.99
				st.drop = 6.5 * a * a
			end, function()
				st.fall = 1
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TONF!", c = BARK, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "wedge", c = LEAF, n = 10, size = 0.45 })
				S.fx("thud", { pos = P, r = 3.6 })
				S.hit(u, P, 3.6, 9 * k, { stun = 0.8, knock = 6, fx = item.fx, bag = bag })
			end)
			S.anim(0.3, function(a)
				st.reach = 1 - a
			end)
		end, "svettatoio croc")
		G.after(2.3, function()
			S.say(T + UP * 13, "MI SENTO PIU' LEGGERO!", LEAF, 0.7)
		end, "svettatoio grazie")
		G.after(2.7, function()
			for _, p in ipairs({ trunk, crown, branch, tuft, pole, jawA, jawB }) do
				S.fade(p, 0.35)
			end
		end, "svettatoio fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.pruneT or 0) then
				return
			end
			G.after(0.1, function()
				prune(ps, item, w)
			end, "svettatoio")
		end,
	}
end
