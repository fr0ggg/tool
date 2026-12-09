-- FUNGO LUMINOSO (stella J, build): il fungo che brilla e cura resta. In piu' fa la LAMPADA ACCHIAPPA-FALENE:
-- la sua luce pulsa sempre piu' forte e una scia di lucine vola a ipnotizzare il nemico ("CHE BELLA
-- LUCE..."), che resta incantato a guardarla mentre a terra si accende il cerchio azzurro. Poi "ZZZAP!":
-- dal cappello parte una scarica e lo fulmina. La lampada si ricarica e lo rifa' una seconda volta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(80, 230, 255)
	local BLUE = Color3.fromRGB(60, 120, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or CYAN)
			local c2 = item.colors[2] or BLUE
			local home = S.ground(spot)
			local lampPos = home + UP * math.max(3, (item.height or 3) * (item.size or 1) + 1)
			-- l'alone della lampada sopra il fungo
			local halo = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, transp = 0.5, life = 6.3, cf = CFrame.new(lampPos) })
			local st = { glow = 0 }
			S.loop(function(dt, t)
				if not (S.alive(rec) and halo.Parent) then
					return false
				end
				local s = 1.5 + st.glow * 2.5 + math.sin(t * (6 + st.glow * 20)) * 0.3
				halo.Size = Vector3.new(s, s, s)
				halo.Transparency = 0.6 - st.glow * 0.4
				return true
			end, 6.4)
			local function zap(t0)
				local P
				S.seq({
					{ t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local e = S.enemy(u, 60)
						P = S.ground(e and G.pos(e) or (home + dir * 14))
						S.anim(1.2, function(a)
							st.glow = a
						end)
						-- le lucine volano a spirale fino al nemico
						for i = 1, 5 do
							local m = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = (i % 2 == 0) and c or c2, neon = true, life = 1.3 })
							local q = P + UP * 4 + Vector3.new(math.cos(i * 1.26), 0, math.sin(i * 1.26)) * 1.5
							S.fly(m, lampPos, q, 0.4 + i * 0.08, 3)
						end
						S.say(lampPos + UP * 2, "GUARDA CHE LUCE!", c, 0.8)
						if e and e.alive then
							G.after(0.4, function()
								if e.alive and S.alive(rec) then
									S.say(e.model or G.pos(e), "CHE BELLA LUCE...", c, 0.8)
									S.show("glyphs", e, { tx = "*", c = c, n = 4, mode = "orbit" })
									S.status(e, "charm", 0.5, 1, u)
								end
							end, "fungo_luminoso")
						end
						G.after(0.6, function()
							if S.alive(rec) and u.alive then
								S.warn(P, 3.8, 0.7, c)
							end
						end, "fungo_luminoso")
					end },
					{ t0 + 1.3, function()
						st.glow = 0
						if not (S.alive(rec) and u.alive and P) then
							return
						end
						S.fx("bolt", { big = true, c = c, from = lampPos, to = P + UP })
						S.show("label", P + UP * 6, { tx = "ZZZAP!", c = c, size = 1.3 })
						S.show("sparkle", P + UP, { c = c, c2 = c2, n = 10 })
						S.hit(u, P, 3.8, 7 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = rec })
					end },
				})
			end
			zap(0.3)
			zap(3.4)
			G.after(5.6, function()
				S.fade(halo, 0.6)
			end, "fungo_luminoso")
		end,
	}
end
