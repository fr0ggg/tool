-- MATITA DA FALEGNAME (stella S, throw): la matita piatta che era dietro l'orecchio e si pianta nel nemico
-- resta. In piu' una matitona piatta rossa scende sdraiata e traccia per terra la LINEA DI TAGLIO tratteggiata
-- che passa sotto il nemico: "MISURA DUE VOLTE...". Poi "...SALTA UNA VOLTA!": i trattini si alzano uno
-- dopo l'altro come un'onda che corre lungo la riga e lo fa saltare. I trattini si accendono di nuovo
-- (l'avviso) e l'onda torna indietro piu' forte: "E RIPASSA!". La matita torna dietro l'orecchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(205, 45, 40)
	local WOOD = Color3.fromRGB(225, 185, 130)
	local LEAD = Color3.fromRGB(45, 45, 50)
	local N = 8
	local HALF = 7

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cW = item.colors[2] or WOOD
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local A = P - d * HALF
				local Z = P + d * HALF
				local L = 3.8
				local body = S.part({ size = Vector3.new(1.6, 0.6, 7), color = cR, life = L })
				local tip = S.part({ shape = "Wedge", size = Vector3.new(1.6, 0.6, 1.6), color = cW, mat = "Wood", life = L })
				local lead = S.part({ size = Vector3.new(0.9, 0.3, 0.5), color = LEAD, life = L })
				local dash, home = {}, {}
				for i = 1, N do
					home[i] = A + d * ((i - 0.5) * (2 * HALF / N)) + UP * 0.08
					dash[i] = S.part({ size = Vector3.new(0.7, 0.12, 1.15), color = LEAD, transp = 1, life = L })
				end
				-- pen = punta della matita lungo la riga (0..1), lift = altezza della matita, wave = fronte dell'onda
				local st = { pen = 0, lift = 8, wave = -1, back = false, glow = false }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					if st.free then
						return S.alive(rec)
					end
					local tipPos = A:Lerp(Z, st.pen) + UP * (0.4 + st.lift)
					local cf = CFrame.lookAt(tipPos, tipPos + d)
					tip.CFrame = cf * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, math.pi, 0)
					lead.CFrame = cf * CFrame.new(0, 0, -0.7)
					body.CFrame = cf * CFrame.new(0, 0, 4.3)
					for i = 1, N do
						local x = (i - 0.5) / N
						if st.back then
							x = 1 - x
						end
						local h = 0
						if st.wave >= 0 then
							local dd = st.wave - x
							if dd > -0.15 and dd < 0.15 then
								h = math.cos(dd / 0.15 * math.pi / 2)
							end
						end
						dash[i].CFrame = CFrame.lookAt(home[i], home[i] + d) * CFrame.new(0, h * 1.6, 0.55) * CFrame.Angles(h * 1.4, 0, 0) * CFrame.new(0, 0, -0.55)
						if st.glow then
							dash[i].Color = (math.floor(t * 10) % 2 == 0) and c or LEAD
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.lift = 8 * (1 - a)
				end, function()
					S.say(P + UP * 5, "MISURA DUE VOLTE...", cR, 0.9)
					S.anim(0.6, function(a)
						st.pen = a
						for i = 1, N do
							if (i - 0.5) / N <= a then
								dash[i].Transparency = 0
							end
						end
					end)
					S.warn(P, 3.2, 1.0, c)
				end)
				local function wave(t0, back, dmg, up, txt)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.back = back
						st.glow = false
						local seen = {}
						local from = back and Z or A
						local to = back and A or Z
						local last = from
						S.show("label", P + UP * 5, { tx = txt, c = c, size = 1 })
						S.anim(0.6, function(a)
							st.wave = -0.15 + 1.3 * a
							local f = from:Lerp(to, math.clamp(st.wave, 0, 1))
							if u.alive and (f - last).Magnitude > 0.01 then
								S.sweep(u, last, f, 2, dmg, { knock = 18, up = up, fx = item.fx, bag = rec }, seen)
							end
							last = f
						end, function()
							st.wave = -1
						end)
					end, "matita onda")
				end
				wave(1.15, false, 6 * k, 16, "...SALTA UNA VOLTA!")
				S.seq({
					{ 1.25, function()
						S.anim(0.4, function(a)
							st.lift = 3 * a
							st.pen = 1 - 0.1 * a
						end)
					end },
					{ 1.8, function()
						st.glow = true
						S.say(P + UP * 6, "E RIPASSA!", cR, 0.7)
						S.warn(P, 3.2, 0.7, c)
					end },
				})
				wave(2.5, true, 7 * k, 22, "ZIG-ZAG!")
				S.seq({
					{ 3.15, function()
						st.free = true
						for i = 1, N do
							S.fade(dash[i], 0.3)
						end
						local o = G.pos(u) + UP * 3
						S.fly(body, body.Position, o, 0.4, 3)
						S.fly(tip, tip.Position, o, 0.4, 3)
						S.fly(lead, lead.Position, o, 0.4, 3)
						S.say(P + UP * 4, "DIETRO L'ORECCHIO!", cW, 0.6)
					end },
					{ 3.5, function()
						S.fade(body, 0.2)
						S.fade(tip, 0.2)
						S.fade(lead, 0.2)
					end },
				})
			end, "matita_falegname")
		end,
	}
end
