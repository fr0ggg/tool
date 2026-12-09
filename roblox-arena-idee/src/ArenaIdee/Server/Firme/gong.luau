-- GONG (stella H, strike): il GOOONG normale che stordisce resta. In piu' davanti a te compare il gong sul
-- suo telaio: il batacchio lo colpisce, "GONG!", e il disco si stacca e parte ROTOLANDO verso il nemico.
-- Li' gira su se stesso come una moneta che si ferma: "wom... wom.. wom.", sempre piu' basso e veloce,
-- e ogni giro manda un'onda. Quando cade di piatto: "GOOONG!", l'onda grande stordisce tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(90, 30, 25)
	local WOOD = Color3.fromRGB(120, 70, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local gold = item.colors[1] or Color3.fromRGB(230, 180, 60)
			local c = G.fxColor(item.fx, gold)
			local r = 3 * sz
			local R = 6 * sz
			local F = S.face(S.ground(G.pos(u) + dir * 5), dir)
			local frame = {
				S.part({ size = Vector3.new(0.5, 2 * r + 2, 0.5), cf = F * CFrame.new(-r - 0.6, r + 1, 0), color = WOOD, mat = "Wood", life = 3.8 }),
				S.part({ size = Vector3.new(0.5, 2 * r + 2, 0.5), cf = F * CFrame.new(r + 0.6, r + 1, 0), color = WOOD, mat = "Wood", life = 3.8 }),
				S.part({ size = Vector3.new(2 * r + 1.7, 0.5, 0.5), cf = F * CFrame.new(0, 2 * r + 2, 0), color = DARK, life = 3.8 }),
			}
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2 * r, 2 * r), color = gold, mat = "Metal", life = 3.8 })
			local boss = S.part({ shape = "Cylinder", size = Vector3.new(0.6, r, r), color = DARK, mat = "Metal", life = 3.8 })
			local mallet = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = item.colors[2] or DARK, life = 1 })
			local st = { mode = "hang", pos = F.Position, d = dir, roll = 0, tilt = 0.12, prec = 0 }
			S.loop(function(dt, t)
				if not disc.Parent then
					return false
				end
				local cf
				if st.mode == "hang" then
					cf = F * CFrame.new(0, r + 1, 0) * CFrame.Angles(0, math.rad(90), 0)
				elseif st.mode == "roll" then
					cf = S.face(st.pos + UP * r, st.d) * CFrame.Angles(st.roll, 0, 0)
				else
					st.prec = st.prec + dt * (4 + 22 * st.tilt)
					local h = r * math.cos(st.tilt) + 0.2
					cf = CFrame.new(st.pos + UP * h) * CFrame.Angles(0, st.prec, 0) * CFrame.Angles(0, 0, st.tilt)
				end
				disc.CFrame = cf
				boss.CFrame = cf
				return t < 3.7
			end, 3.8)
			S.seq({
				{ 0.15, function()
					S.fly(mallet, F.Position + UP * (r + 1) + dir * 4 + F.RightVector * 3, F.Position + UP * (r + 1) + dir * 0.8, 0.2, 1)
				end },
				-- GONG! il disco si stacca e rotola
				{ 0.4, function()
					if not (S.alive(rec) and u.alive and disc.Parent) then
						return
					end
					S.show("label", disc.Position + UP * (r + 1.5), { tx = "GONG!", c = c, size = 1 })
					S.show("ring", disc.Position, { r = r + 2, c = c })
					local e = S.enemy(u, 60)
					local from = S.ground(F.Position)
					local P = S.ground(e and G.pos(e) or (from + dir * 15))
					local d = G.flatDir(from, P)
					if d.Magnitude > 0.1 then
						st.d = d
					end
					st.P = P
					S.warn(P, R, 1.1, c)
					st.pos = from
					st.mode = "roll"
					local len = (P - from).Magnitude
					S.anim(0.7, function(a)
						st.pos = from:Lerp(P, a)
						st.roll = -a * len / r
					end, function()
						st.mode = "settle"
					end)
				end },
				-- giri sempre piu' bassi: piccole onde
				{ 1.5, function()
					if not (st.P and u.alive and disc.Parent) then
						return
					end
					S.anim(1.3, function(a)
						st.tilt = 0.12 + (math.pi / 2 - 0.12) * a * a
					end)
					S.show("label", st.P + UP * 5, { tx = "wom...", c = c, size = 0.7 })
					S.hit(u, st.P, R, 3 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = rec })
					S.warn(st.P, R * 1.4, 1.3, gold)
				end },
				{ 2.1, function()
					if not (st.P and u.alive and disc.Parent) then
						return
					end
					S.show("label", st.P + UP * 5, { tx = "wom.. wom.", c = c, size = 0.85 })
					S.show("ring", st.P, { r = R, c = c })
					S.hit(u, st.P, R, 3 * k, { knock = 0, fx = item.fx, bag = rec })
				end },
				-- cade di piatto: GOOONG!
				{ 2.8, function()
					if not (st.P and S.alive(rec) and u.alive and disc.Parent) then
						return
					end
					S.show("label", st.P + UP * 7, { tx = "GOOONG!", c = c, size = 1.5 })
					S.fx("nova", { c = c, pos = st.P + UP, r = R * 1.4, big = true })
					S.shake(st.P, 1)
					S.hit(u, st.P, R * 1.4, 8 * k, { knock = 25, up = 10, stun = 1.2, fx = item.fx, bag = rec })
				end },
				{ 3.3, function()
					if disc.Parent then
						S.fade(disc, 0.4)
						S.fade(boss, 0.4)
					end
					for i = 1, #frame do
						if frame[i].Parent then
							S.fade(frame[i], 0.4)
						end
					end
				end },
			})
		end,
	}
end
