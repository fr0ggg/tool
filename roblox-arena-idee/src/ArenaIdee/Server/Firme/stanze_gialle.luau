-- STANZE GIALLE (stella D, costruzione): attorno al nemico si accende un cerchio giallo e "BZZZZ...":
-- dal pavimento salgono muri gialli di carta da parati, con due tramezzi storti dentro e due neon che
-- sfarfallano sopra. Chi ci finisce dentro si perde ("DOVE SONO?"), gira confuso e il ronzio lo
-- stordisce un po' alla volta. Poi i muri tremano e crollano tutti verso il centro: "CRASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WALL = Color3.fromRGB(225, 205, 120)
	local NEON = Color3.fromRGB(255, 250, 210)
	local HALF = 6
	local H = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = item.colors[1] or WALL
			local glow = G.fxColor(item.fx, NEON)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 40)
				local ctr = S.ground(t and G.pos(t) or (spot or S.front(u, 12)))
				S.warn(ctr, HALF + 1, 0.8, c)
				S.show("label", ctr + UP * 5, { tx = "BZZZZ...", c = c })
				-- 4 muri esterni (cardine in basso) + 2 tramezzi
				local walls = {}
				local norms = { Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) }
				local fall = { 0, 0, 0, 0 }
				local rise = 0
				for i = 1, 4 do
					walls[i] = S.part({ size = Vector3.new(HALF * 2, H, 0.6), color = c, mat = "Fabric", solid = true, life = 6.5 })
				end
				local inner = {
					S.part({ size = Vector3.new(5, H - 1, 0.5), color = c, mat = "Fabric", life = 6.5 }),
					S.part({ size = Vector3.new(0.5, H - 1, 5), color = c, mat = "Fabric", life = 6.5 }),
				}
				local lamps = {
					S.part({ size = Vector3.new(4, 0.3, 1), color = glow, neon = true, life = 6.5 }),
					S.part({ size = Vector3.new(4, 0.3, 1), color = glow, neon = true, life = 6.5 }),
				}
				S.loop(function(dt, tt)
					if not (S.alive(rec) and walls[1].Parent) then
						return false
					end
					local sink = (1 - rise) * H
					for i = 1, 4 do
						local n = norms[i]
						local hinge = ctr + n * HALF - UP * sink
						walls[i].CFrame = CFrame.lookAt(hinge, hinge + n) * CFrame.Angles(fall[i], 0, 0) * CFrame.new(0, H / 2, 0)
					end
					inner[1].CFrame = CFrame.new(ctr + Vector3.new(-2, (H - 1) / 2 - sink, 2)) * CFrame.Angles(0, 0.3, 0)
					inner[2].CFrame = CFrame.new(ctr + Vector3.new(2.5, (H - 1) / 2 - sink, -1.5)) * CFrame.Angles(0, -0.2, 0)
					for j = 1, 2 do
						lamps[j].CFrame = CFrame.new(ctr + Vector3.new(j * 4 - 6, H + 0.4 - sink, 0))
						lamps[j].Transparency = (math.sin(tt * 37 + j * 2) > 0.6) and 0.8 or 0
					end
					return true
				end, 7)
				S.anim(0.5, function(a)
					rise = S.ease.out(a)
				end)
				-- ronzio: tre piccoli colpi a chi resta dentro (il cerchio e i muri sono l'avviso)
				for n = 1, 3 do
					G.after(0.8 + n * 0.8, function()
						if S.alive(rec) and u.alive then
							local got, list = S.hit(u, ctr, HALF - 0.5, 2 * k, { knock = 0, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1, 1, u)
								if n == 1 then
									S.show("bubble", list[j].u, { tx = "DOVE SONO?", c = c, dur = 1.6 })
								end
							end
							S.show("glyphs", ctr + UP * 2, { tx = "?", c = c, n = 5, mode = "orbit", r = 3 })
						end
					end, "stanze")
				end
				-- tremano (avviso 0,7 s) e crollano verso il centro
				G.after(3.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(ctr, HALF + 0.5, 0.7, glow)
					S.show("shake", ctr, { r = 14, size = 0.6 })
					S.anim(0.7, function(a)
						for i = 1, 4 do
							fall[i] = math.sin(a * 40 + i) * 0.04
						end
					end, function()
						for i = 1, 4 do
							walls[i].CanCollide = false
						end
						S.anim(0.35, function(a)
							for i = 1, 4 do
								fall[i] = (a * a) * math.pi / 2
							end
						end, function()
							if S.alive(rec) and u.alive then
								S.hit(u, ctr, HALF + 0.5, 10 * k, { knock = 20, stun = 0.8, fx = item.fx, bag = rec })
							end
							S.show("label", ctr + UP * 4, { tx = "CRASH!", c = c, size = 1.4 })
							S.show("smoke", ctr, { c = c, n = 10, r = HALF })
							S.shake(ctr, 1.2)
							for i = 1, 4 do
								S.fade(walls[i], 1)
							end
							for j = 1, 2 do
								S.fade(inner[j], 0.6)
								S.remove(lamps[j])
							end
						end)
					end)
				end, "stanze")
			end, "stanze")
		end,
	}
end
