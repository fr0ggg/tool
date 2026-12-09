-- RUNA (stella H, trappola): le rune normali restano incise a terra. In piu' una runa grande e luminosa si
-- stacca dalla pietra e STRISCIA per terra come un segugio dietro al nemico, ronzando "ZZZT... ZZZT...":
-- se corri la seminai, se no ti raggiunge. Quando si ferma gira veloce dentro il cerchio blu (l'avviso)
-- e "SCARICA!": un fulmine cade dal cielo proprio sul segno. Poi la runa si spezza in tre scintille.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(70, 160, 255)
	local STONE = Color3.fromRGB(70, 70, 80)

	local function hound(rec)
		local u = S.owner(rec)
		local item = rec.item
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or BLUE)
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local pos = S.ground(rec.pos or S.front(u, 6))
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 1.6, R * 1.6), color = item.colors[1] or STONE, transp = 0.3, life = 4 })
		local bars = {
			S.part({ size = Vector3.new(0.35, 0.15, R * 1.3), color = c, neon = true, life = 4 }),
			S.part({ size = Vector3.new(0.35, 0.15, R * 0.8), color = c, neon = true, life = 4 }),
			S.part({ size = Vector3.new(0.35, 0.15, R * 0.8), color = c, neon = true, life = 4 }),
		}
		local offs = { CFrame.new(), CFrame.new(R * 0.3, 0, -R * 0.25) * CFrame.Angles(0, math.rad(40), 0), CFrame.new(-R * 0.3, 0, R * 0.25) * CFrame.Angles(0, math.rad(40), 0) }
		S.say(pos + UP * 2, "ZZZT...", c, 0.8)
		local st = { mode = "hunt", spin = 0, P = nil }
		S.loop(function(dt, t)
			if not (disc.Parent and S.alive(rec) and u.alive) then
				return false
			end
			st.spin = st.spin + dt * (st.mode == "hunt" and 2 or 14)
			if st.mode == "hunt" then
				local e = t > 0.2 and S.enemy(u, 60)
				if e then
					local to = S.ground(G.pos(e))
					local flat = Vector3.new(to.X - pos.X, 0, to.Z - pos.Z)
					if flat.Magnitude > 1 then
						pos = pos + flat.Unit * math.min(flat.Magnitude, 16 * dt)
					end
					if flat.Magnitude < 1.5 or t > 1.6 then
						st.mode = "lock"
					end
				elseif t > 1.6 then
					st.mode = "lock"
				end
				if math.random() < 0.06 then
					S.say(pos + UP * 2, "ZZZT...", c, 0.4)
				end
				if st.mode == "lock" then
					st.P = pos
					S.warn(pos, R, 0.7, c)
					st.fire = t + 0.7
				end
			elseif st.mode == "lock" and t >= st.fire then
				st.mode = "done"
				S.show("label", st.P + UP * 6, { tx = "SCARICA!", c = c, size = 1.2 })
				S.fx("bolt", { big = true, c = c, from = st.P + UP * 35, to = st.P })
				S.flash(st.P, c, R + 1)
				S.hit(u, st.P, R, 11 * k, { knock = 20, stun = 0.7, fx = item.fx, bag = rec })
				for i = 1, 3 do
					local a = i * 2 * math.pi / 3
					local spark = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, life = 0.8 })
					S.fly(spark, st.P + UP, S.ground(st.P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6), 0.5, 4)
				end
				S.fade(disc, 0.4)
				for i = 1, 3 do
					S.fade(bars[i], 0.4)
				end
				return false
			end
			local base = CFrame.new(pos + UP * 0.12) * CFrame.Angles(0, st.spin, 0)
			disc.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				if bars[i].Parent then
					bars[i].CFrame = base * CFrame.new(0, 0.1, 0) * offs[i]
				end
			end
			return true
		end, 4)
	end

	return {
		onSpawn = function(rec)
			G.after(0.3, function()
				if S.alive(rec) then
					hound(rec)
				end
			end, "runa")
		end,
	}
end
