-- EVIDENZIATORE (stella J, beam): la riga fosforescente che confonde resta. Al primo colpo e poi ogni
-- tre sopra il nemico cala un evidenziatore gigante che lo sottolinea come una pagina da studiare: tre
-- passate di colori diversi (giallo, rosa, verde) che si incrociano su di lui, "IMPORTANTE!", e ogni
-- striscia si vede in trasparenza prima di passare. Alla fine colora TUTTO il cerchio di fosforescente:
-- "TUTTO IMPORTANTE!"... "...QUINDI NIENTE!", un lampo accecante che lo manda in confusione e lo sbalza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLUO = { Color3.fromRGB(240, 255, 60), Color3.fromRGB(255, 90, 200), Color3.fromRGB(90, 255, 120) }
	local TEXTS = { "IMPORTANTE!", "IMPORTANTISSIMO!", "DA SAPERE!" }

	local function study(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cols = { item.colors[1] or FLUO[1], FLUO[2], FLUO[3] }
		local c = G.fxColor(item.fx, cols[1])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.2
		local LEN = 12
		local body = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.2, 1.2), color = cols[1], life = L })
		local tip = S.part({ shape = "Wedge", size = Vector3.new(1, 0.8, 1), color = item.colors[2] or Color3.fromRGB(25, 25, 25), life = L })
		local st = { pos = P + UP * 12, col = 1 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			-- il pennarello inclinato, punta in basso
			local cf = CFrame.new(st.pos + UP * 2.2) * CFrame.Angles(0, t * 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2 - 0.4)
			body.CFrame = cf
			tip.CFrame = cf * CFrame.new(-2.4, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return t < L - 0.1
		end, L)
		S.warn(P, 4, 1.4, c)
		local strips = {}
		for i = 1, 3 do
			local ang = (i - 1) * math.pi / 3
			local dd = (CFrame.Angles(0, ang, 0) * CFrame.lookAt(Vector3.new(), d)).LookVector
			local A = P - dd * LEN / 2
			local B = P + dd * LEN / 2
			local cf = CFrame.lookAt(P + UP * (0.06 + i * 0.02), P + UP * (0.06 + i * 0.02) + dd)
			G.after((i - 1) * 0.35, function()
				S.part({ size = Vector3.new(2.2, 0.08, LEN), cf = cf, color = cols[i], neon = true, transp = 0.75, life = 0.55 })
			end, "evidenziatore anteprima")
			G.after(0.5 + (i - 1) * 0.35, function()
				if not u.alive then
					return
				end
				st.col = i
				if body.Parent then
					body.Color = cols[i]
				end
				local seen = {}
				local strip = S.part({ size = Vector3.new(2.2, 0.1, 0.1), cf = cf, color = cols[i], neon = true, transp = 0.3, life = 2.6 })
				strips[#strips + 1] = strip
				local last = A + UP
				S.anim(0.2, function(a)
					st.pos = A:Lerp(B, a)
					local now = st.pos + UP
					if strip.Parent then
						strip.Size = Vector3.new(2.2, 0.1, math.max(0.1, LEN * a))
						strip.CFrame = cf * CFrame.new(0, 0, LEN / 2 - LEN * a / 2)
					end
					if u.alive then
						local hits = S.sweep(u, last, now, 1.4, 2 * k, { knock = 0, fx = item.fx, bag = w }, seen)
						for j = 1, #hits do
							S.status(hits[j], "confuse", 1, 1, u)
						end
					end
					last = now
				end)
				S.show("label", P + UP * (5 + i), { tx = TEXTS[i], c = cols[i], size = 0.8 })
			end, "evidenziatore passata")
		end
		G.after(1.45, function()
			S.anim(0.3, function(a)
				st.pos = (P + UP * 6):Lerp(P + UP * 8, a)
			end)
			S.warn(P, 5, 0.6, cols[2])
			S.say(P + UP * 8, "TUTTO IMPORTANTE!", cols[1], 0.8)
		end, "evidenziatore tutto")
		G.after(2.05, function()
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 10, 10), cf = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2), color = cols[1], neon = true, transp = 0.2, life = 0.9 })
			S.fade(disc, 0.8)
			for i = 1, #strips do
				S.fade(strips[i], 0.4)
			end
			S.fade(body, 0.6)
			S.fade(tip, 0.6)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "...QUINDI NIENTE!", c = cols[2], size = 1.2 })
			S.show("flash", P, { c = cols[1], r = 8 })
			local _, list = S.hit(u, P, 5, 7 * k, { knock = 30, up = 8, fx = item.fx, bag = w })
			for j = 1, #(list or {}) do
				S.status(list[j].u, "confuse", 2, 1, u)
			end
		end, "evidenziatore finale")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			study(ps, item, w)
		end,
	}
end
