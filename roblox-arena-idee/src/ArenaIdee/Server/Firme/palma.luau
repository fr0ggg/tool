-- PALMA (stella E, costruzione): pianti una palma che cresce in un attimo. In cima c'e' una scimmietta che
-- allunga il braccio verso il nemico piu' vicino ("QUELLO LA'!") e gli tira due noci di cocco, ognuna col
-- suo cerchio d'avviso. Poi scuote il tronco, "SCUOTI! SCUOTI!", si stacca una grande foglia e lei ci si
-- aggrappa: "FOGLIA-DELTAPLANO!". Plana a onde verso il nemico, con l'ombra che la segue per terra (il
-- cerchio avvisa), e all'ultimo si abbassa e lo travolge: "SWOOSH! TUMP!".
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
		-- la scimmietta scuote il tronco, stacca una grande foglia e ci plana sopra come un deltaplano
		S.seq({ { 2.4, function()
			if not (S.alive(rec) and u.alive and monkey.Parent and palm.Parent) then
				return
			end
			S.remove(arm)
			local LEAF = item.colors and item.colors[1] or Color3.fromRGB(70, 160, 70)
			S.say(monkey, "SCUOTI! SCUOTI!", FUR, 0.6)
			S.anim(0.6, function(a)
				if palm.Parent then
					S.place(palm, S.face(base, dir) * CFrame.Angles(math.sin(a * 30) * 0.05 * (1 - a), 0, math.cos(a * 26) * 0.05 * (1 - a)))
				end
			end)
			S.show("glyphs", top, { tx = "~", c = LEAF, n = 6, mode = "burst", r = 3 })
			S.show("label", top + UP * 3, { tx = "FRUSC FRUSC!", c = LEAF, size = 0.7 })
			local frond = S.part({ size = Vector3.new(4.2, 0.15, 1.4), color = LEAF, mat = "Grass", transp = 1, life = 2.4 })
			local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.06, 2.2, 2.2), color = Color3.fromRGB(30, 30, 30), transp = 1, life = 2.4, shadow = false })
			S.seq({ { 0.7, function()
				if not (S.alive(rec) and u.alive and monkey.Parent) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or (base + dir * 14))
				local f = G.flatDir(base, P)
				if f.Magnitude < 0.1 then
					f = dir
				end
				local side = Vector3.new(-f.Z, 0, f.X)
				S.say(monkey, "FOGLIA-DELTAPLANO!", LEAF, 0.7)
				S.warn(P, 3, 1, LEAF)
				frond.Transparency = 0
				shadow.Transparency = 0.5
				local from = S.cf(monkey).Position
				local to = P + UP * 1.6
				local past = S.ground(P + f * 5) + UP * 0.8
				S.anim(1, function(a)
					if not monkey.Parent then
						return
					end
					-- planata a onde, sempre piu' bassa
					local p = from:Lerp(to, a) + UP * (math.sin(a * math.pi * 2) * 1.2 * (1 - a)) + side * math.sin(a * math.pi * 3) * 1.5 * (1 - a)
					local bank = math.sin(a * math.pi * 3) * 0.3 * (1 - a)
					S.place(monkey, CFrame.lookAt(p, p + f) * CFrame.Angles(0, 0, bank))
					frond.CFrame = CFrame.lookAt(p + UP * 1.6, p + UP * 1.6 + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, bank)
					shadow.CFrame = CFrame.new(S.ground(p) + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "SWOOSH! TUMP!", c = LEAF, size = 1.2 })
					S.fx("poof", { c = LEAF, pos = P + UP, r = 2.5 })
					S.shake(P, 0.4)
					S.hit(u, P, 3, 9 * k, { knock = 22, up = 10, stun = 0.4, fx = item.fx, bag = rec })
					S.fade(shadow, 0.2)
					if monkey.Parent then
						S.say(monkey, "UIII!", FUR, 0.5)
						S.fly(monkey, S.cf(monkey).Position, past, 0.4, 1.5, function()
							S.fade(monkey, 0.5)
						end)
						S.fly(frond, frond.Position, past + UP * 0.2, 0.5, 2, function()
							S.fade(frond, 0.5)
						end, 1)
					end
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
