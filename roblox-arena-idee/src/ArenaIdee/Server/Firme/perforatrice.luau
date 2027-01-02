-- PERFORATRICE (stella I, trap): sotto il nemico scivola la base di una perforatrice gigante, con due
-- cerchi dove cadranno i punzoni. La leva si alza scricchiolando ("PRONTI A BUCARE?")... "CLAC-CLAC!":
-- due buchi tondi nel pavimento, chi c'era sopra ci casca dentro e resta incastrato, mentre i dischetti
-- di pavimento volano in aria come coriandoli. Poi ricadono giu' come tappi: "TAPPO!" e lo sparano fuori.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local DARK = Color3.fromRGB(35, 35, 40)
	local PAPER = Color3.fromRGB(250, 250, 245)

	local function vertical(pos)
		return CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)
	end

	-- sposta un dischetto restando piatto (tilt = giri di dondolo)
	local function move(disc, from, to, time, tilt)
		S.anim(time, function(a)
			if disc.Parent then
				disc.CFrame = CFrame.new(from:Lerp(to, a)) * CFrame.Angles(math.sin(a * math.pi * 2 * tilt) * 0.4, 0, math.pi / 2)
			end
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local body = item.colors[1] or STEEL
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 90, 60))
			local R = 2.4
			local P, d, side, holes, H
			local parts = {}
			local st = { lift = 0 }
			local function lever()
				local F = CFrame.lookAt(H, H + d) * CFrame.Angles(math.rad(55) * st.lift, 0, 0)
				parts.lever.CFrame = F * CFrame.new(0, 0, -2.2)
				for i = 1, 2 do
					parts["pin" .. i].CFrame = vertical(holes[i] + UP * (1.7 + 3.2 * st.lift))
				end
			end
			S.say(u.model, "PRONTI A BUCARE?", body, 0.8)
			S.seq({
				-- la base e la leva sotto al nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + (dir or S.dir(u)) * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = Vector3.new(0, 0, -1)
					end
					side = Vector3.new(-d.Z, 0, d.X)
					holes = { P, P + side * 4.5 }
					local C = P + side * 2.25
					H = C - d * 2.2 + UP * 1.4
					parts.base = S.part({ size = Vector3.new(10, 0.3, 5.5), color = body, mat = "Metal", life = 3.6, cf = S.face(C + UP * 0.15, d) })
					parts.lever = S.part({ size = Vector3.new(10, 0.6, 4.4), color = DARK, mat = "Metal", life = 3.6 })
					parts.pin1 = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 2.6, 2.6), color = STEEL, mat = "Metal", life = 3.6 })
					parts.pin2 = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 2.6, 2.6), color = STEEL, mat = "Metal", life = 3.6 })
					lever()
					S.warn(holes[1], R, 0.9, c)
					S.warn(holes[2], R, 0.9, c)
					S.anim(0.6, function(a)
						st.lift = S.ease.out(a)
						if parts.lever.Parent then
							lever()
						end
					end)
					S.say(H + UP * 4, "CRIIIC...", PAPER, 0.6)
				end },
				-- CLAC-CLAC!
				{ 1.1, function()
					if not (S.alive(rec) and u.alive and holes) then
						return
					end
					S.anim(0.1, function(a)
						st.lift = 1 - a
						if parts.lever.Parent then
							lever()
						end
					end)
					S.show("label", holes[1] + UP * 7, { tx = "CLAC-CLAC!", c = body, size = 1.2 })
					S.shake(P, 0.6)
					for i = 1, 2 do
						local Hp = holes[i]
						parts["hole" .. i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 2, R * 2), color = DARK, life = 2.6, cf = vertical(Hp + UP * 0.32) })
						local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.4, R * 2, R * 2), color = PAPER, life = 2.5, cf = vertical(Hp + UP * 0.4) })
						parts["disc" .. i] = disc
						move(disc, Hp + UP * 0.4, Hp + UP * 11, 0.4, 0)
						S.show("confetti", Hp + UP * 2, { c = PAPER, c2 = body, n = 10 })
						local _, list = S.hit(u, Hp, R, 7 * k, { knock = 0, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "glue", 1.4, 1, u)
						end
					end
					S.fx("pit", { pos = holes[1], r = R })
				end },
				-- i tappi tornano giu': avviso
				{ 1.9, function()
					if not (S.alive(rec) and holes) then
						return
					end
					for i = 1, 2 do
						S.warn(holes[i], R + 0.6, 0.7, PAPER)
						local disc = parts["disc" .. i]
						if disc and disc.Parent then
							move(disc, disc.Position, disc.Position, 0.6, 3)
						end
					end
					S.say(holes[1] + UP * 9, "E ORA...", PAPER, 0.6)
				end },
				{ 2.4, function()
					for i = 1, 2 do
						local disc = parts["disc" .. i]
						if disc and disc.Parent then
							move(disc, disc.Position, holes[i] + UP * 0.4, 0.2, 0)
						end
					end
				end },
				{ 2.6, function()
					if not (S.alive(rec) and u.alive and holes) then
						return
					end
					S.show("label", holes[1] + UP * 7, { tx = "TAPPO!", c = c, size = 1.2 })
					for i = 1, 2 do
						S.fx("pop", { c = PAPER, pos = holes[i] + UP, r = R })
						S.hit(u, holes[i], R + 0.6, 5 * k, { knock = 12, up = 20, fx = item.fx, bag = rec })
					end
				end },
				{ 3.0, function()
					for _, p in pairs(parts) do
						if p.Parent then
							S.fade(p, 0.5)
						end
					end
				end },
			})
		end,
	}
end
