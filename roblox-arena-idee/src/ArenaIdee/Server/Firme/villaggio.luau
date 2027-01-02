-- VILLAGGIO (stella T, strike): il paesino che piove dal cielo casetta dopo casetta resta. In piu' attorno al
-- nemico spunta da terra un BORGO di cinque casette in cerchio, tutte con le persiane chiuse. Nel paese le
-- notizie corrono: una persiana si apre, "PSST...", e la novita' vola di finestra in finestra, "HAI SENTITO?",
-- "NO! DAVVERO?"... finche' l'ultima casetta grida "LO SANNO GIA' TUTTI!" (il cerchio e' l'avviso). Allora
-- tutte le persiane sbattono insieme, "SBAM!", e l'onda d'aria travolge chi sta in piazza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(240, 225, 190)
	local ROOF = Color3.fromRGB(185, 85, 60)
	local GREEN = Color3.fromRGB(60, 130, 80)
	local GLOW = Color3.fromRGB(255, 220, 120)
	local N = 5
	local RAD = 7.5
	local TALK = { "PSST...", "HAI SENTITO?", "NO! DAVVERO?", "DILLO A TUTTI!", "LO SANNO GIA' TUTTI!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cH = item.colors[1] or CREAM
			local cR = item.colors[2] or ROOF
			local c = G.fxColor(item.fx, GREEN)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.9
				local hs = {}
				for i = 1, N do
					local a = i * 2 * math.pi / N
					local H = P + Vector3.new(math.cos(a), 0, math.sin(a)) * RAD
					hs[i] = {
						cf = CFrame.lookAt(H, P),
						body = S.part({ size = Vector3.new(3.2, 3, 3), color = cH, mat = "Concrete", life = L }),
						roof = S.part({ size = Vector3.new(3.6, 2.3, 2.3), color = cR, mat = "Slate", life = L }),
						win = S.part({ size = Vector3.new(1.3, 1.3, 0.1), color = GLOW, neon = true, life = L }),
						sl = S.part({ size = Vector3.new(0.68, 1.4, 0.12), color = GREEN, mat = "Wood", life = L }),
						sr = S.part({ size = Vector3.new(0.68, 1.4, 0.12), color = GREEN, mat = "Wood", life = L }),
						y = -4,
						open = 0,
					}
				end
				S.loop(function()
					if not hs[1].body.Parent then
						return false
					end
					for i = 1, N do
						local h = hs[i]
						local cf = h.cf + UP * h.y
						h.body.CFrame = cf * CFrame.new(0, 1.5, 0)
						h.roof.CFrame = cf * CFrame.new(0, 3, 0) * CFrame.Angles(math.pi / 4, 0, 0)
						h.win.CFrame = cf * CFrame.new(0, 1.7, -1.52)
						local ang = h.open * 2.6
						h.sl.CFrame = cf * CFrame.new(-0.68, 1.7, -1.6) * CFrame.Angles(0, ang, 0) * CFrame.new(0.34, 0, 0)
						h.sr.CFrame = cf * CFrame.new(0.68, 1.7, -1.6) * CFrame.Angles(0, -ang, 0) * CFrame.new(-0.34, 0, 0)
					end
					return S.alive(rec)
				end, L)
				for i = 1, N do
					G.after((i - 1) * 0.06, function()
						S.anim(0.35, function(a)
							hs[i].y = -4 * (1 - S.ease.back(a))
						end)
					end, "villaggio spunta")
				end
				S.fx("build", { c = cH, pos = P, r = RAD })
				S.show("label", P + UP * 7, { tx = "ECCO IL BORGO!", c = cR, size = 0.9 })
				local news = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = GLOW, neon = true, transp = 1, life = L })
				local function shutters(h, to, t)
					local from = h.open
					S.anim(t, function(a)
						h.open = from + (to - from) * a
					end)
				end
				for i = 1, N do
					G.after(0.55 + (i - 1) * 0.28, function()
						if not S.alive(rec) then
							return
						end
						local h = hs[i]
						shutters(h, 1, 0.15)
						S.say(h.body, TALK[i], (i == N) and cR or cH, 0.5)
						if i < N then
							news.Transparency = 0
							S.fly(news, h.win.Position, hs[i + 1].win.Position, 0.26, 2)
						else
							news.Transparency = 1
						end
					end, "villaggio voce")
				end
				S.warn(P, 4, 1.2, c)
				S.seq({
					{ 1.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 3.5, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
						S.show("glyphs", P + UP * 4, { tx = "?!", c = GLOW, mode = "orbit", n = 5, r = 2.5 })
					end },
					{ 1.95, function()
						S.warn(P, 4.5, 0.6, c)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, N do
							shutters(hs[i], 0, 0.08)
						end
						S.show("label", P + UP * 6, { tx = "SBAM!", c = cR, size = 1.4 })
						S.show("ring", P + UP * 1, { c = cH, r = RAD })
						S.shake(P, 0.5)
						S.hit(u, P, 4.5, 10 * k, { knock = 14, up = 18, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						S.say(P + UP * 6, "BUONANOTTE, BORGO!", cH, 0.6)
						for i = 1, N do
							local h = hs[i]
							S.anim(0.5, function(a)
								h.y = -4 * a
							end)
						end
					end },
					{ 3.65, function()
						for i = 1, N do
							local h = hs[i]
							S.fade(h.body, 0.2)
							S.fade(h.roof, 0.2)
							S.fade(h.win, 0.2)
							S.fade(h.sl, 0.2)
							S.fade(h.sr, 0.2)
						end
					end },
				})
			end, "villaggio")
		end,
	}
end
