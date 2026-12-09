-- CAMION DELLA SPAZZATURA (stella E, forza): il camion arriva in RETROMARCIA verso il nemico ("BIP! BIP!
-- BIP!") e si ferma col retro davanti a lui. Il braccio meccanico alza un bidone, lo porta sopra la sua testa
-- a bocca in giu' e lo scrolla: "SCROLLA SCROLLA!". Piovono palle di carta appallottolata, ognuna col suo
-- cerchio, poi resta incastrato uno scatolone testardo... "TONF!", cade anche quello. Il camion riparte
-- suonando: "ALLA PROSSIMA SETTIMANA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TRASH = Color3.fromRGB(110, 120, 80)
	local BAG = Color3.fromRGB(35, 35, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(60, 160, 70))
			local truck = S.model(item, { height = 6 * math.max(1, math.sqrt(item.size or 1)) })
			S.remove(truck, 5.3)
			local h = S.height(truck)
			local half = h * 0.95 -- meta' lunghezza (circa)
			local back = dir
			local p0 = S.ground(G.pos(u) + dir * 3 - dir:Cross(UP) * 7)
			S.place(truck, S.face(p0, -back))
			local door = S.lid(truck, { size = Vector3.new(h * 0.8, h * 0.7, 0.3), pos = Vector3.new(0, h * 0.62, half), hinge = Vector3.new(0, h * 0.35, 0), color = item.colors[2] or Color3.fromRGB(230, 230, 230) })
			local mouth
			local PAPER = Color3.fromRGB(235, 235, 225)
			local BOX = Color3.fromRGB(190, 145, 90)
			local binC = item.colors[1] or Color3.fromRGB(60, 160, 70)
			local arm, bin, binLid
			local st = { bin = nil, flip = 0, shake = 0 }
			local function target()
				local e = S.enemy(u, 55)
				return S.ground(e and G.pos(e) or (mouth or G.pos(u)))
			end
			S.say(truck, "BIP! BIP! BIP!", Color3.fromRGB(255, 200, 40), 1.2)
			S.seq({
				-- retromarcia verso il nemico (bersaglio scelto dopo un attimo)
				{ 0.2, function()
					if not (S.alive(rec) and u.alive and truck.Parent) then
						return
					end
					local e = S.enemy(u, 55)
					local tp = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 20)
					local from = S.ground(S.cf(truck).Position)
					back = G.flatDir(from, tp)
					local stop = S.ground(tp - back * (half + 3))
					mouth = S.ground(stop + back * (half + 2.5))
					S.anim(0.7, function(a)
						if truck.Parent then
							S.place(truck, S.face(S.ground(from:Lerp(stop, S.ease.out(a))), -back) * CFrame.Angles(0, 0, math.sin(a * 25) * 0.02))
						end
					end)
					S.show("label", stop + UP * (h + 2), { tx = "BIP BIP", c = Color3.fromRGB(255, 200, 40), size = 0.7 })
				end },
				-- il braccio alza il bidone sopra il nemico
				{ 0.9, function()
					if not (mouth and S.alive(rec) and truck.Parent) then
						return
					end
					door:open(0.3, -100)
					local root = mouth - back * 1.5
					arm = S.part({ size = Vector3.new(0.6, 0.6, 1), color = Color3.fromRGB(200, 200, 205), mat = "Metal", life = 3 })
					bin = S.part({ size = Vector3.new(2.6, 3.4, 2.6), color = binC, life = 3 })
					binLid = S.part({ size = Vector3.new(2.8, 0.3, 2.8), color = BAG, life = 3 })
					st.bin = root + UP * 1.7
					S.loop(function(dt, t)
						if not (bin.Parent and arm.Parent) then
							return false
						end
						local q = st.bin + Vector3.new(math.sin(t * 40), 0, math.cos(t * 37)) * 0.35 * st.shake
						local cf = CFrame.new(q) * CFrame.fromAxisAngle(back:Cross(UP), st.flip)
						bin.CFrame = cf
						binLid.CFrame = cf * CFrame.new(0, 1.8, 0) * CFrame.Angles(st.flip * 0.6, 0, 0) * CFrame.new(0, 0, 0)
						local a0 = root + UP * 2
						local len = math.max(1, (q - a0).Magnitude)
						arm.Size = Vector3.new(0.6, 0.6, len)
						arm.CFrame = CFrame.lookAt((a0 + q) / 2, q)
						return S.alive(rec)
					end, 3)
					local T = target()
					local from = st.bin
					S.anim(0.4, function(a)
						st.bin = from:Lerp(T + UP * 9, S.ease.inOut(a))
						st.flip = math.pi * a
					end)
				end },
				{ 1.3, function()
					if not (bin and bin.Parent) then
						return
					end
					st.shake = 1
					S.say(bin, "SCROLLA SCROLLA!", c, 0.9)
				end },
				{ 1.35, function()
					if not (mouth and S.alive(rec) and u.alive and bin and bin.Parent) then
						return
					end
					for n = 1, 3 do
						G.after((n - 1) * 0.32, function()
							if not (S.alive(rec) and u.alive and bin.Parent) then
								return
							end
							local T = target() + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 2
							S.warn(T, 2.6, 0.55, PAPER)
							local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = PAPER, mat = "SmoothPlastic", life = 1 })
							S.fly(ball, st.bin - UP * 2, T + UP * 0.8, 0.55, 0, function()
								S.fade(ball, 0.3)
								if not u.alive then
									return
								end
								S.show("label", T + UP * 3, { tx = "PAF!", c = PAPER, size = 0.7 })
								S.hit(u, T, 2.6, 3 * k, { knock = 3, fx = item.fx, bag = rec })
							end)
						end, "camion pallina")
					end
				end },
				{ 2.4, function()
					if not (mouth and S.alive(rec) and u.alive and bin and bin.Parent) then
						return
					end
					st.shake = 0.3
					S.say(bin, "...E QUESTO?", c, 0.6)
					local T = target()
					S.warn(T, 3.8, 0.65, c)
					local box = S.part({ size = Vector3.new(2.4, 2.4, 2.4), color = BOX, mat = "Cardboard", life = 1.2 })
					S.fly(box, st.bin - UP * 2, T + UP * 1.2, 0.65, 0, function()
						st.shake = 0
						S.fade(box, 0.4)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", T + UP * 5, { tx = "TONF!", c = BOX, size = 1.3 })
						S.fx("thud", { pos = T, r = 4 })
						S.show("props", T + UP, { mode = "cube", c = PAPER, c2 = BOX, n = 8, size = 0.5 })
						S.hit(u, T, 3.8, 8 * k, { knock = 14, up = 8, stun = 0.4, fx = item.fx, bag = rec })
					end, 0.6)
				end },
				{ 3.2, function()
					if not (bin and bin.Parent) then
						return
					end
					S.fade(bin, 0.3)
					S.fade(binLid, 0.3)
					S.fade(arm, 0.3)
				end },
				-- se ne va
				{ 3.5, function()
					if not truck.Parent then
						return
					end
					door:close(0.3)
					local from = S.cf(truck)
					S.anim(1.2, function(a)
						if truck.Parent then
							S.place(truck, from * CFrame.new(0, 0, -a * a * 30))
						end
					end, function()
						S.fade(truck, 0.4)
					end)
					S.say(truck, "ALLA PROSSIMA SETTIMANA!", c, 0.9)
				end },
			})
		end,
	}
end
