-- BABA' (stella K, throw): il babà morbido che rimbalza di testa in testa resta. In piu' accanto a te
-- spuntano tre babà giganti lucidi di sciroppo che giocano a CAVALLINA: uno salta, il secondo gli passa
-- sopra, il terzo scavalca tutti e due ("HOP!" "HOP!"), sempre piu' vicini al nemico (ogni atterraggio ha il
-- suo cerchio). L'ultimo gli atterra addosso, "SPLOSH!": schizza sciroppo dorato che rallenta. "SALTA CHI PUO'!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local Z90 = CFrame.Angles(0, 0, math.pi / 2)
	local CAKE = Color3.fromRGB(205, 140, 60)
	local SYRUP = Color3.fromRGB(255, 190, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.5)
			local cC = item.colors[1] or CAKE
			local cS = item.colors[2] or SYRUP
			local c = G.fxColor(item.fx, cS)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local side = Vector3.new(-fwd.Z, 0, fwd.X)
			local A = S.ground(G.pos(u))
			local H, W = 2.2 * s, 2.2 * s
			local babas = {}
			for i = 1, 3 do
				local b = {}
				b.body = S.part({ shape = "Cylinder", size = Vector3.new(H, W, W), color = cC, mat = "Sand", life = 3.6 })
				b.cap = S.part({ shape = "Ball", size = Vector3.new(W * 1.35, W * 1.35, W * 1.35), color = cC, mat = "Sand", life = 3.6 })
				b.shine = S.part({ shape = "Ball", size = Vector3.new(W * 0.5, W * 0.5, W * 0.5), color = cS, neon = true, transp = 0.4, life = 3.6 })
				b.pos = A + side * ((i - 2) * 3) + fwd * 2
				b.sq = 1
				babas[i] = b
			end
			S.loop(function(dt, t)
				if not (S.alive(rec) and babas[1].body.Parent) then
					return false
				end
				for i = 1, 3 do
					local b = babas[i]
					local wob = 1 + math.sin(t * 9 + i * 2) * 0.06
					local h = H * b.sq * wob
					b.body.Size = Vector3.new(h, W / math.sqrt(b.sq), W / math.sqrt(b.sq))
					b.body.CFrame = CFrame.new(b.pos + UP * (h / 2)) * Z90
					b.cap.CFrame = CFrame.new(b.pos + UP * (h + W * 0.25))
					b.shine.CFrame = CFrame.new(b.pos + UP * (h + W * 0.65) + side * W * 0.25)
				end
				return true
			end, 3.6)
			S.say(babas[2].cap, "CAVALLINA!", cS, 0.8)
			local P, d
			local function hop(i, to, t, land)
				local b = babas[i]
				local from = b.pos
				S.anim(0.12, function(a)
					b.sq = 1 - 0.35 * a
				end, function()
					S.anim(t, function(a)
						b.sq = 1.2
						b.pos = from:Lerp(to, a) + UP * (9 * 4 * a * (1 - a))
					end, function()
						b.pos = to
						b.sq = 0.6
						S.anim(0.25, function(a)
							b.sq = 0.6 + 0.4 * S.ease.elastic(a)
						end)
						land(b)
					end)
				end)
			end
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (A + fwd * 18))
					d = G.flatDir(A, P)
					if d.Magnitude < 0.1 then
						d = fwd
					end
					S.warn(P - d * 8, 3, 0.7, c)
					S.warn(P - d * 4, 3.2, 1.2, c)
					S.warn(P, 4, 1.7, c)
					hop(1, P - d * 8, 0.45, function(b)
						S.say(b.cap, "HOP!", cS, 0.5)
						S.fx("thud", { pos = b.pos, r = 2.5 })
						S.hit(u, b.pos, 3, 4 * k, { knock = 6, fx = item.fx, bag = rec })
					end)
				end },
				{ 0.95, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					hop(2, P - d * 4, 0.45, function(b)
						S.say(b.cap, "HOP!", cS, 0.5)
						S.fx("thud", { pos = b.pos, r = 2.5 })
						S.hit(u, b.pos, 3.2, 4 * k, { knock = 6, fx = item.fx, bag = rec })
					end)
				end },
				{ 1.45, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					hop(3, P, 0.5, function(b)
						S.show("label", P + UP * 6, { tx = "SPLOSH!", c = cS, size = 1.3 })
						S.show("props", P + UP, { c = cS, n = 10, mode = "ball", dur = 0.7 })
						S.shake(P, 0.6)
						local pud = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 8, 8), color = cS, transp = 0.35, cf = CFrame.new(P + UP * 0.1) * Z90, life = 1.6 })
						S.fade(pud, 1.5)
						S.hit(u, P, 4, 10 * k, { knock = 10, up = 8, slow = 2.5, fx = item.fx, bag = rec })
					end)
				end },
				{ 2.4, function()
					S.say(babas[1].cap, "SALTA CHI PUO'!", cC, 0.8)
					S.show("sparkle", P and (P + UP * 3) or (A + UP * 3), { c = cS, n = 10 })
				end },
				{ 3.0, function()
					for i = 1, 3 do
						S.fade(babas[i].body, 0.4)
						S.fade(babas[i].cap, 0.4)
						S.fade(babas[i].shine, 0.3)
					end
				end },
			})
		end,
	}
end
