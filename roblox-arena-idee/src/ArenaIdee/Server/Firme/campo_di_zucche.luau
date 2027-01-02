-- CAMPO DI ZUCCHE (stella L, trap): le tre zucche dispettose che azzannano le caviglie restano. In piu'
-- attorno al nemico spuntano tre zucchette sorridenti che fanno la GARA DELLA ZUCCA PIU' GROSSA: a turno
-- si gonfiano, "IO!", "NO, IO!", "IO DI PIU'!" (il cerchio e' l'avviso), finche' sono cosi' ciccione che
-- si schiacciano tutte addosso a lui: "STRIZZ!". Poi tornano piccole e sul nemico cade la coccarda: "PRIMO PREMIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(245, 140, 35)
	local GREEN = Color3.fromRGB(50, 110, 40)
	local BLACK = Color3.fromRGB(30, 25, 20)
	local BLUE = Color3.fromRGB(60, 120, 230)
	local LINES = { "IO!", "NO, IO!", "IO DI PIU'!" }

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
			local cO = item.colors[1] or ORANGE
			local cG = item.colors[2] or GREEN
			local c = G.fxColor(item.fx, cO)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.2
				local pk = {}
				for i = 1, 3 do
					local a = i * math.pi * 2 / 3 + 0.5
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					pk[i] = {
						home = S.ground(P + out * 4.8), out = out, s = 0, push = 0,
						body = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cO, life = L }),
						stem = S.part({ size = Vector3.new(0.3, 0.6, 0.3), color = cG, life = L }),
						eyeL = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK, life = L }),
						eyeR = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK, life = L }),
						smile = S.part({ size = Vector3.new(0.7, 0.15, 0.15), color = BLACK, life = L }),
					}
				end
				S.loop(function(dt, t)
					if not pk[1].body.Parent then
						return false
					end
					for i = 1, 3 do
						local z = pk[i]
						local r = 0.1 + z.s
						local ctr = z.home - z.out * z.push + UP * (r * 0.85)
						local wob = math.sin(t * 9 + i) * 0.08 * r
						local cf = CFrame.lookAt(ctr, ctr - z.out)
						z.body.Size = Vector3.new(2.2 * r + wob, 1.7 * r - wob, 2.2 * r + wob)
						z.body.CFrame = cf
						z.stem.CFrame = cf * CFrame.new(0, 0.85 * r + 0.2, 0) * CFrame.Angles(0, 0, 0.3)
						z.eyeL.CFrame = cf * CFrame.new(-0.35 * r, 0.25 * r, -1.02 * r)
						z.eyeR.CFrame = cf * CFrame.new(0.35 * r, 0.25 * r, -1.02 * r)
						z.smile.CFrame = cf * CFrame.new(0, -0.2 * r, -1.02 * r)
					end
					return S.alive(rec) or t < L
				end, L)
				S.warn(P, 4, 1.7, c)
				for i = 1, 3 do
					G.after((i - 1) * 0.4, function()
						local z = pk[i]
						local from = z.s
						S.say(z.home + UP * 4, LINES[i], cO, 0.6)
						S.anim(0.3, function(a)
							z.s = from + (0.9 + i * 0.3 - from) * S.ease.back(a)
						end)
						for j = 1, 3 do
							if j ~= i and pk[j].s > 0 then
								local f0 = pk[j].s
								S.anim(0.3, function(a)
									pk[j].s = f0 + 0.15 * a
								end)
							end
						end
					end, "campo zucca")
				end
				G.after(1.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						for i = 1, 3 do
							pk[i].push = 3.2 * a * a
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "STRIZZ!", c = cO, size = 1.4 })
						S.fx("pulse", { c = cO, pos = P, r = 4 })
						S.hit(u, P, 4, 10 * k, { knock = 18, up = 14, stun = 0.4, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							for i = 1, 3 do
								pk[i].push = 3.2 * (1 - a)
								pk[i].s = math.max(0.6, pk[i].s - a * 0.1)
							end
						end)
					end)
				end, "campo strizza")
				G.after(2.3, function()
					local rib = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.8, 1.8), color = BLUE, neon = true, life = 1 })
					S.fly(rib, P + UP * 10, P + UP * 4, 0.4, 0, function()
						S.show("label", P + UP * 6, { tx = "PRIMO PREMIO!", c = BLUE, size = 1 })
						S.fade(rib, 0.4)
					end)
					for i = 1, 3 do
						for _, key in ipairs({ "body", "stem", "eyeL", "eyeR", "smile" }) do
							S.fade(pk[i][key], 0.6)
						end
					end
				end, "campo premio")
			end, "campo_di_zucche")
		end,
	}
end
