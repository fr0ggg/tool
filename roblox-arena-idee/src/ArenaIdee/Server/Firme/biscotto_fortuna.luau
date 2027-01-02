-- BISCOTTO DELLA FORTUNA (stella J, throw): il lancio normale resta. In piu' un biscotto gigante rotola
-- in aria e atterra davanti al nemico, trema "CRIC..." e si spezza "CRAC!": ne esce il bigliettino con una
-- PROFEZIA a caso, che si avvera subito (il cerchio dorato a terra e' l'avviso). Puo' piovere una moneta,
-- arrivare un abbraccio stritolante, bussare la fortuna "TOC! TOC!", girare la testa o volare su di morale.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COOKIE = Color3.fromRGB(215, 160, 80)
	local PAPER = Color3.fromRGB(250, 248, 240)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local PROFEZIE = {
		"OGGI PIOVERANNO MONETE.",
		"UN ABBRACCIO TI ASPETTA.",
		"LA FORTUNA BUSSA DUE VOLTE.",
		"OGGI TI GIRERA' LA TESTA DALLA GIOIA.",
		"QUALCUNO TI TIRERA' SU IL MORALE.",
	}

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
			local cK = item.colors[1] or COOKIE
			local c = G.fxColor(item.fx, GOLD)
			local P, d
			local halves = {}
			local function fx(n, pos)
				local o = { fx = item.fx, bag = rec }
				if n == 1 then
					-- la moneta gigante dal cielo
					local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4, 4), color = GOLD, mat = "Metal", life = 1.2 })
					S.anim(0.2, function(a)
						coin.CFrame = CFrame.new(pos + UP * (12 - 10.5 * a * a)) * CFrame.Angles(0, a * 6, 0)
					end, function()
						S.show("label", pos + UP * 5, { tx = "DLIN!", c = GOLD, size = 1.2 })
						S.fx("coins", { pos = pos })
						o.knock = 10
						o.stun = 0.5
						S.hit(u, pos, 3.5, 9 * k, o)
						S.fade(coin, 0.6)
					end)
				elseif n == 2 then
					-- le due meta' del biscotto lo stringono da due lati
					for i = 1, 2 do
						local h = halves[i]
						if h and h.Parent then
							S.fly(h, h.Position, pos + UP * 2 + (d * (i == 1 and -0.8 or 0.8)), 0.15, 1)
						end
					end
					G.after(0.15, function()
						S.show("label", pos + UP * 6, { tx = "ABBRACCIONE!", c = cK, size = 1.1 })
						S.show("glyphs", pos + UP * 3, { tx = "<3", c = Color3.fromRGB(255, 120, 150), n = 5 })
						o.knock = 0
						o.stun = 0.8
						S.hit(u, pos, 3.5, 9 * k, o)
					end, "biscotto abbraccio")
				elseif n == 3 then
					o.knock = 4
					o.stun = 0.3
					S.show("label", pos + UP * 5, { tx = "TOC!", c = c, size = 1 })
					S.fx("thud", { pos = pos, r = 3 })
					S.hit(u, pos, 3.5, 5 * k, o)
					G.after(0.35, function()
						S.show("label", pos + UP * 6, { tx = "TOC!", c = c, size = 1.2 })
						S.fx("thud", { pos = pos, r = 3 })
						S.hit(u, pos, 3.5, 5 * k, { knock = 16, fx = item.fx, bag = rec })
					end, "biscotto toc")
				elseif n == 4 then
					S.fx("vortex", { c = c, pos = pos, r = 3.5, time = 0.8 })
					S.show("label", pos + UP * 6, { tx = "GIRA GIRA!", c = c, size = 1.1 })
					o.knock = 6
					local _, list = S.hit(u, pos, 3.5, 8 * k, o)
					for i = 1, #list do
						S.status(list[i].u, "confuse", 2, 1, u)
					end
				else
					S.fx("geyser", { c = c, pos = pos, r = 3 })
					S.show("label", pos + UP * 6, { tx = "OPLA'!", c = c, size = 1.2 })
					o.knock = 2
					o.up = 40
					S.hit(u, pos, 3.5, 8 * k, o)
				end
			end
			local cookie = S.model(item, { height = 3 })
			S.remove(cookie, 3.6)
			local st = { pos = G.pos(u) + UP * 3, roll = 0, wob = 0 }
			S.loop(function(dt, t)
				if not (S.alive(rec) and cookie.Parent) then
					return false
				end
				local face = d or S.dir(u)
				S.place(cookie, S.face(st.pos, face) * CFrame.Angles(st.roll, 0, math.sin(t * 40) * st.wob))
				return true
			end, 3.6)
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local d0 = dir or S.dir(u)
					P = S.ground(e and G.pos(e) or (G.pos(u) + d0 * 14))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = d0
					end
					local from, to = st.pos, P - d * 3 + UP * 1.5
					S.anim(0.5, function(a)
						st.pos = from:Lerp(to, a) + UP * (7 * 4 * a * (1 - a))
						st.roll = a * math.pi * 3
					end, function()
						st.roll = 0
						S.fx("thud", { pos = to, r = 2 })
						st.wob = 0.08
						S.say(cookie, "CRIC...", cK, 0.5)
					end)
				end },
				{ 1.1, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local n = math.random(1, #PROFEZIE)
					local C = st.pos
					st.wob = 0
					S.show("label", C + UP * 3, { tx = "CRAC!", c = cK, size = 1 })
					S.fx("pop", { c = cK, pos = C, r = 2 })
					S.remove(cookie)
					local right = Vector3.new(-d.Z, 0, d.X)
					for i = 1, 2 do
						local sg = (i == 1) and -1 or 1
						halves[i] = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cK, life = 2.4 })
						S.fly(halves[i], C, C + right * sg * 2.5, 0.25, 1.5)
					end
					-- il bigliettino si srotola verso l'alto
					local strip = S.part({ size = Vector3.new(4, 0.1, 1), color = PAPER, mat = "Fabric", life = 2 })
					S.anim(0.3, function(a)
						strip.Size = Vector3.new(1 + 5 * a, 1.2, 0.1)
						strip.CFrame = CFrame.lookAt(C + UP * (2 + 1.5 * a), C + UP * (2 + 1.5 * a) - d)
					end)
					S.show("label", C + UP * 5.5, { tx = PROFEZIE[n], c = c, size = 0.8, dur = 1.8 })
					S.say(strip, "SI AVVERA!", c, 0.8)
					local T = S.ground(P)
					S.warn(T, 3.5, (n == 3) and 1.2 or 0.8, c)
					G.after(0.8, function()
						if S.alive(rec) and u.alive then
							fx(n, T)
						end
						S.fade(strip, 0.4)
					end, "biscotto profezia")
				end },
				{ 3.0, function()
					for i = 1, 2 do
						if halves[i] and halves[i].Parent then
							S.fade(halves[i], 0.4)
						end
					end
				end },
			})
		end,
	}
end
