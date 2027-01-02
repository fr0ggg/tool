-- CIBO ALIENO (stella R, throw): la gelatina verde che schizza e appiccica resta. In piu' arrivano tre
-- budini alieni con le antenne e gli occhietti (verde, viola e rosa) che saltellano tremolando e litigano
-- su chi va mangiato per primo: "IO PRIMA!", "NO, IO!", "MANGIA ME!". Alla fine viola e rosa si mettono
-- d'accordo: si piazzano ai lati e allungano la loro gelatina come l'elastico di una FIONDA. Il
-- budino verde ci salta in mezzo, l'elastico si tira indietro tremando (il cerchio e' l'avviso)... "VAI!":
-- vola sul nemico, "SPLOT!", e lo lascia tutto appiccicoso. "SAPORE DI GALASSIA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = {
		Color3.fromRGB(110, 255, 90),
		Color3.fromRGB(170, 90, 255),
		Color3.fromRGB(255, 120, 200),
	}
	local EYE = Color3.fromRGB(250, 250, 250)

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
			local cols = { item.colors[1] or COLS[1], item.colors[2] or COLS[2], COLS[3] }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = d:Cross(UP)
				-- la fionda sta 8 passi prima del nemico, verso chi la lancia
				local B = P - d * 8 + UP * 1.1
				local S0 = S.ground(G.pos(u) + d * 2) + UP * 1.1
				local L = 3.6
				local pud = {}
				for i = 1, 3 do
					pud[i] = {
						body = S.part({ size = Vector3.new(2.4, 2, 2.4), color = cols[i], transp = 0.2, mat = "Glass", life = L }),
						stalk = S.part({ size = Vector3.new(0.15, 1.1, 0.15), color = cols[i], life = L }),
						tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cols[i], neon = true, life = L }),
						eye = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = EYE, life = L }),
						pos = S0 + side * (i - 2) * 2.6,
						hop = 0,
					}
				end
				local band = {
					S.part({ size = Vector3.new(0.6, 0.6, 1), color = cols[2], transp = 0.35, mat = "Glass", life = L }),
					S.part({ size = Vector3.new(0.6, 0.6, 1), color = cols[3], transp = 0.35, mat = "Glass", life = L }),
				}
				-- pull = quanto e' tirato l'elastico, sling = la fionda e' montata, wob = tremolio
				local st = { pull = 0, sling = false, wob = 0.12 }
				S.loop(function(dt, t)
					if not pud[1].body.Parent then
						return false
					end
					for i = 1, 3 do
						local p = pud[i]
						local C = p.pos + UP * p.hop
						local s = math.sin(t * 13 + i * 1.7) * st.wob
						p.body.Size = Vector3.new(2.4 * (1 + s), 2 * (1 - s), 2.4 * (1 + s))
						local cf = CFrame.fromMatrix(C, side, UP)
						p.body.CFrame = cf
						p.stalk.CFrame = cf * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, 0, s)
						p.tip.CFrame = cf * CFrame.new(-0.6 * s, 2.05, 0)
						p.eye.CFrame = CFrame.new(C + UP * 0.3 - d * 1.15)
					end
					local K = B - d * st.pull
					for j = 1, 2 do
						local a = pud[j + 1].pos + UP * 0.3
						local len = (K - a).Magnitude
						band[j].Transparency = st.sling and 0.35 or 1
						band[j].Size = Vector3.new(0.6, 0.6 - 0.25 * math.min(1, st.pull / 3.5), math.max(0.2, len))
						band[j].CFrame = CFrame.lookAt((a + K) / 2, K)
					end
					return true
				end, L)
				S.say(pud[1].body, "BLOB! BLEB! BLUB!", cols[2], 0.6)
				local function hopTo(i, to, t, hh)
					local from = pud[i].pos
					S.anim(t, function(a)
						pud[i].pos = from:Lerp(to, a)
						pud[i].hop = math.abs(math.sin(a * math.pi * (hh or 1))) * 2.5
					end)
				end
				hopTo(1, B - d * 4, 0.7, 3)
				hopTo(2, B + side * 2.4, 0.75, 3)
				hopTo(3, B - side * 2.4, 0.8, 3)
				local function shout(i, at, txt)
					G.after(at, function()
						S.say(pud[i].body, txt, cols[i], 0.4)
						S.anim(0.25, function(a)
							pud[i].hop = math.sin(a * math.pi) * 1.8
						end)
					end, "cibo alieno lite")
				end
				shout(1, 0.85, "IO PRIMA!")
				shout(2, 1.05, "NO, IO!")
				shout(3, 1.25, "MANGIA ME!")
				S.seq({
					{ 1.45, function()
						S.say(pud[2].body, "VAI TU!", cols[2], 0.5)
						st.sling = true
						hopTo(1, B, 0.25)
						S.warn(P, 4.2, 0.95, c)
					end },
					{ 1.7, function()
						S.say(pud[1].body, "TIRA, TIRA...", cols[1], 0.5)
						st.wob = 0.22
						S.anim(0.55, function(a)
							st.pull = 3.5 * S.ease.out(a)
							pud[1].pos = B - d * st.pull
						end)
					end },
					{ 2.3, function()
						S.show("label", B + UP * 4, { tx = "VAI!", c = cols[1], size = 1.1 })
						S.anim(0.1, function(a)
							st.pull = 3.5 * (1 - a) - 1 * a
						end, function()
							S.anim(0.25, function(a)
								st.pull = -1 + a
							end)
						end)
						local from = pud[1].pos
						S.anim(0.35, function(a)
							pud[1].pos = from:Lerp(P + UP * 1.1, a)
							pud[1].hop = 7 * 4 * a * (1 - a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "SPLOT!", c = cols[1], size = 1.4 })
							S.show("props", P + UP, { mode = "ball", c = cols[1], n = 8, size = 0.5 })
							local _, list = S.hit(u, P, 4.2, 10 * k, { knock = 16, slow = 1.5, fx = item.fx, bag = rec })
							for i = 1, #(list or {}) do
								S.status(list[i].u, "glue", 1.5)
							end
							st.wob = 0.35
						end)
					end },
					{ 2.9, function()
						st.sling = false
						S.say(pud[1].body, "SAPORE DI GALASSIA!", cols[3], 0.5)
					end },
					{ 3.15, function()
						for i = 1, 3 do
							S.fade(pud[i].body, 0.35)
							S.fade(pud[i].stalk, 0.35)
							S.fade(pud[i].tip, 0.35)
							S.fade(pud[i].eye, 0.35)
						end
					end },
				})
			end, "cibo alieno")
		end,
	}
end
