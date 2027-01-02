-- CARTELLO LAVORI IN CORSO (stella Q, strike): il cartello che crolla in avanti resta. In piu' accanto al
-- nemico spunta il triangolo dei lavori in corso... e l'OMINO NERO disegnato sopra si stacca dal cartello!
-- Salta giu' con la sua pala, "AL LAVORO!", e lancia due palate di terra sul nemico (i cerchi avvisano dove
-- cadono). Poi il mucchietto del disegno cresce sotto di lui, "MONTAGNOLA!", e lo fa saltare in aria.
-- "LAVORO FINITO!": l'omino torna al suo posto sul cartello e lo saluta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local RED = Color3.fromRGB(215, 35, 35)
	local INK = Color3.fromRGB(20, 20, 22)
	local DIRT = Color3.fromRGB(120, 85, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[1] or Color3.fromRGB(250, 205, 40)
				local c = G.fxColor(item.fx, cS)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local M = P - side * 7
				local L = 4.2
				-- triangolo: due cunei bianchi su due cunei rossi un po' piu' grandi (il bordo)
				local tri = {}
				local function wedge(w, h, col, off, sgn, y)
					tri[#tri + 1] = { p = S.part({ shape = "Wedge", size = Vector3.new(0.3, h, w), color = col, life = L }), w = w, h = h, off = off, sgn = sgn, y = y }
				end
				wedge(2.8, 4.8, RED, -0.1, 1, 0)
				wedge(2.8, 4.8, RED, -0.1, -1, 0)
				wedge(2.1, 3.6, WHITE, 0.12, 1, 0.4)
				wedge(2.1, 3.6, WHITE, 0.12, -1, 0.4)
				local leg = S.part({ size = Vector3.new(0.4, 3, 0.4), color = Color3.fromRGB(120, 120, 125), mat = "Metal", life = L })
				local man = {
					head = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = INK, life = L }),
					body = S.part({ size = Vector3.new(0.9, 1.5, 0.2), color = INK, life = L }),
					legs = S.part({ size = Vector3.new(0.8, 1.2, 0.2), color = INK, life = L }),
					stick = S.part({ size = Vector3.new(0.18, 2.2, 0.18), color = INK, life = L }),
					blade = S.part({ size = Vector3.new(0.8, 0.5, 0.2), color = INK, life = L }),
				}
				local heap = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.7, 0.2), color = INK, life = L })
				-- up = cartello che sale; s = scala dell'omino; at = dove sta l'omino; dig = angolo della pala
				local st = { up = 0, s = 0.45, at = M + UP * 3.4, dig = -0.6, heapS = 0 }
				S.loop(function(dt, t)
					if not leg.Parent then
						return false
					end
					local base = M + UP * (5.5 * st.up - 3)
					for i = 1, #tri do
						local w = tri[i]
						local x = w.sgn > 0 and -d or d
						tri[i].p.CFrame = CFrame.fromMatrix(base + UP * (w.h / 2 + 0.6 + w.y) + side * (w.sgn * w.w / 2) - d * w.off, x, UP)
					end
					leg.CFrame = CFrame.new(base - UP * 0.9)
					local F = CFrame.fromMatrix(st.at - d * 0.3, side, UP)
					local s = st.s
					man.legs.CFrame = F * CFrame.new(0, -1.1 * s, 0)
					man.legs.Size = Vector3.new(0.8 * s, 1.2 * s, 0.2)
					man.body.CFrame = F * CFrame.new(0.2 * s, 0.2 * s, 0) * CFrame.Angles(0, 0, -0.35)
					man.body.Size = Vector3.new(0.9 * s, 1.5 * s, 0.2)
					man.head.CFrame = F * CFrame.new(0.55 * s, 1.35 * s, 0)
					man.head.Size = Vector3.new(0.8, 0.8, 0.8) * s
					local hand = F * CFrame.new(0.5 * s, 0.4 * s, -0.05) * CFrame.Angles(0, 0, st.dig)
					man.stick.CFrame = hand * CFrame.new(0, -1.1 * s, 0)
					man.stick.Size = Vector3.new(0.18, 2.2 * s, 0.18)
					man.blade.CFrame = hand * CFrame.new(0, -2.3 * s, 0)
					man.blade.Size = Vector3.new(0.8 * s, 0.5 * s, 0.2)
					heap.CFrame = CFrame.new(P + UP * (st.heapS * 1.2 - 0.2))
					heap.Size = Vector3.new(1.4 + 4 * st.heapS, 0.7 + 2.4 * st.heapS, 1.4 + 4 * st.heapS)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.up = S.ease.back(a)
				end)
				S.say(M + UP * 7, "LAVORI IN CORSO!", cS, 0.7)
				local function shovel(t0, dmg)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = S.ground(e and e.alive and G.pos(e) or P) + (side * (math.random() - 0.5) * 1.5)
						S.warn(T, 3, 0.7, c)
						S.anim(0.3, function(a)
							st.dig = -0.6 - 0.8 * a
						end, function()
							st.dig = 1
							local clod = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = DIRT, life = 1.2 })
							S.fly(clod, man.blade.Position, T + UP * 1.5, 0.4, 5, function()
								S.remove(clod)
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("props", T + UP, { mode = "ball", c = DIRT, n = 6, size = 0.4 })
								S.show("label", T + UP * 5, { tx = "SCIAF!", c = DIRT, size = 0.9 })
								S.hit(u, T, 3, dmg * k, { knock = 8, slow = 1.2, fx = item.fx, bag = rec })
							end)
						end)
					end, "cartello palata")
				end
				S.seq({
					{ 0.45, function()
						S.say(man.head, "AL LAVORO!", WHITE, 0.6)
						local from = st.at
						local to = M + side * 2.6 + UP * 2
						S.anim(0.4, function(a)
							st.s = 0.45 + 0.75 * a
							st.at = from:Lerp(to, a) + UP * (3 * a * (1 - a))
						end)
					end },
					{ 1.6, function()
						S.say(man.head, "MONTAGNOLA!", WHITE, 0.7)
						P = S.ground(e and e.alive and G.pos(e) or P)
						S.warn(P, 3.6, 0.75, c)
						S.anim(0.7, function(a)
							st.dig = math.sin(a * 18) * 0.8
							st.heapS = 0.25 * a
						end)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.heapS = 0.25 + 0.75 * a
						end)
						S.show("label", P + UP * 7, { tx = "OPLA'!", c = cS, size = 1.3 })
						S.fx("uproot", { pos = P, r = 3 })
						S.hit(u, P, 3.6, 8 * k, { knock = 10, up = 34, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						S.say(man.head, "LAVORO FINITO!", WHITE, 0.7)
						local from = st.at
						S.anim(0.45, function(a)
							st.s = 1.2 - 0.75 * a
							st.at = from:Lerp(M + UP * 3.4, a) + UP * (2 * a * (1 - a))
							st.heapS = 1 - a
						end)
					end },
					{ 3.75, function()
						for _, w in ipairs(tri) do
							S.fade(w.p, 0.35)
						end
						for _, p in pairs(man) do
							S.fade(p, 0.35)
						end
						S.fade(leg, 0.35)
						S.fade(heap, 0.35)
					end },
				})
				shovel(0.85, 3)
				shovel(1.3, 3)
			end, "cartello_lavori")
		end,
	}
end
