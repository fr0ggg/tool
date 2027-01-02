-- IDRAULICO (stella E, trappola): vicino al nemico spunta da terra un tubo grigio a gomito col
-- rubinetto rosso che gira da solo e gorgoglia ("GLU GLU GLU..."): l'acqua fa un vortice azzurro a terra
-- (l'avviso). Chi resta nel vortice viene risucchiato nel tubo ("SLURRP!") e sputato da un secondo tubo
-- che spunta accanto a te: esce fradicio, gocciolante e confuso ("SPLASH!"). Il tubo resta qualche
-- secondo e puo' risucchiare ancora.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PIPE = Color3.fromRGB(120, 125, 130)
	local TAP = Color3.fromRGB(220, 50, 50)
	local WATER = Color3.fromRGB(80, 170, 255)

	-- un tubo a gomito: colonna + bocca orizzontale + rubinetto
	local function pipe(at, face, col, life)
		local p = {}
		p[1] = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.6, 1.6), color = col, mat = "Metal", cf = CFrame.new(at + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2), life = life })
		p[2] = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2, 2), color = col, mat = "Metal", cf = CFrame.lookAt(at + UP * 3, at + UP * 3 + face) * CFrame.new(0, 0, -0.6) * CFrame.Angles(0, math.pi / 2, 0), life = life })
		p[3] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.2, 1.2), color = TAP, cf = CFrame.new(at + UP * 4.2) * CFrame.Angles(0, 0, math.pi / 2), life = life })
		return p
	end

	local function warp(v, pos)
		if not (v and v.alive) then
			return
		end
		if v.isNpc then
			v.pos = S.ground(pos)
		elseif v.root then
			v.root.CFrame = CFrame.new(S.ground(pos) + UP * 3)
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local water = G.fxColor(item.fx, WATER)
			local col = item.colors[1] or PIPE
			local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
			dir = dir or S.dir(u)
			local busy = {}
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local at = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local back = G.flatDir(at, G.pos(u))
					local inlet = pipe(at - back * 1.5, back, col, 6.8)
					S.fx("uproot", { pos = at, r = 2 })
					S.say(inlet[3], "GLU GLU GLU...", water, 1)
					S.warn(at, R, 0.8, water)
					S.fx("vortex", { pos = at, r = R, c = water, time = 6 })
					-- il rubinetto gira da solo
					S.loop(function(dt, t)
						if not (S.alive(rec) and inlet[3].Parent) then
							return false
						end
						inlet[3].CFrame = CFrame.new(at - back * 1.5 + UP * 4.2) * CFrame.Angles(0, t * 6, math.pi / 2)
						return true
					end, 6.5)
					local exitPipe = nil
					-- dopo l'avviso: chi e' nel vortice viene risucchiato
					S.loop(function(dt, t)
						if not (S.alive(rec) and u.alive) or t > 6 then
							return false
						end
						if t < 0.8 then
							return true
						end
						for _, en in ipairs(S.targets(u.team, at, R)) do
							local v = en.u
							if (busy[v] or 0) <= G.now() then
								busy[v] = G.now() + 2.5
								S.say(G.pos(v) + UP * 2, "SLURRP!", water, 0.6)
								S.hitOne(u, v, 4 * k, { knock = 0, fx = item.fx, bag = rec })
								S.status(v, "stun", 0.4, 1, u)
								local out = S.ground(G.pos(u) + S.dir(u) * 5 + Vector3.new(-dir.Z, 0, dir.X) * 6)
								if not (exitPipe and exitPipe[1].Parent) then
									exitPipe = pipe(out, S.dir(u), col, 5)
									S.fx("uproot", { pos = out, r = 2 })
								end
								G.after(0.4, function()
									if not (v.alive and u.alive and S.alive(rec)) then
										return
									end
									warp(v, out + S.dir(u) * 3)
									S.show("label", out + UP * 5, { tx = "SPLASH!", c = water })
									S.fx("geyser", { pos = out, r = 2, c = water })
									S.hitOne(u, v, 7 * k, { knock = 0, up = 30, fx = item.fx, bag = rec })
									S.status(v, "confuse", 1.5, 1, u)
									S.status(v, "slow", 2, 0.6, u)
									S.show("glyphs", v, { tx = "'", c = water, n = 8, mode = "rain", dur = 1.5 })
								end, "firma")
							end
						end
						return true
					end, 6.2)
				end },
			})
		end,
	}
end
