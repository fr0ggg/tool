-- DROSERA (stella N, trap): i tentacolini con le goccioline di colla restano. In piu' sotto il nemico
-- si apre una DROSERA GIGANTE a stella, sei foglie lunghe con una goccia di colla lucente in punta (il
-- cerchio e' l'avviso): "GOCCIOLINE DOLCI...". Le foglie si chiudono tutte su di lui, "ACCHIAPPATO!", e
-- lo tengono incollato mentre la pianta fa l'assaggino: "SLURP?"... "PUAH! SA DI CALZINO!". Le foglie
-- si riaprono di scatto come molle e lo rispediscono lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 50)
	local GREEN = Color3.fromRGB(90, 160, 60)
	local DEW = Color3.fromRGB(255, 230, 120)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cG = item.colors[2] or GREEN
			local c = G.fxColor(item.fx, DEW)
			local LEN = 5 * math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.4
				local st = { len = 0, curl = 0.12, wig = 0 }
				local core = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6), color = cG, mat = "Grass", life = L,
					cf = CFrame.new(P + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
				local leaf, drop = {}, {}
				for i = 1, 6 do
					leaf[i] = S.part({ size = Vector3.new(0.5, 0.35, 1), color = cR, life = L })
					drop[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, transp = 0.15, life = L })
				end
				S.loop(function(dt, t)
					if not core.Parent then
						return false
					end
					for i = 1, 6 do
						local a = i * math.pi / 3
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						local phi = st.curl + st.wig * math.sin(t * 12 + i) * 0.15
						local dr = out * math.cos(phi) + UP * math.sin(phi)
						local root = P + out * 1.2 + UP * 0.3
						local len = math.max(0.2, st.len)
						local tip = root + dr * len
						leaf[i].Size = Vector3.new(0.5, 0.35, len)
						leaf[i].CFrame = CFrame.lookAt((root + tip) / 2, tip)
						drop[i].CFrame = CFrame.new(tip + dr * 0.3)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.len = LEN * S.ease.back(a)
				end)
				S.warn(P, LEN + 0.5, 0.8, c)
				S.say(P + UP * 5, "GOCCIOLINE DOLCI...", DEW, 0.8)
				S.show("sparkle", P + UP, { c = DEW, n = 8, r = LEN })
				-- le foglie si chiudono
				G.after(0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.22, function(a)
						st.curl = 0.12 + 2.1 * S.ease.out(a)
					end, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", P + UP * 6, { tx = "ACCHIAPPATO!", c = cR, size = 1.1 })
						local _, list = S.hit(u, P, LEN * 0.8, 5 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1.5, 1, u)
						end
						st.wig = 1
					end)
				end, "drosera chiude")
				-- l'assaggino
				G.after(1.35, function()
					if S.alive(rec) then
						S.say(P + UP * 7, "SLURP?", cR, 0.6)
						S.show("glyphs", P + UP * 5, { tx = "?", c = DEW, n = 3, mode = "burst" })
					end
				end, "drosera assaggia")
				G.after(1.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(P + UP * 8, "PUAH! SA DI CALZINO!", cG, 0.9)
					S.warn(P, LEN * 0.8, 0.6, c)
					st.wig = 2
				end, "drosera puah")
				-- le foglie si riaprono di scatto e lo spediscono via
				G.after(2.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.wig = 0
					S.anim(0.12, function(a)
						st.curl = 2.22 - 2.5 * a
					end)
					S.show("label", P + UP * 6, { tx = "BOING!", c = cR, size = 1.3 })
					S.fx("pop", { pos = P + UP * 2, r = LEN, c = c })
					S.hit(u, P, LEN * 0.8, 8 * k, { knock = 42, up = 28, fx = item.fx, bag = rec })
				end, "drosera molla")
				G.after(2.9, function()
					S.anim(0.4, function(a)
						st.len = LEN * (1 - a)
					end)
					S.fade(core, 0.4)
				end, "drosera via")
			end, "drosera")
		end,
	}
end
