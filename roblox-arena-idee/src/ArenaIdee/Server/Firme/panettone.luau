-- PANETTONE (stella E, bomba): il panettone si posa davanti a te e lievita a cupola ("LIEVITA..."), mentre
-- la fascia di carta dorata lampeggia sempre piu' in fretta. A terra si accendono il cerchio grande e sei
-- cerchietti colorati a raggiera. Poi "BOOM!": la cupola scoppia, l'uvetta schizza in aria e sei canditi
-- colorati volano sui cerchietti; restano a terra appiccicosi e chi ci passa sopra rallenta ("CHE COLLA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(235, 190, 60)
	local CANDY = {
		Color3.fromRGB(240, 70, 60), Color3.fromRGB(90, 200, 90), Color3.fromRGB(255, 160, 40),
		Color3.fromRGB(250, 220, 70), Color3.fromRGB(230, 90, 160), Color3.fromRGB(110, 200, 220),
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			dir = dir or S.dir(u)
			local e0 = S.enemy(u, 30)
			if e0 then
				dir = G.flatDir(G.pos(u), G.pos(e0))
			end
			local at = S.ground(G.pos(u) + dir * 8)
			local cake = S.model(item, { height = 2.6 * sz })
			S.place(cake, S.face(at + UP * 1.3 * sz, dir))
			S.remove(cake, 6)
			local band = S.part({ shape = "Cylinder", size = Vector3.new(1.3 * sz, 3.6 * sz, 3.6 * sz), color = PAPER, mat = "Foil",
				cf = CFrame.new(at + UP * 0.65 * sz) * CFrame.Angles(0, 0, math.pi / 2), life = 6 })
			S.say(cake, "LIEVITA...", PAPER, 1.4)
			S.grow(cake, 1, 1.5, 1.5)
			local blink = { on = true }
			S.loop(function(dt, t)
				if not (S.alive(rec) and band.Parent and blink.on) or t > 2 then
					return false
				end
				local f = 4 + t * 10
				band.Color = (math.sin(t * f) > 0) and PAPER or Color3.fromRGB(255, 250, 220)
				return true
			end, 2.5)
			-- i cerchietti dove cadranno i canditi
			local R = 6 * sz
			local spots = {}
			for i = 1, 6 do
				local a = math.atan2(dir.Z, dir.X) + (i - 1) * math.pi * 2 / 6
				spots[i] = S.ground(at + Vector3.new(math.cos(a), 0, math.sin(a)) * 7 * sz)
			end
			S.seq({
				{ 0.6, function()
					S.warn(at, R, 1.2, PAPER)
					for i = 1, 6 do
						S.warn(spots[i], 2.4, 1.2, CANDY[i])
					end
				end },
				{ 1.8, function()
					blink.on = false
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.remove(cake)
					S.remove(band)
					S.show("label", at + UP * 6, { tx = "BOOM!", c = PAPER, size = 1.4 })
					S.show("props", at + UP * 2, { mode = "ball", c = Color3.fromRGB(90, 50, 40), n = 14, size = 0.35 })
					S.fx("blast", { c = PAPER, pos = at + UP, r = R })
					S.hit(u, at, R, 8 * k, { knock = 50, up = 15, fx = item.fx, bag = rec })
					local bits = {}
					for i = 1, 6 do
						local bit = S.part({ size = Vector3.new(0.9, 0.9, 0.9), color = CANDY[i], mat = "Glass", life = 4.2 })
						bits[i] = bit
						S.fly(bit, at + UP * 2, spots[i] + UP * 0.45, 0.35, 5, function()
							if u.alive and S.alive(rec) then
								S.hit(u, spots[i], 2.4, 4 * k, { knock = 15, fx = item.fx, bag = rec })
							end
						end, 2)
					end
					-- canditi appiccicosi a terra
					local stuck = {}
					S.loop(function(dt, t)
						if not (S.alive(rec) and u.alive) or t > 3.6 then
							for i = 1, 6 do
								if bits[i].Parent then
									S.fade(bits[i], 0.4)
								end
							end
							return false
						end
						if t < 0.4 then
							return true
						end
						for i = 1, 6 do
							local list = S.targets(u.team, spots[i], 2)
							for j = 1, #list do
								local e = list[j].u
								if (stuck[e] or 0) <= G.now() then
									stuck[e] = G.now() + 1.2
									S.status(e, "slow", 1.2, 0.5, u)
									S.say(e.model or spots[i], "CHE COLLA!", CANDY[i], 0.8)
								end
							end
						end
						return true
					end, 4)
				end },
			})
		end,
	}
end
