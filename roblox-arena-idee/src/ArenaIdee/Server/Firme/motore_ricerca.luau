-- MOTORE DI RICERCA (stella O, strike): il colpo dall'alto che trova il nemico resta. In piu' in cielo si
-- apre una BARRA DI RICERCA gigante che scrive da sola "DOVE SEI?", mentre una lente d'ingrandimento
-- spazza l'arena col suo fascio di luce: "CERCO...". La luce si ferma sul nemico (il cerchio e' l'avviso):
-- "1° RISULTATO!". Dalla barra si stacca il tasto INVIO, enorme, che vola e gli piomba addosso: "INVIO!".
-- La barra chiede ancora: "ALTRI RISULTATI?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local BLUE = Color3.fromRGB(70, 150, 255)
	local KEY = Color3.fromRGB(215, 220, 230)
	local GLASS = Color3.fromRGB(190, 230, 255)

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
			local cA = item.colors[1] or BLUE
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cA)
			local L = 3.8
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local U = S.ground(G.pos(u))
				local face = G.flatDir(P, U)
				if face.Magnitude < 0.1 then
					face = -dir
				end
				local right = Vector3.new(-face.Z, 0, face.X)
				local B = U:Lerp(P, 0.5) + UP * 13
				local bcf = CFrame.lookAt(B, B + face)
				local bar = S.part({ size = Vector3.new(14, 2.6, 0.6), color = cA, neon = true, life = L, cf = bcf })
				S.part({ size = Vector3.new(13.4, 2, 0.7), color = cW, life = L, cf = bcf })
				local keys = {
					S.part({ size = Vector3.new(2.6, 1.4, 1.2), color = KEY, life = L }),
					S.part({ size = Vector3.new(1.3, 2.8, 1.2), color = KEY, life = L }),
				}
				local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.4, 3.4), color = GLASS, transp = 0.4, life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.9, 3.9), color = Color3.fromRGB(60, 60, 70), life = L })
				local handle = S.part({ size = Vector3.new(0.6, 0.6, 3), color = Color3.fromRGB(120, 70, 40), life = L })
				local beam = S.part({ shape = "Cylinder", size = Vector3.new(7, 3, 3), color = c, neon = true, transp = 0.6, life = L })
				local st = { spot = P + Vector3.new(9, 0, 0), keyPos = nil }
				S.loop(function(dt, t)
					if not lens.Parent then
						return false
					end
					local Lp = st.spot + UP * 7.5
					local flat = CFrame.new(Lp) * CFrame.Angles(0, 0, math.pi / 2)
					lens.CFrame = flat
					rim.CFrame = flat * CFrame.new(0.05, 0, 0)
					handle.CFrame = CFrame.lookAt(Lp, Lp + right) * CFrame.new(0, 0, -3.2)
					beam.CFrame = CFrame.new(st.spot + UP * 3.6) * CFrame.Angles(0, 0, math.pi / 2)
					beam.Transparency = 0.55 + math.sin(t * 20) * 0.1
					local kp = st.keyPos and CFrame.lookAt(st.keyPos, st.keyPos + face) or (bcf * CFrame.new(-5.6, 0, -0.9))
					keys[1].CFrame = kp * CFrame.new(-0.4, -0.5, 0)
					keys[2].CFrame = kp * CFrame.new(0.6, 0, 0)
					return true
				end, L)
				local words = { "D", "DOVE", "DOVE SE", "DOVE SEI?" }
				for i = 1, 4 do
					G.after((i - 1) * 0.22, function()
						S.say(bar, words[i], cA, i == 4 and 0.9 or 0.25)
					end, "barra scrive")
				end
				S.say(lens, "CERCO...", cW, 0.9)
				S.anim(1.0, function(a)
					local r = 9 * (1 - a)
					st.spot = P + Vector3.new(math.cos(a * 9) * r, 0, math.sin(a * 9) * r)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.spot = P
					S.warn(P, 4, 0.85, c)
					S.show("label", P + UP * 6, { tx = "1° RISULTATO!", c = cA, size = 1.1 })
					local from = keys[2].Position
					G.after(0.15, function()
						S.anim(0.65, function(a)
							st.keyPos = from:Lerp(P + UP * 1.5, a) + UP * math.sin(a * math.pi) * 4
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 7.5, { tx = "INVIO!", c = cW, size = 1.4 })
							S.fx("thud", { pos = P, r = 4 })
							S.shake(P, 0.7)
							S.hit(u, P, 4, 10 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = rec })
						end)
					end, "tasto invio")
				end)
				G.after(2.4, function()
					S.say(bar, "ALTRI RISULTATI?", cA, 0.8)
					S.fade(beam, 0.4)
					S.fade(lens, 0.6)
					S.fade(rim, 0.6)
					S.fade(handle, 0.6)
				end, "barra chiede")
			end, "motore ricerca")
		end,
	}
end
