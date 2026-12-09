-- OSSERVATORIO (stella H, colpo dall'alto): alle tue spalle sale da terra un piccolo osservatorio con la
-- cupola bianca e il telescopio punta il cielo sopra il nemico; attorno a lui gira un MIRINO ("MIRA...").
-- In cielo si accende una stella e il telescopio la aggancia con un raggio: "AGGANCIATA!". Il cerchio a
-- terra avvisa, e il raggio la tira giu' come un pesce all'amo: la stella piomba sul nemico e scoppia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STAR = Color3.fromRGB(255, 225, 90)
	local WHITE = Color3.fromRGB(240, 240, 245)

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
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local R = 7 * sz
			local c1 = item.colors[1] or WHITE
			local hot = G.fxColor(item.fx, STAR)
			local side = dir:Cross(UP).Unit
			local O = S.ground(G.pos(u) - dir * 6 + side * 3)
			local st = { rise = -7, aim = UP, P = S.ground(spot + dir * 10), star = nil }
			local drum = S.part({ shape = "Cylinder", size = Vector3.new(4, 7, 7), color = c1, life = 4 })
			local dome = S.part({ shape = "Ball", size = Vector3.new(7, 7, 7), color = c1, life = 4 })
			local tube = S.part({ shape = "Cylinder", size = Vector3.new(7, 1.3, 1.3), color = Color3.fromRGB(70, 75, 95), mat = "Metal", life = 4 })
			local beam = S.part({ size = Vector3.new(0.5, 0.5, 1), color = hot, neon = true, transp = 1, life = 4 })
			local ticks = {}
			for i = 1, 4 do
				ticks[i] = S.part({ size = Vector3.new(0.4, 0.2, 2), color = Color3.fromRGB(255, 60, 60), neon = true, life = 2.4 })
			end
			S.loop(function(dt, t)
				if not drum.Parent then
					return false
				end
				local base = O + UP * st.rise
				drum.CFrame = CFrame.new(base + UP * 2) * CFrame.Angles(0, 0, math.pi / 2)
				dome.CFrame = CFrame.new(base + UP * 4)
				local D = base + UP * 5
				local goal = st.star and st.star.Position or (st.P + UP * 40)
				local want = (goal - D).Unit
				st.aim = st.aim:Lerp(want, math.min(1, dt * 6)).Unit
				local tip = D + st.aim * 6.5
				tube.CFrame = CFrame.lookAt(D + st.aim * 3.5, tip) * CFrame.Angles(0, math.pi / 2, 0)
				if st.star and st.star.Parent then
					local len = (goal - tip).Magnitude
					beam.Size = Vector3.new(0.5, 0.5, len)
					beam.CFrame = CFrame.lookAt((tip + goal) / 2, goal)
				end
				for i = 1, 4 do
					local p = ticks[i]
					if p.Parent then
						local a = t * 2 + i * math.pi / 2
						local o = Vector3.new(math.cos(a), 0, math.sin(a))
						p.CFrame = CFrame.lookAt(st.P + UP * 0.4 + o * (R + 1), st.P + UP * 0.4)
					end
				end
				return true
			end, 4)
			S.anim(0.45, function(a)
				st.rise = -7 * (1 - S.ease.out(a))
			end)
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 60)
					if e then
						st.P = S.ground(G.pos(e))
					end
					S.say(dome, "MIRA...", hot, 0.6)
				end },
				{ 0.8, function()
					if not S.alive(rec) then
						return
					end
					local star = S.part({ shape = "Ball", size = Vector3.new(3.5, 3.5, 3.5), color = hot, neon = true, life = 2, cf = CFrame.new(st.P + UP * 40) })
					st.star = star
					beam.Transparency = 0.2
					S.warn(st.P, R, 1.2, hot)
					S.show("sparkle", star, { c = hot, n = 12 })
					S.show("label", st.P + UP * 12, { tx = "AGGANCIATA!", c = hot })
					S.anim(1.2, function(a)
						if star.Parent then
							star.CFrame = CFrame.new(st.P + UP * (40 * (1 - a * a) + 1.5)) * CFrame.Angles(0, a * 8, 0)
						end
					end)
				end },
				{ 2.0, function()
					if not S.alive(rec) then
						return
					end
					if st.star then
						S.remove(st.star)
					end
					st.star = nil
					beam.Transparency = 1
					for i = 1, 4 do
						S.remove(ticks[i])
					end
					S.fx("nova", { big = true, c = hot, pos = st.P, r = R })
					S.fx("crater", { pos = st.P, r = R * 0.6 })
					S.show("firework", st.P + UP * 3, { c = hot, c2 = c1, n = 4 })
					S.show("label", st.P + UP * 9, { tx = "STELLA PRESA!", c = hot, size = 1.4 })
					S.shake(st.P, 2)
					S.hit(u, st.P, R, 16 * k, { knock = 40, up = 15, fx = item.fx, bag = rec })
				end },
				{ 2.9, function()
					S.anim(0.6, function(a)
						st.rise = -7 * a
					end, function()
						S.remove(drum)
						S.remove(dome)
						S.remove(tube)
						S.remove(beam)
					end)
				end },
			})
		end,
	}
end
