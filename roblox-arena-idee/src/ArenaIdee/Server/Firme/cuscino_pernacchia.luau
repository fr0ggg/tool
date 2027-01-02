-- CUSCINO PERNACCHIA (stella D): il cuscino rosa si appiattisce a terra e striscia di nascosto verso il
-- nemico ("SHHH..."), sgonfio come un tappetino. Quando gli arriva sotto si ferma e trema (cerchio
-- d'avviso): "PRRRT!" una pernacchia fortissima. Tutti si girano: risate da ogni parte ("AH AH AH!"),
-- un faro lo illumina e lui diventa tutto rosso, fermo dalla vergogna. Poi il cuscino si gonfia come
-- un pallone sotto di lui (secondo avviso) e lo sbalza in aria con un ultimo "PFFFT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 170)
	local BLUSH = Color3.fromRGB(255, 50, 60)
	local SPEED = 13

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or PINK
			rec.life = 8
			rec.expires = G.now() + 8
			local cush = S.model(item, { height = 0.8 })
			local pos = S.ground(spot)
			S.place(cush, CFrame.new(pos))
			S.remove(cush, 8)
			S.say(cush, "SHHH...", c, 1)
			local phase, t0 = "sneak", 0
			S.loop(function(dt, t)
				if not (S.alive(rec) and u and u.alive and cush.Parent) then
					return false
				end
				if phase == "sneak" then
					local e = t > 0.25 and S.enemy(u, 40)
					if e then
						local goal = S.ground(G.pos(e))
						local v = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
						if v.Magnitude < 1.2 or t > 4 then
							phase, t0 = "armed", t
							S.warn(pos, 3, 0.6, c)
						else
							pos = S.ground(pos + v.Unit * math.min(v.Magnitude, SPEED * dt))
						end
						S.place(cush, S.face(pos, v.Magnitude > 0.1 and v or dir) * CFrame.new(0, math.abs(math.sin(t * 14)) * 0.25, 0))
					end
					return t < 6
				end
				-- trema prima della pernacchia
				S.place(cush, CFrame.new(pos) * CFrame.Angles(math.sin(t * 60) * 0.08, 0, math.sin(t * 50) * 0.08))
				return t - t0 < 0.6
			end, 7)
			local function burst()
				S.show("label", pos + UP * 5, { tx = "PRRRT!", c = c, size = 1.5 })
				S.show("ring", pos, { c = c, r = 5 })
				S.show("glyphs", pos, { tx = "AH", c = Color3.new(1, 1, 1), mode = "burst", n = 8 })
				S.say(u.model, "AH AH AH!", c, 1.2)
				local _, hits = S.hit(u, pos, 3, 8 * k, { knock = 0, fx = item.fx, bag = rec })
				local v = hits and hits[1] and hits[1].u
				if v then
					S.status(v, "stun", 1.4)
					S.show("tint", v, { c = BLUSH, dur = 1.6 })
					S.show("spot", v, { c = Color3.fromRGB(255, 250, 200), dur = 1.6 })
					if v.model then
						S.say(v.model, "...!", BLUSH, 1.4)
					end
				end
				-- il cuscino si gonfia come un pallone
				G.after(1, function()
					if not (S.alive(rec) and u.alive and cush.Parent) then
						return
					end
					S.warn(pos, 4, 0.6, c)
					S.grow(cush, 1, 2.6, 0.6, function()
						if not u.alive then
							return
						end
						S.show("label", pos + UP * 6, { tx = "PFFFT!", c = c })
						S.fx("poof", { pos = pos, r = 4, c = c })
						S.hit(u, pos, 4, 6 * k, { knock = 70, bag = rec })
						S.fade(cush, 0.3)
						rec.expires = G.now() + 0.5
					end)
				end, "firma cuscino")
			end
			-- aspetta la fine della fase di avviso
			S.loop(function()
				if not (S.alive(rec) and u and u.alive and cush.Parent) then
					return false
				end
				if phase == "armed" and t0 > 0 then
					phase = "boom"
					G.after(0.6, function()
						if S.alive(rec) and u.alive and cush.Parent then
							burst()
						end
					end, "firma cuscino")
					return false
				end
				return true
			end, 7)
		end,
	}
end
