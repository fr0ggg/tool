-- DIECI E LODE (stella M, buff): ti senti un genio e picchi fortissimo, come sempre. In piu' accanto a te
-- compare il voto in oro: lo "0" parte rotolando come un cerchione sulla pista segnata, "ZERO SBAVATURE!",
-- e travolge il nemico; l'"1" atterra dietro di lui, traballa e gli crolla addosso come un albero, "TOC!".
-- Per finire "E LODE!": una corona d'alloro ti gira sopra la testa tra le scintille.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local LEAF = Color3.fromRGB(70, 170, 70)

	local function grade(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 240, 120))
		local U0 = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U0, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.6
		local A = U0 + d * 3
		local zero = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 4, 4), color = cG, mat = "Metal", life = L })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.2, 2.2), color = Color3.fromRGB(60, 40, 10), life = L })
		local one = S.part({ size = Vector3.new(1.2, 8, 1.2), color = cG, mat = "Metal", life = L })
		local nib = S.part({ size = Vector3.new(1.2, 0.8, 1.8), color = cG, mat = "Metal", life = L })
		local st = { zp = A, roll = 0, fall = 0, oneY = 24 }
		local OB = P + d * 4.5
		S.loop(function()
			if not zero.Parent then
				return false
			end
			local zc = S.face(st.zp + UP * 2, d) * CFrame.Angles(-st.roll, 0, 0)
			zero.CFrame = zc
			hole.CFrame = zc
			local oc = S.face(OB + UP * st.oneY, -d) * CFrame.Angles(-st.fall, 0, 0) * CFrame.new(0, 4, 0)
			one.CFrame = oc
			nib.CFrame = oc * CFrame.new(0, 3.5, 0.6) * CFrame.Angles(-0.6, 0, 0)
			return true
		end, L)
		S.say(A + UP * 6, "ZERO SBAVATURE!", cG, 0.8)
		for i = 1, 3 do
			S.warn(A:Lerp(P, i / 3), 2.2, 0.7, c)
		end
		S.anim(0.5, function(a)
			st.oneY = 24 * (1 - a * a)
		end)
		local seen = {}
		S.seq({
			{ 0.7, function()
				local last = A
				S.anim(0.55, function(a, dt)
					if not u.alive then
						return
					end
					local p = A:Lerp(P + d * 1.5, a)
					st.zp = p
					st.roll = st.roll + dt * 12
					S.sweep(u, last + UP * 2, p + UP * 2, 1.8, 5 * k, { knock = 12, fx = item.fx, bag = bag }, seen)
					last = p
				end, function()
					S.fade(zero, 0.4)
					S.fade(hole, 0.4)
				end)
			end },
			{ 1.1, function()
				S.say(one, "TRABALLA...", cG, 0.6)
				S.warn(P, 3.5, 0.8, c)
				S.anim(0.6, function(a)
					st.fall = math.sin(a * math.pi * 3) * 0.12
				end)
			end },
			{ 1.7, function()
				S.anim(0.25, function(a)
					st.fall = 1.57 * a * a
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC!", c = cG, size = 1.3 })
				S.fx("thud", { pos = P, r = 4 })
				S.shake(P, 0.4)
				S.hit(u, P, 3.5, 7 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				S.fade(one, 0.4)
				S.fade(nib, 0.4)
				if not u.alive then
					return
				end
				S.title(u, "E LODE!", cG)
				S.show("sparkle", u.model or G.pos(u), { c = cG, n = 12 })
				local leaves = {}
				for i = 1, 6 do
					leaves[i] = S.part({ size = Vector3.new(0.4, 0.2, 0.9), color = LEAF, life = 1.4 })
				end
				S.anim(1.3, function(a)
					local H = G.pos(u) + UP * (3.6 + 0.3 * math.sin(a * 12))
					for i = 1, 6 do
						local ang = i / 6 * math.pi * 2 + a * 6
						local p = H + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.1
						if leaves[i].Parent then
							leaves[i].CFrame = S.face(p, Vector3.new(-math.sin(ang), 0, math.cos(ang)))
						end
					end
				end)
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
				grade(ps, item)
			end, "dieci_e_lode")
		end,
	}
end
