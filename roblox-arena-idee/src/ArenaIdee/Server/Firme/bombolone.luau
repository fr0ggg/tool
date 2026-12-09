-- BOMBOLONE (stella F, bomba): lanci il bombolone che atterra vicino al nemico ("PLOF!"). Dall'alto
-- scende una sac a poche gigante, infila il beccuccio e comincia a riempirlo: "SQUISH! SQUISH! SQUISH!".
-- A ogni spremuta il bombolone si gonfia e il cerchio giallo si allarga. Troppa crema: "SPLOFF!",
-- scoppia in una nuvola di zucchero a velo e schizzi di crema. Resta una pozza di crema dove chi ci
-- passa resta invischiato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(255, 220, 110)
	local SUGAR = Color3.fromRGB(255, 255, 250)
	local BAG = Color3.fromRGB(235, 235, 245)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cc = G.fxColor(item.fx, item.colors[2] or CREAM)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 8 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 30))
				local donut = S.model(item, { height = 1.6 * sz })
				S.remove(donut, 2.5)
				S.say(u.model, "HOP!", cc, 0.5)
				S.warn(P, R * 0.45, 0.6, cc)
				S.fly(donut, G.pos(u) + UP * 2, P + UP * 0.8 * sz, 0.5, 6, nil, 1)
				-- la sac a poche: corpo morbido + beccuccio
				local body = S.part({ shape = "Ball", size = Vector3.new(3, 4.5, 3) * sz, color = BAG, mat = "Fabric", life = 2.3 })
				local tip = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.6, 0.6) * sz, color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = 2.3 })
				local bagY, squash = 14, 0
				local function placeBag()
					if body.Parent then
						body.Size = Vector3.new(3 + squash, 4.5 - squash * 1.5, 3 + squash) * sz
						body.CFrame = CFrame.new(P + UP * (bagY + 3.5) * sz)
						tip.CFrame = CFrame.new(P + UP * (bagY + 0.8) * sz) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end
				placeBag()
				S.seq({
					{ 0.5, function()
						S.say(P + UP * 2, "PLOF!", SUGAR, 0.5)
						S.anim(0.3, function(a)
							bagY = 14 - 12.5 * S.ease.out(a)
							placeBag()
						end)
					end },
				})
				-- tre spremute: si gonfia e il cerchio cresce
				for i = 1, 3 do
					G.after(0.5 + i * 0.35, function()
						if not (S.alive(rec) and donut.Parent) then
							return
						end
						S.warn(P, R * (0.45 + i * 0.18), 0.4, cc)
						S.show("label", P + UP * (3 + i), { tx = "SQUISH!", c = cc, size = 0.7 + i * 0.15 })
						S.anim(0.3, function(a)
							squash = 0.8 * math.sin(a * math.pi)
							placeBag()
						end)
						S.grow(donut, 1 + (i - 1) * 0.25, 1 + i * 0.25, 0.25)
					end, "bombolone spremuta")
				end
				-- SPLOFF!
				G.after(2, function()
					S.remove(donut)
					S.fade(body, 0.3)
					S.fade(tip, 0.3)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "SPLOFF!", c = cc, size = 1.6 })
					S.show("smoke", P, { c = SUGAR, n = 10, r = R * 0.7 })
					S.show("props", P + UP * 2, { mode = "ball", c = cc, c2 = SUGAR, n = 12, size = 0.6 })
					S.boom(u, P, R, 12 * k, { knock = 40, up = 15, slow = 2.5, fx = item.fx, bag = rec, c = cc })
					-- la pozza di crema
					local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, R * 1.3, R * 1.3), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = cc, mat = "SmoothPlastic", transp = 0.15, life = 3.6 })
					local seen = {}
					S.loop(function(dt, t)
						if not (pool.Parent and S.alive(rec)) or t > 3.2 then
							S.fade(pool, 0.4)
							return false
						end
						if t < 0.5 then
							return true
						end
						local list = S.targets(u.team, P, R * 0.65)
						for j = 1, #list do
							local o = list[j].u
							if (seen[o] or 0) < G.now() then
								seen[o] = G.now() + 1.2
								S.hitOne(u, o, 1.5 * k, { knock = 0, fx = item.fx, bag = rec })
								S.status(o, "glue", 0.8, 1, u)
								S.show("label", o, { tx = "APPICCICA!", c = cc, size = 0.8 })
							end
						end
						return true
					end, 3.5)
				end, "bombolone scoppia")
			end, "bombolone")
		end,
	}
end
