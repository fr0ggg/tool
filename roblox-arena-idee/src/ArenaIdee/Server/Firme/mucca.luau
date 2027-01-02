-- MUCCA (stella A): la mucca guarda in camera "MUUU?", si gonfia come un pallone e sale in cielo.
-- Ricade a testa in giu' come una meteora pezzata (ombra che si allarga = avviso): schianto,
-- onda di latte che fa scivolare, e un campanaccio gigante che cade e suona stordendo tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MILK = Color3.fromRGB(250, 250, 245)
	local SPOT = Color3.fromRGB(30, 30, 30)
	local BRASS = Color3.fromRGB(220, 170, 60)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, MILK)
		local cow = S.model(item)
		rec.model = cow
		local h = math.clamp(S.height(cow), 2, 12)
		local face = S.face(spot, -dir)
		S.place(cow, face)
		S.fx("spawn", { pos = spot, r = 3, c = MILK })
		S.pose(cow, "Head", CFrame.Angles(0, 0, math.rad(20)), 0.3)
		S.say(cow, "MUUU?", Color3.new(1, 1, 1), 1.1)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.cine(u, {
			title = "MUCCA IN ORBITA!",
			c = MILK,
			shots = {
				{ from = spot - dir * (h * 1.6) + UP * (h * 0.8), at = spot - dir * (h * 0.4) + UP * (h * 0.75), t = 1.1, fov = 40 },
				{ from = spot - dir * 6 + side * 4 + UP * 1, at = spot + UP * 22, t = 1.0, fov = 70 },
			},
		})
		local R = 11 * math.clamp(item.size or 1, 0.8, 1.6)
		local target = spot + dir * 12
		local land = S.ground(target)
		S.seq({
			-- 1) si gonfia come un pallone
			{ 0.9, function()
				if not (S.alive(rec) and cow.Parent) then
					return
				end
				S.pose(cow, "Head", CFrame.new(), 0.2)
				S.say(cow, "MUUUH?!", Color3.new(1, 1, 1), 0.8)
				S.grow(cow, 1, 1.7, 0.6)
				S.fx("pop", { pos = spot + UP * h, r = 3, c = MILK })
			end },
			-- 2) sale in cielo girando piano
			{ 1.5, function()
				if not (S.alive(rec) and cow.Parent) then
					return
				end
				S.say(cow, "MUUUUUU!", Color3.new(1, 1, 1), 1)
				S.anim(0.9, function(a)
					if cow.Parent then
						S.place(cow, CFrame.new(spot + UP * (45 * a * a)) * (face - face.Position) * CFrame.Angles(0, a * 4, math.sin(a * 9) * 0.2))
					end
				end)
			end },
			-- 3) mira: ombra che si allarga sul nemico (avviso 1,1 s)
			{ 1.7, function()
				if not S.alive(rec) then
					return
				end
				local e = S.enemy(u, 60)
				if e then
					target = G.pos(e)
				end
				land = S.ground(target)
				S.warn(land, R, 1.15, Color3.fromRGB(255, 80, 60))
				local shadow = S.part({ size = Vector3.new(0.12, 2, 2), cf = CFrame.new(land + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), shape = "Cylinder", color = SPOT, transp = 0.75, life = 1.3 })
				S.anim(1.1, function(a)
					if shadow.Parent then
						local d = 2 + R * 1.4 * a
						shadow.Size = Vector3.new(0.12, d, d)
						shadow.Transparency = 0.75 - 0.3 * a
					end
				end)
			end },
			-- 4) meteora pezzata: a testa in giu', scia bianca e nera
			{ 2.45, function()
				if not (S.alive(rec) and cow.Parent) then
					return
				end
				S.grow(cow, 1.7, 1, 0.2)
				local top = land + UP * 40
				local puff = 0
				local white = true
				S.anim(0.4, function(a)
					if not cow.Parent then
						return
					end
					local p = top:Lerp(land + UP * h, a * a)
					S.place(cow, CFrame.new(p) * CFrame.Angles(-math.pi / 2, a * 6, 0))
					if a >= puff then
						puff = a + 0.12
						white = not white
						S.fx("poof", { pos = p + UP * h, r = 2.5, c = white and MILK or SPOT })
					end
				end, function()
					if not S.alive(rec) then
						return
					end
					-- 5) schianto
					if cow.Parent then
						S.place(cow, CFrame.new(land) * CFrame.Angles(0, math.random() * 6, math.rad(80)))
					end
					S.fx("boom", { pos = land + UP, r = R * 0.65, c = MILK })
					S.fx("crater", { pos = land, r = R * 0.45 })
					S.shake(land, 3)
					S.say(land + UP * 4, "MUUUBOOM!", Color3.new(1, 1, 1), 1)
					S.hit(u, land, R * 0.65, 14 * k, { knock = 60, fx = item.fx, bag = rec })
					-- onda di latte: chi la tocca scivola via
					local wave = S.part({ size = Vector3.new(0.25, 2, 2), cf = CFrame.new(land + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2), shape = "Cylinder", color = c, transp = 0.05, life = 1.6 })
					local slipped = {}
					local said = false
					S.anim(0.7, function(a)
						local r = 1 + R * S.ease.out(a)
						if wave.Parent then
							wave.Size = Vector3.new(0.25, r * 2, r * 2)
						end
						for _, e in ipairs(G.targets(u.team, land, r)) do
							if not slipped[e.u] then
								slipped[e.u] = true
								S.hit(u, G.pos(e.u), 0.5, 4 * k, { knock = 0, slow = 2, bag = rec })
								G.knock(e.u, G.flatDir(land, G.pos(e.u)) * 40 + UP * 12)
								if not said then
									said = true
									S.say(G.pos(e.u) + UP * 2, "SPLASH!", c, 0.8)
								end
							end
						end
					end, function()
						if wave.Parent then
							S.fade(wave, 0.7)
						end
					end)
				end)
			end },
			-- 6) il campanaccio gigante (ombra 0,6 s), poi DLONG! che stordisce
			{ 3.4, function()
				if not S.alive(rec) then
					return
				end
				local bellAt = land
				local br = 8 * math.clamp(item.size or 1, 0.8, 1.6)
				S.warn(bellAt, br, 0.65, BRASS)
				local bell = S.prop("bell", "cowbell", { BRASS, Color3.fromRGB(120, 80, 40), Color3.fromRGB(60, 40, 30) }, 6)
				rec.bell = bell
				S.place(bell, CFrame.new(bellAt + UP * 30))
				S.anim(0.65, function(a)
					if bell.Parent then
						S.place(bell, CFrame.new(bellAt + UP * (30 * (1 - a * a))))
					end
				end, function()
					if not S.alive(rec) then
						return
					end
					S.fx("thud", { pos = bellAt, r = br * 0.6 })
					S.say(bellAt + UP * 7, "DLOOONG!", BRASS, 1.2)
					S.fx("pulse", { pos = bellAt + UP * 2, r = br, c = BRASS })
					S.shake(bellAt, 1.5)
					S.hit(u, bellAt, br, 4 * k, { knock = 15, stun = 1.2, bag = rec })
					S.seq({
						{ 0.3, function()
							S.fx("pulse", { pos = bellAt + UP * 2, r = br * 1.3, c = BRASS })
						end },
					})
					-- il campanaccio dondola dopo il colpo
					S.anim(0.9, function(a)
						if bell.Parent then
							S.place(bell, CFrame.new(bellAt) * CFrame.Angles(0, 0, math.sin(a * 18) * 0.25 * (1 - a)))
						end
					end)
				end)
			end },
			-- 7) finale: la mucca si rialza intontita e saluta
			{ 4.8, function()
				if not S.alive(rec) then
					return
				end
				if cow.Parent then
					S.place(cow, S.face(land, -dir))
					S.say(cow, "MUUU... CHE BOTTA.", Color3.fromRGB(255, 240, 200), 1)
				end
			end },
			{ 5.6, function()
				if cow.Parent then
					S.fade(cow, 0.5)
				end
				if rec.bell and rec.bell.Parent then
					S.fade(rec.bell, 0.5)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6.3
			rec.expires = G.now() + 6.3
			run(rec, spot or S.front(u, 6), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			if rec.bell and rec.bell.Parent then
				S.fade(rec.bell, 0.3)
			end
		end,
	}
end
