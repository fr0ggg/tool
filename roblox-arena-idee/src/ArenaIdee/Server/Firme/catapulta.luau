-- CATAPULTA (stella B): la catapulta si monta da sola asse per asse ("TOC! TAC!"), girata verso il
-- nemico. Poi spara tre volte: il braccio torna indietro, nel cucchiaio cade un masso (o a volte una
-- mucca che protesta "MUUU?!"), il punto d'arrivo si segna per terra e il braccio scatta: il colpo vola in
-- parabola e all'impatto apre crepe nel terreno. Alla fine la catapulta si sfascia in assi che volano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local CRACK = Color3.fromRGB(90, 60, 40)

	local PIVOT = Vector3.new(0, 2.6, 0.6)
	local ARM = 6.5
	local REST = -0.18
	local FIRE = -1.85

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 1.8)
		local c1 = item.colors[1] or WOOD
		local c2 = item.colors[2] or Color3.fromRGB(110, 110, 120)
		local e = S.enemy(u, 70)
		if e then
			dir = G.flatDir(spot, G.pos(e))
		end
		local base = S.face(spot, dir)
		rec.parts = {}

		local function local2world(v)
			return base * CFrame.new(v * sz)
		end

		-- pezzi: { misura, posizione, forma, colore }
		local pieces = {
			{ Vector3.new(4, 0.8, 7), Vector3.new(0, 1.3, 0), nil, c1 },
			{ Vector3.new(0.7, 2.2, 2.2), Vector3.new(-2.3, 1.1, -2.4), "Cylinder", c2 },
			{ Vector3.new(0.7, 2.2, 2.2), Vector3.new(2.3, 1.1, -2.4), "Cylinder", c2 },
			{ Vector3.new(0.7, 2.2, 2.2), Vector3.new(-2.3, 1.1, 2.4), "Cylinder", c2 },
			{ Vector3.new(0.7, 2.2, 2.2), Vector3.new(2.3, 1.1, 2.4), "Cylinder", c2 },
			{ Vector3.new(0.6, 4, 0.6), Vector3.new(-1.5, 3.6, -0.6), nil, c1 },
			{ Vector3.new(0.6, 4, 0.6), Vector3.new(1.5, 3.6, -0.6), nil, c1 },
			{ Vector3.new(3.6, 0.6, 0.6), Vector3.new(0, 5.4, -0.6), nil, c1 },
		}
		for i = 1, #pieces do
			local pc = pieces[i]
			S.seq({
				{ (i - 1) * 0.14, function()
					if not S.alive(rec) then
						return
					end
					local target = local2world(pc[2])
					local p = S.part({ size = pc[1] * sz, color = pc[4], mat = "WoodPlanks", shape = pc[3], cf = target + UP * 6 })
					rec.parts[#rec.parts + 1] = p
					S.anim(0.2, function(a)
						if p.Parent then
							p.CFrame = target + UP * (6 * (1 - a * a))
						end
					end, function()
						S.fx("build", { c = c1, pos = target.Position, r = 1.5 })
						if i % 3 == 1 then
							S.say(target.Position + UP * 2, (i % 2 == 1) and "TOC!" or "TAC!", Color3.fromRGB(255, 230, 170), 0.5)
						end
					end)
				end },
			})
		end

		-- braccio e cucchiaio
		local arm = S.part({ size = Vector3.new(0.6, 0.6, ARM) * sz, color = c1, mat = "WoodPlanks", transp = 1 })
		local cup = S.part({ size = Vector3.new(1.8, 0.6, 1.8) * sz, color = c2, mat = "Metal", transp = 1 })
		rec.parts[#rec.parts + 1] = arm
		rec.parts[#rec.parts + 1] = cup
		local angle = REST
		local function armCf()
			return local2world(PIVOT) * CFrame.Angles(angle, 0, 0) * CFrame.new(0, 0, ARM * sz / 2)
		end
		local function cupCf()
			return armCf() * CFrame.new(0, 0.5 * sz, ARM * sz / 2)
		end
		local live = true
		S.loop(function()
			if not (live and arm.Parent and S.alive(rec)) then
				return false
			end
			arm.CFrame = armCf()
			cup.CFrame = cupCf()
			return true
		end, 11)
		S.seq({
			{ 1.15, function()
				arm.Transparency = 0
				cup.Transparency = 0
				S.say(cup, "PRONTA!", Color3.fromRGB(255, 230, 170), 0.8)
				S.shake(spot, 0.8)
			end },
		})

		-- un colpo: ricarica, avviso, scatto, volo, crepe
		local function shot(n)
			if not (S.alive(rec) and arm.Parent and u and u.alive) then
				return
			end
			local cow = math.random() < 0.3
			local t = S.enemy(u, 70)
			local land
			if t and (G.pos(t) - spot).Magnitude < 60 then
				land = S.ground(G.pos(t))
			else
				land = S.ground(spot + dir * (14 + n * 4))
			end
			local R = (cow and 6 or 5) * sz
			-- il braccio torna giu' e il proiettile cade nel cucchiaio
			S.anim(0.3, function(a)
				angle = FIRE + (REST - FIRE) * a
			end)
			local ammo
			if cow then
				ammo = S.prop("quad", "cow", { Color3.fromRGB(250, 250, 250), Color3.fromRGB(40, 40, 40) }, 2.2 * sz)
			else
				ammo = S.prop("boulder", "boulder", { item.colors[3] or Color3.fromRGB(120, 115, 110) }, 1.8 * sz)
			end
			rec.parts[#rec.parts + 1] = ammo
			local riding = true
			S.loop(function()
				if not (riding and ammo.Parent and cup.Parent) then
					return false
				end
				S.place(ammo, cupCf() * CFrame.new(0, 0.4 * sz, 0))
				return true
			end, 3)
			S.say(ammo, cow and "MUUU?!" or "CARICA!", Color3.fromRGB(255, 240, 200), 0.9)
			S.warn(land, R, 1.7, Color3.fromRGB(255, 120, 60))
			S.seq({
				-- lo scatto del braccio
				{ 0.6, function()
					if not (S.alive(rec) and arm.Parent and ammo.Parent) then
						riding = false
						return
					end
					S.anim(0.18, function(a)
						angle = REST + (FIRE - REST) * (a * a)
					end, function()
						riding = false
						if not (ammo.Parent and S.alive(rec)) then
							return
						end
						S.fx("thud", { pos = local2world(Vector3.new(0, 5.4, -0.6)).Position, r = 2 })
						local from = S.cf(ammo).Position
						if cow then
							S.say(ammo, "MUUUUU!", Color3.new(1, 1, 1), 1)
						end
						S.fly(ammo, from, land + UP * 1, 0.9, 16, function()
							if not S.alive(rec) then
								S.remove(ammo)
								return
							end
							-- impatto con le crepe
							S.fx("crater", { pos = land, r = R * 0.6 })
							S.shake(land, cow and 1.5 or 2)
							for j = 1, 5 do
								local a = (j / 5) * math.pi * 2 + math.random() * 0.5
								local d = Vector3.new(math.cos(a), 0, math.sin(a))
								S.fx("line", { c = CRACK, from = land + UP * 0.1, to = land + d * (R + 2) + UP * 0.1, w = 0.4 })
							end
							if cow then
								S.hit(u, land, R, 8 * k, { bag = rec, fx = item.fx, knock = 60, stun = 0.8 })
								S.show("label", land, { tx = "MUUU-BAM!", c = Color3.new(1, 1, 1) })
								S.fly(ammo, land + UP, land + dir * 5 + UP, 0.4, 3, function()
									S.fade(ammo, 0.4)
								end)
							else
								S.hit(u, land, R, 11 * k, { bag = rec, fx = item.fx, knock = 50 })
								S.show("label", land, { tx = "CRASH!", c = Color3.fromRGB(255, 200, 120) })
								S.show("props", land, { c = item.colors[3] or Color3.fromRGB(120, 115, 110), n = 6, mode = "cube" })
								S.fade(ammo, 0.5)
							end
						end, 1)
					end)
				end },
			})
		end

		S.seq({
			{ 1.6, function()
				shot(1)
			end },
			{ 3.9, function()
				shot(2)
			end },
			{ 6.2, function()
				shot(3)
			end },
			-- finale: si sfascia
			{ 8.6, function()
				live = false
				if not S.alive(rec) then
					return
				end
				S.say(spot + UP * 6, "CRAC... CRAC!", Color3.fromRGB(255, 230, 170), 0.9)
				for i = 1, #rec.parts do
					local p = rec.parts[i]
					if p.Parent and p:IsA("BasePart") then
						local from = p.Position
						local a = math.random() * math.pi * 2
						local to = S.ground(from + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 + math.random() * 5))
						S.fly(p, from, to, 0.6, 4, function()
							S.fade(p, 0.4)
						end, 1)
					end
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 10
			rec.expires = G.now() + 10
			run(rec, spot or S.front(u, 9), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.parts then
				for i = 1, #rec.parts do
					local p = rec.parts[i]
					if p and p.Parent then
						S.fade(p, 0.4)
					end
				end
			end
		end,
	}
end
