-- CROCETTE DISTANZIATRICI (stella Q, trap): le crocette sparse a terra restano. In piu' attorno al nemico
-- quattro crocette saltano ai quattro angoli, "PIC! PIC! PIC! PIC!": "TUTTO IN SQUADRA!". Poi davanti a lui
-- spunta una CROCETTA GIGANTE che si mette a girare come un tornello: "AVANTI UN ALTRO!", e a ogni giro un
-- braccio gli passa addosso (il cerchio e' l'avviso). Alla fine, "ORA LE PIASTRELLE!": quattro piastrelle
-- giganti spuntano in piedi attorno a lui e si chiudono di colpo, "CLAC!": "PIASTRELLATO! FUGHE PERFETTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 240)
	local GREY = Color3.fromRGB(200, 205, 210)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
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
				local cW = item.colors[1] or WHITE
				local cG = item.colors[2] or GREY
				local c = G.fxColor(item.fx, Color3.fromRGB(90, 200, 255))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				-- quattro crocette piccole agli angoli
				local small = {}
				local corners = { d + side, d - side, -d + side, -d - side }
				for i = 1, 4 do
					local cp = S.ground(P + corners[i] * 3.2) + UP * 0.25
					local a1 = S.part({ size = Vector3.new(1.6, 0.4, 0.45), color = cG, life = L, cf = CFrame.new(cp - UP * 3) })
					local a2 = S.part({ size = Vector3.new(0.45, 0.4, 1.6), color = cG, life = L, cf = CFrame.new(cp - UP * 3) })
					small[i] = { a1, a2, cp }
				end
				-- crocetta gigante (tornello): centro davanti al nemico, un braccio arriva su di lui
				local C = S.ground(P - d * 4.5)
				local arm1 = S.part({ size = Vector3.new(10, 1.2, 1.5), color = cW, life = L })
				local arm2 = S.part({ size = Vector3.new(1.5, 1.2, 10), color = cW, life = L })
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2, 2), color = c, neon = true, life = L })
				-- quattro piastrelle in piedi attorno al nemico, che poi si chiudono su di lui
				local dirs4 = { d, -d, side, -side }
				local tiles = {}
				for i = 1, 4 do
					tiles[i] = { p = S.part({ size = Vector3.new(3.4, 3.4, 0.4), color = (i % 2 == 0) and cW or c, mat = "Marble", life = L, transp = 1 }), r = 6, y = -2, dir = dirs4[i] }
				end
				S.loop(function()
					if not tiles[1].p.Parent then
						return false
					end
					for i = 1, 4 do
						local tl = tiles[i]
						local q = P + tl.dir * tl.r + UP * (1.7 + tl.y)
						tl.p.CFrame = CFrame.lookAt(q, P + UP * (1.7 + tl.y))
					end
					return S.alive(rec)
				end, L)
				local pAng = math.atan2(d.X, d.Z) -- angolo (attorno a Y) che punta verso il nemico
				local st = { pos = C - UP * 2, rot = 0, vel = 0, flat = 0, hitT = 0, armed = false }
				S.loop(function(dt, t)
					if not arm1.Parent then
						return false
					end
					st.rot = st.rot + st.vel * dt
					local cf = CFrame.new(st.pos + UP * 1.2) * CFrame.Angles(0, st.rot, 0) * CFrame.Angles(st.flat, 0, 0)
					arm1.CFrame = cf
					arm2.CFrame = cf
					hub.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					-- quando un braccio passa sul nemico: colpo (dopo l'avviso)
					if st.armed and st.vel > 0 and t > st.hitT then
						local rel = (st.rot - pAng) % (math.pi / 2)
						if rel < 0.25 or rel > math.pi / 2 - 0.05 then
							st.hitT = t + 0.3
							if u.alive and S.alive(rec) then
								S.hit(u, P, 2.8, 3 * k, { knock = 6, fx = item.fx, bag = rec })
								S.show("label", P + UP * 5, { tx = "TAC!", c = cW, size = 0.7 })
							end
						end
					end
					return S.alive(rec)
				end, L)
				for i = 1, 4 do
					S.seq({
						{ (i - 1) * 0.1, function()
							local s = small[i]
							S.fly(s[1], s[3] + UP * 3, s[3], 0.25, 3)
							S.fly(s[2], s[3] + UP * 3, s[3], 0.25, 3)
							S.show("label", s[3] + UP * 2, { tx = "PIC!", c = cG, size = 0.5 })
						end },
					})
				end
				S.seq({
					{ 0.45, function()
						S.say(P + UP * 6, "TUTTO IN SQUADRA!", c, 0.6)
						S.anim(0.35, function(a)
							st.pos = C - UP * 2 * (1 - S.ease.back(a))
						end)
						S.warn(C, 5.2, 0.8, c)
						S.warn(P, 2.8, 0.8, c)
					end },
					{ 0.7, function()
						S.say(hub, "AVANTI UN ALTRO!", cW, 0.7)
						S.anim(0.5, function(a)
							st.vel = 1.2 * a
						end)
					end },
					{ 1.0, function()
						st.armed = true
					end },
					{ 1.25, function()
						st.vel = 3.9
						S.warn(P, 2.8, 1.0, c)
					end },
					{ 2.25, function()
						st.vel = 0
						st.armed = false
						S.say(hub, "ORA LE PIASTRELLE!", c, 0.6)
						S.warn(P, 3, 0.75, c)
						for i = 1, 4 do
							local tl = tiles[i]
							tl.p.Transparency = 0
							S.anim(0.25, function(a)
								tl.y = -2 + 2 * S.ease.back(a)
							end)
						end
					end },
					{ 2.6, function()
						for i = 1, 4 do
							local tl = tiles[i]
							S.anim(0.4, function(a)
								tl.r = 6 - 4.6 * a * a
							end)
						end
					end },
					{ 3.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CLAC!", c = cW, size = 1.3 })
						S.show("props", P + UP * 2, { mode = "cube", c = cG, n = 8, size = 0.4 })
						S.shake(P, 0.4)
						S.hit(u, P, 3, 7 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
						S.say(P + UP * 8, "PIASTRELLATO! FUGHE PERFETTE!", c, 0.7)
					end },
					{ 3.5, function()
						for _, p in ipairs({ arm1, arm2, hub }) do
							S.fade(p, 0.4)
						end
						for i = 1, 4 do
							S.fade(tiles[i].p, 0.4)
						end
						for i = 1, 4 do
							S.fade(small[i][1], 0.4)
							S.fade(small[i][2], 0.4)
						end
					end },
				})
			end, "crocette_distanziatrici")
		end,
	}
end
