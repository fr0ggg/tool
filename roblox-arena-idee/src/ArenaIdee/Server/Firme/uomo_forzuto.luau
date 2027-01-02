-- UOMO FORZUTO (stella M, throw): il bilanciere lanciato che rotola resta. In piu' attorno al nemico
-- spuntano da terra due colonne e sopra la sua testa compare un BILANCIERE da campione. "AGGIUNGI UN
-- DISCO!": i dischi volano dentro a coppie, "100 KG!", "500 KG!", "1000 KG!!", e la sbarra si piega
-- sempre di piu' ("SCRICCH...", cerchio d'avviso). Poi "CRAC!": si spezza in due e tutti i dischi gli
-- cadono addosso, e rotolano via come ruote.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local TAGS = { "100 KG!", "500 KG!", "1000 KG!!" }
	local XS = { 4.1, 3.4, 2.7 }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or Color3.fromRGB(30, 30, 35)
			local cG = item.colors[2] or Color3.fromRGB(235, 185, 50)
			local c = G.fxColor(item.fx, cG)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local T, H, HW = 3.6, 6, 5
				local posts = {}
				for i = 1, 2 do
					posts[i] = S.part({ size = Vector3.new(0.8, H, 0.8), color = cG, mat = "Metal", life = T })
				end
				local segs = {}
				for i = 1, 4 do
					segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.45, 0.45), color = STEEL, mat = "Metal", life = T })
				end
				local plates = {}
				local st = { rise = 0, sag = 0, wob = 0, snap = 0, n = 0 }
				local function barPt(x)
					local y = H + 0.4 - st.sag * (1 - (x / HW) * (x / HW))
					return P + side * x + UP * y
				end
				local function seg(p, a, b)
					local m = (a + b) / 2
					p.Size = Vector3.new(math.max(0.3, (b - a).Magnitude), 0.45, 0.45)
					p.CFrame = CFrame.lookAt(m, b) * CFrame.Angles(0, math.pi / 2, 0)
				end
				S.loop(function(dt, t)
					if not segs[1].Parent then
						return false
					end
					for i = 1, 2 do
						local sx = (i == 1) and -1 or 1
						posts[i].CFrame = CFrame.new(P + side * sx * HW + UP * (H / 2 - H * (1 - st.rise)))
					end
					st.sag = st.sag + math.sin(t * 30) * 0.03 * st.wob
					if st.snap <= 0 then
						local xs = { -HW, -HW / 2, 0, HW / 2, HW }
						for i = 1, 4 do
							seg(segs[i], barPt(xs[i]), barPt(xs[i + 1]))
						end
						for i = 1, #plates do
							local pl = plates[i]
							if pl.on and pl.p.Parent then
								local q = barPt(pl.x)
								pl.p.CFrame = CFrame.lookAt(q, q + side) * CFrame.Angles(0, math.pi / 2, 0)
							end
						end
					else
						for sx = -1, 1, 2 do
							local top = P + side * sx * HW + UP * (H + 0.4)
							local tip = barPt(0):Lerp(P + side * sx * 1.2 + UP * 0.5, st.snap)
							local i0 = (sx < 0) and 1 or 3
							seg(segs[i0], top, top:Lerp(tip, 0.5))
							seg(segs[i0 + 1], top:Lerp(tip, 0.5), tip)
						end
					end
					return t < T - 0.05
				end, T)
				S.anim(0.3, function(a)
					st.rise = a
				end)
				S.say(u.model, "AGGIUNGI UN DISCO!", cG, 0.8)
				for j = 1, 3 do
					G.after(0.15 + j * 0.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for sx = -1, 1, 2 do
							local r = 3.4 - j * 0.35
							local p = S.part({ shape = "Cylinder", size = Vector3.new(0.6, r, r), color = cP, life = T - j * 0.3 })
							local x = sx * XS[j]
							local pl = { p = p, x = x, on = false }
							plates[#plates + 1] = pl
							S.fly(p, G.pos(u) + UP * 3, barPt(x), 0.3, 4, function()
								pl.on = true
							end)
						end
						G.after(0.3, function()
							st.sag = j * 0.9
							S.show("label", P + UP * (H + 3), { tx = TAGS[j], c = cG, size = 0.8 + j * 0.2 })
						end, "forzuto kg")
					end, "forzuto disco")
				end
				S.seq({
					{ 0.9, function()
						S.warn(P, 4.5, 1.05, c)
					end },
					{ 1.35, function()
						st.wob = 1
						S.say(P + UP * (H + 2), "SCRICCH...", STEEL, 0.6)
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						S.show("label", P + UP * (H + 2), { tx = "CRAC!", c = c, size = 1.4 })
						S.anim(0.2, function(a)
							st.snap = 0.05 + 0.95 * a * a
						end)
						for i = 1, #plates do
							local pl = plates[i]
							pl.on = false
							if pl.p.Parent then
								S.fly(pl.p, pl.p.Position, P + side * (pl.x * 0.25) + UP * 1, 0.2, 0)
							end
						end
						S.fx("thud", { pos = P, r = 4.5 })
						S.shake(P, 1)
						S.hit(u, P, 4.5, 10 * k, { knock = 16, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.35, function()
						for i = 1, #plates do
							local pl = plates[i]
							if pl.p.Parent then
								local out = (pl.x < 0) and -side or side
								S.fly(pl.p, pl.p.Position, P + out * (5 + i) + d * ((i % 3) - 1) * 3 + UP * 1, 0.6, 1.5, function()
									S.fade(pl.p, 0.3)
								end, 1)
							end
						end
					end },
					{ 3, function()
						for i = 1, 4 do
							S.fade(segs[i], 0.3)
						end
						S.fade(posts[1], 0.3)
						S.fade(posts[2], 0.3)
					end },
				})
			end, "uomo forzuto")
		end,
	}
end
