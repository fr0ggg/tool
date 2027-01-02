-- CODICE (stella G, trappola): le righe di codice in corto circuito si piazzano come sempre. In piu' attorno
-- al nemico piu' vicino compare un anello di blocchetti verdi luminosi e sopra di lui la scritta "while true
-- do": un bit di luce comincia a girare nell'anello, sempre piu' veloce (il cerchio d'avviso). Il ciclo non
-- finisce mai e la memoria scoppia: "STACK OVERFLOW!", i blocchetti schizzano via e chi c'e' resta in tilt.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 255, 120)
	local DARK = Color3.fromRGB(15, 25, 15)
	local WHITE = Color3.fromRGB(230, 255, 235)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cg = item.colors[1] or GREEN
			local cd = item.colors[2] or DARK
			local c = G.fxColor(item.fx, cg)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local R = 5
				local blocks = {}
				for i = 1, N do
					blocks[i] = S.part({ size = Vector3.new(1, 1, 1), color = (i % 2 == 0) and cd or cg, neon = i % 2 == 1, life = 2.6 })
				end
				local bit = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = WHITE, neon = true, life = 1.4 })
				S.show("label", P + UP * 7, { tx = "while true do", c = cg, size = 0.8 })
				S.show("screen", P + UP * 5, { tx = "LOOP_LOOP_LOOP", c = cg, dur = 1.2 })
				S.warn(P, R, 1.2, c)
				local st = { ang = 0, boom = false }
				S.loop(function(dt, t)
					if not blocks[1].Parent or st.boom then
						return false
					end
					st.ang = st.ang + dt * (2 + t * t * 9)
					for i = 1, N do
						local a = (i - 1) / N * math.pi * 2 + t * 0.6
						local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * (1 + math.sin(t * 6 + i) * 0.2)
						blocks[i].CFrame = CFrame.new(p) * CFrame.Angles(t * 2, a, 0)
					end
					if bit.Parent then
						bit.CFrame = CFrame.new(P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R + UP * 2)
					end
					return S.alive(rec)
				end, 2)
				G.after(1.2, function()
					st.boom = true
					S.remove(bit)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "STACK OVERFLOW!", c = WHITE, size = 1.2 })
					S.show("glyphs", P + UP * 2, { tx = "01", c = cg, n = 16, mode = "burst", dur = 1 })
					S.fx("blast", { c = c, pos = P + UP, r = R })
					local _, list = S.hit(u, P, R, 11 * k, { knock = 30, stun = 1, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.show("glitch", list[j].u, { c = cg, dur = 1 })
					end
					for i = 1, N do
						local b = blocks[i]
						if b.Parent then
							local out = S.ground(P + (b.Position - P) * 2.2)
							S.fly(b, b.Position, out + UP * 0.5, 0.5, 4, function()
								S.fade(b, 0.4)
							end, 1)
						end
					end
					S.say(P + UP * 3, "RIAVVIO IN CORSO...", cg, 1)
				end, "codice")
			end, "codice")
		end,
	}
end
