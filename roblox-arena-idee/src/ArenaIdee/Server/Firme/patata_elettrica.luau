-- PATATA ELETTRICA (stella M, throw): la patata che fulmina resta. In piu' attorno al nemico spunta
-- l'ESPERIMENTO DELLA FIERA DELLA SCIENZA: tre patate col chiodo di rame, collegate da fili colorati, e
-- sopra la sua testa una lampadina spenta. Una scintilla corre in tondo nei fili sempre piu' veloce (la
-- barra VOLT si riempie), poi la lampadina si accende di colpo: "ECCO L'IDEA!", e la scossa scende su di
-- lui. Ma le patate si scaldano troppo... fumano, saltano in aria e ricadono: "PATATE AL FORNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POTATO = Color3.fromRGB(196, 150, 90)
	local COPPER = Color3.fromRGB(215, 120, 60)
	local ZINC = Color3.fromRGB(190, 195, 205)
	local GLASS = Color3.fromRGB(220, 225, 230)
	local LIGHT = Color3.fromRGB(255, 240, 120)
	local WIRES = { Color3.fromRGB(230, 60, 60), Color3.fromRGB(60, 200, 90), Color3.fromRGB(60, 120, 230) }

	local function setWire(p, a, b)
		p.Size = Vector3.new(0.18, 0.18, math.max(0.2, (b - a).Magnitude))
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or POTATO
			local c = G.fxColor(item.fx, LIGHT)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local L = 3.4
				local R = 4.5
				local pots, tops = {}, {}
				for i = 1, 3 do
					local a = (i / 3) * math.pi * 2
					local at = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
					pots[i] = {
						at = at,
						body = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.6, 1.7), color = cP, mat = "Sand", life = L }),
						cu = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.25, 0.25), color = COPPER, mat = "Metal", life = L }),
						zn = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.25, 0.25), color = ZINC, mat = "Metal", life = L }),
					}
					tops[i] = at + UP * 2.1
				end
				local wires = {}
				for i = 1, 3 do
					wires[i] = S.part({ size = Vector3.new(0.18, 0.18, 1), color = WIRES[i], life = L })
				end
				local bulb = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = GLASS, transp = 0.45, life = L })
				local sock = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1, 1), color = ZINC, mat = "Metal", life = L })
				local spark = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, life = L })
				local st = { rise = 0, run = 0, speed = 1.5, hop = 0, on = false }
				S.loop(function(dt, t)
					if not bulb.Parent then
						return false
					end
					for i = 1, 3 do
						local p = pots[i]
						local base = p.at + UP * (-1.5 + st.rise * 2.3 + st.hop * (2 + i))
						local cf = CFrame.new(base) * CFrame.Angles(0, i * 2.1 + st.hop * 6, 0)
						p.body.CFrame = cf
						p.cu.CFrame = cf * CFrame.new(-0.5, 0.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
						p.zn.CFrame = cf * CFrame.new(0.5, 0.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
						tops[i] = base + UP * 1.5
					end
					for i = 1, 3 do
						setWire(wires[i], tops[i], tops[(i % 3) + 1])
					end
					local bp = P + UP * (7.5 + math.sin(t * 5) * 0.2)
					bulb.CFrame = CFrame.new(bp)
					sock.CFrame = CFrame.new(bp + UP * 1.2) * CFrame.Angles(0, 0, math.pi / 2)
					if not st.on then
						bulb.Transparency = 0.45 + math.sin(t * 40) * 0.15 * st.run
					end
					-- la scintilla corre lungo il triangolo dei fili
					st.run = math.min(1, st.run + dt * 0.8)
					local f = (t * st.speed * (1 + st.run * 2)) % 3
					local i0 = math.floor(f) + 1
					local a = tops[i0]
					local b = tops[(i0 % 3) + 1]
					spark.CFrame = CFrame.new(a:Lerp(b, f - math.floor(f)))
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
				S.fx("uproot", { pos = P, r = R })
				S.say(P + UP * 10, "ESPERIMENTO!", cP, 0.8)
				S.show("meter", P + UP * 11, { tx = "VOLT", c = c, dur = 1.1 })
				S.warn(P, R, 1.15, c)
				S.seq({
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.on = true
						bulb.Material = Enum.Material.Neon
						bulb.Color = LIGHT
						bulb.Transparency = 0
						S.show("label", P + UP * 10, { tx = "ECCO L'IDEA!", c = LIGHT, size = 1.3 })
						S.fx("bolt", { c = c, from = P + UP * 7.5, to = P })
						S.flash(P, LIGHT, R + 2)
						S.hit(u, P, R, 9 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 1.6, function()
						S.say(P + UP * 6, "SCOTTANO...", COPPER, 0.7)
						S.show("smoke", P + UP * 1, { c = Color3.fromRGB(140, 140, 140), n = 6 })
						S.warn(P, R, 0.75, COPPER)
						bulb.Color = Color3.fromRGB(255, 160, 60)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.6, function(a)
							st.hop = math.sin(a * math.pi)
						end)
						S.show("label", P + UP * 9, { tx = "PATATE AL FORNO!", c = COPPER, size = 1.2 })
						S.fx("poof", { c = cP, pos = P, r = R })
						S.show("sparkle", P + UP * 2, { c = c, n = 10 })
						S.hit(u, P, R, 6 * k, { knock = 18, up = 10, fx = item.fx, bag = rec })
					end },
					{ 2.95, function()
						for i = 1, 3 do
							S.fade(pots[i].body, 0.4)
							S.fade(pots[i].cu, 0.4)
							S.fade(pots[i].zn, 0.4)
							S.fade(wires[i], 0.4)
						end
						S.fade(bulb, 0.4)
						S.fade(sock, 0.4)
						S.fade(spark, 0.3)
					end },
				})
			end, "patata elettrica")
		end,
	}
end
