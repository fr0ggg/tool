-- CUCCHIAIO CATAPULTA (stella M, throw): la cucchiaiata di pappa appiccicosa parte come sempre. In piu'
-- accanto a te si pianta un cucchiaione in bilico su una zolletta di zucchero: "MENU' DEL GIORNO!".
-- Serve tre portate al nemico, ognuna col suo cerchio d'avviso: "PRIMO: PISELLI!" (una pioggia di
-- palline verdi), "SECONDO: PURE'!" (uno sploff che appiccica) e "DOLCE: GELATINA!", che rimbalza e lo
-- manda in aria: "BOING!". Il cucchiaione si inchina: "BUON APPETITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local SUGAR = Color3.fromRGB(250, 250, 245)
	local PEA = Color3.fromRGB(110, 200, 70)
	local MASH = Color3.fromRGB(250, 235, 180)
	local JELLY = Color3.fromRGB(240, 60, 90)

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
			local cS = item.colors[1] or SILVER
			local c = G.fxColor(item.fx, MASH)
			local d = dir
			if not d or d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local F = S.ground(G.pos(u) + side * 4 + d * 2)
			local L = 4
			local cube = S.part({ size = Vector3.new(1.4, 1.4, 1.4), color = SUGAR, life = L, cf = CFrame.new(F + UP * 0.7) })
			local handle = S.part({ size = Vector3.new(0.5, 0.25, 6), color = cS, mat = "Metal", life = L })
			local bowl = S.part({ shape = "Ball", size = Vector3.new(2.4, 1, 2.8), color = cS, mat = "Metal", life = L })
			local st = { ang = 0.25 }
			local pivot = S.face(F + UP * 1.5, d)
			S.loop(function()
				if not handle.Parent then
					return false
				end
				local cf = pivot * CFrame.Angles(st.ang, 0, 0)
				handle.CFrame = cf * CFrame.new(0, 0, -0.8)
				bowl.CFrame = cf * CFrame.new(0, 0.1, 3)
				return S.alive(rec)
			end, L)
			S.say(cube, "MENU' DEL GIORNO!", cS, 0.8)
			local function bowlPos()
				return (pivot * CFrame.Angles(st.ang, 0, 0) * CFrame.new(0, 0.6, 3)).Position
			end
			-- una portata: il cibo compare nel cucchiaio, avviso, scatto, volo e colpo
			local function course(t0, name, food, col, sz, n, dmg, opts, fin)
				G.after(t0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local P = S.ground(e and G.pos(e) or spot)
					S.say(F + UP * 5, name, col, 0.8)
					local bits = {}
					for i = 1, n do
						bits[i] = S.part({ shape = food, size = sz, color = col, mat = (food == "Block") and "Glass" or "SmoothPlastic", transp = (food == "Block") and 0.3 or 0, life = 1.6, cf = CFrame.new(bowlPos() + UP * 0.3 * i) })
					end
					S.warn(P, opts.r, 0.8, col)
					S.anim(0.3, function(a)
						st.ang = 0.25 + 0.25 * a
						for i = 1, n do
							if bits[i].Parent then
								bits[i].CFrame = CFrame.new(bowlPos() + UP * 0.3 * i)
							end
						end
					end, function()
						S.anim(0.12, function(a)
							st.ang = 0.5 - 1.8 * a
						end, function()
							S.show("label", F + UP * 4, { tx = "TAC!", c = cS, size = 0.7 })
							for i = 1, n do
								local b = bits[i]
								local to = P + UP * 0.6 + Vector3.new(math.cos(i * 2.4), 0, math.sin(i * 2.4)) * ((n > 1) and 2 or 0)
								S.fly(b, bowlPos(), to, 0.38, 9, function()
									S.fade(b, 0.2)
								end)
							end
							S.anim(0.3, function(a)
								st.ang = -1.3 + 1.55 * a
							end)
						end)
					end)
					G.after(0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						opts.bag = rec
						opts.fx = item.fx
						local _, list = S.hit(u, P, opts.r, dmg * k, opts)
						fin(P, list)
					end, "cucchiaio portata")
				end, "cucchiaio menu")
			end
			course(0.3, "PRIMO: PISELLI!", "Ball", PEA, Vector3.new(0.7, 0.7, 0.7), 5, 4, { r = 4, knock = 6 }, function(P)
				S.show("label", P + UP * 5, { tx = "PIC PIC PIC!", c = PEA, size = 0.9 })
				S.show("props", P + UP, { c = PEA, n = 6, mode = "ball" })
			end)
			course(1.25, "SECONDO: PURE'!", "Ball", MASH, Vector3.new(2, 1.4, 2), 1, 6, { r = 4, knock = 4 }, function(P, list)
				S.show("label", P + UP * 5, { tx = "SPLOFF!", c = c, size = 1.1 })
				S.fx("pop", { c = MASH, pos = P + UP, r = 3 })
				for i = 1, #list do
					S.status(list[i].u, "sticky", 1.5)
				end
			end)
			course(2.2, "DOLCE: GELATINA!", "Block", JELLY, Vector3.new(1.8, 1.8, 1.8), 1, 7, { r = 4.5, knock = 8, up = 14 }, function(P)
				S.show("label", P + UP * 6, { tx = "BOING!", c = JELLY, size = 1.3 })
				S.show("ring", P + UP * 0.5, { c = JELLY, r = 5 })
			end)
			S.seq({
				{ 3.3, function()
					S.say(F + UP * 4, "BUON APPETITO!", cS, 0.7)
					S.anim(0.3, function(a)
						st.ang = 0.25 - 0.5 * math.sin(a * math.pi)
					end)
				end },
				{ 3.6, function()
					S.fade(cube, 0.35)
					S.fade(handle, 0.35)
					S.fade(bowl, 0.35)
				end },
			})
		end,
	}
end
