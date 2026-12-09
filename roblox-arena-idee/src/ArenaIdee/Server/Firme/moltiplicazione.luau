-- MOLTIPLICAZIONE (stella P, bomb): il "per" che esplode in cinque bombette resta. In piu' accanto al nemico
-- spunta un CONIGLIETTO... e si moltiplica come fanno i conigli! "PER DUE!": da ogni coniglio ne salta fuori
-- un altro, "PER QUATTRO!", "PER OTTO!", e a ogni salto battono le zampe (il cerchio avvisa). Alla fine gli
-- otto coniglietti si accucciano tutti insieme e pestano le zampe di dietro: "TUTUM!", la terra trema.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(225, 50, 50)
			local cW = item.colors[2] or Color3.fromRGB(245, 245, 245)
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				-- otto posti attorno al nemico (non e' un girotondo: ognuno salta fuori dal suo "genitore")
				local spots, bun = {}, {}
				for i = 1, N do
					local a = i * 2.4
					spots[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (3 + (i % 2) * 1.3))
					bun[i] = { on = false, pos = spots[i], hop = 0, sq = 1,
						body = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cW, life = 3.8, transp = 1 }),
						head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cW, life = 3.8, transp = 1 }),
						e1 = S.part({ size = Vector3.new(0.3, 1.3, 0.15), color = cR, life = 3.8, transp = 1 }),
						e2 = S.part({ size = Vector3.new(0.3, 1.3, 0.15), color = cR, life = 3.8, transp = 1 }) }
				end
				S.loop(function(dt, t)
					if not S.alive(rec) then
						return false
					end
					for i = 1, N do
						local b = bun[i]
						if b.on and b.body.Parent then
							local F = S.face(b.pos + UP * (b.hop + 0.8 * b.sq), G.flatDir(b.pos, P))
							b.body.CFrame = F
							b.head.CFrame = F * CFrame.new(0, 0.9 * b.sq, -0.5)
							local wig = math.sin(t * 10 + i) * 0.15
							b.e1.CFrame = F * CFrame.new(0.25, 1.9 * b.sq, -0.5) * CFrame.Angles(0, 0, -0.2 + wig)
							b.e2.CFrame = F * CFrame.new(-0.25, 1.9 * b.sq, -0.5) * CFrame.Angles(0, 0, 0.2 - wig)
						end
					end
					return true
				end, 3.8)
				local function show(i)
					local b = bun[i]
					b.on = true
					b.body.Transparency = 0
					b.head.Transparency = 0
					b.e1.Transparency = 0
					b.e2.Transparency = 0
				end
				show(1)
				S.fx("poof", { c = cW, pos = spots[1] + UP, r = 1.5 })
				S.say(bun[1].body, "UNO...", cW, 0.5)
				-- raddoppia: ogni coniglio i ne fa saltare fuori uno nuovo i + n
				local steps = { { 0.45, 1, "PER DUE!" }, { 1.05, 2, "PER QUATTRO!" }, { 1.65, 4, "PER OTTO!" } }
				for s = 1, #steps do
					local sp = steps[s]
					G.after(sp[1] - 0.15, function()
						if S.alive(rec) then
							S.warn(P, 5, 0.55, c)
						end
					end, "molt avviso")
					G.after(sp[1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (5 + s), { tx = sp[3], c = (s % 2 == 0) and cW or cR, size = 0.8 + s * 0.15 })
						for i = 1, sp[2] do
							local j = i + sp[2]
							local b = bun[j]
							local from = bun[i].pos
							show(j)
							S.anim(0.35, function(a)
								b.pos = from:Lerp(spots[j], a)
								b.hop = 2.5 * 4 * a * (1 - a)
							end)
						end
					end, "molt raddoppia")
					G.after(sp[1] + 0.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 5, 2 * k, { knock = 2, up = 6, fx = item.fx, bag = rec })
					end, "molt zampe")
				end
				-- finale: tutti accucciati, poi TUTUM
				G.after(2.25, function()
					if not S.alive(rec) then
						return
					end
					S.warn(P, 6, 0.8, c)
					S.say(P + UP * 6, "TUTTI INSIEME!", cR, 0.7)
					S.anim(0.6, function(a)
						for i = 1, N do
							bun[i].sq = 1 - 0.35 * a
						end
					end)
				end, "molt accucciati")
				G.after(3.05, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						for i = 1, N do
							bun[i].sq = 0.65 + 0.5 * math.sin(a * math.pi)
							bun[i].hop = 1.5 * math.sin(a * math.pi)
						end
					end)
					S.show("label", P + UP * 7, { tx = "TUTUM!", c = cR, size = 1.4 })
					S.fx("quake", { pos = P, r = 7 })
					S.shake(P, 1.2)
					S.hit(u, P, 6, 9 * k, { knock = 14, up = 14, stun = 0.4, fx = item.fx, bag = rec })
				end, "molt tutum")
				G.after(3.45, function()
					for i = 1, N do
						local b = bun[i]
						S.fx("poof", { c = cW, pos = b.pos + UP, r = 1 })
						S.fade(b.body, 0.3)
						S.fade(b.head, 0.3)
						S.fade(b.e1, 0.3)
						S.fade(b.e2, 0.3)
					end
				end, "molt via")
			end, "moltiplicazione")
		end,
	}
end
