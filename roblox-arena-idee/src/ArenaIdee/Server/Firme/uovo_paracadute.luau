-- ESPERIMENTO DELL'UOVO (stella O, throw): l'uovo che si spiaccica e appiccica resta. In piu' attorno al
-- nemico si monta una TORRE DI CANNUCCE colorate e in cima c'e' un uovo con gli occhietti e il suo
-- paracadute di tovagliolo: "SONO PRONTO!". Conto alla rovescia, "VIA!": l'uovo scende dondolando,
-- "VOLO SICURO...", ma i fili si staccano, "OPS!", e precipita sulla testa del nemico (il cerchio e'
-- l'avviso): "SPLAT!". Il tuorlo lo appiccica a terra, e spunta il cartello della giuria: "SI RIPROVA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(255, 252, 240)
	local YOLK = Color3.fromRGB(255, 200, 40)
	local INK = Color3.fromRGB(25, 25, 30)
	local STRAWS = { Color3.fromRGB(255, 90, 120), Color3.fromRGB(80, 200, 255), Color3.fromRGB(130, 220, 90), Color3.fromRGB(255, 200, 60) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cE = item.colors[1] or SHELL
			local c = G.fxColor(item.fx, YOLK)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local face = G.flatDir(P, G.pos(u))
				if face.Magnitude < 0.1 then
					face = -dir
				end
				local H = 11
				local L = 3
				local legs = {}
				for i = 1, 4 do
					local an = i * math.pi / 2 + math.pi / 4
					legs[i] = { p = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.3, 0.3), color = STRAWS[i], life = L }), off = Vector3.new(math.cos(an), 0, math.sin(an)) * 3 }
				end
				local deck = S.part({ size = Vector3.new(4.4, 0.25, 4.4), color = Color3.fromRGB(240, 240, 240), life = L })
				local egg = S.part({ shape = "Ball", size = Vector3.new(1.6, 2.1, 1.6), color = cE, life = L })
				local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = INK, life = L })
				local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = INK, life = L })
				local chute = S.part({ shape = "Ball", size = Vector3.new(3.2, 1, 3.2), color = Color3.fromRGB(255, 255, 255), life = L })
				local cord = S.part({ size = Vector3.new(0.06, 1.6, 0.06), color = INK, life = L })
				-- rise = torre che sale, y = altezza dell'uovo, sway = dondolio, cut = fili staccati
				local st = { rise = 0, y = H + 1.3, sway = 0, cut = false, cy = 0 }
				S.loop(function(dt, t)
					if not egg.Parent then
						return false
					end
					local hgt = H * st.rise
					for i = 1, 4 do
						legs[i].p.CFrame = CFrame.new(P + legs[i].off + UP * (hgt / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					end
					deck.CFrame = CFrame.new(P + UP * hgt)
					local sw = math.sin(t * 5) * 0.25 * st.sway
					local E = CFrame.lookAt(P + UP * (st.y - H + hgt), P + UP * (st.y - H + hgt) + face) * CFrame.Angles(0, 0, sw)
					egg.CFrame = E
					eyeL.CFrame = E * CFrame.new(-0.3, 0.35, -0.72)
					eyeR.CFrame = E * CFrame.new(0.3, 0.35, -0.72)
					if not st.cut then
						chute.CFrame = E * CFrame.new(0, 2.6, 0)
						cord.CFrame = E * CFrame.new(0, 1.6, 0)
					else
						st.cy = st.cy + (dt or 0.03) * 6
						chute.CFrame = CFrame.new(chute.Position + UP * (dt or 0.03) * 6) * CFrame.Angles(0, st.cy, 0.3)
						cord.CFrame = chute.CFrame * CFrame.new(0, -1, 0)
					end
					return true
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end, function()
					S.say(egg, "SONO PRONTO!", cE, 0.5)
				end)
				S.show("count", P + UP * (H + 4), { n = 3, tx = "VIA!", c = YOLK })
				S.seq({
					{ 0.85, function()
						if not S.alive(rec) then
							return
						end
						st.sway = 1
						-- la botola della torre si apre
						S.fade(deck, 0.15)
						S.warn(P, 3.4, 0.9, c)
						local y0 = st.y
						S.anim(0.6, function(a)
							st.y = y0 - 5.5 * a
						end)
						S.say(egg, "VOLO SICURO...", cE, 0.5)
					end },
					{ 1.45, function()
						if not S.alive(rec) then
							return
						end
						st.cut = true
						st.sway = 0
						S.say(egg, "OPS!", YOLK, 0.4)
						local y0 = st.y
						S.anim(0.3, function(a)
							st.y = y0 - (y0 - 2.6) * a * a
						end)
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.remove(egg)
						S.remove(eyeL)
						S.remove(eyeR)
						S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4, 4), color = YOLK, life = 1.4, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
						S.show("label", P + UP * 6, { tx = "SPLAT!", c = YOLK, size = 1.4 })
						S.show("props", P + UP * 2, { mode = "wedge", c = cE, c2 = YOLK, n = 10, size = 0.35 })
						S.hit(u, P, 3.4, 10 * k, { knock = 4, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 2.2, function()
						S.show("label", P + UP * 8, { tx = "SI RIPROVA!", c = Color3.fromRGB(255, 80, 80), size = 1.1 })
						for i = 1, 4 do
							S.fade(legs[i].p, 0.5)
						end
						S.fade(chute, 0.5)
						S.fade(cord, 0.5)
					end },
				})
			end, "uovo_paracadute")
		end,
	}
end
