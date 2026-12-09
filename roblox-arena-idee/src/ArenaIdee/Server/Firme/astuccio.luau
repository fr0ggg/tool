-- ASTUCCIO (stella J, shoot): il ventaglio di matite resta. Al primo colpo e poi ogni quattro le matite
-- colorate piovono attorno al nemico e si piantano per terra a punta in giu', "TOC TOC TOC", come un
-- recinto (il cerchio e' l'avviso). Dall'alto cala l'astuccio gigante, aperto, e si chiude sopra di lui
-- con la cerniera che corre: "ZIIIP!", chiuso dentro! L'astuccio si scuote, "CLACK! CLACK!", e alla fine
-- si riapre di scatto e lo sputa fuori in aria: "PTUI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ZIP = Color3.fromRGB(250, 210, 40)
	local COLS = {
		Color3.fromRGB(230, 50, 50), Color3.fromRGB(250, 160, 30), Color3.fromRGB(250, 220, 40),
		Color3.fromRGB(60, 180, 70), Color3.fromRGB(50, 120, 230), Color3.fromRGB(150, 70, 200),
	}

	local function zipUp(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(40, 80, 200)
		local cZ = item.colors[2] or ZIP
		local c = G.fxColor(item.fx, cZ)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.3
		local R = 3
		S.warn(P, R, 1.1, c)
		local pens = {}
		for i = 1, 6 do
			local a = i * math.pi / 3
			local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
			local p = S.part({ size = Vector3.new(0.5, 3.4, 0.5), cf = CFrame.new(q + UP * 16), color = COLS[i], life = L })
			local tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.8, 0.5), cf = CFrame.new(q + UP * 14), color = Color3.fromRGB(240, 210, 160), life = L })
			pens[i] = { p, tip }
			G.after((i - 1) * 0.07, function()
				S.anim(0.3, function(t)
					local y = 16 - 14.3 * t * t
					p.CFrame = CFrame.new(q + UP * y)
					tip.CFrame = CFrame.new(q + UP * (y - 1.9))
				end)
			end, "astuccio matita")
		end
		G.after(0.5, function()
			S.show("label", P + UP * 5, { tx = "TOC TOC TOC", c = cB, size = 0.8 })
		end, "astuccio toc")
		-- l'astuccio: fondo e coperchio, con la cerniera
		local cf0 = S.face(P, d)
		local W, H, D = 8, 2.4, 8
		local bottom = S.part({ size = Vector3.new(W, H, D), cf = cf0 * CFrame.new(0, 20, 0), color = cB, mat = "Fabric", transp = 0.25, life = L })
		local lid = S.part({ size = Vector3.new(W, H, D), cf = cf0 * CFrame.new(0, 20, 0), color = cB, mat = "Fabric", transp = 0.25, life = L })
		local zip = S.part({ size = Vector3.new(0.3, 0.3, 0.3), color = cZ, neon = true, life = L })
		local st = { y = 20, open = 1.2, zip = 0, shake = 0 }
		S.loop(function(dt, t)
			if not bottom.Parent then
				return false
			end
			local base = cf0 * CFrame.new(math.sin(t * 40) * st.shake, st.y, 0)
			bottom.CFrame = base * CFrame.new(0, H / 2, 0)
			lid.CFrame = base * CFrame.new(0, H * 1.5 + 4 * st.open, -D / 2) * CFrame.Angles(-st.open, 0, 0) * CFrame.new(0, 0, D / 2)
			zip.Size = Vector3.new(0.3, 0.3, math.max(0.3, D * st.zip))
			zip.CFrame = base * CFrame.new(W / 2, H, D / 2 - D * st.zip / 2)
			return t < L - 0.1
		end, L)
		S.seq({
			{ 0.3, function()
				S.anim(0.4, function(a)
					st.y = 20 - 20 * S.ease.out(a)
				end)
			end },
			{ 0.75, function()
				S.anim(0.2, function(a)
					st.open = 1.2 * (1 - a)
				end)
				S.anim(0.35, function(a)
					st.zip = a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZIIIP!", c = cZ, size = 1.2 })
				local _, list = S.hit(u, P, R + 0.5, 4 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = w })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "glue", 1.4, 1, u)
				end
			end },
			{ 1.2, function()
				st.shake = 0.4
				for i = 1, 2 do
					G.after((i - 1) * 0.35, function()
						if u.alive then
							S.show("label", P + UP * (5 + i), { tx = "CLACK!", c = cB, size = 0.8 })
							S.hit(u, P, R + 0.5, 2.5 * k, { knock = 0, fx = item.fx, bag = w })
						end
					end, "astuccio clack")
				end
			end },
			{ 1.9, function()
				st.shake = 0
				S.anim(0.15, function(a)
					st.open = 1.3 * a
				end)
				for i = 1, 6 do
					local p = pens[i][1]
					if p.Parent then
						local out = p.Position + (p.Position - P) * 2 + UP * 6
						S.fly(p, p.Position, out, 0.5, 2, function()
							S.fade(p, 0.2)
						end, 2)
					end
					S.fade(pens[i][2], 0.2)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PTUI!", c = cZ, size = 1.3 })
				S.fx("pop", { c = cZ, pos = P + UP * 2, r = 4 })
				S.hit(u, P, R + 0.5, 6 * k, { knock = 16, up = 26, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				S.fade(bottom, 0.5)
				S.fade(lid, 0.5)
				S.fade(zip, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			zipUp(ps, item, w)
		end,
	}
end
