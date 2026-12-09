-- PNEUMATICO (stella L, throw): il copertone lanciato rotola e travolge come sempre. In piu' accanto a te
-- ne spunta un secondo che SGOMMA sul posto: gira a vuoto nel fumo, "SKRRRR!", e per terra si allungano le
-- due strisce nere delle frenate fino al nemico (la corsia e' l'avviso). Poi parte come un razzo lungo le
-- strisce travolgendo chi trova, e in fondo fa un gran rimbalzo e gli ricade addosso: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUBBER = Color3.fromRGB(35, 35, 38)
	local HUB = Color3.fromRGB(170, 170, 175)
	local SMOKE = Color3.fromRGB(190, 190, 190)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RUBBER
			local cH = item.colors[2] or HUB
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local B = S.ground(G.pos(u) + (dir or Vector3.new(0, 0, -1)) * 3)
				local d = G.flatDir(B, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local R = 2 * sz
				local tyre = S.part({ shape = "Cylinder", size = Vector3.new(1.4 * sz, R * 2, R * 2), color = cR, life = 3.4 })
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(1.5 * sz, R, R), color = cH, mat = "Metal", life = 3.4 })
				local nut = S.part({ size = Vector3.new(1.6 * sz, 0.4, 0.4), color = cR, life = 3.4 })
				local lane = (P - B).Magnitude + 5
				local marks = {}
				for i = 1, 2 do
					marks[i] = S.part({ size = Vector3.new(0.5, 0.08, 0.1), color = Color3.fromRGB(20, 20, 20), life = 3 })
				end
				local st = { pos = B + UP * R, ang = 0, spin = 0, grow = 0 }
				local rot = CFrame.fromMatrix(Vector3.new(), side, UP)
				S.loop(function(dt, t)
					if not tyre.Parent then
						return false
					end
					st.ang = st.ang + dt * st.spin
					local cf = CFrame.new(st.pos) * rot * CFrame.Angles(-st.ang, 0, 0)
					tyre.CFrame = cf
					hub.CFrame = cf
					nut.CFrame = cf * CFrame.new(0, R * 0.3, 0)
					local l = math.max(0.1, lane * st.grow)
					for i = 1, 2 do
						local s = (i == 1) and 0.5 or -0.5
						marks[i].Size = Vector3.new(0.5, 0.08, l)
						marks[i].CFrame = CFrame.new(B + side * s * sz + d * (l / 2) + UP * 0.06) * rot
					end
					return S.alive(rec)
				end, 3.4)
				S.say(B + UP * 6, "SKRRRRR!", c, 1)
				S.show("smoke", B + UP, { c = SMOKE, n = 12, dur = 1.1 })
				S.anim(1, function(a)
					st.spin = 40 * a
					st.grow = S.ease.out(a)
					st.pos = B + UP * R + side * math.sin(a * 60) * 0.15
				end)
				S.warn(P, 3.5, 1, c)
				S.seq({
					{ 1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", B + UP * 5, { tx = "VIAAA!", c = c, size = 1 })
						local seen = {}
						local from = B + UP * R
						local to = B + d * lane + UP * R
						local last = from
						S.anim(0.45, function(a)
							st.pos = from:Lerp(to, a)
							if u.alive then
								S.sweep(u, last, st.pos, R + 0.5, 8 * k, { knock = 30, up = 8, fx = item.fx, bag = rec }, seen)
							end
							last = st.pos
						end)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground(e and e.alive and G.pos(e) or P)
						S.warn(Q, 3.5, 0.65, c)
						local from = st.pos
						st.spin = 18
						S.anim(0.65, function(a)
							st.pos = from:Lerp(Q + UP * R, a) + UP * (9 * 4 * a * (1 - a))
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Q + UP * 6, { tx = "BOING!", c = c, size = 1.3 })
							S.fx("thud", { pos = Q, r = 3.5 })
							S.hit(u, Q, 3.5, 5 * k, { knock = 12, up = 14, stun = 0.5, fx = item.fx, bag = rec })
							st.spin = 0
						end)
					end },
					{ 2.6, function()
						S.fade(tyre, 0.5)
						S.fade(hub, 0.5)
						S.fade(nut, 0.5)
						S.fade(marks[1], 0.5)
						S.fade(marks[2], 0.5)
					end },
				})
			end, "pneumatico")
		end,
	}
end
