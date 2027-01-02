-- UOVO ALIENO (stella G, trappola): due uova cadono ai lati del nemico e pulsano come un cuore,
-- "TU-TUM... TU-TUM!", sempre piu' veloci. Poi la cima si apre come una bocca e da ogni uovo parte una
-- lingua di bava (prima si accende la riga): chi viene preso resta incollato e viene tirato dentro
-- l'uovo, "GNAM!"... ma l'uovo lo trova disgustoso e lo risputa lontano: "BLEAH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOO = Color3.fromRGB(140, 255, 90)
	local SHELL = Color3.fromRGB(110, 60, 150)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.8
			rec.expires = G.now() + 4.8
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, GOO)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local n = math.clamp((item.count or 1) + 1, 2, 3)
			local eggs = {}
			local st = {}
			local P, T
			local function mouth(i)
				return eggs[i].pos + UP * (2.6 * sz)
			end
			S.seq({
				-- le uova cadono ai lati del nemico
				{ 0.2, function()
					local e = S.enemy(u, 50)
					P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 18)
					local d = G.flatDir(G.pos(u), P)
					for i = 1, n do
						local a = (i - 0.5) / n * math.pi * 2 + math.pi / 2
						local off = Vector3.new(d.X * math.cos(a) - d.Z * math.sin(a), 0, d.Z * math.cos(a) + d.X * math.sin(a))
						local E = S.ground(P + off * 8)
						local m = S.model(item, { height = 3 * sz })
						S.remove(m, 4.6)
						local core = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * sz, color = c, neon = true, transp = 0.6, life = 4.6,
							cf = CFrame.new(E + UP * 1.5 * sz) })
						eggs[i] = { m = m, pos = E, core = core }
						S.fly(m, E + UP * 22, E, 0.35, 0, function()
							S.fx("thud", { pos = E, r = 2 })
							if m.Parent then
								eggs[i].lid = S.lid(m, { size = Vector3.new(1.8, 0.5, 1.8) * sz, pos = Vector3.new(0, 2.9 * sz, 0),
									color = item.colors[2] or SHELL, hinge = Vector3.new(0, 0, 0.9 * sz) })
							end
						end)
					end
				end },
				-- battito sempre piu' veloce
				{ 0.6, function()
					S.say(P + UP * 4, "TU-TUM... TU-TUM!", c, 1)
					S.loop(function(dt, t)
						if not S.alive(rec) or t > 1.6 then
							return false
						end
						local beat = math.abs(math.sin(t * (4 + t * 6)))
						for i = 1, #eggs do
							local g = eggs[i]
							if g.core.Parent then
								g.core.Size = Vector3.new(2, 2, 2) * sz * (1 + beat * 0.35)
								g.core.CFrame = CFrame.new(g.pos + UP * 1.5 * sz)
							end
						end
						return true
					end, 1.7)
				end },
				-- le bocche si aprono: righe d'avviso verso il nemico (mira bloccata)
				{ 1.3, function()
					if not S.alive(rec) then
						return
					end
					local e = S.enemy(u, 50)
					T = e and S.ground(G.pos(e)) or P
					for i = 1, #eggs do
						local a, b = eggs[i].pos, T
						if eggs[i].lid then
							eggs[i].lid:open(0.3, 110)
						end
						S.part({ size = Vector3.new(1.6, 0.1, (b - a).Magnitude), color = c, neon = true, transp = 0.5, life = 0.6,
							cf = CFrame.lookAt((a + b) / 2 + UP * 0.08, b + UP * 0.08) })
					end
				end },
				-- SLURP: le lingue partono
				{ 1.9, function()
					if not (S.alive(rec) and T) then
						return
					end
					for i = 1, #eggs do
						local a = mouth(i)
						local b = T + UP * 1.5
						local tongue = S.part({ size = Vector3.new(0.6, 0.6, 1), color = c, neon = true, life = 0.5 })
						S.anim(0.15, function(x)
							if tongue.Parent then
								local p = a:Lerp(b, x)
								tongue.Size = Vector3.new(0.6, 0.6, math.max(0.2, (p - a).Magnitude))
								tongue.CFrame = CFrame.lookAt((a + p) / 2, b)
							end
						end)
						local hit = S.sweep(u, a - UP * 1.5, b - UP * 1.5, 1.6, 4 * k, { knock = 0, fx = item.fx, bag = rec }, {})
						if hit[1] and not st.v then
							st.v, st.egg = hit[1], eggs[i]
						end
					end
					local v = st.v
					if not v then
						S.say(P + UP * 4, "SLURP... NIENTE?", c, 0.8)
						return
					end
					S.status(v, "glue", 0.8, 1, u)
					S.loop(function(dt, t)
						if not (v.alive and S.alive(rec)) or t > 0.5 then
							return false
						end
						local off = st.egg.pos - G.pos(v)
						local fl = Vector3.new(off.X, 0, off.Z)
						if fl.Magnitude > 2.5 then
							G.pull(v, fl.Unit * math.min(fl.Magnitude - 2.5, 40 * dt))
						end
						return true
					end, 0.6)
				end },
				-- GNAM!
				{ 2.5, function()
					local v, g = st.v, st.egg
					if not (v and v.alive and S.alive(rec)) then
						return
					end
					if g.lid then
						g.lid:close(0.15)
					end
					S.show("label", g.pos + UP * 5, { tx = "GNAM!", c = c, size = 1.2 })
					S.hitOne(u, v, 6 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
				end },
				-- BLEAH! lo risputa
				{ 3.2, function()
					local v, g = st.v, st.egg
					if not (v and v.alive and S.alive(rec)) then
						return
					end
					if g.lid then
						g.lid:open(0.2, 120)
					end
					S.say(g.m, "BLEAH!", c, 0.8)
					S.show("props", g.pos + UP * 3, { mode = "ball", c = c, n = 6, size = 0.4 })
					S.hitOne(u, v, 3 * k, { knock = 60, up = 25, fx = item.fx, bag = rec })
				end },
				{ 4, function()
					for i = 1, #eggs do
						S.fx("poof", { pos = eggs[i].pos + UP * 1.5, r = 3, c = SHELL })
						S.fade(eggs[i].m, 0.5)
						S.fade(eggs[i].core, 0.5)
					end
				end },
			})
		end,
	}
end
