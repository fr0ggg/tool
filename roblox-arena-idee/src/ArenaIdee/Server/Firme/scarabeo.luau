-- SCARABEO (stella H, throw): lo scarabeo stercorario arriva con la sua palla puzzolente, ci sale sopra e
-- gira su se stesso per orientarsi con le stelle ("ORIENTAMENTO..."). In cielo si accende una stella
-- sopra il nemico che punta un raggio su di lui, e a terra si illumina la corsia. Lo scarabeo scende, si
-- mette a testa in giu' e spinge coi piedi: la palla rotola e cresce, travolge chi c'e' e scoppia: "SPLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUNG = Color3.fromRGB(110, 80, 45)
	local STINK = Color3.fromRGB(150, 200, 60)
	local STAR = Color3.fromRGB(255, 245, 190)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, STINK)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local d = S.dir(u, rec.ps.aim)
			local B = S.ground(G.pos(u) + d * 4)
			local r0 = 1.1 * sz
			local ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * r0, color = item.colors[2] or DUNG, mat = "Ground", life = 4, pos = B + UP * r0 })
			local bug = S.model(item, { height = 1.3 * sz })
			S.remove(bug, 4)
			S.place(bug, S.face(B - d * (r0 + 0.8), d))
			S.say(bug, "LA MIA PALLA!", c, 0.6)
			local P
			S.seq({
				-- sale sulla palla e gira per orientarsi
				{ 0.25, function()
					if not (S.alive(rec) and u.alive and bug.Parent) then
						return
					end
					local e = S.enemy(u, 45)
					P = S.ground(e and G.pos(e) or (B + d * 14))
					d = G.flatDir(B, P)
					if d.Magnitude < 0.1 then
						d = S.dir(u, rec.ps.aim)
					end
					local topP = B + UP * (r0 * 2)
					S.fly(bug, S.cf(bug).Position, topP, 0.25, 1.5, function()
						if bug.Parent then
							S.place(bug, S.face(topP, d))
							S.spin(bug, 2, 0.5)
							S.say(bug, "ORIENTAMENTO...", STAR, 0.7)
						end
					end)
					-- la stella guida e la corsia
					local star = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = STAR, neon = true, life = 1.4, pos = P + UP * 22 })
					S.fx("line", { c = STAR, from = star.Position, to = P + UP * 0.5, w = 0.3 })
					S.show("sparkle", star, { c = STAR, n = 8 })
					S.fx("line", { c = c, from = B + UP * 0.2, to = P + d * 3 + UP * 0.2, w = 2.2 * r0 })
					S.warn(P, 3.5, 1.3, c)
				end },
				-- a testa in giu', spinge coi piedi: la palla rotola e cresce
				{ 1.0, function()
					if not (P and S.alive(rec) and u.alive and ball.Parent) then
						return
					end
					S.show("label", B + UP * 4, { tx = "SPINGI!", c = c, size = 0.9 })
					local seen = {}
					local A = B
					local Z = P + d * 2
					local last = A + UP * r0
					S.anim(0.7, function(a)
						local r = r0 * (1 + 0.6 * a)
						local p = A:Lerp(Z, a) + UP * r
						ball.Size = Vector3.new(2, 2, 2) * r
						ball.CFrame = CFrame.new(p) * CFrame.Angles(-a * 12, 0, 0)
						if bug.Parent then
							S.place(bug, S.face(p - d * (r + 0.6) - UP * (r - 0.6), d) * CFrame.Angles(math.rad(-70), 0, 0))
						end
						S.sweep(u, last, p, r, 7 * k, { knock = 30, up = 8, fx = item.fx, bag = rec }, seen)
						last = p
					end)
				end },
				-- SPLOF! la palla scoppia in una nuvola puzzolente
				{ 1.75, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					local Q = P
					S.remove(ball)
					S.show("label", Q + UP * 4, { tx = "SPLOF!", c = c, size = 1.2 })
					S.show("props", Q + UP, { mode = "ball", c = item.colors[2] or DUNG, n = 10, size = 0.5 })
					S.fx("cloud", { c = c, pos = Q + UP, r = 4, time = 1.5 })
					S.hit(u, Q, 3.5, 4 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = rec })
				end },
				{ 2.3, function()
					if bug.Parent then
						S.say(bug, "CONSEGNATA!", c, 0.7)
						S.fade(bug, 0.8)
					end
				end },
			})
		end,
	}
end
