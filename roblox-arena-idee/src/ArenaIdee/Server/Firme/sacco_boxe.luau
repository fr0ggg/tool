-- SACCO DA BOXE (stella G, costruzione): davanti a te cade un cavalletto con il sacco appeso alla catena.
-- Per due secondi e mezzo il sacco INCASSA: ogni proiettile nemico che gli passa vicino ci sprofonda dentro,
-- il sacco dondola e conta i colpi ("+1"). Poi "TOCCA A ME!": la catena scricchiola, a terra si accende la
-- corsia verso il nemico, "CRAC!" la catena si spezza e il sacco parte come un ariete, tanto piu' forte
-- quanti piu' colpi ha incassato. In fondo: "SBAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 30, 35)
	local DARK = Color3.fromRGB(35, 35, 40)
	local METAL = Color3.fromRGB(160, 165, 175)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or RED
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local base = S.ground((typeof(spot) == "Vector3" and spot) or S.front(u, 7))
			local d = (typeof(dir) == "Vector3" and dir.Magnitude > 0.1) and G.flatDir(Vector3.new(), dir) or S.dir(u)
			local side = Vector3.new(-d.Z, 0, d.X)
			local H = 8 * sz
			local postA = S.part({ size = Vector3.new(0.5, H, 0.5), cf = CFrame.new(base + side * 2.5 + UP * H / 2), color = METAL, mat = "Metal", life = 5.4 })
			local postB = S.part({ size = Vector3.new(0.5, H, 0.5), cf = CFrame.new(base - side * 2.5 + UP * H / 2), color = METAL, mat = "Metal", life = 5.4 })
			local beam = S.part({ size = Vector3.new(0.5, 0.5, 5.5), cf = S.face(base + UP * H, side), color = METAL, mat = "Metal", life = 5.4 })
			local chain = S.part({ size = Vector3.new(0.2, 1.6, 0.2), color = DARK, mat = "Metal", life = 5.4 })
			local bag = S.part({ shape = "Cylinder", size = Vector3.new(4.5 * sz, 2.2 * sz, 2.2 * sz), color = c, mat = "Fabric", life = 5.4 })
			S.fx("thud", { pos = base, r = 3 })
			local pivot = base + UP * H
			local swing, vel, hits, mode = 0, 0, 0, "hang"
			S.say(bag, "INCASSO TUTTO!", c, 0.9)
			S.loop(function(dt, t)
				if not (S.alive(rec) and bag.Parent) or mode ~= "hang" then
					return false
				end
				vel = vel - swing * 30 * dt - vel * 2 * dt
				swing = swing + vel * dt
				local cf = S.face(pivot, d) * CFrame.Angles(swing, 0, 0)
				chain.CFrame = cf * CFrame.new(0, -0.8, 0)
				bag.CFrame = cf * CFrame.new(0, -1.6 - 2.25 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
				local list = S.projectiles(u, bag.Position, 6)
				for i = 1, #list do
					S.absorb(list[i])
					hits = hits + 1
					vel = vel - 3
					S.show("label", bag.Position + UP * 3, { tx = "+" .. hits, c = c, size = 0.7 })
					S.fx("shieldhit", { model = bag, pos = bag.Position })
				end
				return true
			end, 3)
			local L = 20
			G.after(1.7, function()
				if not (S.alive(rec) and bag.Parent) then
					return
				end
				local e = S.enemy(u, 45)
				if e then
					d = G.flatDir(base, G.pos(e))
					L = math.clamp((G.pos(e) - base).Magnitude + 5, 10, 26)
				end
				S.say(bag, "TOCCA A ME!", c, 0.7)
				S.show("shake", pivot, { r = 8, size = 0.4 })
				for i = 1, 4 do
					S.warn(S.ground(base + d * (L * i / 4)), 3.5, 0.75, c)
				end
				local strip = S.part({ size = Vector3.new(3.5, 0.15, L), cf = S.face(base + d * (L / 2) + UP * 0.1, d), color = c, neon = true, transp = 0.55, life = 0.8 })
				S.fade(strip, 0.75)
			end, "sacco avviso")
			G.after(2.5, function()
				mode = "fly"
				S.remove(chain)
				if not (S.alive(rec) and bag.Parent and u.alive) then
					return
				end
				S.show("label", pivot, { tx = "CRAC!", c = METAL, size = 0.9 })
				local from = base + UP * 3
				local to = base + d * L + UP * 3
				local seen, prev = {}, from
				local dmg = (9 + math.min(10, hits * 2)) * k
				S.anim(0.4, function(a)
					if not bag.Parent then
						return
					end
					local p = from:Lerp(to, a)
					bag.CFrame = S.face(p, d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 8, 0, 0)
					S.sweep(u, prev, p, 2.5 * sz, dmg, { knock = 60, up = 12, fx = item.fx, bag = rec }, seen)
					prev = p
				end, function()
					S.fx("blast", { pos = to, r = 4, c = c })
					S.show("label", to + UP * 3, { tx = "SBAM!", c = c, size = 1.3 })
					S.fade(bag, 0.5)
				end)
				S.fade(postA, 0.8)
				S.fade(postB, 0.8)
				S.fade(beam, 0.8)
			end, "sacco ariete")
		end,
	}
end
