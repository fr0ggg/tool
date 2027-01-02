-- CALCIO BALILLA (stella G, costruzione): il tavolino con gli omini che sparano palline resta. In piu' dietro
-- al nemico spunta una porta da calcio e a terra si accende il dischetto (l'avviso). Accanto a te sbuca un
-- omino di legno gigante infilzato sulla sua stecca con davanti una palla enorme: gira su se stesso tre volte
-- ("RULLATA!") e la calcia rasoterra. La palla travolge chi sta davanti alla porta: "GOOOL!", coriandoli e
-- sopra la porta compare il punteggio "1-0".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 140, 80)
	local RED = Color3.fromRGB(220, 50, 50)
	local WHITE = Color3.fromRGB(245, 245, 245)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(60, 170, 80))
			local sc = math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.25, function()
				local e = S.enemy(u, 50)
				if not (e and u.alive and S.alive(rec)) then
					return
				end
				-- mira bloccata qui: dischetto e porta restano fermi fino al tiro
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local from = S.ground(G.pos(u) + side * 3 + d * 2)
				local aim = G.flatDir(from, P)
				local aside = Vector3.new(-aim.Z, 0, aim.X)
				local goal = P + aim * 4
				local gcf = S.face(goal, -aim)
				local net = {
					S.part({ size = Vector3.new(0.4, 4, 0.4), cf = gcf * CFrame.new(-3.5, 2, 0), color = WHITE, life = 3.4 }),
					S.part({ size = Vector3.new(0.4, 4, 0.4), cf = gcf * CFrame.new(3.5, 2, 0), color = WHITE, life = 3.4 }),
					S.part({ size = Vector3.new(7.4, 0.4, 0.4), cf = gcf * CFrame.new(0, 4, 0), color = WHITE, life = 3.4 }),
					S.part({ size = Vector3.new(7, 4, 0.1), cf = gcf * CFrame.new(0, 2, 1.5), color = WHITE, transp = 0.7, mat = "Fabric", life = 3.4 }),
				}
				S.fx("build", { c = WHITE, pos = goal, r = 4 })
				S.warn(P, 4, 1.15, c)
				S.warn(S.ground(from:Lerp(P, 0.5)), 2.5, 1.15, c)
				-- omino gigante: stecca, busto, testa, gamba; la palla davanti
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6) * sc, cf = CFrame.new(from + UP * 1.3 * sc), color = WHITE, life = 3 })
				local mancf = S.face(from - aim * 1.8 + UP * 3.6 * sc, aim)
				local rod = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.4, 0.4), color = Color3.fromRGB(150, 150, 160), mat = "Metal", life = 2.4 })
				local man = {
					S.part({ size = Vector3.new(1.6, 2, 0.9) * sc, color = item.colors[2] or RED, life = 2.4 }),
					S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2) * sc, color = WOOD, life = 2.4 }),
					S.part({ size = Vector3.new(1, 2.4, 0.8) * sc, color = WOOD, life = 2.4 }),
				}
				local ang = 0
				S.loop(function(dt, t)
					if not man[1].Parent then
						return false
					end
					local r = mancf * CFrame.Angles(ang, 0, 0)
					rod.CFrame = mancf
					man[1].CFrame = r
					man[2].CFrame = r * CFrame.new(0, 1.6 * sc, 0)
					man[3].CFrame = r * CFrame.new(0, -2.1 * sc, 0)
					return t < 2.4
				end, 2.5)
				S.say(man[2], "RULLATA!", c, 0.9)
				-- tre giri sulla stecca, poi caricato all'indietro
				S.anim(0.9, function(a)
					ang = -a * math.pi * 6 - a * 0.6
				end)
				S.seq({
					{ 1.05, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.anim(0.12, function(a)
							ang = -0.6 + a * 1.8
						end)
						local seen = {}
						local prev = ball.Position
						local p0 = prev
						local p1 = goal + UP * 1.3 * sc
						S.anim(0.35, function(a)
							if not ball.Parent then
								return
							end
							local p = p0:Lerp(p1, a)
							ball.CFrame = CFrame.new(p) * CFrame.fromAxisAngle(aside, -a * 12)
							if u.alive then
								S.sweep(u, prev, p, 1.6 * sc, 10 * k, { knock = 35, fx = item.fx, bag = rec }, seen)
							end
							prev = p
						end, function()
							if not (u.alive and S.alive(rec)) then
								return
							end
							net[4].Transparency = 0.4
							S.show("label", goal + UP * 6, { tx = "GOOOL!", c = c, size = 1.4 })
							S.show("confetti", goal + UP * 4, { n = 30 })
							S.hit(u, P, 4, 4 * k, { knock = 20, up = 12, fx = item.fx, bag = rec, skip = seen })
							G.after(0.5, function()
								S.show("label", goal + UP * 7, { tx = "1-0", c = WHITE, size = 1 })
							end, "balilla punteggio")
						end)
					end },
					{ 3, function()
						S.fade(ball, 0.3)
						for i = 1, #net do
							S.fade(net[i], 0.3)
						end
					end },
				})
			end, "calcio balilla")
		end,
	}
end
