-- SECCHIO SULLA PORTA (stella M, strike): il secchio che cade in testa resta. In piu' proprio dietro al
-- nemico sale da terra una porta con il secchio in bilico sopra. La porta si apre piano piano cigolando,
-- "IIIIIH...", il secchio si rovescia sopra di lui... ma l'ACQUA resta sospesa a mezz'aria a forma di
-- secchio, tremolante come una gelatina ("EH?", il cerchio e' l'avviso). Poi si ricorda di cadere:
-- "SPLASH!", pozzanghera e nemico fradicio e lento. Per finire dal secchio vuoto scende un'ultima
-- goccia minuscola, proprio sul naso: "PLIC." (e lui resta li' impalato).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local WATER = Color3.fromRGB(80, 170, 255)
	local GREY = Color3.fromRGB(150, 155, 165)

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
			local cB = item.colors[2] or GREY
			local cW = item.colors[1] or WATER
			local c = G.fxColor(item.fx, cW)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 16))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local Fr = CFrame.lookAt(P + d * 2.4, P + d * 3.4)
				local L = 3.6
				local postL = S.part({ size = Vector3.new(0.5, 7, 0.5), color = WOOD, mat = "Wood", life = L })
				local postR = S.part({ size = Vector3.new(0.5, 7, 0.5), color = WOOD, mat = "Wood", life = L })
				local lintel = S.part({ size = Vector3.new(4.5, 0.5, 0.6), color = WOOD, mat = "Wood", life = L })
				local door = S.part({ size = Vector3.new(3.4, 6.6, 0.3), color = Color3.fromRGB(190, 140, 90), mat = "WoodPlanks", life = L })
				local bucket = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.6, 1.6), color = cB, mat = "Metal", life = L })
				local blob = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.5, 1.5), color = cW, mat = "Glass", transp = 1, life = L })
				local st = { y = -7.6, open = 0, tipped = false, bpos = P, brot = 0, wob = 0 }
				S.loop(function(dt, t)
					if not door.Parent then
						return false
					end
					local base = Fr * CFrame.new(0, st.y, 0)
					postL.CFrame = base * CFrame.new(-2, 3.5, 0)
					postR.CFrame = base * CFrame.new(2, 3.5, 0)
					lintel.CFrame = base * CFrame.new(0, 7.2, 0)
					door.CFrame = base * CFrame.new(1.7, 3.3, 0) * CFrame.Angles(0, -1.5 * st.open, 0) * CFrame.new(-1.7, 0, 0)
					if not st.tipped then
						bucket.CFrame = door.CFrame * CFrame.new(0, 4.1, 0) * CFrame.Angles(0, 0, math.pi / 2 + math.sin(t * 9) * 0.08)
					else
						bucket.CFrame = CFrame.new(st.bpos) * CFrame.Angles(0, 0, math.pi / 2 + st.brot)
					end
					local s = 1 + math.sin(t * 22) * 0.12 * st.wob
					blob.Size = Vector3.new(1.8 / s, 1.5 * s, 1.5 * s)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = -7.6 * (1 - S.ease.out(a))
				end)
				S.seq({
					{ 0.4, function()
						S.show("label", P + d * 2.4 + UP * 8, { tx = "IIIIIH...", c = WOOD, size = 0.8 })
						S.anim(0.7, function(a)
							st.open = a
						end)
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.tipped = true
						local from = bucket.Position
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						S.anim(0.3, function(a)
							st.bpos = from:Lerp(P + UP * 8.5, a) + UP * math.sin(a * math.pi) * 1.5
							st.brot = a * math.pi
						end)
					end },
					{ 1.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						blob.Transparency = 0.25
						blob.CFrame = CFrame.new(P + UP * 7) * CFrame.Angles(0, 0, math.pi / 2)
						st.wob = 1
						S.show("label", P + UP * 10, { tx = "...", c = cW, size = 0.9 })
						S.say(P + UP * 5, "EH?", Color3.new(1, 1, 1), 0.7)
						S.warn(P, 3.8, 0.75, c)
					end },
					{ 1.85, function()
						local p0 = blob.Position
						S.anim(0.15, function(a)
							if blob.Parent then
								blob.CFrame = CFrame.new(p0:Lerp(P + UP * 1, a * a)) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						blob.Size = Vector3.new(0.2, 7, 7)
						blob.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
						st.wob = 0
						S.fade(blob, 1.2)
						S.show("label", P + UP * 8, { tx = "SPLASH!", c = cW, size = 1.4 })
						S.show("props", P + UP * 3, { c = cW, mode = "ball", n = 14 })
						S.fx("pop", { c = cW, pos = P + UP * 2, r = 4 })
						S.hit(u, P, 3.8, 8 * k, { knock = 8, slow = 2.5, fx = item.fx, bag = rec })
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 2.6, 0.6, c)
						local drop = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.6, 0.45), color = cW, mat = "Glass", life = 1 })
						local from = st.bpos
						S.anim(0.6, function(a)
							if drop.Parent then
								drop.CFrame = CFrame.new(from:Lerp(P + UP * 4.6, (a < 0.4) and 0 or ((a - 0.4) / 0.6) ^ 2))
							end
						end, function()
							S.remove(drop)
						end)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PLIC.", c = cW, size = 0.6 })
						S.hit(u, P, 2.6, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
						S.anim(0.25, function()
							st.open = 0
						end)
					end },
					{ 2.95, function()
						S.show("label", P + d * 2.4 + UP * 6, { tx = "CLIC.", c = WOOD, size = 0.6 })
						S.anim(0.4, function(a)
							st.y = -7.6 * a
						end)
						S.fade(bucket, 0.4)
					end },
				})
			end, "secchio sulla porta")
		end,
	}
end
