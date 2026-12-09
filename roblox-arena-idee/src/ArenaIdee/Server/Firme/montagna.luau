-- MONTAGNA (stella D, sradicare): sotto il nemico la terra trema (cerchio d'avviso) e di colpo spunta
-- una montagna che lo spara in cima: resta aggrappato a una bandierina che trema, "AIUTOOO!". Poi sulla cima
-- nevica, ai piedi del pendio spunta un PUPAZZO DI NEVE (cerchio d'avviso) e sotto il nemico compare uno
-- SLITTINO rosso: "WHEEE!", giu' a tutta per il pendio dritto contro il pupazzo, che scoppia in una nuvola
-- di neve, "PUF!", travolgendo chi c'e' vicino. Infine la montagna rientra nel terreno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 248, 255)
	local SLED = Color3.fromRGB(220, 50, 45)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			rec.life = 7
			rec.expires = G.now() + 7
			dir = dir or S.dir(u)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(130, 120, 110))
			local H = 12 * math.clamp((item.size or 1) / 0.6, 0.8, 1.4)
			local at, target, mount, summit, flag, B, sled, men = nil, nil, nil, nil, nil, nil, nil, {}

			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u and u.alive) then
						return
					end
					target = S.enemy(u, 55)
					at = target and S.ground(G.pos(target)) or S.ground(G.pos(u) + dir * 14)
					S.warn(at, 5, 0.9, c)
					S.fx("quake", { pos = at, r = 8 })
					S.say(at + UP * 2, "BRRRRR...", c, 0.9)
				end },
				-- la montagna spunta e lo spara in cima
				{ 1.15, function()
					if not (S.alive(rec) and u.alive and at) then
						return
					end
					mount = S.model(item, { height = H })
					summit = S.part({ size = Vector3.new(1, 1, 1), transp = 1, cf = CFrame.new(at + UP * H), life = 6 })
					flag = S.prop("sign_held", "flag", { Color3.fromRGB(230, 40, 40), Color3.new(1, 1, 1) }, 3)
					S.remove(mount, 6)
					S.remove(flag, 6)
					S.anim(0.4, function(a)
						if mount.Parent then
							S.place(mount, S.face(at - UP * (H * (1 - S.ease.out(a))), dir))
							S.place(flag, S.face(at + UP * (H * S.ease.out(a) - 0.5), dir))
						end
					end)
					S.fx("uproot", { pos = at, r = 6 })
					S.shake(at, 2)
					local n, list = S.hit(u, at, 5, 10 * k, { fx = item.fx, knock = 0, bag = rec })
					if target and target.alive and (G.pos(target) - at).Magnitude < 8 then
						S.ride(target, summit, 2.2)
						S.status(target, "stun", 2.2, 1, u)
						S.say(target.model, "AIUTOOO!", Color3.new(1, 1, 1), 1.6)
					else
						target = nil
					end
					-- la bandierina trema
					S.anim(2.4, function(a)
						if flag.Parent then
							S.place(flag, S.face(at + UP * (H - 0.5), dir) * CFrame.Angles(0, 0, math.sin(a * 60) * 0.12))
						end
					end)
				end },
				-- nevicata, pupazzo di neve ai piedi del pendio e slittino sotto il nemico
				{ 2.9, function()
					if not (mount and mount.Parent and S.alive(rec)) then
						return
					end
					local d = G.flatDir(at, G.pos(u))
					if d.Magnitude < 0.1 then
						d = -dir
					end
					B = S.ground(at + d * 9)
					S.show("props", at + UP * (H + 3), { mode = "ball", c = SNOW, n = 10, r = 5, size = 0.3 })
					S.say(mount, "NEVICA...", SNOW, 0.6)
					men[1] = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = SNOW, cf = CFrame.new(B + UP * 1.4), life = 2 })
					men[2] = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = SNOW, cf = CFrame.new(B + UP * 3.6), life = 2 })
					men[3] = S.part({ size = Vector3.new(0.3, 0.3, 0.9), color = Color3.fromRGB(255, 140, 40), cf = S.face(B + UP * 3.7 - d * 1.1, -d), life = 2 })
					S.warn(B, 5, 1.0, SNOW)
					sled = S.part({ size = Vector3.new(1.8, 0.4, 3.2), color = SLED, cf = S.face(at + UP * (H - 0.2), d), life = 2.2 })
				end },
				-- giu' con lo slittino contro il pupazzo
				{ 3.4, function()
					if not (sled and sled.Parent and S.alive(rec) and u.alive) then
						return
					end
					local top = at + UP * (H - 0.2)
					if target and target.alive then
						S.unride(target)
						S.ride(target, sled, 0.6)
						S.say(target.model, "WHEEE!", SNOW, 0.6)
					end
					local d = G.flatDir(at, B)
					S.anim(0.5, function(a)
						if sled.Parent then
							sled.CFrame = S.face(top:Lerp(B + UP * 0.6, a * a), d) * CFrame.Angles(-0.6 * (1 - a), 0, 0)
						end
					end)
				end },
				{ 3.95, function()
					if not (B and S.alive(rec) and u.alive) then
						return
					end
					for i = 1, 3 do
						S.remove(men[i])
					end
					S.show("label", B + UP * 6, { tx = "PUF!", c = SNOW, size = 1.3 })
					S.show("smoke", B + UP * 2, { c = SNOW, n = 12, r = 5 })
					S.fx("cloud", { pos = B + UP, r = 5, c = SNOW, time = 1 })
					local skip = {}
					if target and target.alive then
						skip[target] = true
						S.unride(target)
						S.hitOne(u, target, 8 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
					end
					S.hit(u, B, 5, 6 * k, { fx = item.fx, knock = 25, slow = 1.5, skip = skip, bag = rec })
					if sled then
						S.fade(sled, 0.4)
					end
				end },
				-- rientra nel terreno
				{ 4.5, function()
					if mount and mount.Parent then
						S.fx("quake", { pos = at, r = 8 })
						S.anim(0.8, function(a)
							if mount.Parent then
								S.place(mount, S.face(at - UP * (H * a), dir))
							end
						end, function()
							S.remove(mount)
						end)
					end
					if flag and flag.Parent then
						S.fade(flag, 0.5)
					end
				end },
			})
		end,
	}
end
