-- ALLARME DELL'AUTO (stella Q, build): l'auto parcheggiata che strilla senza sosta resta. In piu' accanto al
-- nemico spunta una macchinina giocattolo che prova TUTTE le suonerie del suo allarme, una dopo l'altra:
-- "UIII-UUU!" (un'onda che si allarga), "PIO-PIO-PIO!" (saltella sulle molle), "BLIP-BLIP!" (le frecce
-- lampeggiano e fanno girare la testa). Ogni suoneria ha il suo cerchio. Poi "BIP BIP.", si spegne, silenzio...
-- e all'improvviso un ultimo "UEEEEEE!" fortissimo che fa saltare tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AMBER = Color3.fromRGB(255, 170, 40)
	local OFF = Color3.fromRGB(90, 70, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[1] or Color3.fromRGB(220, 40, 40)
				local cS = item.colors[2] or Color3.fromRGB(200, 205, 215)
				local c = G.fxColor(item.fx, cR)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local C = S.ground(P - d * 4)
				local L = 4.3
				local car = S.prop("car", "car", { cR, cS }, 3)
				S.remove(car, L)
				local lights = {}
				for j = 1, 2 do
					lights[j] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = OFF, life = L })
				end
				local st = { hop = 0, tilt = 0, blink = 0, s = 0.1 }
				S.loop(function(dt, t)
					if not car.Parent then
						return false
					end
					local cf = S.face(C + UP * st.hop, side) * CFrame.Angles(0, 0, st.tilt)
					S.place(car, cf)
					for j = 1, 2 do
						lights[j].CFrame = cf * CFrame.new((j == 1) and -1.2 or 1.2, 3.1, 0)
						local on = st.blink > 0 and math.floor(t * st.blink) % 2 == (j - 1)
						lights[j].Color = on and AMBER or OFF
						lights[j].Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
					end
					return S.alive(rec)
				end, L)
				S.fx("spawn", { c = cR, pos = C, r = 3 })
				local function alive()
					return S.alive(rec) and u.alive and car.Parent
				end
				S.seq({
					-- 1) la sirena: onda che si allarga
					{ 0.3, function()
						st.blink = 4
						S.say(C + UP * 5, "UIII-UUU!", cR, 0.6)
						S.warn(C, 6, 0.65, c)
					end },
					{ 0.95, function()
						if not alive() then
							return
						end
						S.show("ring", C + UP, { c = cR, r = 6 })
						S.hit(u, C, 6, 3 * k, { knock = 10, fx = item.fx, bag = rec })
					end },
					-- 2) il cinguettio: saltella sulle molle
					{ 1.05, function()
						S.say(C + UP * 5, "PIO-PIO-PIO!", AMBER, 0.6)
						S.warn(C, 6, 0.6, c)
						S.anim(0.75, function(a)
							st.hop = math.abs(math.sin(a * math.pi * 3)) * 1.8
						end)
					end },
					{ 1.65, function()
						if not alive() then
							return
						end
						S.fx("thud", { pos = C, r = 4 })
						S.hit(u, C, 6, 3 * k, { knock = 4, up = 6, fx = item.fx, bag = rec })
					end },
					-- 3) le frecce: girano la testa
					{ 1.85, function()
						st.blink = 14
						S.say(C + UP * 5, "BLIP-BLIP!", AMBER, 0.5)
						S.warn(C, 6, 0.55, c)
						S.anim(0.5, function(a)
							st.tilt = math.sin(a * math.pi * 6) * 0.12
						end)
					end },
					{ 2.4, function()
						if not alive() then
							return
						end
						S.show("glyphs", C + UP * 3, { tx = "?!", c = AMBER, n = 6, mode = "spin" })
						local n, list = S.hit(u, C, 6, 2 * k, { knock = 0, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "confuse", 1.2, 1, u)
						end
					end },
					-- 4) spenta... o forse no
					{ 2.55, function()
						st.blink = 0
						st.tilt = 0
						S.say(C + UP * 4, "BIP BIP.", cS, 0.5)
					end },
					{ 2.95, function()
						S.say(C + UP * 4, "...", cS, 0.4)
						S.warn(C, 7, 0.6, c)
					end },
					{ 3.55, function()
						if not alive() then
							return
						end
						st.blink = 20
						S.show("label", C + UP * 7, { tx = "UEEEEEE!", c = cR, size = 1.5 })
						S.show("ring", C + UP, { c = AMBER, r = 7 })
						S.shake(C, 0.6)
						S.hit(u, C, 7, 8 * k, { knock = 18, up = 12, stun = 0.3, fx = item.fx, bag = rec })
					end },
					{ 3.85, function()
						S.fade(car, 0.3)
						for j = 1, 2 do
							S.fade(lights[j], 0.3)
						end
					end },
				})
			end, "allarme_auto")
		end,
	}
end
