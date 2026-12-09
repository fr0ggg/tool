-- MONTAGNA (stella D, sradicare): sotto il nemico la terra trema (cerchio d'avviso) e di colpo spunta
-- una montagna che lo spara in cima: resta aggrappato a una bandierina che trema, "AIUTOOO!". Poi la
-- montagna fa "AAAH..." (cerchio attorno alla base) e "...ETCIUUUM!": starnutisce una nuvola di polvere
-- e lui scivola giu' dal pendio, travolgendo chi c'e' sotto. Infine la montagna rientra nel terreno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(200, 190, 170)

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
			local at, target, mount, summit, flag = nil, nil, nil, nil, nil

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
				-- AAAH... (avviso attorno alla base)
				{ 2.9, function()
					if mount and mount.Parent then
						S.say(mount, "AAAH...", DUST, 0.7)
						S.warn(at, 9, 0.7, DUST)
						S.shake(at, 1)
					end
				end },
				-- ETCIUUUM!: nuvola di polvere e giu' dal pendio
				{ 3.6, function()
					if not (mount and mount.Parent and S.alive(rec) and u.alive) then
						return
					end
					S.say(mount, "...ETCIUUUM!", DUST, 1)
					S.fx("cloud", { pos = at + UP * H, r = 9, c = DUST, time = 1.8 })
					S.show("smoke", at + UP * H, { c = DUST, n = 12, dur = 1.6 })
					local skip = {}
					if target and target.alive then
						skip[target] = true
						S.unride(target)
						local d = G.flatDir(at, G.pos(u))
						G.knock(target, (d.Magnitude > 0.1 and d or -dir) * 55 + UP * 10)
						S.hitOne(u, target, 8 * k, { knock = 0, fx = item.fx, bag = rec })
						S.show("label", target, { tx = "WHEEEE!", c = DUST })
					end
					S.hit(u, at, 9, 6 * k, { fx = item.fx, knock = 45, skip = skip, bag = rec })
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
