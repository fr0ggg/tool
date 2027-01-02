-- ZUCCA ROTOLANTE (stella L, throw): la zuccona con la faccia sorridente parte rotolando verso il nemico,
-- ma lungo la corsia (l'avviso) spuntano tre MUCCHI DI FOGLIE secche. Ogni mucchio che attraversa le resta
-- appiccicato addosso, "FRUSC!", e lei diventa sempre piu' grossa: una palla di foglie gigante che
-- travolge chi trova sulla strada e in fondo si schianta sul nemico: "CRUNCH!", in una pioggia d'autunno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(245, 135, 30)
	local GREEN = Color3.fromRGB(60, 110, 40)
	local LEAF = { Color3.fromRGB(200, 70, 30), Color3.fromRGB(240, 170, 40), Color3.fromRGB(170, 100, 40) }
	local BLACK = Color3.fromRGB(35, 25, 20)
	-- rotazione che fa guardare una parte verso l'esterno della palla (dir = punto sulla superficie)
	local function rotFor(v)
		if math.abs(v.Y) > 0.95 then
			return CFrame.new()
		end
		return CFrame.lookAt(Vector3.new(0, 0, 0), v).Rotation
	end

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
			local k = S.mul(item)
			local cO = item.colors[1] or ORANGE
			local cG = item.colors[2] or GREEN
			local c = G.fxColor(item.fx, cO)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(G.pos(u) + d * 3)
				local len = math.max(8, (P - A).Magnitude)
				local L = 3.4
				S.part({ size = Vector3.new(4.5, 0.06, len), color = c, neon = true, transp = 0.55, life = 1.2, cf = S.face(A + d * len / 2 + UP * 0.06, d) })
				S.warn(P, 5, 1.6, c)
				local r0 = 1.5 * sz
				local pk = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * r0, color = cO, life = L })
				local deco = {
					{ S.part({ size = Vector3.new(0.4, 0.9, 0.4) * r0, color = cG, life = L }), Vector3.new(0, 1, 0) },
					{ S.part({ size = Vector3.new(0.35, 0.35, 0.15) * r0, color = BLACK, life = L }), Vector3.new(-0.4, 0.3, -0.92) },
					{ S.part({ size = Vector3.new(0.35, 0.35, 0.15) * r0, color = BLACK, life = L }), Vector3.new(0.4, 0.3, -0.92) },
					{ S.part({ size = Vector3.new(0.9, 0.18, 0.15) * r0, color = BLACK, life = L }), Vector3.new(0, -0.3, -0.95) },
				}
				local piles = {}
				for i = 1, 3 do
					local at = S.ground(A + d * len * (0.2 + i * 0.18))
					piles[i] = { at = at, s = (i - 1) * 0.18 + 0.2, p = S.part({ shape = "Ball", size = Vector3.new(3, 1.2, 3), color = LEAF[i], cf = CFrame.new(at + UP * 0.4), life = L }) }
					S.show("props", at, { mode = "wedge", c = LEAF[i], n = 3, r = 2, size = 0.5 })
				end
				local st = { s = 0, r = r0, roll = 0 }
				local seen = {}
				local last = A + UP * r0
				S.say(pk, "ROTOLOOO!", cO, 0.7)
				S.loop(function(dt, t)
					if not pk.Parent then
						return false
					end
					local ctr = S.ground(A + d * len * st.s) + UP * st.r
					local cf = S.face(ctr, d) * CFrame.Angles(-st.roll, 0, 0)
					pk.Size = Vector3.new(2, 2, 2) * st.r
					pk.CFrame = cf
					for i = 1, #deco do
						deco[i][1].CFrame = cf * CFrame.new(deco[i][2] * st.r) * rotFor(deco[i][2])
					end
					return S.alive(rec) or t < L
				end, L)
				S.anim(1.5, function(a, dt)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local prev = st.s
					st.s = a
					st.roll = st.roll + (a - prev) * len / st.r
					for i = 1, 3 do
						local pl = piles[i]
						if pl.p.Parent and a >= pl.s then
							pl.p:Destroy()
							st.r = st.r + 0.45 * sz
							S.show("label", pl.at + UP * (st.r * 2 + 1), { tx = "FRUSC!", c = LEAF[i], size = 0.9 })
							local leaf = S.part({ size = Vector3.new(1.2, 0.9, 0.15) * sz, color = LEAF[i], life = L })
							deco[#deco + 1] = { leaf, Vector3.new(math.cos(i * 2.1), 0.3 * i - 0.6, math.sin(i * 2.1)).Unit }
							leaf = S.part({ size = Vector3.new(1.2, 0.9, 0.15) * sz, color = LEAF[(i % 3) + 1], life = L })
							deco[#deco + 1] = { leaf, Vector3.new(-math.cos(i * 1.3), 0.5 - 0.3 * i, -math.sin(i * 1.3)).Unit }
						end
					end
					local now = S.ground(A + d * len * a) + UP * st.r
					if a < 0.9 then
						S.sweep(u, last, now, st.r, 4 * k, { knock = 14, fx = item.fx, bag = rec }, seen)
					end
					last = now
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "CRUNCH!", c = cO, size = 1.4 })
					S.show("confetti", P + UP * 3, { c = LEAF[1], c2 = LEAF[2], n = 16 })
					S.shake(P, 0.6)
					S.hit(u, P, 5, 10 * k, { knock = 34, up = 12, fx = item.fx, bag = rec })
					S.fade(pk, 0.3)
					for i = 1, #deco do
						S.fade(deco[i][1], 0.3)
					end
				end)
			end, "zuccone_rotolante")
		end,
	}
end
