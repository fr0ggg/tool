-- POZZO (stella H, forza): dietro il nemico spunta un pozzo dei desideri di pietra. Tu ci lanci dentro
-- una moneta d'oro ("ESPRIMI UN DESIDERIO..."), "PLIN!", e l'acqua comincia a girare: il cerchio grande
-- risucchia chi c'e' dentro verso il pozzo ("GLU GLU"). Poi il pozzo decide che il nemico non e' un
-- desiderio valido e lo risputa in alto con uno spruzzo pieno di monete: "ESAUDITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local WATER = Color3.fromRGB(60, 140, 220)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life, rec.expires = 4, G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, WATER)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 9 * sz
			local W, well, pulling
			local function ok()
				return S.alive(rec) and u.alive and W ~= nil
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 50)
					local T = e and G.pos(e) or (G.pos(u) + dir * 18)
					local d = G.flatDir(G.pos(u), T)
					W = S.ground(T + d * 3)
					well = S.model(item, { height = 4.5 * sz })
					S.remove(well, 3.8)
					S.anim(0.35, function(a)
						if well.Parent then
							S.place(well, S.face(W - UP * 4.5 * sz * (1 - S.ease.back(a)), -d))
						end
					end)
					S.fx("uproot", { pos = W, r = 3 })
					local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.9, 0.9), color = GOLD, mat = "Metal", life = 0.7 })
					S.fly(coin, G.pos(u) + UP * 3, W + UP * 3, 0.45, 6, nil, 3)
					S.say(u.model, "ESPRIMI UN DESIDERIO...", GOLD, 0.8)
				end },
				{ 0.7, function()
					if not ok() then
						return
					end
					S.show("label", W + UP * 6, { tx = "PLIN!", c = GOLD, size = 0.8 })
					S.warn(W, R, 1.2, c)
					S.fx("vortex", { c = c, pos = W + UP * 0.5, r = R, time = 1.3 })
					pulling = true
					S.loop(function(dt, t)
						if not (ok() and pulling) then
							return false
						end
						local list = S.targets(u.team, W, R)
						for i = 1, #list do
							local o = list[i].u
							local to = G.flatDir(G.pos(o), W)
							G.pull(o, to * 10 * dt)
						end
						return t < 1.4
					end, 1.5)
				end },
				{ 1.4, function()
					if not ok() then
						return
					end
					S.say(W + UP * 5, "GLU GLU", c, 0.6)
					S.hit(u, W, R, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
					S.warn(W, 4.5, 0.7, GOLD)
				end },
				{ 2.1, function()
					pulling = false
					if not ok() then
						return
					end
					S.show("label", W + UP * 7, { tx = "ESAUDITO!", c = GOLD, size = 1.3 })
					S.fx("geyser", { c = c, pos = W, r = 4 })
					S.fx("coins", { pos = W + UP * 3 })
					S.show("glyphs", W + UP * 2, { tx = "$", c = GOLD, n = 12, mode = "burst", r = 5 })
					S.hit(u, W, 4.5, 10 * k, { knock = 25, up = 45, fx = item.fx, bag = rec })
				end },
				{ 2.9, function()
					if well and well.Parent then
						local top = S.cf(well)
						S.anim(0.5, function(a)
							if well.Parent then
								S.place(well, top - UP * 5 * a)
							end
						end, function()
							S.remove(well)
						end)
					end
				end },
			})
		end,
	}
end
