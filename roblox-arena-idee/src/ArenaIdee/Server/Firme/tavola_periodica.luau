-- TAVOLA PERIODICA (stella M, build): il muro di caselle colorate si alza come sempre. In piu' tre caselle
-- si staccano e volano dal nemico, ognuna col suo elemento: "He" si attacca a lui e gonfia un palloncino che
-- lo solleva ("ELIO! squit squit"), "Fe" diventa pesantissima e gli piomba in testa ("FERRO! TONF!"), "Ne" si
-- accende a intermittenza come un'insegna e lo abbaglia: "NEON!". Poi tornano al loro posto nel muro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(120, 200, 255)
	local IRON = Color3.fromRGB(130, 135, 145)
	local PINK = Color3.fromRGB(255, 80, 170)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cHe = item.colors[2] or SKY
			local cNe = item.colors[3] or PINK
			local c = G.fxColor(item.fx, cNe)
			local W = S.ground(spot) + UP * 5
			local L = 3.9
			local function tile(col, sym, at)
				local p = S.part({ size = Vector3.new(2.4, 2.4, 0.4), color = col, life = L, cf = CFrame.new(at) })
				S.say(p, sym, Color3.new(1, 1, 1), 1.4)
				return p
			end
			local P = W
			local function lockP()
				local e = S.enemy(u, 55)
				P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				return P
			end
			-- He: palloncino che solleva
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local Q = lockP()
				local he = tile(cHe, "He", W)
				S.warn(Q, 3.5, 0.7, cHe)
				S.fly(he, W, Q + UP * 4, 0.6, 5, function()
					if not u.alive then
						return
					end
					local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cHe, transp = 0.1, life = 1.2 })
					S.anim(0.4, function(a)
						local r = 1 + a * 3.5
						ball.Size = Vector3.new(r, r * 1.15, r)
						ball.CFrame = CFrame.new(Q + UP * (5.5 + r / 2))
						he.CFrame = CFrame.new(Q + UP * (4 + a * 2))
					end, function()
						S.show("label", Q + UP * 10, { tx = "POP!", c = cHe, size = 0.9 })
						S.fade(ball, 0.15)
					end)
					S.say(Q + UP * 8, "ELIO! squit squit", cHe, 0.8)
					S.hit(u, Q, 3.5, 3 * k, { knock = 0, up = 20, fx = item.fx, bag = rec })
					S.fade(he, 1.5)
				end)
			end, "tavola He")
			-- Fe: casella pesantissima
			G.after(1.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local Q = lockP()
				local fe = tile(IRON, "Fe", W)
				fe.Material = Enum.Material.Metal
				S.fly(fe, W, Q + UP * 12, 0.45, 3, function()
					if not u.alive then
						return
					end
					S.warn(Q, 4, 0.7, IRON)
					S.say(Q + UP * 15, "FERRO...", IRON, 0.6)
					S.anim(0.45, function(a)
						local sz = 2.4 + a * 2.6
						fe.Size = Vector3.new(sz, sz, 0.4 + a * 1.2)
						fe.CFrame = CFrame.new(Q + UP * 12) * CFrame.Angles(math.pi / 2, 0, 0)
					end)
					G.after(0.65, function()
						if not u.alive then
							return
						end
						S.anim(0.15, function(a)
							fe.CFrame = CFrame.new(Q + UP * (12 - 11 * a * a)) * CFrame.Angles(math.pi / 2, 0, 0)
						end, function()
							if not u.alive then
								return
							end
							S.show("label", Q + UP * 6, { tx = "TONF!", c = IRON, size = 1.3 })
							S.fx("thud", { pos = Q, r = 4 })
							S.hit(u, Q, 4, 8 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
							S.fade(fe, 0.8)
						end)
					end, "tavola Fe cade")
				end)
			end, "tavola Fe")
			-- Ne: insegna che lampeggia
			G.after(2.1, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local Q = lockP()
				local ne = tile(cNe, "Ne", W)
				local d = G.flatDir(G.pos(u), Q)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local at = Q - d * 4 + UP * 4
				S.warn(Q, 5, 0.85, c)
				S.fly(ne, W, at, 0.4, 3, function()
					if not ne.Parent then
						return
					end
					ne.CFrame = S.face(at, d)
					S.anim(0.4, function(a)
						local on = math.floor(a * 6) % 2 == 0
						ne.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
					end, function()
						if not u.alive then
							return
						end
						ne.Material = Enum.Material.Neon
						S.show("label", at + UP * 3, { tx = "NEON!", c = c, size = 1.3 })
						S.show("flash", at, { c = c, r = 14 })
						S.flash(Q, c, 8)
						S.hit(u, Q, 5, 6 * k, { knock = 14, stun = 0.6, slow = 1.5, fx = item.fx, bag = rec })
						S.say(W + UP * 3, "TORNATE AL VOSTRO POSTO!", Color3.new(1, 1, 1), 0.7)
						S.fly(ne, at, W, 0.5, 2)
						S.fade(ne, 0.6)
					end)
				end)
			end, "tavola Ne")
		end,
	}
end
