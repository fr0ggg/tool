-- GOMITATA VOLANTE (stella O, move): il tuffo in avanti a gomito teso resta. In piu' accanto a te spunta
-- il PALETTO D'ANGOLO di un ring di gommapiuma con le sue corde: "DING DING!". Sopra ci sale un GOMITONE
-- imbottito gigante, prende la mira (il cerchio sul nemico e' l'avviso), "DALL'ANGOLO!", vola ad arco e
-- "SBAM!" atterra sul nemico. Poi batte il tappeto come l'arbitro, "UNO!", "DUE!", "TRE!": l'ultimo
-- colpo fa un'onda che lo sbalza via, e piovono coriandoli: "VITTORIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local BLUE = Color3.fromRGB(60, 110, 220)

	local function drop(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or RED
		local cS = item.colors[1] or Color3.fromRGB(240, 195, 160)
		local c = G.fxColor(item.fx, cR)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = S.ground(O - d * 3 + side * 4)
		local L = 3.4
		local post = S.part({ shape = "Cylinder", size = Vector3.new(6, 1.2, 1.2), color = cR, mat = "Metal", life = L, cf = CFrame.new(C + UP * -3) * CFrame.Angles(0, 0, math.pi / 2) })
		local pad = S.part({ size = Vector3.new(1.6, 1.4, 1.6), color = BLUE, mat = "Fabric", life = L })
		local ropes = {}
		for i = 1, 2 do
			ropes[i] = S.part({ size = Vector3.new(0.2, 0.2, 7), color = WHITE, mat = "Fabric", life = L })
		end
		local upper = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.3, 1.3), color = cS, life = L })
		local fore = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.2, 1.2), color = cS, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9), color = cR, mat = "Fabric", life = L })
		-- rise = paletto che sale, at = dove sta il gomito, tilt = colpo sul tappeto
		local st = { rise = 0, at = C + UP * 7, tilt = 0 }
		S.loop(function(dt, t)
			if not post.Parent then
				return false
			end
			local top = C + UP * (6 * st.rise)
			post.CFrame = CFrame.new(top - UP * 3) * CFrame.Angles(0, 0, math.pi / 2)
			pad.CFrame = CFrame.new(top + UP * 0.2)
			for i = 1, 2 do
				local q = top - UP * (1.2 + i * 1.3)
				local far = q + d * 7
				ropes[i].CFrame = CFrame.lookAt((q + far) / 2, far)
			end
			local p = st.at
			local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(st.tilt, 0, 0)
			tip.CFrame = cf
			upper.CFrame = cf * CFrame.new(0, 1.5, 0.2) * CFrame.Angles(0, 0, math.pi / 2)
			fore.CFrame = cf * CFrame.new(0, 0.2, 1.5) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.show("label", C + UP * 8, { tx = "DING DING!", c = WHITE, size = 1 })
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		G.after(0.35, function()
			S.say(u.model, "DALL'ANGOLO!", cR, 0.8)
			S.warn(P, 4.5, 0.9, c)
		end, "gomito mira")
		G.after(0.75, function()
			local from = st.at
			S.anim(0.5, function(a)
				st.at = from:Lerp(P + UP * 1.6, a) + UP * 9 * math.sin(a * math.pi)
				st.tilt = -a * 0.6
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SBAM!", c = c, size = 1.4 })
				S.fx("crater", { pos = P, r = 3.5 })
				S.shake(P, 0.6)
				S.hit(u, P, 4.5, 10 * k, { knock = 6, stun = 1, fx = item.fx, bag = bag })
				S.warn(P, 5, 1.3, c)
			end)
		end, "gomito vola")
		local words = { "UNO!", "DUE!", "TRE!" }
		for i = 1, 3 do
			G.after(1.6 + i * 0.4, function()
				S.anim(0.18, function(a)
					st.tilt = -0.6 + math.sin(a * math.pi) * 0.5
				end)
				S.show("label", P + UP * (7 + i * 0.4), { tx = words[i], c = WHITE, size = 0.8 + i * 0.15 })
				S.fx("thud", { pos = P, r = 2 })
				if i == 3 and u.alive then
					S.show("ring", P + UP * 0.5, { c = cR, r = 5, n = 2, dur = 0.5 })
					S.hit(u, P, 5, 6 * k, { knock = 34, up = 14, fx = item.fx, bag = bag })
					S.say(P + UP * 10, "VITTORIA!", cR, 0.9)
					S.show("confetti", P + UP * 4, { c = cR, c2 = BLUE, n = 14 })
				end
			end, "gomito conta")
		end
		G.after(3, function()
			S.fade(post, 0.3)
			S.fade(pad, 0.3)
			S.fade(upper, 0.3)
			S.fade(fore, 0.3)
			S.fade(tip, 0.3)
			for i = 1, 2 do
				S.fade(ropes[i], 0.3)
			end
		end, "gomito via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				drop(ps, item)
			end, "gomitata_volante")
		end,
	}
end
