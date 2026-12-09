-- RONZIO (stella N, strike): il BZZZ fortissimo in faccia resta. In piu' il ronzio diventa vero: tre
-- grosse lettere Z a strisce gialle e nere ronzano attorno alla testa del nemico come mosche. Il volume
-- sale da solo, "bzz..." poi "BZZ!" poi "BZZZZZ!!!", e le Z diventano sempre piu' grosse e veloci (il
-- cerchio e' l'avviso). Al massimo volume gli piombano in testa tutte e tre: "TONK!", e gli resta un
-- fischio nelle orecchie che lo fa girare confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 210, 40)
	local BLACK = Color3.fromRGB(30, 25, 25)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cK = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, cY)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 2.9
				-- ogni Z: sbarra in alto, diagonale, sbarra in basso
				local zs = {}
				for i = 1, 3 do
					local col = (i == 2) and cK or cY
					zs[i] = {
						S.part({ size = Vector3.new(1.4, 0.3, 0.3), color = col, neon = i ~= 2, life = L }),
						S.part({ size = Vector3.new(1.9, 0.3, 0.3), color = (i == 2) and cY or cK, life = L }),
						S.part({ size = Vector3.new(1.4, 0.3, 0.3), color = col, neon = i ~= 2, life = L }),
					}
				end
				local st = { sc = 0.6, sp = 4, ang = 0, rad = 3.5, y = 4.5 }
				S.loop(function(dt, t)
					if not zs[1][1].Parent then
						return false
					end
					st.ang = st.ang + dt * st.sp
					for i = 1, 3 do
						local a = st.ang + i * 2 * math.pi / 3
						local o = Vector3.new(math.cos(a), 0, math.sin(a))
						local pos = P + o * st.rad + UP * (st.y + math.sin(t * 20 + i) * 0.3)
						local cf = CFrame.lookAt(pos, pos + o) * CFrame.Angles(0, 0, math.sin(t * 25 + i) * 0.2)
						local s = st.sc
						local z = zs[i]
						z[1].Size = Vector3.new(1.4, 0.3, 0.3) * s
						z[2].Size = Vector3.new(1.9, 0.3, 0.3) * s
						z[3].Size = Vector3.new(1.4, 0.3, 0.3) * s
						z[1].CFrame = cf * CFrame.new(0, 0.7 * s, 0)
						z[2].CFrame = cf * CFrame.Angles(0, 0, math.rad(-45 + 180))
						z[3].CFrame = cf * CFrame.new(0, -0.7 * s, 0)
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3.5, 1.2, c)
				S.show("meter", P + UP * 7, { tx = "VOLUME", c = c, dur = 1.4 })
				S.show("label", P + UP * 6, { tx = "bzz...", c = cY, size = 0.6 })
				G.after(0.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						st.sc = 0.6 + 0.5 * a
						st.sp = 4 + 4 * a
					end)
					S.show("label", P + UP * 7, { tx = "BZZ!", c = cY, size = 0.9 })
					S.show("ring", P + UP * 4, { c = c, r = 5, n = 1 })
					S.hit(u, P, 3.5, 2 * k, { knock = 4, slow = 1, fx = item.fx, bag = rec })
				end, "ronzio due")
				G.after(1.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						st.sc = 1.1 + 0.6 * a
						st.sp = 8 + 6 * a
					end)
					S.show("label", P + UP * 8, { tx = "BZZZZZ!!!", c = cY, size = 1.2 })
					S.show("shake", P, { r = 12, size = 0.6 })
					S.warn(P, 3.5, 0.7, c)
				end, "ronzio tre")
				G.after(1.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.15, function(a)
						st.rad = 3.5 * (1 - a) + 0.3
						st.y = 4.5 - 1.5 * a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TONK!", c = cK, size = 1.3 })
						S.shake(P, 0.6)
						local _, list = S.hit(u, P, 3.5, 8 * k, { knock = 12, stun = 0.5, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "confuse", 1.5, 1, u)
							S.show("glyphs", list[j].u, { tx = "Z", c = cY, n = 5, mode = "orbit" })
						end
					end)
				end, "ronzio tonk")
				G.after(2.4, function()
					for i = 1, 3 do
						for j = 1, 3 do
							S.fade(zs[i][j], 0.3)
						end
					end
				end, "ronzio fine")
			end, "ronzio")
		end,
	}
end
