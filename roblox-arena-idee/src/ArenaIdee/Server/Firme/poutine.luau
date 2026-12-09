-- POUTINE (stella P, trap): le pozze di patatine, sugo e formaggio restano. In piu' sopra il nemico arriva
-- volando una SALSIERA gigante che si inclina (il cerchio marrone avvisa): "SUGO IN ARRIVO!", e gli versa
-- addosso un fiume di sugo caldo, "GLU GLU GLU!". Dalla pozza saltano fuori cinque cubetti di formaggio con
-- gli occhietti che squittiscono, "SQUIIK!": saltellano in cerchio attorno a lui e poi gli rimbalzano
-- addosso tutti insieme: "SQUIIIK SQUIIIK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRAVY = Color3.fromRGB(120, 70, 35)
	local CURD = Color3.fromRGB(250, 240, 200)
	local BOAT = Color3.fromRGB(240, 240, 235)
	local INK = Color3.fromRGB(25, 25, 25)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GRAVY
			local cF = item.colors[2] or CURD
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 4
				local boat = S.part({ size = Vector3.new(3.4, 1.6, 5), color = BOAT, mat = "Glass", life = L })
				local spout = S.part({ shape = "Wedge", size = Vector3.new(1.4, 1.2, 1.8), color = BOAT, mat = "Glass", life = L })
				local stream = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.3, 1.3), color = cG, transp = 1, life = L })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = cG, transp = 1, life = L })
				local curds = {}
				for i = 1, 5 do
					curds[i] = {
						b = S.part({ size = Vector3.new(1.2, 1.2, 1.2), color = cF, life = L }),
						eye = S.part({ size = Vector3.new(0.7, 0.25, 0.1), color = INK, life = L }),
					}
				end
				local H = 9
				-- tilt = salsiera inclinata, pour = sugo che scende, ring = cubetti in cerchio, jump = salto finale
				local st = { y = 16, tilt = 0, pour = 0, pool = 0, curd = 0, ring = 4.5, jump = 0, on = true }
				local face = CFrame.lookAt(P, P + d)
				S.loop(function(dt, t)
					if not (st.on and boat.Parent) then
						return false
					end
					local bc = face * CFrame.new(0, st.y, 2) * CFrame.Angles(st.tilt, 0, 0)
					boat.CFrame = bc
					spout.CFrame = bc * CFrame.new(0, 0.3, -3.2) * CFrame.Angles(0, math.pi, 0)
					if st.pour > 0 then
						local len = math.max(0.1, (st.y - 1) * st.pour)
						stream.Transparency = 0.1
						stream.CFrame = CFrame.new(P + UP * (st.y - 1 - len / 2)) * CFrame.Angles(0, 0, math.pi / 2)
						stream.Size = Vector3.new(len, 1.3, 1.3)
					end
					if st.pool > 0 then
						pool.Transparency = 0.15
						pool.Size = Vector3.new(0.2, 8 * st.pool, 8 * st.pool)
						pool.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
					end
					for i = 1, 5 do
						local q = curds[i]
						local a = t * 2.5 + i * math.pi * 0.4
						local hop = math.abs(math.sin(t * 9 + i)) * 1.4
						local pos = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.ring * (1 - st.jump) + UP * (0.6 + hop * st.curd + st.jump * 5 * (1 - st.jump) * 4) - UP * 2 * (1 - st.curd)
						local cf = CFrame.lookAt(pos, Vector3.new(P.X, pos.Y, P.Z))
						q.b.CFrame = cf * CFrame.Angles(math.sin(t * 7 + i) * 0.3, 0, 0)
						q.eye.CFrame = q.b.CFrame * CFrame.new(0, 0.2, -0.62)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.y = H + 7 * (1 - S.ease.out(a))
				end)
				S.warn(P, 4, 0.8, c)
				S.say(P + UP * (H + 4), "SUGO IN ARRIVO!", cG, 0.8)
				S.anim(0.6, function(a)
					st.tilt = -1 * S.ease.inOut(a)
				end)
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							st.pour = a
						end)
						S.anim(0.5, function(a)
							st.pool = S.ease.out(a)
						end)
						S.show("label", P + UP * 6, { tx = "GLU GLU GLU!", c = cG, size = 1.2 })
						S.hit(u, P, 4, 5 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 1.3, function()
						S.anim(0.25, function(a)
							st.pour = 1 - a
							st.curd = a
						end)
						S.anim(0.4, function(a)
							st.tilt = -1 + a
							st.y = H + 10 * a
						end)
						S.say(P + UP * 5, "SQUIIK!", cF, 0.6)
					end },
					{ 1.9, function()
						S.warn(P, 3.5, 0.7, c)
						S.show("bubble", P + UP * 4, { tx = "SQUIIK SQUIIK!", c = cF })
					end },
					{ 2.2, function()
						S.anim(0.4, function(a)
							st.jump = a
						end)
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SQUIIIK!", c = cF, size = 1.4 })
						S.show("props", P + UP * 2, { mode = "cube", c = cF, n = 8, size = 0.5 })
						S.hit(u, P, 3.5, 7 * k, { knock = 10, up = 12, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						S.fade(boat, 0.3)
						S.fade(spout, 0.3)
						S.fade(stream, 0.3)
						S.fade(pool, 0.5)
						for i = 1, 5 do
							S.fade(curds[i].b, 0.3)
							S.fade(curds[i].eye, 0.3)
						end
					end },
					{ 3.7, function()
						st.on = false
					end },
				})
			end, "poutine")
		end,
	}
end
