-- PACCO FRAGILE (stella M, bomb): il pacco che si rompe appena tocca terra resta. In piu' dai cocci vola via
-- la grande ETICHETTA rossa "FRAGILE" e si appiccica addosso al nemico: "ETICHETTATO!". Adesso il fragile
-- e' LUI: diventa tutto lucido come vetro e trema ("SONO DI VETRO?!", il cerchio e' l'avviso). Dal cielo
-- scende piano piano, dondolando, un minuscolo truciolo da imballaggio... "tic." e il nemico va in mille
-- pezzi di luce: "CRAAASH!", sbalzato via (tranquilli, si ricompone subito). "MANEGGIARE CON CURA!"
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
				local L = 3.2
				local back = S.part({ size = Vector3.new(3.2, 1.8, 0.12), color = cR, life = L })
				local front = S.part({ size = Vector3.new(2.8, 1.4, 0.14), color = WHITE, life = L })
				local glass = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.2), color = cR, life = L })
				local st = { pos = S.ground(spot) + UP * 2, stuck = false, gone = false }
				S.loop(function()
					if not back.Parent then
						return false
					end
					local p = st.pos
					if st.stuck and not st.gone and e and e.alive then
						p = G.pos(e) + UP * 0.6
					end
					local face = G.flatDir(p, me)
					if face.Magnitude < 0.1 then
						face = -dir
					end
					local cf = S.face(p + face * 1.2, face)
					back.CFrame = cf
					front.CFrame = cf * CFrame.new(0, 0, -0.03)
					glass.CFrame = cf * CFrame.new(-0.9, 0, -0.1)
					return true
				end, L)
				S.warn(P, 2.6, 0.7, c)
				local from = st.pos
				S.anim(0.45, function(a)
					st.pos = from:Lerp(P + UP * 3, a) + UP * math.sin(a * math.pi) * 4
				end)
				S.seq({
					{ 0.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.stuck = true
						S.say(back, "FRAGILE", cR, 2)
						S.show("label", P + UP * 7, { tx = "ETICHETTATO!", c = cR, size = 1 })
						S.hit(u, P, 2.6, 2 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = rec })
					end },
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						if e and e.alive then
							P = S.ground(G.pos(e))
							S.show("tint", e, { c = GLASS, dur = 1.4 })
							S.show("glyphs", e, { tx = "/\\", c = GLASS, n = 6 })
						end
						S.say(P + UP * 6, "SONO DI VETRO?!", GLASS, 1)
						S.warn(P, 3.2, 1.25, GLASS)
						-- il truciolo minuscolo che scende dondolando
						local bit = S.part({ size = Vector3.new(0.5, 0.2, 0.8), color = WHITE, life = 1.4 })
						local top = P + UP * 14
						S.anim(1.2, function(a)
							if bit.Parent then
								local sw = math.sin(a * math.pi * 5) * 1.5
								bit.CFrame = CFrame.new(top:Lerp(P + UP * 4.5, a) + Vector3.new(sw, 0, 0)) * CFrame.Angles(0, a * 6, sw * 0.4)
							end
						end, function()
							S.remove(bit)
						end)
					end },
					{ 1.9, function()
						S.show("label", P + UP * 5, { tx = "tic.", c = WHITE, size = 0.5 })
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.gone = true
						S.show("label", P + UP * 9, { tx = "CRAAASH!", c = GLASS, size = 1.5 })
						S.show("props", P + UP * 3, { c = GLASS, mode = "wedge", n = 14 })
						S.show("sparkle", P + UP * 3, { c = GLASS, n = 8 })
						S.fx("pop", { c = GLASS, pos = P + UP * 3, r = 4 })
						S.shake(P, 0.4)
						S.hit(u, P, 3.2, 10 * k, { knock = 22, up = 16, stun = 0.5, fx = item.fx, bag = rec })
						S.say(me + UP * 6, "MANEGGIARE CON CURA!", cR, 1)
						local p0 = back.Position
						st.stuck = false
						S.anim(0.6, function(a)
							st.pos = p0 + UP * (a * 8)
						end)
					end },
					{ 2.6, function()
						S.fade(back, 0.3)
						S.fade(front, 0.3)
						S.fade(glass, 0.3)
					end },
				})
			end, "pacco fragile")
		end,
	}
end
