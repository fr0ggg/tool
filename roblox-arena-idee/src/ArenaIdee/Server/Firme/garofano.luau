-- GAROFANO (stella S, throw): lo lanci come un dardo e si appunta sul nemico, come sempre. In piu' accanto
-- a lui salta su un garofano gigante tutto arruffato di balze e grida "CHIODI DI GAROFANO!": attorno al
-- nemico spuntano tre chiodini giganti (la spezia ha proprio la forma di un chiodo!). Il garofano fa una
-- capriola e li pianta a TESTATE, a testa in giu' come un martello, "TOC! TOC! TOC!" (ogni chiodo ha il
-- suo cerchio), e a ogni colpo le balze rosa si arruffano ancora di piu'. L'ultimo chiodo, enorme, spunta
-- proprio sotto i piedi del nemico: capriolone, "TOOONC!", e lui salta per aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(245, 110, 160)
	local STEM = Color3.fromRGB(110, 165, 120)
	local CLOVE = Color3.fromRGB(120, 70, 40)
	local NF = 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[1] or PINK
				local cS = item.colors[2] or STEM
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local st = { H = P + side * 5 + UP * 3.6, flip = 0, fluff = 0, on = true }
				local stem = S.part({ size = Vector3.new(0.3, 3.2, 0.3), color = cS, life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.4, 1.8), color = cP, mat = "Fabric", life = L })
				local frills = {}
				for i = 1, NF do
					frills[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.4, 2.4), color = cP, mat = "Fabric", life = L })
				end
				local cloves = {}
				local function clove(Q, s)
					local shaft = S.part({ size = Vector3.new(0.5 * s, 2.2 * s, 0.5 * s), color = CLOVE, mat = "Wood", life = L, pos = Q - UP * 2 })
					local knob = S.part({ shape = "Ball", size = Vector3.new(1 * s, 1 * s, 1 * s), color = CLOVE, mat = "Wood", life = L, pos = Q - UP * 2 })
					local cl = { Q = Q, s = s, h = -2, shaft = shaft, knob = knob }
					cloves[#cloves + 1] = cl
					S.anim(0.25, function(a)
						cl.h = -2 + 2 * S.ease.back(a)
					end)
					return cl
				end
				S.loop(function(dt, t)
					if not (st.on and head.Parent) then
						return false
					end
					local F = CFrame.new(st.H) * CFrame.fromAxisAngle(side, st.flip)
					stem.CFrame = F * CFrame.new(0, -2.1, 0)
					head.CFrame = F
					for i = 1, NF do
						local wob = math.sin(t * 20 + i) * 0.25 * st.fluff
						frills[i].CFrame = F * CFrame.Angles(0, i * math.pi / NF, 0) * CFrame.Angles(0, 0, math.pi / 2 + 0.5 + wob) * CFrame.new(0.3 * st.fluff, 0, 0)
					end
					for i = 1, #cloves do
						local cl = cloves[i]
						cl.shaft.CFrame = CFrame.new(cl.Q + UP * (cl.h + 1.1 * cl.s - 0.6))
						cl.knob.CFrame = CFrame.new(cl.Q + UP * (cl.h + 2.2 * cl.s - 0.4))
					end
					return S.alive(rec)
				end, L)
				S.say(head, "CHIODI DI GAROFANO!", cP, 0.9)
				local spots = {}
				for i = 1, 3 do
					local a = i * math.pi * 2 / 3
					spots[i] = clove(P + (d * math.cos(a) + side * math.sin(a)) * 2.4, 1)
				end
				-- capriola fino sopra il chiodo e testata a testa in giu'
				local function bonk(cl, t0, big)
					G.after(t0, function()
						local R = big and 3.4 or 2.6
						S.warn(cl.Q, R, big and 0.7 or 0.55, c)
						local from = st.H
						local f0 = st.flip
						local top = cl.Q + UP * (2.2 * cl.s + 1.2)
						local T = big and 0.7 or 0.55
						local target = (f0 < 0.1) and math.pi or (math.pi + math.pi * 2 * (big and 2 or 1))
						S.anim(T, function(a)
							local arc = (big and 9 or 4) * 4 * a * (1 - a)
							st.H = from:Lerp(top, S.ease.inOut(a)) + UP * arc
							st.flip = f0 + (target - f0) * a
						end, function()
							st.flip = math.pi
							st.fluff = 1
							cl.h = cl.h - 1.2 * cl.s
							S.anim(0.3, function(a)
								st.fluff = 1 - a * 0.5
							end)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("props", cl.Q + UP * 2, { c = cP, n = big and 10 or 5, mode = "cyl" })
							if big then
								S.show("label", cl.Q + UP * 7, { tx = "TOOONC!", c = cP, size = 1.4 })
								S.shake(cl.Q, 1.2)
								S.hit(u, cl.Q, R, 9 * k, { knock = 10, up = 28, fx = item.fx, bag = rec })
							else
								S.show("label", cl.Q + UP * 5, { tx = "TOC!", c = CLOVE, size = 0.8 })
								S.hit(u, cl.Q, R, 4 * k, { knock = 5, slow = 0.8, fx = item.fx, bag = rec })
							end
						end)
					end, "garofano testata")
				end
				bonk(spots[1], 0.4, false)
				bonk(spots[2], 1.0, false)
				bonk(spots[3], 1.6, false)
				G.after(2.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local Q = S.ground((e and e.alive and G.pos(e)) or P)
					S.say(Q + UP * 6, "L'ULTIMO!", CLOVE, 0.7)
					bonk(clove(Q, 2), 0, true)
				end, "garofano ultimo")
				G.after(3.4, function()
					st.on = false
					S.fade(stem, 0.3)
					S.fade(head, 0.3)
					for i = 1, NF do
						S.fade(frills[i], 0.3)
					end
					for i = 1, #cloves do
						S.fade(cloves[i].shaft, 0.3)
						S.fade(cloves[i].knob, 0.3)
					end
				end, "garofano fine")
			end, "garofano")
		end,
	}
end
