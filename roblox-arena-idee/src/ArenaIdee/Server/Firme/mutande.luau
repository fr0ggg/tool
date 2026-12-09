-- MUTANDE (stella C, throw): davanti a te spuntano due paletti con l'elastico delle mutande teso in mezzo:
-- una fionda di biancheria! "TIRA...", e le mutande volano ad arco e si spiaccicano per terra sul nemico
-- ("CIAF!"), che non capisce piu' niente. All'ultimo tiro arrivano i MUTANDONI a pois: atterrano in piedi,
-- si gonfiano tremando e "POIS IN LIBERTA'!": tutti i pallini saltano via e rimbalzano addosso al nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local BAND = Color3.fromRGB(255, 120, 170)
	local DOTS = { Vector3.new(-0.6, 0.15, -0.3), Vector3.new(0, -0.15, -0.3), Vector3.new(0.6, 0.15, -0.3), Vector3.new(-0.3, -0.3, 0.3), Vector3.new(0.3, 0.2, 0.3), Vector3.new(0.65, -0.3, 0.3) }

	-- le mutande: corpo, elastico, due buchi per le gambe e (se servono) i pois
	local function pants(c1, c2, s, dotC)
		local ps = {
			{ S.part({ size = Vector3.new(2, 1.1, 0.5) * s, color = c1, mat = "Fabric", life = 9 }), CFrame.new() },
			{ S.part({ size = Vector3.new(2.1, 0.3, 0.6) * s, color = c2, mat = "Fabric", life = 9 }), CFrame.new(0, 0.6 * s, 0) },
			{ S.part({ size = Vector3.new(0.6, 0.6, 0.6) * s, shape = "Ball", color = c2, life = 9 }), CFrame.new(-0.55 * s, -0.45 * s, 0) },
			{ S.part({ size = Vector3.new(0.6, 0.6, 0.6) * s, shape = "Ball", color = c2, life = 9 }), CFrame.new(0.55 * s, -0.45 * s, 0) },
		}
		local o = { parts = ps, dots = {} }
		if dotC then
			for i = 1, #DOTS do
				local d = S.part({ size = Vector3.new(0.45, 0.45, 0.45) * s, shape = "Ball", color = dotC, neon = true, life = 9 })
				o.dots[i] = { d, CFrame.new(DOTS[i] * s) }
			end
		end
		function o:at(cf)
			for i = 1, #ps do
				if ps[i][1].Parent then
					ps[i][1].CFrame = cf * ps[i][2]
				end
			end
			if not o.free then
				for i = 1, #o.dots do
					o.dots[i][1].CFrame = cf * o.dots[i][2]
				end
			end
		end
		function o:gone(t)
			for i = 1, #ps do
				S.fade(ps[i][1], t or 0.3)
			end
		end
		return o
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.new(1, 1, 1)
			local c2 = item.colors[2] or Color3.fromRGB(230, 50, 60)
			local band = G.fxColor(item.fx, BAND)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local fork = spot + UP * 2.6
			local posts, elastic = {}, {}
			for i = 1, 2 do
				posts[i] = S.part({ size = Vector3.new(0.4, 3, 0.4), cf = CFrame.new(spot + side * (i == 1 and 1.6 or -1.6) + UP * 1.5), color = WOOD, mat = "Wood", life = 8.5 })
				elastic[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = band, neon = true, life = 8.5 })
			end
			S.fx("uproot", { pos = spot, r = 3 })
			local function stretch(at)
				for i = 1, 2 do
					local a = posts[i].Position + UP * 1.4
					if elastic[i].Parent then
						elastic[i].Size = Vector3.new(0.15, 0.15, math.max(0.1, (at - a).Magnitude))
						elastic[i].CFrame = CFrame.lookAt((a + at) / 2, at)
					end
				end
			end
			stretch(fork)
			local shots = math.clamp(2 + (item.count or 1), 3, 4)
			local function shoot(n)
				if not (S.alive(rec) and u.alive) or n > shots then
					return
				end
				local big = n == shots
				local s = (big and 2 or 1) * math.clamp(item.size or 1, 0.8, 1.5)
				local p = pants(c1, big and band or c2, s, big and c2 or nil)
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (spot + dir * 20))
				local aimDir = G.flatDir(spot, P)
				S.say(fork, big and "MUTANDONI!" or "TIRA...", band, 0.8)
				S.anim(0.8, function(a)
					local back = fork - aimDir * (0.5 + 4 * S.ease.out(a))
					p:at(CFrame.lookAt(back, back + aimDir))
					stretch(back)
				end, function()
					stretch(fork)
					if not (S.alive(rec) and u.alive) then
						p:gone()
						return
					end
					S.say(fork, "BOING!", band, 0.5)
					-- la mira si fissa al lancio: il cerchio resta fermo per tutto il volo
					e = S.enemy(u, 50)
					if e then
						P = S.ground(G.pos(e))
					end
					S.warn(P, big and 4.5 or 3, 0.6, band)
					local from = fork - aimDir * 4.5
					local stand = big and (P + UP * 1.1 * s) or (P + UP * 0.3)
					S.anim(0.55, function(a)
						local q = from:Lerp(stand, a) + UP * (6 * 4 * a * (1 - a))
						p:at(CFrame.lookAt(q, q + aimDir) * CFrame.Angles(a * 6, 0, 0))
					end, function()
						if not big then
							-- spiaccicate per terra: CIAF!
							p:at(CFrame.new(P + UP * 0.3) * CFrame.Angles(-math.pi / 2, 0, 0))
							p:gone(0.8)
							S.show("label", P + UP * 4, { tx = "CIAF!", c = band })
							local _, list = S.hit(u, P, 3, 5 * k, { knock = 10, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1.6, 1, u)
								S.show("glyphs", list[j].u, { tx = "?!", c = band, n = 6, mode = "orbit", dur = 1.4 })
							end
							G.after(0.6, function()
								shoot(n + 1)
							end, "mutande")
							return
						end
						-- i mutandoni in piedi si gonfiano e i pois lampeggiano
						local face = CFrame.lookAt(stand, stand - aimDir)
						S.say(stand + UP * 3, "SI GONFIANO...", c2, 0.7)
						S.warn(P, 4.5, 0.75, band)
						S.anim(0.75, function(a)
							p:at(face * CFrame.Angles(0, 0, math.sin(a * 40) * 0.12 * a) * CFrame.new(0, a * 0.4, 0))
							for j = 1, #p.dots do
								p.dots[j][1].Transparency = 0.5 * (0.5 + 0.5 * math.sin(a * 30 + j))
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								p:gone()
								return
							end
							p.free = true
							S.show("label", P + UP * 6, { tx = "POIS IN LIBERTA'!", c = c2, size = 1.2 })
							for j = 1, #p.dots do
								local d = p.dots[j][1]
								local a0 = j * math.pi * 2 / #p.dots
								local land = S.ground(P + Vector3.new(math.cos(a0), 0, math.sin(a0)) * 1.8) + UP * 0.4
								S.fly(d, d.Position, land, 0.35, 5, function()
									S.fly(d, land, land + Vector3.new(math.cos(a0), 0, math.sin(a0)) * 3, 0.3, 2.5, function()
										S.fade(d, 0.3)
									end)
								end)
							end
							G.after(0.35, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("props", P + UP, { mode = "ball", c = c2, c2 = c1, n = 10, r = 4, size = 0.5 })
								local _, list = S.hit(u, P, 4.5, 9 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
								for j = 1, #list do
									S.status(list[j].u, "confuse", 2.5, 1, u)
									S.say(G.pos(list[j].u) + UP * 5, "TUTTO A POIS!", c2, 1)
								end
								p:gone(0.6)
							end, "mutande pois")
						end)
					end)
				end)
			end
			G.after(0.5, function()
				shoot(1)
			end, "mutande")
			G.after(7.8, function()
				for i = 1, 2 do
					S.fade(posts[i], 0.4)
					S.fade(elastic[i], 0.4)
				end
			end, "mutande")
		end,
	}
end
