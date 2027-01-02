-- SPUMA PER CAPELLI (stella Q, bomb): la bomboletta che si attacca e scoppia in una montagna di schiuma
-- resta. In piu' attorno al nemico si gonfia un mucchio di spuma (il cerchio e' l'avviso) e arrivano due
-- MANONE coi guanti bianchi da parrucchiere che la strizzano come si fa coi capelli: "SCRUNCH! SCRUNCH!",
-- a ogni strizzata la spuma sbuffa e lo impiastriccia. Poi "E ORA... VOLUME!": la spuma si gonfia
-- tutta in un colpo, enorme e soffice, "VOLUMONE!", e lo sbalza via lento e appiccicoso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(250, 252, 255)
	local SKY = Color3.fromRGB(160, 215, 255)
	local GLOVE = Color3.fromRGB(245, 245, 245)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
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
				local cF = item.colors[1] or FOAM
				local cS = item.colors[2] or SKY
				local c = G.fxColor(item.fx, cS)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local heap = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cF, mat = "Sand", life = L })
				local puff = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cS, mat = "Sand", life = L })
				local hands = {}
				for h = 1, 2 do
					local hand = { palm = S.part({ shape = "Ball", size = Vector3.new(1.4, 3, 3), color = GLOVE, mat = "Fabric", life = L }), f = {} }
					for i = 1, 3 do
						hand.f[i] = S.part({ size = Vector3.new(0.7, 0.7, 2.2), color = GLOVE, mat = "Fabric", life = L })
					end
					hands[h] = hand
				end
				-- g = grandezza della spuma; sq = strizzata (0..1); hy = quota delle mani; gap = distanza delle mani
				local st = { g = 0, sq = 0, hy = 12, gap = 6 }
				S.loop(function(dt, t)
					if not heap.Parent then
						return false
					end
					local w = 6 * st.g * (1 + st.sq * 0.25)
					local h = 4 * st.g * (1 - st.sq * 0.45)
					heap.Size = Vector3.new(math.max(0.5, w), math.max(0.5, h), math.max(0.5, w))
					heap.CFrame = CFrame.new(P + UP * (h * 0.35))
					puff.Size = heap.Size * 0.55
					puff.CFrame = CFrame.new(P + UP * (h * 0.7) + sd * math.sin(t * 3) * 0.4)
					for s = 1, 2 do
						local side = (s == 1) and 1 or -1
						local pos = P + sd * side * (st.gap + 0.7) + UP * (st.hy + 2)
						local F = CFrame.lookAt(pos, pos - sd * side)
						hands[s].palm.CFrame = F
						for i = 1, 3 do
							hands[s].f[i].CFrame = F * CFrame.new(0, (i - 2) * 0.9, -0.4) * CFrame.Angles(-0.2 - st.sq * 1.1, 0, 0) * CFrame.new(0, 0, -1.3)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.g = S.ease.back(a)
				end)
				S.anim(0.4, function(a)
					st.hy = 12 * (1 - S.ease.out(a))
				end)
				S.warn(P, 3.6, 0.7, c)
				S.say(P + UP * 7, "UN PO' DI PIEGA?", cS, 0.6)
				local function scrunch(at, warnNext)
					S.seq({
						{ at, function()
							S.anim(0.15, function(a)
								st.gap = 6 - 3 * a
								st.sq = a
							end)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "SCRUNCH!", c = cS, size = 1 })
							S.show("smoke", P + UP * 2, { c = cF, n = 5 })
							S.hit(u, P, 3.6, 3 * k, { knock = 2, slow = 1.2, fx = item.fx, bag = rec })
							if warnNext then
								S.warn(P, 3.6, 0.55, c)
							end
						end },
						{ at + 0.3, function()
							S.anim(0.2, function(a)
								st.gap = 3 + 3 * a
								st.sq = 1 - a
							end)
						end },
					})
				end
				scrunch(0.7, true)
				scrunch(1.3, false)
				S.seq({
					{ 1.55, function()
						S.say(P + UP * 8, "E ORA... VOLUME!", cS, 0.7)
						S.warn(P, 6, 0.7, c)
						S.anim(0.5, function(a)
							st.hy = 6 * a
							st.gap = 6 + 3 * a
						end)
					end },
					{ 2.25, function()
						S.anim(0.25, function(a)
							st.g = 1 + 1.4 * S.ease.back(a)
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "VOLUMONE!", c = cF, size = 1.4 })
						S.show("sparkle", P + UP * 4, { c = cS, n = 10 })
						S.hit(u, P, 6, 8 * k, { knock = 16, up = 12, slow = 2.5, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.fade(heap, 0.4)
						S.fade(puff, 0.4)
						for s = 1, 2 do
							S.fade(hands[s].palm, 0.3)
							for i = 1, 3 do
								S.fade(hands[s].f[i], 0.3)
							end
						end
					end },
				})
			end, "spuma_per_capelli")
		end,
	}
end
