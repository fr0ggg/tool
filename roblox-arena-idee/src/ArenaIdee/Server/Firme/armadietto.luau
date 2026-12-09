-- ARMADIETTO (stella J, build): la gabbia-armadietto che rinchiude resta. In piu' ai due lati del nemico
-- spuntano da terra due armadietti della palestra, uno di fronte all'altro: "CORRIDOIO!". Le ante tremano
-- e poi si spalancano a turno come racchette, "SBAM!... SBAM!... SBAM!", rimbalzandolo da un lato
-- all'altro come una pallina. Alla fine i due armadietti si inclinano e gli crollano addosso insieme:
-- "CRASH!", e restano li' per terra un attimo prima di sparire.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 100, 200)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local DARK = Color3.fromRGB(30, 35, 45)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BLUE
			local cS = item.colors[2] or STEEL
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			local L = 3.8
			local lk = {}
			for i = 1, 2 do
				lk[i] = {
					body = S.part({ size = Vector3.new(2.8, 7, 2.2), color = cB, mat = "Metal", life = L }),
					door = S.part({ size = Vector3.new(2.5, 6.4, 0.2), color = cS, mat = "Metal", life = L }),
					vent = S.part({ size = Vector3.new(1.6, 0.8, 0.25), color = DARK, life = L }),
					knob = S.part({ size = Vector3.new(0.3, 0.8, 0.3), color = DARK, mat = "Metal", life = L }),
					ang = 0, tilt = 0,
				}
			end
			local st = { P = nil, side = dir, y = -8 }
			S.loop(function(dt, t)
				if not lk[1].body.Parent then
					return false
				end
				if not st.P then
					return true
				end
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					local o = lk[i]
					local g = st.P + st.side * (3.9 * s) + UP * st.y
					local body = S.face(g, -st.side * s) * CFrame.new(0, 0, -1.1) * CFrame.Angles(-o.tilt, 0, 0) * CFrame.new(0, 3.5, 1.1)
					o.body.CFrame = body
					local dc = body * CFrame.new(1.25, 0, -1.2) * CFrame.Angles(0, -o.ang, 0) * CFrame.new(-1.25, 0, 0)
					o.door.CFrame = dc
					o.vent.CFrame = dc * CFrame.new(0, 2.2, -0.05)
					o.knob.CFrame = dc * CFrame.new(-0.9, 0, -0.2)
				end
				return true
			end, L)
			local function swat(i, n)
				if not (S.alive(rec) and u.alive and st.P) then
					return
				end
				local o = lk[i]
				local s = (i == 1) and 1 or -1
				S.anim(0.1, function(a)
					o.ang = (math.pi / 2) * a
				end, function()
					S.show("label", st.P + st.side * (2 * s) + UP * 6, { tx = "SBAM!", c = cS, size = 0.8 + n * 0.1 })
					S.hit(u, st.P + st.side * (2.6 * s), 3.2, 4 * k, { knock = 22, fx = item.fx, bag = rec })
					S.anim(0.3, function(a)
						o.ang = (math.pi / 2) * (1 - a)
					end)
				end)
			end
			local function rattle(i)
				local o = lk[i]
				S.anim(0.35, function(a)
					o.ang = 0.12 * math.abs(math.sin(a * 18))
				end)
			end
			S.seq({
				{ 0.15, function()
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.side = Vector3.new(-d.Z, 0, d.X)
					st.P = P
					S.anim(0.35, function(a)
						st.y = -8 * (1 - S.ease.back(a))
					end)
					S.say(P + UP * 7, "CORRIDOIO!", c, 0.8)
					S.warn(P, 3.2, 0.85, c)
				end },
				{ 0.6, function() rattle(1) end },
				{ 1.0, function()
					swat(1, 1)
					rattle(2)
					if st.P then
						S.warn(st.P, 3.2, 0.5, c)
					end
				end },
				{ 1.5, function()
					swat(2, 2)
					rattle(1)
					if st.P then
						S.warn(st.P, 3.2, 0.5, c)
					end
				end },
				{ 2.0, function()
					swat(1, 3)
					if st.P then
						S.warn(st.P, 4, 0.7, Color3.fromRGB(255, 80, 60))
						S.say(st.P + UP * 8, "OCCHIO!", Color3.fromRGB(255, 80, 60), 0.5)
					end
				end },
				{ 2.35, function()
					if not st.P then
						return
					end
					S.anim(0.35, function(a)
						lk[1].tilt = 1.15 * a * a
						lk[2].tilt = 1.15 * a * a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st.P + UP * 6, { tx = "CRASH!", c = cB, size = 1.3 })
						S.shake(st.P, 0.7)
						S.fx("poof", { c = cS, pos = st.P, r = 3 })
						S.hit(u, st.P, 4, 9 * k, { knock = 6, stun = 1, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.2, function()
					for i = 1, 2 do
						S.fade(lk[i].body, 0.4)
						S.fade(lk[i].door, 0.4)
						S.fade(lk[i].vent, 0.4)
						S.fade(lk[i].knob, 0.4)
					end
				end },
			})
		end,
	}
end
