-- ROBOT VIGILE (stella R, build): il robot-semaforo che fischia e ferma tutti resta. In piu' accanto a te
-- si pianta un secondo vigile con la testa a semaforo: "FIII! TRAFFICO REGOLATO!". Le tre luci gli saltano
-- fuori dalla testa una alla volta, come palline: la VERDE rotola fino al nemico ("VIA!"), la GIALLA ci
-- arriva a saltelli lampeggiando ("PIANO!"), la ROSSA si gonfia sopra di lui (il cerchio avvisa) e gli
-- casca in testa: "ALT!". Alla fine il vigile resta con la testa spenta: "...CHI HA SPENTO LA LUCE?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 210, 40)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local LG = Color3.fromRGB(60, 230, 90)
	local LY = Color3.fromRGB(255, 200, 30)
	local LR = Color3.fromRGB(255, 50, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YEL
			local cK = item.colors[2] or BLACK
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local B = S.ground(G.pos(u) + side * 4 + dir * 1.5)
			local L = 3.9
			local f = S.face(B, dir)
			local body = S.part({ size = Vector3.new(1.8, 2.6, 1.2), color = cY, mat = "Metal", cf = f * CFrame.new(0, 1.3, 0), life = L })
			local head = S.part({ size = Vector3.new(1.4, 3.6, 1.2), color = cK, mat = "Metal", cf = f * CFrame.new(0, 4.4, 0), life = L })
			local arm = S.part({ size = Vector3.new(0.4, 2.2, 0.4), color = cY, cf = f * CFrame.new(1.2, 3, 0) * CFrame.Angles(0, 0, -2.6), life = L })
			local cols = { LR, LY, LG }
			local lamps = {}
			for i = 1, 3 do
				lamps[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cols[i], neon = true, cf = f * CFrame.new(0, 5.6 - (i - 1) * 1.2, -0.65), life = L })
			end
			S.show("bubble", head, { tx = "FIII! TRAFFICO REGOLATO!", c = cY, dur = 1 })
			S.show("ring", head.Position, { c = Color3.new(1, 1, 1), r = 3 })
			local P
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or spot)
					local d = G.flatDir(B, P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					local A = B + d * 1.5
					local len = (P - A).Magnitude
					S.part({ size = Vector3.new(2.4, 0.1, len), color = LG, neon = true, transp = 0.6, life = 0.8, cf = CFrame.lookAt((A + P) / 2 + UP * 0.06, P + UP * 0.06) })
					S.warn(P, 3.2, 0.65, LG)
					S.say(lamps[3], "VERDE: VIA!", LG, 0.6)
					local from = lamps[3].Position
					S.anim(0.65, function(a)
						local p = from:Lerp(P + UP * 0.6, a) + UP * (a < 0.25 and 2 * (1 - a * 4) * a * 4 or 0)
						lamps[3].CFrame = CFrame.new(p) * CFrame.Angles(a * 12, 0, 0)
					end, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 4, { tx = "VIA!", c = LG, size = 0.8 })
							S.hit(u, P, 3.2, 3 * k, { knock = 14, fx = item.fx, bag = rec })
						end
					end)
				end },
				{ 1.0, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, 3.5, 0.6, LY)
					S.say(lamps[2], "GIALLO: PIANO!", LY, 0.6)
					local from = lamps[2].Position
					S.anim(0.6, function(a)
						local hop = math.abs(math.sin(a * math.pi * 3)) * 3 * (1 - a * 0.5)
						lamps[2].CFrame = CFrame.new(from:Lerp(P + UP * 0.6, a) + UP * hop)
						lamps[2].Transparency = (math.floor(a * 10) % 2 == 0) and 0 or 0.6
					end, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 5, { tx = "PIANO...", c = LY, size = 0.8 })
							S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
						end
					end)
				end },
				{ 1.6, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, 4, 0.75, LR)
					S.say(lamps[1], "ROSSO...", LR, 0.7)
					local from = lamps[1].Position
					S.anim(0.5, function(a)
						local s = 1 + 4 * a
						lamps[1].Size = Vector3.new(s, s, s)
						lamps[1].CFrame = CFrame.new(from:Lerp(P + UP * 9, S.ease.out(a)))
					end)
				end },
				{ 2.35, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.15, function(a)
						lamps[1].CFrame = CFrame.new(P + UP * (9 - 6.5 * a))
					end, function()
						S.show("label", P + UP * 7, { tx = "ALT!", c = LR, size = 1.4 })
						S.shake(P, 1)
						S.hit(u, P, 4, 8 * k, { knock = 6, up = 6, stun = 1, fx = item.fx, bag = rec })
					end)
				end },
				{ 2.9, function()
					S.say(head, "...CHI HA SPENTO LA LUCE?", cY, 0.8)
					head.Color = Color3.fromRGB(60, 60, 65)
					for i = 1, 3 do
						S.fade(lamps[i], 0.4)
					end
				end },
				{ 3.5, function()
					for _, p in ipairs({ body, head, arm }) do
						S.fade(p, 0.35)
					end
				end },
			})
		end,
	}
end
