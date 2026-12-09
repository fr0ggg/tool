-- PALMA (stella E, costruzione): pianti una palma che cresce in un attimo. In cima c'e' una scimmietta che
-- allunga il braccio verso il nemico piu' vicino ("QUELLO LA'!") e gli tira due noci di cocco, ognuna col
-- suo cerchio d'avviso. Poi la palma si secca (diventa marrone, "CRRR...") e crolla come un albero tagliato
-- proprio verso di lui: la striscia dove cadra' si vede prima. La scimmietta salta giu' all'ultimo: "UIII!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(130, 85, 45)
	local NUT = Color3.fromRGB(110, 70, 35)
	local DRY = Color3.fromRGB(150, 110, 60)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 1.5)
		local H = 9 * sz
		local base = S.ground(spot or (G.pos(u) + dir * 6))
		local palm = S.model(item, { height = H })
		S.remove(palm, 6)
		S.place(palm, S.face(base, dir))
		S.grow(palm, 0.2, 1, 0.5)
		S.fx("build", { pos = base, r = 3, c = item.colors and item.colors[1] or FUR })
		local top = base + UP * (H - 0.5)
		local monkey = S.prop("biped", "monkey", { FUR, Color3.fromRGB(230, 190, 150) }, 1.6)
		S.remove(monkey, 6)
		S.place(monkey, S.face(top, -dir))
		local arm = S.part({ size = Vector3.new(0.3, 0.3, 1.6), color = FUR, life = 4 })
		local function point(at)
			if arm.Parent and monkey.Parent then
				local from = S.cf(monkey).Position + UP * 1
				arm.CFrame = CFrame.lookAt(from, at) * CFrame.new(0, 0, -0.8)
			end
		end
		point(top + dir * 5)
		-- due noci di cocco
		for n = 1, 2 do
			S.seq({ { 0.7 + (n - 1) * 1.0, function()
				if not (S.alive(rec) and u.alive and monkey.Parent) then
					return
				end
				local e = S.enemy(u, 45)
				local land = S.ground(e and G.pos(e) or (base + dir * 12))
				point(land)
				S.place(monkey, S.face(top, G.flatDir(top, land)))
				S.pose(monkey, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.2)
				S.say(monkey, n == 1 and "QUELLO LA'!" or "UN ALTRO!", FUR, 0.6)
				S.warn(land, 2.8, 0.65, NUT)
				local nut = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = NUT, mat = "Wood", life = 1 })
				S.fly(nut, top + UP, land + UP, 0.65, 4, function()
					S.remove(nut)
					if S.alive(rec) then
						S.hit(u, land, 2.8, 5 * k, { knock = 15, stun = 0.3, fx = item.fx, bag = rec })
						S.show("label", land + UP * 4, { tx = "TOC!", c = NUT })
					end
				end, 2)
			end } })
		end
		-- si secca e crolla verso il nemico
		S.seq({ { 2.6, function()
			if not (S.alive(rec) and palm.Parent) then
				return
			end
			S.say(palm, "CRRR...", DRY, 0.9)
			local parts = {}
			for _, d in ipairs(palm:GetDescendants()) do
				if d:IsA("BasePart") then
					parts[#parts + 1] = { d, d.Color }
				end
			end
			S.anim(0.6, function(a)
				for i = 1, #parts do
					if parts[i][1].Parent then
						parts[i][1].Color = parts[i][2]:Lerp(DRY, a)
					end
				end
			end)
			local e = S.enemy(u, 45)
			local fall = e and G.flatDir(base, G.pos(e)) or dir
			for i = 1, 3 do
				S.warn(S.ground(base + fall * (H * i / 3)), 2.5, 0.9, DRY)
			end
			S.seq({ { 0.5, function()
				if monkey.Parent then
					S.remove(arm)
					S.say(monkey, "UIII!", FUR, 0.6)
					S.fly(monkey, S.cf(monkey).Position, S.ground(base - fall * 3), 0.5, 4, function()
						S.fade(monkey, 0.4)
					end)
				end
				S.anim(0.4, function(a)
					if palm.Parent then
						S.place(palm, S.face(base, fall) * CFrame.Angles(-math.pi / 2 * a * a, 0, 0))
					end
				end, function()
					if not S.alive(rec) then
						return
					end
					local tip = S.ground(base + fall * H)
					S.fx("thud", { pos = tip, r = 4 })
					S.shake(tip, 1)
					S.line(u, base, tip, 2.5, 9 * k, { knock = 30, stun = 0.5, fx = item.fx, bag = rec })
					S.show("label", tip + UP * 4, { tx = "CROLLO!", c = DRY })
					S.fade(palm, 0.8)
				end)
			end } })
		end } })
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			local u = S.owner(rec)
			run(rec, typeof(spot) == "Vector3" and spot or nil, dir or S.dir(u))
		end,
	}
end
