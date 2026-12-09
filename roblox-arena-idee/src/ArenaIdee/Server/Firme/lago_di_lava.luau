-- LAGO DI LAVA (stella M, trappola): sotto i piedi del nemico spunta un TRAMPOLINO da piscina (cerchio
-- d'avviso). "BOING!": lo sbalza in alto e, mentre e' per aria, sotto di lui si apre un laghetto di lava.
-- "TUFFO!": ci cade dentro di pancia e schizza fuori arrostito. Dal bordo del lago spuntano tre cartellini dei
-- giudici, "8!", "9!", "10!", e la lava continua a ribollire e scottare chi ci resta sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAVA = Color3.fromRGB(255, 100, 20)
	local CRUST = Color3.fromRGB(50, 35, 35)
	local WOOD = Color3.fromRGB(230, 230, 235)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cL = G.fxColor(item.fx, item.colors[1] or LAVA)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), E)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				-- trampolino: piedistallo + asse che si piega
				local stand = S.part({ size = Vector3.new(1.6, 1.4, 1.6), color = Color3.fromRGB(70, 140, 230), life = 1.6, cf = S.face(E - d * 2.5 + UP * 0.7, d) })
				local plank = S.part({ size = Vector3.new(2, 0.3, 6), color = item.colors[2] or WOOD, life = 1.6 })
				local st = { bend = 0 }
				local hinge = S.face(E - d * 2.5 + UP * 1.5, d)
				S.loop(function(dt, t)
					if not plank.Parent then
						return false
					end
					plank.CFrame = hinge * CFrame.Angles(st.bend, 0, 0) * CFrame.new(0, 0, -3)
					return true
				end, 1.6)
				S.say(E + UP * 6, "TRAMPOLINO!", WOOD, 0.7)
				S.warn(E, 3.5, 0.7, cL)
				S.anim(0.6, function(a)
					st.bend = -0.3 * a + 0.05 * math.sin(a * 30)
				end)
				local lake, crust
				G.after(0.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						st.bend = -0.3 + 0.75 * S.ease.elastic(a)
					end, function()
						S.fade(plank, 0.3)
						S.fade(stand, 0.3)
					end)
					S.show("label", E + UP * 6, { tx = "BOING!", c = WOOD, size = 1 })
					S.hit(u, E - d * 0.5, 3.5, 4 * k, { knock = 3, up = 24, fx = item.fx, bag = rec })
					-- il lago si apre sotto di lui
					crust = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = CRUST, mat = "Basalt", life = L - 0.7, cf = CFrame.new(E + UP * 0.1) * VERT })
					lake = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1, 1), color = cL, neon = true, life = L - 0.7, cf = CFrame.new(E + UP * 0.15) * VERT })
					S.anim(0.5, function(a)
						crust.Size = Vector3.new(0.3, 12 * a, 12 * a)
						lake.Size = Vector3.new(0.35, 10 * a, 10 * a)
					end)
					S.warn(E, 5, 0.8, cL)
				end, "lago boing")
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", E + UP * 7, { tx = "TUFFO!", c = cL, size = 1.3 })
					S.fx("geyser", { c = cL, pos = E, r = 5 })
					S.shake(E, 0.5)
					S.hit(u, E, 5, 9 * k, { knock = 14, up = 10, burn = 2, fx = item.fx, bag = rec })
				end, "lago tuffo")
				-- i cartellini dei giudici
				local votes = { "8!", "9!", "10!" }
				for i = 1, 3 do
					G.after(1.8 + (i - 1) * 0.25, function()
						if not S.alive(rec) then
							return
						end
						local B = S.ground(E + d * 6.5 + side * (i - 2) * 2.4)
						local post = S.part({ size = Vector3.new(0.2, 2.5, 0.2), color = Color3.fromRGB(120, 90, 60), life = 2 })
						local card = S.part({ size = Vector3.new(1.8, 1.3, 0.15), color = Color3.fromRGB(250, 250, 250), life = 2 })
						S.anim(0.3, function(a)
							local y = -2.5 + 3.8 * S.ease.back(a)
							post.CFrame = CFrame.new(B + UP * (y + 1.25))
							card.CFrame = CFrame.lookAt(B + UP * (y + 2.9), B + UP * (y + 2.9) - d)
						end)
						S.say(card, votes[i], Color3.fromRGB(30, 30, 30), 1.4)
						G.after(1.5, function()
							S.fade(post, 0.3)
							S.fade(card, 0.3)
						end, "lago voto via")
					end, "lago voto")
				end
				-- la lava ribolle: chi resta sopra si scotta ancora
				for j = 1, 2 do
					G.after(2.3 + (j - 1) * 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("smoke", E + UP, { c = cL, n = 4, r = 4 })
						S.hit(u, E, 5, 2 * k, { knock = 2, burn = 1, fx = item.fx, bag = rec })
					end, "lago bolle")
				end
				G.after(3.4, function()
					if lake then
						S.fade(lake, 0.4)
						S.fade(crust, 0.4)
					end
				end, "lago via")
			end, "lago_di_lava")
		end,
	}
end
