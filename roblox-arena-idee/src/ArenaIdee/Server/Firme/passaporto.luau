-- PASSAPORTO (stella K, shield): documenti in regola, e i colpi tornano al mittente come sempre. In piu' il
-- libretto vola sopra il nemico, si apre e dice "PASSAPORTO, PREGO!": attorno a lui spuntano quattro
-- COLONNINE da fila col cordone rosso (il cerchio avvisa) e lo chiudono nel recinto, "IN FILA!". Il cordone
-- davanti si tira indietro come una fionda, "TIIIRA...", e "TWANG!": lo spara via tra timbri inventati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLDP = Color3.fromRGB(225, 185, 70)
	local VELVET = Color3.fromRGB(200, 30, 50)
	local PAGE = Color3.fromRGB(245, 240, 225)

	local function queue(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(120, 25, 40)
		local cG = item.colors[2] or GOLDP
		local c = G.fxColor(item.fx, cG)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local sd = Vector3.new(-d.Z, 0, d.X)
			local L = 3
			local coverL = S.part({ size = Vector3.new(2.4, 0.2, 3.2), color = cB, life = L })
			local coverR = S.part({ size = Vector3.new(2.4, 0.2, 3.2), color = cB, life = L })
			local page = S.part({ size = Vector3.new(4.4, 0.1, 3), color = PAGE, transp = 1, life = L })
			-- colonnine: 1 e 2 dalla tua parte, 3 e 4 dall'altra
			local corners = { -d * 3.5 - sd * 3.5, -d * 3.5 + sd * 3.5, d * 3.5 + sd * 3.5, d * 3.5 - sd * 3.5 }
			local posts = {}
			for i = 1, 4 do
				posts[i] = { p = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.5, 0.5), color = cG, mat = "Metal", life = L }),
					top = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cG, mat = "Metal", life = L }) }
			end
			local ropes = {}
			for i = 1, 5 do
				ropes[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = VELVET, mat = "Fabric", transp = 1, life = L })
			end
			-- open = libretto aperto (0..1), rise = colonnine fuori, pull = fionda tirata (<0 = scatto)
			local st = { open = 0, rise = 0, pull = 0, ropes = false }
			local function rope(r, A, B)
				local len = math.max(0.2, (B - A).Magnitude)
				r.Transparency = 0
				r.Size = Vector3.new(0.3, 0.3, len)
				r.CFrame = CFrame.lookAt((A + B) / 2, B)
			end
			S.loop(function(dt, t)
				if not coverL.Parent then
					return false
				end
				local B = CFrame.lookAt(P + UP * (8 + math.sin(t * 3) * 0.3), P + UP * 8 + d)
				local ang = (1 - st.open) * math.pi / 2
				coverL.CFrame = B * CFrame.Angles(0, 0, -ang) * CFrame.new(-1.2, 0, 0)
				coverR.CFrame = B * CFrame.Angles(0, 0, ang) * CFrame.new(1.2, 0, 0)
				page.CFrame = B * CFrame.new(0, 0.12, 0)
				local tops = {}
				for i = 1, 4 do
					local h = 3 * st.rise
					local base = P + corners[i]
					posts[i].p.CFrame = CFrame.new(base + UP * (h - 1.5)) * CFrame.Angles(0, 0, math.pi / 2)
					tops[i] = base + UP * (h + 0.2)
					posts[i].top.CFrame = CFrame.new(tops[i])
				end
				if st.ropes then
					local M = (tops[1] + tops[2]) / 2 - d * (3.5 * st.pull) - UP * 0.4
					rope(ropes[1], tops[1], M)
					rope(ropes[2], M, tops[2])
					rope(ropes[3], tops[2], tops[3])
					rope(ropes[4], tops[3], tops[4])
					rope(ropes[5], tops[4], tops[1])
				end
				return t < L - 0.05
			end, L)
			S.anim(0.35, function(a)
				st.open = S.ease.out(a)
				page.Transparency = 1 - a
			end)
			S.say(P + UP * 11, "PASSAPORTO, PREGO!", cG, 0.9)
			S.warn(P, 4.5, 1.1, c)
			S.anim(0.35, function(a)
				st.rise = S.ease.back(a)
			end)
			S.fx("uproot", { pos = P, r = 4 })
			S.seq({
				{ 0.55, function()
					st.ropes = true
				end },
				{ 0.9, function()
					if u.alive then
						S.show("label", P + UP * 6, { tx = "IN FILA!", c = VELVET, size = 1 })
						S.hit(u, P, 4.5, 2 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = bag })
					end
				end },
				{ 1.0, function()
					S.say(ropes[1], "TIIIRA...", VELVET, 0.7)
					S.warn(P - d * 2, 4.5, 0.85, cG)
					S.anim(0.75, function(a)
						st.pull = S.ease.inOut(a)
					end)
				end },
				{ 1.85, function()
					S.anim(0.25, function(a)
						st.pull = 1 - 1.6 * math.sin(a * math.pi * 0.5) + 0.6 * a * a
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TWANG!", c = VELVET, size = 1.3 })
					S.show("glyphs", P + UP * 3, { tx = "*o+", c = cG, n = 8, mode = "burst", dur = 0.7 })
					S.show("confetti", P + UP * 4, { c = cB, c2 = cG, n = 12 })
					S.hit(u, P - d * 2, 4.5, 7 * k, { knock = 34, up = 10, fx = item.fx, bag = bag })
				end },
				{ 2.2, function()
					S.say(coverL, "BUON VIAGGIO!", cG, 0.6)
					S.anim(0.3, function(a)
						st.open = 1 - a
						st.rise = 1 - a
					end)
				end },
				{ 2.6, function()
					S.fade(coverL, 0.3)
					S.fade(coverR, 0.3)
					S.fade(page, 0.3)
					for i = 1, 4 do
						S.fade(posts[i].p, 0.3)
						S.fade(posts[i].top, 0.3)
					end
					st.ropes = false
					for i = 1, 5 do
						S.fade(ropes[i], 0.3)
					end
				end },
			})
		end, "passaporto")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			queue(ps, item)
		end,
	}
end
