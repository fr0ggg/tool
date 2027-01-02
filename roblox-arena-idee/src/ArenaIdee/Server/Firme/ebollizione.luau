-- EBOLLIZIONE (stella L, aura): l'acqua bollente attorno a te resta. In piu' vicino al nemico piomba un uovo
-- gigante, "PLOF!", in una pozza che si mette subito a bollire (il cerchio e' l'avviso), e sopra si gira una
-- clessidra da cucina: "TRE MINUTI... ANZI DUE SECONDI!". L'uovo ballonzola tra le bolle "BLUB! BLUB!" e
-- quando la sabbia finisce: "DRIIIN! UOVO SODO!", il guscio salta e sputa un getto di vapore che lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 200, 255)
	local EGG = Color3.fromRGB(255, 245, 225)
	local SAND = Color3.fromRGB(240, 200, 110)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local GLASS = Color3.fromRGB(220, 240, 255)

	local function boil(ps, item)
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
		local cW = item.colors[2] or WATER
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 150, 80))
		local P = S.ground(G.pos(e))
		local R = 6
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local E = P + Vector3.new(-d.Z, 0, d.X) * 2.5
		local L = 3
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cW, neon = true, transp = 0.45, life = L })
		local egg = S.part({ shape = "Ball", size = Vector3.new(2.6, 3.4, 2.6), color = EGG, mat = "SmoothPlastic", life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(2.3, 1.2, 2.3), color = EGG, mat = "SmoothPlastic", life = L })
		local hg = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.2, 2.2), color = WOOD, mat = "Wood", life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.2, 2.2), color = WOOD, mat = "Wood", life = L }),
			S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = GLASS, mat = "Glass", transp = 0.6, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = GLASS, mat = "Glass", transp = 0.6, life = L }),
		}
		local sandT = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = SAND, mat = "Sand", life = L })
		local sandB = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = SAND, mat = "Sand", life = L })
		local st = { r = 0.5, y = 14, bob = 0, flipA = 0, sand = 0, capUp = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and pool.Parent) then
				return false
			end
			pool.Size = Vector3.new(0.2, st.r * 2, st.r * 2)
			pool.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
			local wob = math.sin(t * 24) * 0.25 * st.bob
			local ecf = CFrame.new(E + UP * (1.4 + st.y + math.abs(math.sin(t * 12)) * 0.6 * st.bob)) * CFrame.Angles(wob, 0, -wob)
			egg.CFrame = ecf
			cap.CFrame = ecf * CFrame.new(0, 1.3 + st.capUp, 0) * CFrame.Angles(st.capUp * 0.5, 0, st.capUp * 0.3)
			-- la clessidra sopra il nemico: si capovolge e la sabbia scende
			local hcf = CFrame.new(P + UP * 8.5) * CFrame.Angles(0, t, st.flipA)
			hg[1].CFrame = hcf * CFrame.new(0, 1.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
			hg[2].CFrame = hcf * CFrame.new(0, -1.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
			hg[3].CFrame = hcf * CFrame.new(0, 0.85, 0)
			hg[4].CFrame = hcf * CFrame.new(0, -0.85, 0)
			local sT = math.max(0.15, 1.4 * (1 - st.sand))
			local sB = math.max(0.15, 1.4 * st.sand)
			sandT.Size = Vector3.new(sT, sT, sT)
			sandB.Size = Vector3.new(sB, sB, sB)
			sandT.CFrame = CFrame.new(P + UP * (8.5 + 0.85))
			sandB.CFrame = CFrame.new(P + UP * (8.5 - 1.4 + sB / 2))
			return t < L
		end, L)
		S.anim(0.3, function(a)
			st.y = 14 * (1 - a * a)
		end, function()
			if not u.alive then
				return
			end
			S.show("label", E + UP * 5, { tx = "PLOF!", c = cW, size = 1 })
			S.fx("poof", { c = cW, pos = P + UP, r = 3 })
			S.warn(P, R, 1.35, c)
			S.anim(0.25, function(a)
				st.r = 0.5 + (R - 0.5) * S.ease.out(a)
			end)
			S.say(P + UP * 11, "TRE MINUTI... ANZI DUE SECONDI!", SAND, 1.1)
			S.anim(0.3, function(a)
				st.flipA = math.pi * a
			end)
			S.anim(1.3, function(a)
				st.sand = a
				st.bob = a
			end)
			for i = 1, 4 do
				G.after(i * 0.28, function()
					if u.alive then
						local a = math.random() * math.pi * 2
						local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (math.random() * (R - 1))
						local b = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cW, mat = "Glass", transp = 0.3, life = 0.6, cf = CFrame.new(q) })
						S.fly(b, q, q + UP * 2.5, 0.4, 0)
						S.show("label", q + UP * 3, { tx = "BLUB!", c = cW, size = 0.6 })
					end
				end, "ebollizione bolla")
			end
		end)
		S.seq({
			{ 1.0, function()
				if u.alive then
					S.hit(u, P, R, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
				end
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 10, { tx = "DRIIIN! UOVO SODO!", c = c, size = 1.3 })
				S.fx("geyser", { c = Color3.fromRGB(245, 245, 250), pos = E, r = 3 })
				S.show("smoke", P + UP * 3, { c = Color3.fromRGB(245, 245, 250), n = 10, r = R * 0.7 })
				S.anim(0.4, function(a)
					st.capUp = a * 9
				end)
				S.hit(u, P, R, 11 * k, { knock = 12, up = 16, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				S.fade(pool, 0.5)
				S.fade(egg, 0.5)
				S.fade(cap, 0.5)
				S.fade(sandT, 0.5)
				S.fade(sandB, 0.5)
				for i = 1, 4 do
					S.fade(hg[i], 0.5)
				end
			end },
			{ 2.7, function()
				st.on = false
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			boil(ps, item)
		end,
	}
end
