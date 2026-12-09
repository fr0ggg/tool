-- PONTE DI SPAGHETTI (stella O, build): il ponticello di spaghetti crudi si monta come sempre. In piu'
-- sopra la testa del nemico si fa la PROVA DI CARICO della fiera della scienza: due pile di libri ai lati
-- e in mezzo un ponte di spaghetti. Cadono i pesi uno sopra l'altro, "1 KG... REGGE!", "2 KG... REGGE
-- ANCORA!", e il ponte si piega sempre di piu'. Arriva il "10 KG": "CRIC... CRAC..." (il cerchio e'
-- l'avviso) e "CRACK!", gli spaghetti si spezzano e pesi e pasta cruda gli piovono addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PASTA = Color3.fromRGB(245, 215, 120)
	local IRON = Color3.fromRGB(90, 95, 105)
	local BOOKS = { Color3.fromRGB(200, 60, 60), Color3.fromRGB(60, 110, 200) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PASTA
			local c = G.fxColor(item.fx, cP)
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
				local H, W = 5.5, 4
				local L = 3.3
				for s = -1, 1, 2 do
					for j = 1, 2 do
						S.part({ size = Vector3.new(2.2, H / 2, 1.6), color = BOOKS[j], life = L, cf = S.face(P + side * s * (W + 1) + UP * (H / 4 + (j - 1) * H / 2), d) })
					end
				end
				local strands = {}
				for i = 1, 6 do
					strands[i] = S.part({ shape = "Cylinder", size = Vector3.new(W, 0.18, 0.18), color = cP, life = L })
				end
				local wts = {}
				local WS = { 0.9, 1.2, 2 }
				for i = 1, 3 do
					wts[i] = { p = S.part({ shape = "Cylinder", size = Vector3.new(WS[i] * 0.7, WS[i] * 1.4, WS[i] * 1.4), color = IRON, mat = "Metal", transp = 1, life = L }), y = 10, on = false }
				end
				-- sag = piega del ponte (0..1), fall = caduta finale dei pesi
				local st = { sag = 0, shake = 0, fall = 0 }
				S.loop(function(dt, t)
					if not strands[1].Parent then
						return false
					end
					local th = st.sag * 0.55 + math.sin(t * 45) * 0.03 * st.shake
					for s = -1, 1, 2 do
						local outer = P + side * s * W + UP * H
						local f = -side * s * math.cos(th) - UP * math.sin(th)
						for j = 1, 3 do
							local mid = outer + f * (W / 2) + d * ((j - 2) * 0.3)
							strands[(s + 1) / 2 * 3 + j].CFrame = CFrame.lookAt(mid, mid + f) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end
					local cy = H - W * math.sin(math.min(th, 0.55))
					local stack = 0
					for i = 1, 3 do
						local w = wts[i]
						if w.on then
							local y = (cy + stack + WS[i] * 0.35 + w.y) * (1 - st.fall) + (WS[i] * 0.35 + (i - 1) * 0.6) * st.fall
							w.p.CFrame = CFrame.new(P + UP * y) * CFrame.Angles(0, 0, math.pi / 2)
							stack = stack + WS[i] * 0.7
						end
					end
					return true
				end, L)
				S.say(P + UP * (H + 3), "PROVA DI CARICO!", cP, 0.7)
				local texts = { { "1 KG", "REGGE!" }, { "2 KG", "REGGE ANCORA!" }, { "10 KG", "CRIC... CRAC..." } }
				for i = 1, 3 do
					G.after(0.2 + (i - 1) * 0.5, function()
						if not S.alive(rec) then
							return
						end
						local w = wts[i]
						w.on = true
						w.p.Transparency = 0
						S.anim(0.25, function(a)
							w.y = 10 * (1 - a * a)
						end, function()
							st.sag = i * 0.3
							st.shake = i == 3 and 1 or 0
							S.show("label", P + UP * (H + 2 + i), { tx = texts[i][1], c = IRON, size = 0.7 + i * 0.15 })
							S.say(P + UP * (H + 4), texts[i][2], cP, 0.45)
							S.fx("thud", { pos = P + UP * H, r = 1.5 })
						end)
					end, "ponte peso")
				end
				S.seq({
					{ 1.3, function()
						if S.alive(rec) then
							S.warn(P, 3.6, 0.85, c)
						end
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0
						S.anim(0.15, function(a)
							st.sag = 0.9 + a * 1.6
							st.fall = a
						end)
						S.show("label", P + UP * 7, { tx = "CRACK!", c = cP, size = 1.4 })
						S.show("props", P + UP * 3, { mode = "cyl", c = cP, n = 14, size = 0.25 })
						S.shake(P, 0.4)
						S.hit(u, P, 3.6, 11 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						S.say(P + UP * 5, "TROPPO CRUDI!", cP, 0.5)
						for i = 1, 6 do
							S.fade(strands[i], 0.4)
						end
						for i = 1, 3 do
							S.fade(wts[i].p, 0.5)
						end
					end },
				})
			end, "ponte_spaghetti")
		end,
	}
end
