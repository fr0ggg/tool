-- PACCO FRAGILE (stella M, bomb): il pacco che si rompe appena tocca terra resta. In piu' sul nemico cala
-- dall'alto una grande CAMPANA DI VETRO, come quelle delle vetrine (il cerchio e' l'avviso): "IN VETRINA!",
-- e lui resta chiuso dentro. Dai cocci del pacco vola la grande etichetta rossa "FRAGILE" e si appiccica
-- sulla campana, che trema tutta. Dal cielo scende piano piano, dondolando, un minuscolo truciolo da
-- imballaggio... "tic." sulla cima: "CRAAASH!", la campana va in mille pezzi e il nemico salta fuori
-- intero ma stordito, sbalzato via. "MANEGGIARE CON CURA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 35, 40)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local GLASS = Color3.fromRGB(190, 235, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[2] or RED
			local c = G.fxColor(item.fx, cR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 16))
				local face = G.flatDir(P, me)
				if face.Magnitude < 0.1 then
					face = -dir
				end
				local L = 3.2
				local bell = S.part({ shape = "Ball", size = Vector3.new(6, 9, 6), color = GLASS, mat = "Glass", transp = 0.6, life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6.4, 6.4), color = GLASS, mat = "Glass", transp = 0.4, life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = GLASS, mat = "Glass", transp = 0.3, life = L })
				local back = S.part({ size = Vector3.new(3.2, 1.8, 0.12), color = cR, life = L })
				local front = S.part({ size = Vector3.new(2.8, 1.4, 0.14), color = WHITE, life = L })
				local st = { y = 20, shake = 0, tag = S.ground(spot) + UP * 2, stuck = false }
				S.loop(function(dt, t)
					if not back.Parent then
						return false
					end
					local wob = math.sin(t * 40) * 0.08 * st.shake
					local b = CFrame.new(P + UP * st.y) * CFrame.Angles(wob, 0, wob)
					if bell.Parent then
						bell.CFrame = b * CFrame.new(0, 2.5, 0)
						rim.CFrame = b * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
						knob.CFrame = b * CFrame.new(0, 7.3, 0)
					end
					local tp = st.stuck and (b * CFrame.new(0, 3.5, 0)).Position + face * 2.9 or st.tag
					local cf = S.face(tp, face)
					back.CFrame = cf
					front.CFrame = cf * CFrame.new(0, 0, -0.03)
					return true
				end, L)
				S.warn(P, 3, 0.7, GLASS)
				S.anim(0.45, function(a)
					st.y = 20 * (1 - a * a)
				end)
				local from = st.tag
				S.anim(0.65, function(a)
					st.tag = from:Lerp(P + UP * 3.5 + face * 2.9, a) + UP * math.sin(a * math.pi) * 4
				end)
				S.seq({
					{ 0.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "IN VETRINA!", c = GLASS, size = 1 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3, 2 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = rec })
					end },
					{ 0.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.stuck = true
						S.say(back, "FRAGILE", cR, 1.4)
						st.shake = 1
						S.say(P + UP * 10, "OCCHIO, E' FRAGILE!", cR, 1)
						S.warn(P, 3.4, 1.3, c)
						-- il truciolo minuscolo che scende dondolando
						local bit = S.part({ size = Vector3.new(0.5, 0.2, 0.8), color = WHITE, life = 1.5 })
						local top = P + UP * 18
						S.anim(1.25, function(a)
							if bit.Parent then
								local sw = math.sin(a * math.pi * 5) * 1.5
								bit.CFrame = CFrame.new(top:Lerp(P + UP * 7.9, a) + Vector3.new(sw * (1 - a), 0, 0)) * CFrame.Angles(0, a * 6, sw * 0.4)
							end
						end, function()
							S.remove(bit)
						end)
					end },
					{ 1.9, function()
						S.show("label", P + UP * 9, { tx = "tic.", c = WHITE, size = 0.5 })
						st.shake = 2.5
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 10, { tx = "CRAAASH!", c = GLASS, size = 1.5 })
						S.show("props", P + UP * 4, { c = GLASS, mode = "wedge", n = 14 })
						S.show("sparkle", P + UP * 4, { c = GLASS, n = 8 })
						S.fx("pop", { c = GLASS, pos = P + UP * 3, r = 4 })
						S.shake(P, 0.4)
						S.remove(bell)
						S.remove(rim)
						S.remove(knob)
						S.hit(u, P, 3.4, 10 * k, { knock = 18, up = 14, stun = 0.6, fx = item.fx, bag = rec })
						S.say(me + UP * 6, "MANEGGIARE CON CURA!", cR, 1)
						st.stuck = false
						local p0 = back.Position
						st.tag = p0
						S.anim(0.6, function(a)
							st.tag = p0 + UP * (a * 8)
						end)
					end },
					{ 2.6, function()
						S.fade(back, 0.3)
						S.fade(front, 0.3)
					end },
				})
			end, "pacco fragile")
		end,
	}
end
