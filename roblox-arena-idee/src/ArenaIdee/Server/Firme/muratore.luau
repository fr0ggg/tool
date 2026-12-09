-- MURATORE (stella G, costruzione): il fortino si tira su come sempre. In piu' accanto a te arriva il
-- muratore col secchio: con la cazzuola lancia una palata di cemento fresco ai piedi del nemico (pozza
-- grigia: l'avviso), che resta incollato. Poi gli costruisce sopra un ARCO di mattoni volanti, uno alla
-- volta. Manca solo la chiave di volta... la tira troppo forte, "OPS!", e l'arco gli crolla in testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(180, 75, 50)
	local CEMENT = Color3.fromRGB(150, 150, 145)
	local N = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = item.colors[1] or Color3.fromRGB(250, 200, 40)
			local bc = item.colors[3] or BRICK
			local fxc = G.fxColor(item.fx, CEMENT)
			local d0 = S.dir(u, rec.ps and rec.ps.aim)
			local side = Vector3.new(-d0.Z, 0, d0.X)
			local stand = S.ground(G.pos(u) + side * 4)
			local guy = S.prop("biped", "builder", { c, CEMENT, bc }, 5)
			rec.guy = guy
			S.place(guy, S.face(stand, d0))
			S.say(guy, "CEMENTO FRESCO!", c, 0.9)
			local e, at, bricks = nil, nil, {}
			local function ok()
				return S.alive(rec) and u.alive and e and e.alive and guy.Parent
			end
			S.seq({
				{ 0.2, function()
					e = S.enemy(u, 60)
					if not (e and S.alive(rec)) then
						return
					end
					at = S.ground(G.pos(e))
					S.place(guy, S.face(stand, G.flatDir(stand, at)))
					S.pose(guy, "ArmR", CFrame.Angles(math.rad(-140), 0, 0), 0.2)
					S.warn(at, 4, 0.7, fxc)
					local glob = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = CEMENT, mat = "Concrete", life = 1 })
					S.fly(glob, stand + UP * 4, at + UP * 0.5, 0.6, 5)
				end },
				{ 0.9, function()
					if not ok() then
						return
					end
					S.pose(guy, "ArmR", CFrame.new(), 0.2)
					S.part({ shape = "Cylinder", size = Vector3.new(0.3, 8, 8), cf = CFrame.new(at + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2), color = CEMENT, mat = "Concrete", life = 3.4 })
					S.show("label", at + UP * 4, { tx = "SPLOF!", c = CEMENT })
					local _, list = S.hit(u, at, 4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 2, 1, u)
					end
					-- i mattoni volano uno alla volta e formano l'arco sopra il nemico
					local across = G.flatDir(stand, at)
					across = Vector3.new(-across.Z, 0, across.X)
					for i = 1, N do
						G.after((i - 1) * 0.12, function()
							if not ok() then
								return
							end
							local ang = math.pi * (i - 1) / (N - 1)
							local p = at + across * math.cos(ang) * 3.6 + UP * (math.sin(ang) * 4.5 + 0.6)
							local b = S.part({ size = Vector3.new(1.6, 0.8, 1), color = bc, mat = "Brick", life = 3 })
							bricks[i] = { p = b, at = p, ang = ang }
							S.fly(b, stand + UP * 2, p, 0.3, 3)
						end, "muratore mattone " .. i)
					end
				end },
				{ 1.9, function()
					if not ok() then
						return
					end
					S.say(guy, "MANCA LA CHIAVE...", c, 0.7)
					S.warn(at, 4.5, 0.8, BRICK)
					S.pose(guy, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.15)
					local key = S.part({ size = Vector3.new(1.2, 1, 1.2), color = Color3.fromRGB(210, 190, 150), mat = "Slate", life = 1.4 })
					S.fly(key, stand + UP * 4, at + UP * 7, 0.4, 3, nil, 2)
				end },
				{ 2.35, function()
					if ok() then
						S.say(guy, "OPS!", c, 0.6)
						S.pose(guy, "Head", CFrame.Angles(math.rad(20), 0, 0), 0.2)
					end
				end },
				{ 2.7, function()
					if not (S.alive(rec) and u.alive and at) then
						return
					end
					for i = 1, #bricks do
						local b = bricks[i]
						if b and b.p.Parent then
							local from = b.p.Position
							local to = at + Vector3.new(math.random() * 3 - 1.5, 0.4, math.random() * 3 - 1.5)
							S.fly(b.p, from, to, 0.25, 0, nil, 1)
						end
					end
					G.after(0.25, function()
						if S.alive(rec) and u.alive then
							S.show("label", at + UP * 5, { tx = "CRASH!", c = bc, size = 1.3 })
							S.fx("crater", { pos = at, r = 3 })
							S.show("props", at, { c = bc, n = 8, mode = "cube" })
							S.hit(u, at, 4.5, 10 * k, { knock = 20, stun = 0.6, fx = item.fx, bag = rec })
						end
					end, "muratore crollo")
				end },
				{ 3.6, function()
					if guy.Parent then
						S.fade(guy, 0.5)
					end
				end },
			})
		end,
		onEnd = function(rec)
			if rec.guy and rec.guy.Parent then
				S.remove(rec.guy)
			end
		end,
	}
end
