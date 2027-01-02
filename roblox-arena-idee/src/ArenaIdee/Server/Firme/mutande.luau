-- MUTANDE (stella C, throw): davanti a te spuntano due paletti con l'elastico delle mutande teso in mezzo:
-- una fionda di biancheria! "TIRA...", e le mutande volano ad arco e si spiaccicano per terra sul nemico
-- ("CIAF!"), che non capisce piu' niente. All'ultimo tiro arrivano i MUTANDONI: atterrano in piedi davanti a
-- lui, dai due buchi spuntano due gambette, "GAMBE IN SPALLA!", trotterellano fino al nemico (il cerchio e'
-- l'avviso) e gli mollano un calcione a piedi uniti: "CALCIONE!". Poi scappano via saltellando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local BAND = Color3.fromRGB(255, 120, 170)

	-- le mutande: corpo, elastico, due buchi per le gambe e (se servono) due gambette
	local function pants(c1, c2, s, legs)
		local ps = {
			{ S.part({ size = Vector3.new(2, 1.1, 0.5) * s, color = c1, mat = "Fabric", life = 9 }), CFrame.new() },
			{ S.part({ size = Vector3.new(2.1, 0.3, 0.6) * s, color = c2, mat = "Fabric", life = 9 }), CFrame.new(0, 0.6 * s, 0) },
			{ S.part({ size = Vector3.new(0.6, 0.6, 0.6) * s, shape = "Ball", color = c2, life = 9 }), CFrame.new(-0.55 * s, -0.45 * s, 0) },
			{ S.part({ size = Vector3.new(0.6, 0.6, 0.6) * s, shape = "Ball", color = c2, life = 9 }), CFrame.new(0.55 * s, -0.45 * s, 0) },
		}
		local o = { parts = ps, legs = {}, step = 0, kick = 0, leg = 0 }
		if legs then
			for i = 1, 2 do
				o.legs[i] = S.part({ size = Vector3.new(0.3, 1, 0.3) * s, color = Color3.fromRGB(240, 200, 160), life = 9, transp = 1 })
			end
		end
		function o:at(cf)
			for i = 1, #ps do
				if ps[i][1].Parent then
					ps[i][1].CFrame = cf * ps[i][2]
				end
			end
			for i = 1, #o.legs do
				local g = o.legs[i]
				if g.Parent then
					local sx = (i == 1) and -1 or 1
					local sw = math.sin(o.step + i * math.pi) * 0.6 - o.kick * 1.2
					g.Transparency = (o.leg > 0.05) and 0 or 1
					g.Size = Vector3.new(0.3, 1.1 * o.leg + 0.05, 0.3) * s
					g.CFrame = cf * CFrame.new(0.55 * sx * s, -0.6 * s, 0) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -0.55 * o.leg * s, 0)
				end
			end
		end
		function o:gone(t)
			for i = 1, #ps do
				S.fade(ps[i][1], t or 0.3)
			end
			for i = 1, #o.legs do
				S.fade(o.legs[i], t or 0.3)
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
				local p = pants(c1, big and band or c2, s, big)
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
					-- i mutandoni atterrano un po' prima del nemico (senza colpire): poi ci vanno a piedi
					local G0 = big and S.ground(P - aimDir * 4.5) or P
					if not big then
						S.warn(P, 3, 0.6, band)
					end
					local from = fork - aimDir * 4.5
					local stand = big and (G0 + UP * 0.7 * s) or (P + UP * 0.3)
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
						-- spuntano le gambette dai due buchi
						local pos = G0
						local fdir = aimDir
						local function put()
							p:at(CFrame.lookAt(pos, pos + fdir) * CFrame.new(0, (0.6 + 1.1 * p.leg) * s + math.abs(math.sin(p.step)) * 0.25, 0))
						end
						S.say(G0 + UP * 4 * s, "GAMBE IN SPALLA!", c2, 0.7)
						S.anim(0.3, function(a)
							p.leg = S.ease.back(a)
							put()
						end, function()
							if not (S.alive(rec) and u.alive) then
								p:gone()
								return
							end
							e = S.enemy(u, 50)
							local Q = (e and S.ground(G.pos(e))) or P
							if (Q - G0).Magnitude > 14 then
								Q = P
							end
							local to = Q - aimDir * 1.4 * s
							local f2 = G.flatDir(G0, Q)
							if f2.Magnitude > 0.1 then
								fdir = f2
							end
							S.warn(Q, 3.8, 0.85, band)
							S.show("label", G0 + UP * 3 * s, { tx = "TROTTA TROTTA!", c = band, size = 0.9 })
							S.anim(0.55, function(a)
								pos = G0:Lerp(to, a)
								p.step = a * 16
								put()
							end, function()
								-- saltello e calcione a piedi uniti
								S.anim(0.3, function(a)
									p.kick = math.sin(a * math.pi)
									pos = to + UP * math.sin(a * math.pi) * 1.2
									put()
								end)
								G.after(0.3, function()
									if not (S.alive(rec) and u.alive) then
										p:gone()
										return
									end
									S.show("label", Q + UP * 6, { tx = "CALCIONE!", c = c2, size = 1.3 })
									S.shake(Q, 0.4)
									local _, list = S.hit(u, Q, 3.8, 9 * k, { knock = 24, up = 8, fx = item.fx, bag = rec })
									for j = 1, #list do
										S.status(list[j].u, "confuse", 2.5, 1, u)
									end
									-- e via di corsa, saltellando
									local away = to - fdir * 6
									fdir = -fdir
									S.anim(0.6, function(a)
										pos = to:Lerp(away, a)
										p.step = 16 + a * 18
										put()
									end, function()
										p:gone(0.3)
									end)
								end, "mutande calcione")
							end)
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
