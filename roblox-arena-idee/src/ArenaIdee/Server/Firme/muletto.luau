-- MULETTO (stella H, sradica): accanto a te arriva un muletto giallo con il lampeggiante che gira e un
-- bancale sulle forche. Sotto il nemico si accende il cerchio col timbro "FRAGILE": il muletto gli infila
-- il bancale sotto i piedi e lo solleva in alto ("SU!"), lo scuote un attimo... poi inclina le forche:
-- il nemico cade giu' di peso insieme al bancale, "MERCE CONSEGNATA!", e il legno si sfascia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 195, 25)
	local DARK = Color3.fromRGB(45, 45, 50)
	local WOOD = Color3.fromRGB(180, 135, 80)
	local RED = Color3.fromRGB(220, 40, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, YEL)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local wood = item.colors[1] or WOOD
			local L = 4.5
			-- pezzi del muletto (tutto relativo alla base): corpo, contrappeso, tetto, montanti, forche, bancale
			local defs = {
				{ Vector3.new(3, 2, 4), Vector3.new(0, 1.4, 0.4), YEL },
				{ Vector3.new(3.2, 1.6, 1), Vector3.new(0, 1.4, 2.7), DARK },
				{ Vector3.new(3, 0.25, 3), Vector3.new(0, 4.6, 0.6), DARK },
				{ Vector3.new(0.25, 2.2, 0.25), Vector3.new(-1.3, 3.5, -0.8), DARK },
				{ Vector3.new(0.25, 2.2, 0.25), Vector3.new(1.3, 3.5, -0.8), DARK },
				{ Vector3.new(0.3, 6, 0.3), Vector3.new(-1, 3, -1.8), DARK },
				{ Vector3.new(0.3, 6, 0.3), Vector3.new(1, 3, -1.8), DARK },
			}
			local parts = {}
			for i = 1, #defs do
				parts[i] = S.part({ size = defs[i][1] * sz, color = defs[i][3], mat = (i == 1) and "SmoothPlastic" or "Metal", life = 4.2 })
			end
			local beacon = S.part({ size = Vector3.new(0.6, 0.6, 0.6) * sz, color = Color3.fromRGB(255, 140, 0), neon = true, life = 4.2 })
			local forks = S.part({ size = Vector3.new(2.4, 0.3, 3.4) * sz, color = DARK, mat = "Metal", life = 4.2 })
			local pallet = S.part({ size = Vector3.new(3.6, 0.6, 3.6) * sz, color = wood, mat = "WoodPlanks", life = 4.2 })
			local d = dir
			local F = S.ground(G.pos(u) + d * 3)
			local lift, tilt, shake = 0.3, 0, 0
			S.loop(function(dt, tt)
				if not pallet.Parent then
					return false
				end
				local base = CFrame.lookAt(F, F + d)
				for i = 1, #defs do
					parts[i].CFrame = base * CFrame.new(defs[i][2] * sz)
				end
				beacon.CFrame = base * CFrame.new(Vector3.new(0, 5, 0.6) * sz) * CFrame.Angles(0, tt * 10, 0)
				beacon.Transparency = (math.floor(tt * 6) % 2 == 0) and 0 or 0.6
				local j = Vector3.new(math.sin(tt * 40) * shake, 0, 0)
				local fcf = base * CFrame.new(Vector3.new(0, 0, -1.9 - L * 0.5) * sz + UP * lift + j) * CFrame.Angles(-tilt, 0, 0)
				forks.CFrame = fcf
				pallet.CFrame = fcf * CFrame.new(0, 0.45 * sz, 0)
				return tt < 4.1
			end, 4.3)
			local P
			local riders = {}
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					d = G.flatDir(G.pos(u), P)
					S.warn(P, 3.5 * sz, 1.1, c)
					S.show("label", P + UP * 5, { tx = "FRAGILE", c = RED, size = 0.9 })
					S.say(parts[3], "CARICO IN ARRIVO!", c, 0.8)
					-- il muletto corre fino al nemico con il bancale avanti
					local from = F
					local to = S.ground(P - d * (1.9 + L * 0.5) * sz)
					S.anim(0.6, function(a)
						F = from:Lerp(to, S.ease.out(a))
					end)
				end },
				{ 1.3, function()
					if not (u.alive and S.alive(rec) and P) then
						return
					end
					local _, list = S.hit(u, P, 3.5 * sz, 6 * k, { stun = 1.4, fx = item.fx, bag = rec })
					S.say(pallet, "SU!", c, 0.6)
					for j = 1, math.min(3, #(list or {})) do
						riders[j] = list[j].u
						S.ride(riders[j], pallet, 1.1)
						S.show("bubble", riders[j], { tx = "MI METTA GIU'!", c = c })
					end
					S.anim(0.5, function(a)
						lift = 0.3 + 6.5 * S.ease.out(a)
					end)
				end },
				{ 1.7, function()
					if P then
						S.warn(P, 4 * sz, 0.75, RED)
						shake = 0.25
						S.show("glyphs", pallet, { tx = "!", c = RED, mode = "burst", dur = 0.6 })
					end
				end },
				{ 2.4, function()
					shake = 0
					tilt = 0.5
					for j = 1, #riders do
						S.unride(riders[j])
					end
					S.anim(0.15, function(a)
						lift = 6.8 * (1 - a) + 0.3 * a
					end)
				end },
				{ 2.55, function()
					if not (u.alive and S.alive(rec) and P) then
						return
					end
					S.fx("thud", { pos = P, r = 4 })
					S.show("props", P + UP, { c = wood, n = 8, mode = "cube" })
					S.show("label", P + UP * 6, { tx = "MERCE CONSEGNATA!", c = c, size = 1 })
					S.hit(u, P, 4 * sz, 9 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
					pallet.Transparency = 1
				end },
				{ 3.3, function()
					tilt = 0
					local from = F
					S.anim(0.6, function(a)
						F = from - d * (5 * a)
					end)
					for i = 1, #parts do
						S.fade(parts[i], 0.6)
					end
					S.fade(beacon, 0.6)
					S.fade(forks, 0.6)
				end },
			})
		end,
	}
end
