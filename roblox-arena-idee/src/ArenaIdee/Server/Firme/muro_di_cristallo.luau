-- MURO DI CRISTALLO (stella M, build): il muro di cristallo durissimo resta. In piu' arriva una seconda
-- LASTRA di cristallo con l'adesivo rosso "FRAGILE!" che cammina da sola su due gambette, di traverso come
-- quando si porta un vetro in trasloco. Si ferma accanto al nemico e si appanna tutta, "HAAAH...": un dito
-- invisibile ci disegna sopra un OMINO stilizzato, che si stacca dal vetro, va a dargli tre calci negli stinchi
-- (il cerchio e' l'avviso) e poi torna di corsa dentro la lastra, mentre la condensa sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(215, 200, 255)
	local RED = Color3.fromRGB(230, 50, 60)
	local LEG = Color3.fromRGB(120, 110, 150)
	local FOG = Color3.fromRGB(245, 245, 250)
	local INK = Color3.fromRGB(60, 70, 110)
	local SC = 1.5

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or GLASS)
			local W, Hh = 5, 6
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local H0 = P + side * 4
				local L = 3.6
				local pane = S.part({ size = Vector3.new(W, Hh, 0.4), color = c, mat = "Glass", transp = 0.35, life = L })
				local fog = S.part({ size = Vector3.new(W - 0.3, Hh - 0.3, 0.1), color = FOG, transp = 1, life = L })
				local tag = S.part({ size = Vector3.new(1.8, 0.8, 0.45), color = RED, life = L })
				local legs = { S.part({ size = Vector3.new(0.35, 1.3, 0.35), color = LEG, life = L }), S.part({ size = Vector3.new(0.35, 1.3, 0.35), color = LEG, life = L }) }
				-- l'omino: testa, busto, braccia, due gambe (linee di condensa scura)
				local man = {
					S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.9 * SC, 0.9 * SC), color = INK, transp = 1, life = L }),
					S.part({ size = Vector3.new(0.15 * SC, 1.4 * SC, 0.1), color = INK, transp = 1, life = L }),
					S.part({ size = Vector3.new(1.5 * SC, 0.15 * SC, 0.1), color = INK, transp = 1, life = L }),
					S.part({ size = Vector3.new(0.15 * SC, 1.3 * SC, 0.1), color = INK, transp = 1, life = L }),
					S.part({ size = Vector3.new(0.15 * SC, 1.3 * SC, 0.1), color = INK, transp = 1, life = L }),
				}
				local st = { at = H0 + side * 8, step = 0, fog = 1, mpos = nil, kick = 0, walk = 0 }
				S.loop(function()
					if not pane.Parent then
						return false
					end
					local center = st.at + UP * (1.3 + Hh / 2)
					local cf = CFrame.lookAt(center, center - d)
					pane.CFrame = cf
					fog.CFrame = cf * CFrame.new(0, 0, -0.26)
					fog.Transparency = st.fog
					tag.CFrame = cf * CFrame.new(1.4, 1.8, -0.25)
					for i = 1, 2 do
						local lift = math.max(0, math.sin(st.step + (i - 1) * math.pi)) * 0.5
						legs[i].CFrame = CFrame.new(st.at + side * ((i == 1) and 1.5 or -1.5) + UP * (0.65 + lift))
					end
					-- l'omino: sul vetro o a spasso
					local hip = st.mpos or (center + UP * -0.3 - d * 0.3)
					local sf = CFrame.lookAt(hip, hip - d)
					local sw = math.sin(st.walk) * 0.4
					man[1].CFrame = sf * CFrame.new(0, 2.15 * SC, 0) * CFrame.Angles(0, math.pi / 2, 0)
					man[2].CFrame = sf * CFrame.new(0, 1 * SC, 0)
					man[3].CFrame = sf * CFrame.new(0, 1.3 * SC, 0) * CFrame.Angles(0, 0, sw * 0.5)
					man[4].CFrame = sf * CFrame.Angles(0, 0, -0.35 - sw) * CFrame.new(0, -0.6 * SC, 0)
					man[5].CFrame = sf * CFrame.Angles(0, 0, 0.35 + sw - st.kick) * CFrame.new(0, -0.6 * SC, 0)
					return true
				end, L)
				S.say(tag, "FRAGILE!", RED, 0.8)
				-- cammina di traverso fino accanto al nemico
				local a0 = st.at
				S.anim(0.7, function(a)
					st.at = a0:Lerp(H0, a)
					st.step = a * 16
				end)
				local function manVis(t)
					for i = 1, #man do
						man[i].Transparency = t
					end
				end
				S.seq({
					{ 0.75, function()
						S.show("label", H0 + UP * 8, { tx = "HAAAH...", c = FOG, size = 0.9 })
						S.anim(0.3, function(a)
							st.fog = 1 - 0.75 * a
						end)
					end },
					{ 1.05, function()
						-- il dito invisibile disegna l'omino, un tratto alla volta
						for i = 1, #man do
							G.after((i - 1) * 0.08, function()
								if man[i].Parent then
									man[i].Transparency = 0
								end
							end, "muro tratto")
						end
						S.say(pane, "UN OMINO!", INK, 0.6)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- si stacca dal vetro e corre dal nemico
						S.warn(P, 2.8, 0.75, c)
						local from = st.at + UP * (1.3 + Hh / 2) + UP * -0.3 - d * 0.3
						local to = P + side * 1.4 + UP * 1.1 * SC
						S.anim(0.5, function(a)
							st.mpos = from:Lerp(to, a) - d * (1.5 * math.sin(a * math.pi))
							st.walk = a * 14
						end)
					end },
				})
				local words = { "TIC!", "TOC!", "STINCO!" }
				for i = 1, 3 do
					G.after(2.1 + (i - 1) * 0.35, function()
						if not (S.alive(rec) and u.alive and pane.Parent) then
							return
						end
						if i == 2 then
							S.warn(P, 3, 0.6, c)
						end
						S.anim(0.2, function(a)
							st.kick = 1.3 * math.sin(a * math.pi)
						end)
						S.show("label", P + UP * 4, { tx = words[i], c = INK, size = (i == 3) and 1.2 or 0.8 })
						if i < 3 then
							S.hit(u, P, 3, 4 * k, { knock = 4, stun = 0.25, fx = item.fx, bag = rec })
						else
							S.hit(u, P, 3, 6 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
						end
					end, "muro calcio")
				end
				G.after(2.95, function()
					-- l'omino torna di corsa nel vetro e la condensa sparisce
					local from = st.mpos or H0
					local to = st.at + UP * (1.3 + Hh / 2) + UP * -0.3 - d * 0.3
					S.anim(0.35, function(a)
						st.mpos = from:Lerp(to, a)
						st.walk = a * 12
					end, function()
						manVis(1)
						S.anim(0.2, function(a)
							st.fog = 0.25 + 0.75 * a
						end)
						S.fade(pane, 0.3)
						S.fade(tag, 0.3)
						S.fade(legs[1], 0.3)
						S.fade(legs[2], 0.3)
					end)
				end, "muro ritorno")
			end, "muro di cristallo")
		end,
	}
end
