-- MONGOLFIERA (stella D): la mongolfiera si posa accanto a te e tu sali nella cesta. Fiammata "FUUUSH!"
-- e il pallone si alza piano sopra l'arena, dondolando, e va alla deriva verso i nemici. Dalla cesta
-- cadono sacchetti di sabbia: sotto ognuno si accende prima un cerchio, poi "TUMP!". Alla fine il
-- bruciatore si spegne "PFFF...", il pallone scende e la cesta tocca terra rimbalzando: "BOING!"
-- e l'onda dell'atterraggio spinge via chi c'e' attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLAME = Color3.fromRGB(255, 150, 40)
	local SAND = Color3.fromRGB(200, 170, 110)
	local ROPE = Color3.fromRGB(120, 90, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local H = 9 * math.clamp(item.size or 1, 0.8, 1.4)
			local balloon = S.model(item, { height = H })
			local plat = S.part({ size = Vector3.new(4, 0.4, 4), transp = 1, life = 8 })
			local flame = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = FLAME, neon = true, transp = 1, life = 8 })
			S.remove(balloon, 8)
			local ground0 = S.ground(G.pos(u))
			local pos = ground0
			local alt, burner = 0, 0
			local function placeAll(t)
				local sway = CFrame.Angles(math.sin(t * 1.7) * 0.06, 0, math.cos(t * 1.3) * 0.06)
				S.place(balloon, S.face(pos + UP * alt, dir) * sway)
				plat.CFrame = CFrame.new(pos + UP * (alt + 0.2))
				flame.CFrame = CFrame.new(pos + UP * (alt + H * 0.42))
				flame.Transparency = burner > 0 and (0.1 + math.random() * 0.3) or 1
			end
			placeAll(0)
			S.ride(u, plat, 6.6)
			S.loop(function(dt, t)
				if not (S.alive(rec) and balloon.Parent) then
					return false
				end
				burner = math.max(0, burner - dt)
				if t < 1.6 then
					alt = 16 * S.ease.inOut(t / 1.6)
				elseif t < 5.4 then
					pos = S.ground(pos + dir * (2.6 * dt))
				elseif t < 6.6 then
					alt = 16 * (1 - S.ease.bounce((t - 5.4) / 1.2))
				end
				placeAll(t)
				return t < 6.7
			end, 7)
			S.say(balloon, "FUUUSH!", FLAME, 1)
			burner = 1.4
			-- deriva verso il nemico
			G.after(0.3, function()
				local e = u.alive and S.enemy(u, 45)
				if e then
					dir = G.flatDir(pos, G.pos(e))
				end
			end, "firma mongolfiera")
			-- sacchetti di sabbia
			local drops = 2 + math.clamp(math.floor(item.count or 1), 1, 3)
			for i = 1, drops do
				G.after(1.7 + (i - 1) * 1.1, function()
					if not (S.alive(rec) and u.alive and balloon.Parent) then
						return
					end
					local e = S.enemy(u, 45)
					local goal = e and G.pos(e) or S.ground(pos + dir * 6)
					burner = 0.4
					S.warn(S.ground(goal), 3, 0.7, SAND)
					local sack = S.part({ size = Vector3.new(1.2, 1.4, 1.2), color = SAND, mat = "Fabric", life = 2 })
					local knot = S.part({ size = Vector3.new(0.5, 0.4, 0.5), color = ROPE, life = 2 })
					local from = pos + UP * (alt - 0.5)
					S.anim(0.7, function(a)
						local p = from:Lerp(goal, a * a)
						sack.CFrame = CFrame.new(p) * CFrame.Angles(a * 3, 0, a * 2)
						knot.CFrame = sack.CFrame * CFrame.new(0, 0.85, 0)
					end, function()
						if u.alive then
							S.show("label", goal + UP * 3, { tx = "TUMP!", c = SAND })
							S.fx("thud", { pos = S.ground(goal), r = 2.5 })
							S.hit(u, goal, 3, 7 * k, { knock = 20, fx = item.fx, bag = rec })
						end
						S.fade(sack, 0.5)
						S.fade(knot, 0.5)
					end)
				end, "firma mongolfiera")
			end
			-- discesa e rimbalzo
			local landAt
			G.after(5.4, function()
				if not (S.alive(rec) and balloon.Parent) then
					return
				end
				landAt = S.ground(pos)
				S.say(balloon, "PFFF...", ROPE, 1)
				S.warn(landAt, 6, 0.8, FLAME)
			end, "firma mongolfiera")
			G.after(6.3, function()
				if not (landAt and S.alive(rec) and u.alive) then
					return
				end
				S.show("label", landAt + UP * 4, { tx = "BOING!", c = FLAME })
				S.show("ring", landAt, { c = FLAME, r = 6 })
				S.hit(u, landAt, 6, 6 * k, { knock = 50, bag = rec })
			end, "firma mongolfiera")
			G.after(6.8, function()
				S.unride(u)
				if balloon.Parent then
					S.fade(balloon, 0.8)
				end
				rec.expires = math.min(rec.expires, G.now() + 1)
			end, "firma mongolfiera")
		end,
	}
end
