-- DIVANO (stella C): un divano cade davanti a te, gli spuntano quattro zampette e trotterella
-- verso il nemico. Si ferma, solleva il cuscino come una bocca ("SIEDITI!", avviso a terra),
-- e se ti prende ti inghiotte fra i cuscini (GNAM!) e ti tiene fermo un attimo; poi le molle
-- saltano fuori e ti sputano in aria (BOING!). Lo fa due volte, poi si siede soddisfatto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPRING = Color3.fromRGB(200, 205, 215)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 3 * sz
		local cCush = item.colors[1] or Color3.fromRGB(150, 40, 40)
		local c = G.fxColor(item.fx, cCush)
		local P = S.ground(G.pos(u) + dir * 6)
		local sofa = S.model(item, { height = H })
		rec.model = sofa
		S.warn(P, 3.5, 0.5, c)
		S.place(sofa, S.face(P + UP * 20, dir))
		local w, lid
		S.fly(sofa, P + UP * 20, P, 0.5, 0, function()
			if not sofa.Parent then
				return
			end
			S.fx("thud", { pos = P, r = 4 })
			S.place(sofa, S.face(P, dir))
			w = S.legs(sofa, { n = 4, len = 1.2 * sz, color = item.colors[3] or Color3.fromRGB(90, 60, 40), width = H * 0.45 })
			lid = S.lid(sofa, {
				size = Vector3.new(H * 1.1, 0.5 * sz, H * 0.45),
				pos = Vector3.new(0, H * 0.45, -H * 0.05),
				hinge = Vector3.new(0, 0, H * 0.22),
				color = cCush,
			})
			S.say(sofa, "CHI SI SIEDE?", cCush, 1)
		end)

		local function gulp(t0)
			local victims = {}
			S.seq({
				-- trotterella verso il nemico
				{ t0, function()
					if not (S.alive(rec) and sofa.Parent and w and u.alive) then
						return
					end
					local e = S.enemy(u, 40)
					local here = S.cf(sofa).Position
					local to = e and G.pos(e) - G.flatDir(here, G.pos(e)) * 2.5 or here + dir * 6
					w:go(to, 22)
				end },
				-- si ferma e apre la "bocca"
				{ t0 + 1.0, function()
					if not (S.alive(rec) and sofa.Parent and w) then
						return
					end
					w.token = nil
					w.moving = false
					if lid then
						lid:open(0.3, 75)
					end
					S.warn(S.ground(S.cf(sofa).Position), 4.5, 0.7, c)
					S.show("bubble", sofa, { tx = "SIEDITI!", c = cCush })
				end },
				-- GNAM: chi e' vicino finisce fra i cuscini
				{ t0 + 1.7, function()
					if not (S.alive(rec) and sofa.Parent) then
						return
					end
					local at = S.cf(sofa).Position
					local _, got = S.hit(u, at, 4.5, 4 * k, { fx = item.fx, knock = 0, bag = rec })
					for i = 1, #got do
						local t = got[i].u
						victims[#victims + 1] = t
						S.status(t, "grab", 1.2, 1, u)
						local d = at - G.pos(t)
						G.pull(t, Vector3.new(d.X, 0, d.Z))
					end
					if lid then
						lid:close(0.12)
					end
					S.show("label", at + UP * (H + 3), { tx = #got > 0 and "GNAM!" or "MANCATO...", c = cCush })
					local base = S.cf(sofa)
					S.anim(1.1, function(a)
						if sofa.Parent then
							S.place(sofa, base * CFrame.Angles(0, 0, math.sin(a * 30) * 0.08 * (1 - a)))
						end
					end, function()
						if sofa.Parent then
							S.place(sofa, base)
						end
					end)
				end },
				-- le molle saltano fuori e sputano in aria
				{ t0 + 2.9, function()
					if not (S.alive(rec) and sofa.Parent) then
						return
					end
					local cf = S.cf(sofa)
					if lid then
						lid:open(0.15, 100)
					end
					for j = -1, 1, 2 do
						local sp = S.part({ size = Vector3.new(H * 0.5, 0.5, 0.5), color = SPRING, mat = "Metal", shape = "Cylinder", life = 1.2 })
						local from = cf * CFrame.new(j * H * 0.3, H * 0.4, 0)
						S.anim(0.25, function(a)
							if sp.Parent then
								sp.CFrame = from * CFrame.new(0, H * 0.6 * S.ease.back(a), 0) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end)
					end
					S.show("label", cf.Position + UP * (H + 3), { tx = "BOING!", c = SPRING })
					S.show("props", cf.Position + UP * H, { c = cCush, n = 6, mode = "cube", size = 0.5 })
					for i = 1, #victims do
						local t = victims[i]
						if t.alive then
							S.hitOne(u, t, 7 * k, { fx = item.fx, knock = 10, bag = rec })
							G.knock(t, UP * 70 + G.flatDir(cf.Position, G.pos(t)) * 25)
						end
					end
					S.seq({ { 0.5, function()
						if lid then
							lid:close(0.2)
						end
					end } })
				end },
			})
		end
		gulp(0.7)
		gulp(4.0)

		S.seq({
			{ 7.2, function()
				if sofa.Parent then
					S.say(sofa, "AAAH... RELAX.", cCush, 1)
					S.show("smoke", S.cf(sofa).Position, { c = cCush, n = 3 })
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 8
			rec.expires = G.now() + 8
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, dir.Unit)
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
