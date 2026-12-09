-- STAMPANTE 3D (stella L, build): il fortino stampato in pochi secondi resta. In piu' sopra il nemico si monta
-- un portale con l'ugello che scalda: "STAMPA IN CORSO...". L'ugello gira tondo tondo e gli stampa attorno
-- una TORRE di plastica, uno strato dopo l'altro (il cerchio e' l'avviso, dentro si va piano). Ma a meta'
-- la torre si storce: "ERRORE DI STAMPA!" e crolla in un groviglio di SPAGHETTI DI PLASTICA che lo
-- travolgono e lo lasciano impigliato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 240)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local NL = 8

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cO = item.colors[2] or ORANGE
			local c = G.fxColor(item.fx, cO)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local R = 3.4
				local L = 3.4
				local TOP = 7.5
				-- il portale: due colonne, la trave e l'ugello
				for s = -1, 1, 2 do
					S.part({ size = Vector3.new(0.5, TOP, 0.5), color = cW, mat = "Metal", life = L, cf = CFrame.new(P + Vector3.new(s * (R + 1.2), TOP / 2, 0)) })
				end
				S.part({ size = Vector3.new(2 * R + 3, 0.5, 0.6), color = cW, mat = "Metal", life = L, cf = CFrame.new(P + UP * TOP) })
				local nozzle = S.part({ size = Vector3.new(0.8, 1, 0.8), color = cO, life = L })
				local hot = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(255, 80, 40), neon = true, life = L })
				local layers = {}
				local st = { ang = 0, h = 0.3, wob = 0 }
				S.loop(function(dt, t)
					if not nozzle.Parent then
						return false
					end
					local np = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R + UP * (st.h + 0.8)
					nozzle.CFrame = CFrame.new(np)
					hot.CFrame = CFrame.new(np - UP * 0.6)
					for i = 1, #layers do
						local ly = layers[i]
						if ly.Parent and st.wob > 0 then
							local off = Vector3.new(math.sin(t * 9 + i * 0.7), 0, math.cos(t * 7 + i)) * st.wob * (i / NL) * 0.9
							ly.CFrame = CFrame.new(P + UP * (0.3 + (i - 1) * 0.6) + off) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(P + UP * (TOP + 2), "STAMPA IN CORSO...", cO, 0.9)
				S.warn(P, R + 1, 2.1, c)
				S.anim(1.3, function(a)
					st.ang = a * math.pi * 2 * NL
					st.h = 0.3 + a * 0.6 * NL
				end)
				for i = 1, NL do
					G.after(0.16 * i, function()
						if not S.alive(rec) then
							return
						end
						layers[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.55, 2 * R, 2 * R), color = (i % 2 == 0) and cO or cW, transp = 0.35, life = L - 0.16 * i, cf = CFrame.new(P + UP * (0.3 + (i - 1) * 0.6)) * CFrame.Angles(0, 0, math.pi / 2) })
					end, "stampante_3d strato")
				end
				S.seq({
					{ 0.75, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, R + 0.6, 0, { knock = 0, slow = 1.2, bag = rec })
						end
					end },
					{ 1.45, function()
						S.show("glitch", nozzle, { c = cO, dur = 0.6 })
						S.show("label", P + UP * (TOP + 1), { tx = "ERRORE DI STAMPA!", c = Color3.fromRGB(255, 60, 60), size = 1.1 })
						S.anim(0.6, function(a)
							st.wob = a * 2.5
						end)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						for i = 1, #layers do
							if layers[i] and layers[i].Parent then
								local a = i * 2.4
								local out = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R + 2) + UP * 0.4
								S.fly(layers[i], layers[i].Position, out, 0.35, 2)
								S.fade(layers[i], 0.5)
							end
						end
						-- il groviglio di spaghetti di plastica
						for i = 1, 6 do
							local a = i * 1.05
							local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (0.6 + (i % 3) * 1.1) + UP * 0.3
							local sp = S.part({ size = Vector3.new(0.25, 0.25, 3 + (i % 2)), color = (i % 2 == 0) and cO or cW, neon = true, life = 1.6, cf = CFrame.new(q) * CFrame.Angles(0.3 * (i % 3), a * 1.7, 0.4) })
							S.fade(sp, 1.5)
						end
						S.show("label", P + UP * 6, { tx = "SPAGHETTI DI PLASTICA!", c = cO, size = 1.1 })
						S.fx("poof", { c = cW, pos = P + UP * 2, r = R + 1 })
						S.hit(u, P, R + 1, 12 * k, { knock = 10, up = 6, slow = 2.5, fx = item.fx, bag = rec })
						S.fade(nozzle, 0.3)
						S.fade(hot, 0.3)
					end },
				})
			end, "stampante_3d")
		end,
	}
end
