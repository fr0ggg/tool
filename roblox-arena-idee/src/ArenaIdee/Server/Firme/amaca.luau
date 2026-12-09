-- AMACA (stella F, trappola): sotto il nemico spuntano due pali con un'amaca tesa in mezzo, tutta
-- invitante. Se ci resta sopra l'amaca trema e si accende il cerchio... poi i lembi si chiudono e lo
-- impacchettano come un salame ("PRESO!"). L'amaca lo dondola piano piano "NINNA NANNA..." con le Z che
-- salgono, poi si ribalta di colpo e lo sbatte giu' a faccia in terra: "SBAM!". Scatta al massimo due volte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(225, 205, 160)
	local POLE = Color3.fromRGB(120, 85, 50)
	local GREEN = Color3.fromRGB(90, 160, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local c1 = item.colors[1] or CLOTH
			local c2 = item.colors[2] or GREEN
			local cfx = G.fxColor(item.fx, c2)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 45)
				local C = S.ground(t and G.pos(t) or (spot or S.front(u, 14)))
				local f = G.flatDir(G.pos(u), C)
				local side = Vector3.new(-f.Z, 0, f.X)
				local W = 7 * sz
				local Y = 1.6
				local poles = {}
				for s = -1, 1, 2 do
					local p = S.part({ shape = "Cylinder", size = Vector3.new(4.5, 0.6, 0.6), color = POLE, mat = "Wood", life = 9 })
					p.CFrame = CFrame.new(C + side * s * (W / 2 + 0.4) + UP * 2.25) * CFrame.Angles(0, 0, math.pi / 2)
					poles[#poles + 1] = p
				end
				-- la tela: un fondo e due lembi che si possono chiudere
				local bed = S.part({ size = Vector3.new(W, 0.15, 2.4), color = c1, mat = "Fabric", life = 9 })
				local flaps = { S.part({ size = Vector3.new(W, 0.15, 1.6), color = c2, mat = "Fabric", life = 9 }), S.part({ size = Vector3.new(W, 0.15, 1.6), color = c2, mat = "Fabric", life = 9 }) }
				local close, roll, sway, shake = 0, 0, 0, 0
				local hold = nil
				S.loop(function(dt, tt)
					if not (S.alive(rec) and bed.Parent) then
						return false
					end
					local centre = C + UP * Y
					if hold and hold.alive then
						centre = centre:Lerp(G.pos(hold), 0.3)
					end
					local j = shake > 0 and (math.random() - 0.5) * shake or 0
					local cf = CFrame.lookAt(centre, centre + side) * CFrame.Angles(0, math.pi / 2, 0)
					cf = cf * CFrame.Angles(sway + roll + j, 0, 0)
					bed.CFrame = cf
					for s = 1, 2 do
						local sg = (s == 1) and -1 or 1
						local edge = cf * CFrame.new(0, 0, sg * 1.2)
						flaps[s].CFrame = edge * CFrame.Angles(sg * -close * 2.2, 0, 0) * CFrame.new(0, 0, sg * 0.8)
					end
					return true
				end, 9)
				S.say(C + UP * 4, "CHE COMODA...", c1, 0.8)
				local snaps, busy = 0, false
				local function snap()
					busy = true
					snaps = snaps + 1
					shake = 0.25
					S.warn(C, 3.5 * sz, 0.6, cfx)
					G.after(0.6, function()
						shake = 0
						if not (S.alive(rec) and u.alive) then
							busy = false
							return
						end
						S.anim(0.2, function(a)
							close = a
						end)
						local _, list = S.hit(u, C, 3.5 * sz, 4 * k, { knock = 0, stun = 1.8, fx = item.fx, bag = rec })
						local v = list and list[1] and list[1].u
						if not v then
							S.say(C + UP * 3, "VUOTA...", c1, 0.6)
							S.anim(0.3, function(a)
								close = 1 - a
							end, function()
								busy = false
							end)
							return
						end
						hold = v
						S.show("label", C + UP * 4, { tx = "PRESO!", c = c2 })
						S.say(C + UP * 5, "NINNA NANNA...", c1, 1.1)
						S.show("glyphs", v, { tx = "Z", c = Color3.fromRGB(180, 200, 255), n = 4, mode = "rise", dur = 1.2 })
						S.anim(1.2, function(a)
							sway = math.sin(a * math.pi * 4) * 0.45
						end, function()
							sway = 0
							-- il ribaltone
							S.anim(0.3, function(a)
								roll = a * math.pi * 2
							end, function()
								roll = 0
								hold = nil
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", C + UP * 3, { tx = "SBAM!", c = c2, size = 1.3 })
								S.fx("thud", { pos = C, r = 3 })
								S.hitOne(u, v, 9 * k, { knock = 20, stun = 0.6, fx = item.fx, bag = rec })
								S.show("glyphs", v, { tx = "*", c = Color3.new(1, 1, 0.6), n = 5, mode = "orbit", dur = 1 })
								S.anim(0.3, function(a)
									close = 1 - a
								end, function()
									busy = false
								end)
							end)
						end)
					end, "amaca")
				end
				S.loop(function(dt, tt)
					if not (S.alive(rec) and u.alive) or snaps >= 2 then
						return false
					end
					if tt > 0.3 and not busy and S.targets(u.team, C, 3 * sz)[1] then
						snap()
					end
					return true
				end, 8.5)
				G.after(8.4, function()
					S.fade(bed, 0.5)
					S.fade(flaps[1], 0.5)
					S.fade(flaps[2], 0.5)
					S.fade(poles[1], 0.5)
					S.fade(poles[2], 0.5)
				end, "amaca")
			end, "amaca")
		end,
	}
end
