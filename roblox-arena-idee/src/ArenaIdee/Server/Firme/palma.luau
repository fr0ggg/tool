-- PALMA (stella E, costruzione): pianti una palma che cresce in un attimo. In cima c'e' una scimmietta che
-- allunga il braccio verso il nemico piu' vicino ("QUELLO LA'!") e gli tira due noci di cocco, ognuna col
-- suo cerchio d'avviso. Poi salta giu', prende due mezze noci e le batte come ZOCCOLI: "CLOP! CLOP! CLOP!".
-- Per terra spuntano le impronte di zoccolo fino al nemico (l'avviso) e una mandria che non si vede arriva
-- al galoppo in una nuvola di polvere e lo travolge: "CATAPUM CATAPUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(130, 85, 45)
	local NUT = Color3.fromRGB(110, 70, 35)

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
		-- la scimmietta scende e batte due mezze noci di cocco come zoccoli: arriva la mandria
		S.seq({ { 2.4, function()
			if not (S.alive(rec) and u.alive and monkey.Parent) then
				return
			end
			S.remove(arm)
			local e = S.enemy(u, 45)
			local tgt = S.ground(e and G.pos(e) or (base + dir * 14))
			local f = G.flatDir(base, tgt)
			if f.Magnitude < 0.1 then
				f = dir
			end
			local side = Vector3.new(-f.Z, 0, f.X)
			local stand = S.ground(base + side * 2.5)
			S.fly(monkey, S.cf(monkey).Position, stand + UP * 0.8, 0.4, 3, function()
				if monkey.Parent then
					S.place(monkey, S.face(stand + UP * 0.8, f))
				end
			end)
			S.say(monkey, "SENTITE?", FUR, 0.6)
			local halves = {}
			for i = 1, 2 do
				halves[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 1, 1), color = NUT, mat = "Wood", life = 3.4 })
			end
			local st = { clap = 0 }
			S.loop(function(dt, t)
				if not (halves[1].Parent and monkey.Parent) then
					return false
				end
				local m = S.cf(monkey).Position + UP * 1.2 + f * 0.6
				local gap = 0.35 + 0.6 * math.abs(math.sin(t * 9)) * st.clap
				halves[1].CFrame = CFrame.lookAt(m + side * gap, m) * CFrame.Angles(0, math.pi / 2, 0)
				halves[2].CFrame = CFrame.lookAt(m - side * gap, m) * CFrame.Angles(0, math.pi / 2, 0)
				return true
			end, 3.4)
			-- le impronte di zoccolo compaiono una dopo l'altra fino al nemico (sono l'avviso)
			local A = S.ground(base + f * 2)
			local B = S.ground(tgt + f * 5)
			local len = (B - A).Magnitude
			local n = math.clamp(math.floor(len / 2.6), 4, 10)
			S.seq({ { 0.45, function()
				st.clap = 1
				S.say(monkey, "CLOP! CLOP! CLOP!", NUT, 1)
			end } })
			for i = 1, n do
				G.after(0.45 + i * 0.07, function()
					if not S.alive(rec) then
						return
					end
					local p = A:Lerp(B, i / n) + side * ((i % 2 == 0) and 0.8 or -0.8)
					S.part({ shape = "Cylinder", size = Vector3.new(0.08, 1.1, 1.1), color = Color3.fromRGB(70, 50, 30), life = 1.6,
						cf = CFrame.new(p + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2), shadow = false })
				end, "palma impronta")
			end
			S.seq({ { 0.6, function()
				S.warn(tgt, 3.2, 0.9, NUT)
			end } })
			S.seq({ { 1.4, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", A + UP * 4, { tx = "CATAPUM CATAPUM!", c = NUT, size = 1 })
				local seen = {}
				local last = A
				S.anim(0.55, function(a)
					local now = A:Lerp(B, a)
					S.sweep(u, last + UP, now + UP, 2.6, 9 * k, { knock = 22, up = 10, stun = 0.4, fx = item.fx, bag = rec }, seen)
					if math.floor(a * 10) ~= math.floor((a - 0.06) * 10) then
						S.fx("poof", { c = Color3.fromRGB(210, 180, 130), pos = now + UP, r = 2.5 })
					end
					last = now
				end, function()
					st.clap = 0
					S.shake(B, 0.5)
					S.say(monkey, "UIII!", FUR, 0.6)
					for i = 1, 2 do
						S.fade(halves[i], 0.4)
					end
					S.fade(monkey, 0.8)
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
