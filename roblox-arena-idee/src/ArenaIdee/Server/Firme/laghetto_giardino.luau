-- LAGHETTO DA GIARDINO (stella Q, trap): il laghetto dove si scivola a mollo resta. In piu' accanto al
-- nemico si apre un secondo laghetto con le ninfee, e un pesce rosso curioso sbircia fuori: "BLUB?". Fa un
-- saltino e ricade, "PLIC!": dall'acqua parte un CERCHIO D'ONDA che si allarga e spinge via chi tocca (il
-- cerchio segnato e' l'avviso). Poi un salto piu' alto, "PLIC!", e infine il tuffo da campione, "GUARDA CHE
-- TUFFO!": "SPLASH!", l'onda piu' grossa lancia il nemico in aria. Il pesce saluta con la pinna: "BLUB!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 150, 200)
	local PAD = Color3.fromRGB(60, 150, 70)
	local FISH = Color3.fromRGB(255, 130, 30)
	local LOTUS = Color3.fromRGB(255, 170, 210)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WATER
			local c = G.fxColor(item.fx, cW)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = S.ground(P - d * 3)
				local L = 3.8
				local flat = CFrame.Angles(0, 0, math.pi / 2)
				local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 6, 6), cf = CFrame.new(Q + UP * 0.1) * flat, color = cW, mat = "Glass", transp = 0.3, life = L })
				local pads = {}
				for i = 1, 3 do
					local a = i * 2.1
					local pp = Q + Vector3.new(math.cos(a), 0, math.sin(a)) * 2 + UP * 0.22
					pads[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4, 1.4), cf = CFrame.new(pp) * flat, color = PAD, life = L })
				end
				local lotus = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.45, 0.6), cf = CFrame.new(pads[1].Position + UP * 0.2), color = LOTUS, life = L })
				local fish = S.part({ shape = "Ball", size = Vector3.new(1, 0.9, 1.6), color = item.colors[2] or FISH, life = L })
				local tail = S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.9, 0.8), color = item.colors[2] or FISH, life = L })
				local eye = S.part({ shape = "Ball", size = Vector3.new(0.25, 0.25, 0.25), color = Color3.new(0.1, 0.1, 0.1), life = L })
				local discs = {}
				local st = { y = -0.6, pitch = 0 }
				S.loop(function(dt, t)
					if not fish.Parent then
						return false
					end
					local fp = Q + UP * st.y
					local cf = CFrame.lookAt(fp, fp + d) * CFrame.Angles(st.pitch, 0, 0)
					fish.CFrame = cf
					tail.CFrame = cf * CFrame.new(0, 0, 1.1) * CFrame.Angles(0, math.sin(t * 18) * 0.4, 0)
					eye.CFrame = cf * CFrame.new(0.35, 0.2, -0.5)
					return true
				end, L)
				S.anim(0.25, function(a)
					st.y = -0.6 + 0.9 * a
				end)
				S.say(Q + UP * 3, "BLUB?", FISH, 0.6)
				-- un'onda: un disco d'acqua che si allarga e spinge chi raggiunge (una volta sola a testa)
				local function ripple(n, dmg, opts)
					local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), cf = CFrame.new(Q + UP * 0.3) * flat, color = cW, mat = "Glass", transp = 0.35, life = 1.2 })
					discs[n] = disc
					local seen = {}
					S.show("ring", Q + UP * 0.5, { c = c, r = 11, n = 1 })
					S.anim(0.8, function(a)
						local r = 1 + 10 * a
						if disc.Parent then
							disc.Size = Vector3.new(0.15, r * 2, r * 2)
							disc.Transparency = 0.35 + 0.6 * a
						end
						if not u.alive then
							return
						end
						local list = S.targets(u.team, Q, r)
						for i = 1, #list do
							local t = list[i].u
							if not seen[t] then
								seen[t] = true
								S.hitOne(u, t, dmg, opts)
							end
						end
					end)
				end
				-- un salto del pesce: arco in alto e tuffo
				local function leap(h, time, warnR)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(Q, warnR, time, c)
					S.anim(time, function(a)
						st.y = 0.3 + h * math.sin(a * math.pi)
						st.pitch = -1.2 + 2.4 * a
					end, function()
						st.y = -0.2
						st.pitch = 0
					end)
				end
				S.seq({
					{ 0.4, function()
						leap(4, 0.6, 9)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 4, { tx = "PLIC!", c = cW, size = 0.9 })
						ripple(1, 3 * k, { knock = 10, slow = 0.8, fx = item.fx, bag = rec })
					end },
					{ 1.1, function()
						leap(6, 0.6, 9)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 5, { tx = "PLIC!", c = cW, size = 1 })
						ripple(2, 3 * k, { knock = 12, slow = 0.8, fx = item.fx, bag = rec })
					end },
					{ 1.8, function()
						S.say(Q + UP * 4, "GUARDA CHE TUFFO!", FISH, 0.7)
						leap(10, 0.75, 9.5)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 7, { tx = "SPLASH!", c = cW, size = 1.4 })
						S.fx("geyser", { c = cW, pos = Q, r = 3 })
						ripple(3, 7 * k, { knock = 14, up = 28, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						if fish.Parent then
							st.y = 0.4
							S.say(fish, "BLUB!", FISH, 0.5)
						end
					end },
					{ 3.35, function()
						for _, p in ipairs({ pond, lotus, fish, tail, eye, pads[1], pads[2], pads[3] }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "laghetto_giardino")
		end,
	}
end
