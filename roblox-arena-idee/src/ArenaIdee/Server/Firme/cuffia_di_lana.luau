-- CUFFIA DI LANA (stella Q, buff): testa al caldo e colpi che fanno meno male, come sempre. In piu' sopra il
-- nemico arrivano due FERRI DA MAGLIA giganti che sferruzzano a tutta velocita', "TIC TIC TIC!": giro dopo
-- giro, a strisce, attorno a lui cresce una cuffia enorme (il cerchio e' l'avviso). "FATTO!": in cima cade il
-- pompon, "PLOF!", e lui resta li' intontito al calduccio ("CHE TEPORE..."). Poi la maglia si disfa e i giri
-- di lana schizzano via tutti insieme facendolo ruzzolare: "SI E' SFILATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 50, 55)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local WOOD = Color3.fromRGB(190, 140, 80)
	local ROWS = 7

	local function knit(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local L = 4
		local nA = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.4, 0.4), color = WOOD, life = L })
		local nB = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.4, 0.4), color = WOOD, life = L })
		local kA = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, life = L })
		local kB = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, life = L })
		local st = { h = 10, tic = 1, spread = 0 }
		S.loop(function(dt, t)
			if not nA.Parent then
				return false
			end
			local w = math.sin(t * 28) * 0.25 * st.tic
			local top = P + UP * st.h
			nA.CFrame = CFrame.new(top) * CFrame.Angles(0, 0.6 + w, 0.5)
			nB.CFrame = CFrame.new(top) * CFrame.Angles(0, -0.6 - w, -0.5)
			kA.CFrame = nA.CFrame * CFrame.new(4.6, 0, 0)
			kB.CFrame = nB.CFrame * CFrame.new(4.6, 0, 0)
			return u.alive
		end, L)
		S.say(P + UP * 12, "TIC TIC TIC!", c, 1.2)
		S.warn(P, 4.2, 1.6, c)
		local rows = {}
		for i = 1, ROWS do
			G.after(0.15 + i * 0.17, function()
				local r = 8.6 - i * 0.55
				rows[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.05, r, r), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", transp = 0.15, life = L - 0.3, cf = CFrame.new(P + UP * (0.5 + (i - 1) * 1.05)) * CFrame.Angles(0, 0, math.pi / 2) })
				S.show("smoke", P + UP * (0.5 + i), { c = c2, n = 1 })
			end, "cuffia_di_lana")
		end
		local pom = S.part({ shape = "Ball", size = Vector3.new(2.8, 2.8, 2.8), color = c2, mat = "Fabric", cf = CFrame.new(P + UP * 9), transp = 1, life = L })
		S.seq({
			{ 1.4, function()
				st.tic = 0
				S.say(P + UP * 11, "FATTO!", c1, 0.6)
				pom.Transparency = 0
				local from = P + UP * 9.5
				S.anim(0.22, function(a)
					pom.CFrame = CFrame.new(from:Lerp(P + UP * 8.2, a * a))
				end)
				S.anim(0.4, function(a)
					st.h = 10 + 6 * a
				end)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 10, { tx = "PLOF!", c = c2, size = 1.2 })
				S.hit(u, P, 4.2, 8 * k, { knock = 0, stun = 1.1, slow = 1.5, fx = item.fx, bag = bag })
				S.say(P + UP * 6, "CHE TEPORE...", c1, 1)
				S.fade(nA, 0.4)
				S.fade(nB, 0.4)
				S.fade(kA, 0.4)
				S.fade(kB, 0.4)
			end },
			{ 2.4, function()
				S.warn(P, 4.6, 0.7, c)
				S.say(P + UP * 9, "...UN FILO TIRA?", c2, 0.6)
			end },
			{ 3.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "SI E' SFILATA!", c = c1, size = 1 })
				S.hit(u, P, 4.6, 6 * k, { knock = 18, up = 12, fx = item.fx, bag = bag })
				S.show("confetti", P + UP * 4, { c = c1, c2 = c2, n = 12 })
				for i = 1, ROWS do
					local p = rows[i]
					if p and p.Parent then
						local a0 = p.CFrame
						local ang = i * 2.4
						local out = Vector3.new(math.cos(ang), 0.6, math.sin(ang)) * 9
						S.anim(0.5, function(a)
							p.CFrame = a0 + out * a
						end)
						S.fade(p, 0.5)
					end
				end
				S.fade(pom, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				knit(ps, item)
			end, "cuffia_di_lana")
		end,
	}
end
