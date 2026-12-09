-- TRAMPOLINO (stella C): un trampolino si apre di scatto sotto il nemico (le zampe si srotolano,
-- cerchio d'avviso) e "BOING!": il telo si abbassa e lo spara in aria. Subito dopo il trampolino
-- lancia anche te: voli ad arco verso di lui mentre a terra il cerchio rosso dice dove atterrerai,
-- e cadi giu' con un PESTONE che schiaccia chi c'e' sotto. Per finire il telo vibra ancora un po'
-- (boing boing...) e il trampolino si richiude e sparisce in uno sbuffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLAT = CFrame.Angles(0, 0, math.rad(90)) -- il cilindro (asse X) messo in piano

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local bed = item.colors[2] or Color3.fromRGB(40, 90, 255)
			local frame = item.colors[1] or Color3.fromRGB(20, 20, 20)
			local c = G.fxColor(item.fx, bed)
			local red = Color3.fromRGB(255, 70, 50)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local R = 4.5 * sz

			-- il trampolino va sotto il nemico vicino (o davanti a te)
			local foe = S.enemy(u, 32)
			local center = S.ground(foe and G.pos(foe) or spot)
			S.warn(center, R + 1, 0.9, c)
			S.say(center + UP * 3, "CLIC-CLAC!", c, 0.8)

			local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.5, R * 2 + 0.6, R * 2 + 0.6), color = frame, life = 4.5 })
			local cloth = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = bed, neon = true, transp = 0.15, life = 4.5 })
			local legs = {}
			for i = 1, 4 do
				legs[i] = S.part({ size = Vector3.new(0.4, 0.1, 0.4), color = frame, life = 4.5 })
			end
			-- stato del telo: altezza del trampolino (h) e quanto e' schiacciato (dip)
			local st = { h = 0.1, dip = 0 }
			S.loop(function()
				if not (ring.Parent and cloth.Parent) then
					return false
				end
				local top = center + UP * st.h
				ring.CFrame = CFrame.new(top) * FLAT
				cloth.CFrame = CFrame.new(top - UP * st.dip) * FLAT
				for i = 1, 4 do
					local a = (i - 0.5) * math.pi / 2
					local lp = center + Vector3.new(math.cos(a) * R * 0.85, st.h / 2, math.sin(a) * R * 0.85)
					legs[i].Size = Vector3.new(0.4, math.max(0.1, st.h), 0.4)
					legs[i].CFrame = CFrame.new(lp)
				end
				return true
			end, 4.6)
			-- le zampe si srotolano
			S.anim(0.5, function(a)
				st.h = 0.1 + 1.6 * S.ease.back(a)
			end)

			local function boing(depth, time)
				S.anim(time, function(a)
					st.dip = depth * math.sin(a * math.pi)
				end)
			end

			S.seq({
				-- 1) BOING: il nemico vola in aria
				{ 0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					boing(1.2, 0.35)
					S.show("label", center + UP * 3, { tx = "BOING!", c = c })
					S.fx("jump", { pos = center, c = c })
					local list = G.targets(u.team, center + UP, R + 1)
					S.hit(u, center + UP, R + 1, 5 * k, { fx = item.fx, knock = 5, bag = rec })
					for i = 1, #list do
						G.knock(list[i].u, UP * 95)
					end
				end },
				-- 2) il trampolino lancia anche te, verso il centro
				{ 1.2, function()
					if not (S.alive(rec) and u.alive and u.root) then
						return
					end
					local T = 1
					local from = G.pos(u)
					local flat = Vector3.new(center.X - from.X, 0, center.Z - from.Z)
					local v = flat / T + UP * (workspace.Gravity * T / 2 + 4)
					G.motion(u, "impulse", v)
					G.fx("jump", { pos = S.ground(from), c = c })
					S.say(u.model, "SALTO!", c, 0.8)
					S.warn(center, R + 2, 1, red)
				end },
				-- 3) PESTONE
				{ 2.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					boing(1.6, 0.4)
					S.fx("quake", { pos = center, r = R + 3 })
					S.show("label", center + UP * 4, { tx = "PESTONE!", c = red })
					S.show("ring", center, { c = c, r = R + 2 })
					S.hit(u, center + UP, R + 2, 12 * k, { fx = item.fx, knock = 55, bag = rec })
				end },
				-- 4) vibra ancora e si richiude
				{ 2.8, function()
					boing(0.6, 0.3)
					S.say(center + UP * 3, "boing boing...", c, 0.9)
				end },
				{ 3.2, function()
					boing(0.3, 0.25)
				end },
				{ 3.6, function()
					S.anim(0.4, function(a)
						st.h = 1.7 * (1 - a) + 0.1
					end, function()
						S.fx("poof", { pos = center, r = R, c = c })
						S.remove(ring)
						S.remove(cloth)
						for i = 1, 4 do
							S.remove(legs[i])
						end
					end)
				end },
			})
		end,
	}
end
