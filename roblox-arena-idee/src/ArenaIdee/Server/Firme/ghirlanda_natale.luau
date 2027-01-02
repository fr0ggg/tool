-- GHIRLANDA DI NATALE (stella L, throw): la ghirlanda vola a frisbee e torna come sempre. In piu' alle
-- spalle del nemico spunta da terra una PORTA DI CASA con una ghirlanda appesa: "DIN DON!" (il cerchio
-- davanti alla porta e' l'avviso). La porta si spalanca di colpo, "SBAM!", e lo spazza via. Poi la
-- ghirlanda si stacca dal chiodo, gli vola addosso e gli si stringe attorno: "INGHIRLANDATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 40, 40)
	local FRAME = Color3.fromRGB(245, 240, 225)
	local NB = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or Color3.fromRGB(30, 100, 50)
			local cR = item.colors[2] or Color3.fromRGB(210, 30, 40)
			local cO = item.colors[3] or Color3.fromRGB(240, 190, 60)
			local c = G.fxColor(item.fx, cO)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local B = P + d * 2.2
				-- la porta guarda verso di te; il cardine e' a sinistra
				local hinge = S.face(B, -d) * CFrame.new(-2, 0, 0)
				local postL = S.part({ size = Vector3.new(0.5, 7.5, 0.6), color = FRAME, life = 3.6 })
				local postR = S.part({ size = Vector3.new(0.5, 7.5, 0.6), color = FRAME, life = 3.6 })
				local top = S.part({ size = Vector3.new(5, 0.5, 0.6), color = FRAME, life = 3.6 })
				local door = S.part({ size = Vector3.new(4, 7, 0.35), color = WOOD, mat = "Wood", life = 3.6 })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cO, mat = "Metal", life = 3.6 })
				local balls = {}
				for i = 1, NB do
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = (i % 4 == 0) and cO or cG, mat = "Grass", life = 3.6 })
				end
				local bow = S.part({ size = Vector3.new(1.2, 0.6, 0.3), color = cR, life = 3.6 })
				local st = { y = -8, ang = 0, free = false, wc = nil, wr = 1.1, jig = 0 }
				local function wreathAt(cf, r)
					for i = 1, NB do
						local a = i * 2 * math.pi / NB
						if balls[i].Parent then
							balls[i].CFrame = cf * CFrame.new(math.cos(a) * r, math.sin(a) * r, 0)
						end
					end
					if bow.Parent then
						bow.CFrame = cf * CFrame.new(0, -r, -0.1)
					end
				end
				S.loop(function(dt, t)
					if not door.Parent then
						return false
					end
					local h = hinge * CFrame.new(0, st.y, 0)
					postL.CFrame = h * CFrame.new(-0.25, 3.75, 0)
					postR.CFrame = h * CFrame.new(4.25, 3.75, 0)
					top.CFrame = h * CFrame.new(2, 7.5, 0)
					local dcf = h * CFrame.Angles(0, st.ang, 0) * CFrame.new(2, 3.5, 0)
					door.CFrame = dcf
					knob.CFrame = dcf * CFrame.new(1.5, 0, -0.3)
					if st.free then
						wreathAt(st.wc, st.wr)
					else
						wreathAt(dcf * CFrame.new(0, 1.3, -0.35) * CFrame.Angles(0, 0, math.sin(t * 30) * st.jig), 1.1)
					end
					return S.alive(rec)
				end, 3.6)
				S.anim(0.4, function(a)
					st.y = -8 + 8 * S.ease.back(a)
				end)
				S.warn(P, 4, 1.15, c)
				S.seq({
					{ 0.5, function()
						st.jig = 0.25
						S.show("label", B + UP * 9, { tx = "DIN DON!", c = cO, size = 1 })
					end },
					{ 0.85, function()
						st.jig = 0
						S.say(B + UP * 8, "CHI E'?", cR, 0.5)
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.ang = a * math.pi * 0.55
						end)
						S.show("label", P + UP * 6, { tx = "SBAM!", c = cR, size = 1.3 })
						S.shake(P, 0.6)
						S.hit(u, B, 4.5, 8 * k, { knock = 22, up = 8, fx = item.fx, bag = rec })
					end },
					-- la ghirlanda si stacca e vola sul nemico
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground(e and e.alive and G.pos(e) or P)
						S.warn(Q, 2.5, 0.75, cG)
						local c0 = balls[1].CFrame * CFrame.new(-1.1, 0, 0)
						st.wc = c0
						st.free = true
						local a0 = c0.Position
						S.anim(0.75, function(a)
							local p = a0:Lerp(Q + UP * 1.5, a) + UP * math.sin(a * math.pi) * 5
							st.wc = CFrame.new(p) * CFrame.Angles(0, a * 10, 0) * CFrame.Angles(math.pi / 2 * a, 0, 0)
							st.wr = 1.1 + a * 1.4
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Q + UP * 6, { tx = "INGHIRLANDATO!", c = cO, size = 1.1 })
							S.show("sparkle", Q + UP * 2, { c = cO, n = 10 })
							S.anim(0.2, function(a)
								st.wr = 2.5 - a * 1.4
							end)
							local _, list = S.hit(u, Q, 2.5, 5 * k, { knock = 0, fx = item.fx, bag = rec })
							for i = 1, #list do
								S.status(list[i].u, "glue", 1.2, 1, u)
							end
						end)
					end },
					{ 2.9, function()
						S.anim(0.4, function(a)
							st.y = -8 * a
						end)
						for i = 1, NB do
							S.fade(balls[i], 0.5)
						end
						S.fade(bow, 0.5)
					end },
				})
			end, "ghirlanda_natale")
		end,
	}
end
