-- MELONE (stella E, lancio): fai rotolare il melone verso il nemico. A meta' strada si ferma, si apre in
-- due come una bocca ("GNAM?") e salta ad azzannare il primo che trova (cerchio d'avviso): "CRUNCH!".
-- Poi fa un saltello indietro, spalanca la bocca (il ventaglio si vede prima) e gli sputa addosso tutti
-- i semi a raffica ("PTU PTU PTU!"), che rallentano. Alla fine si richiude e sparisce in una nuvoletta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RIND = Color3.fromRGB(200, 170, 60)
	local FLESH = Color3.fromRGB(255, 160, 80)
	local SEED = Color3.fromRGB(70, 50, 30)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local D = 2.4 * math.clamp(item.size or 1, 0.8, 1.6)
		local c = G.fxColor(item.fx, FLESH)
		local low = S.part({ shape = "Ball", size = Vector3.new(D, D * 0.6, D), color = cols[1] or RIND, life = 4.5 })
		local up = S.part({ shape = "Ball", size = Vector3.new(D, D * 0.6, D), color = cols[2] or cols[1] or RIND, life = 4.5 })
		local pulp = S.part({ shape = "Cylinder", size = Vector3.new(0.1, D * 0.9, D * 0.9), color = c, life = 4.5 })
		local st = { pos = S.ground(G.pos(u) + dir * 2), face = dir, roll = 0, open = 0 }
		local function put()
			local cf = S.face(st.pos + UP * (D / 2), st.face) * CFrame.Angles(-st.roll, 0, 0)
			low.CFrame = cf * CFrame.new(0, -D * 0.2, 0)
			pulp.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			up.CFrame = cf * CFrame.new(0, D * 0.15, D / 2) * CFrame.Angles(st.open, 0, 0) * CFrame.new(0, D * 0.05, -D / 2)
		end
		local e = S.enemy(u, 45)
		local T = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
		local M = S.ground(st.pos:Lerp(T, 0.5))
		local p0 = st.pos
		st.face = G.flatDir(p0, T)
		S.say(low, "ROTOLO!", cols[1] or RIND, 0.6)
		S.anim(0.6, function(a, dt)
			st.pos = S.ground(p0:Lerp(M, a))
			st.roll = st.roll + dt * 14
			put()
		end, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			st.roll = 0
			S.anim(0.3, function(a)
				st.open = 0.9 * S.ease.back(a)
				put()
			end)
			S.say(up, "GNAM?", c, 0.6)
			-- azzanna il primo che trova
			local t = S.enemy(u, 45)
			local B = S.ground(t and G.pos(t) or T)
			S.warn(B, 3, 0.65, c)
			local from = st.pos
			st.face = G.flatDir(from, B)
			S.seq({ { 0.35, function()
				S.anim(0.3, function(a)
					st.pos = S.ground(from:Lerp(B, a)) + UP * (3 * math.sin(a * math.pi))
					st.open = 1.2 * (1 - a * a)
					put()
				end, function()
					if not S.alive(rec) then
						return
					end
					S.fx("pop", { pos = B + UP * 2, r = 2.5, c = c })
					S.show("label", B + UP * 4, { tx = "CRUNCH!", c = c })
					S.hit(u, B, 3, 8 * k, { knock = 20, stun = 0.5, fx = item.fx, bag = rec })
					-- saltello indietro e sputo di semi
					local back = S.ground(B - st.face * 5)
					S.anim(0.3, function(a)
						st.pos = S.ground(B:Lerp(back, a)) + UP * (2 * math.sin(a * math.pi))
						put()
					end, function()
						if not S.alive(rec) then
							return
						end
						local aim = st.face
						S.anim(0.25, function(a)
							st.open = 1.3 * a
							put()
						end)
						S.fx("cone", { c = c, dir = aim, from = back + UP, range = 11 })
						S.say(up, "PTU PTU PTU!", SEED, 0.8)
						S.seq({ { 0.55, function()
							if not S.alive(rec) then
								return
							end
							S.cone(u, back, aim, 11, 50, 4 * k, { knock = 15, slow = 1.5, fx = item.fx, bag = rec })
							local side = Vector3.new(-aim.Z, 0, aim.X)
							for i = 1, 6 do
								local sd = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = SEED, life = 0.6 })
								S.fly(sd, back + UP * D * 0.6, S.ground(back + aim * 10 + side * ((i - 3.5) * 1.6)), 0.35, 1)
							end
							S.seq({ { 0.5, function()
								S.fx("poof", { pos = back + UP, r = 2, c = c })
								S.remove(low)
								S.remove(up)
								S.remove(pulp)
							end } })
						end } })
					end)
				end)
			end } })
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			local d = dir or S.dir(u)
			S.seq({ { 0.2, function()
				if S.alive(rec) then
					run(rec, d)
				end
			end } })
		end,
	}
end
