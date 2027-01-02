-- FRONTE CALDO (stella P, strike): la striscia di aria rovente resta. In piu' per terra, dalla tua parte fino
-- al nemico, la sabbia diventa COSI' CALDA che brilla a quadrotti, uno dopo l'altro. Un paio di INFRADITO
-- vuote ci cammina sopra e non resiste: "AHI! SCOTTA! AHI!", saltellano di quadrotto in quadrotto (ognuno si
-- accende prima di bruciare) fino ai piedi del nemico. Li' la sabbia si arroventa tutta (il cerchio avvisa)
-- e "L'ARIA CALDA SALE!": una colonna di calore tremolante lo spara in alto, e le infradito scappano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(240, 200, 120)
	local HOT = Color3.fromRGB(255, 120, 40)
	local SOLE = Color3.fromRGB(60, 170, 220)
	local SAYS = { "AHI!", "SCOTTA!", "AHI AHI!", "OUCH!" }
	local N = 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[2] or SAND
			local cH = item.colors[1] or HOT
			local c = G.fxColor(item.fx, cH)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local spots = {}
				for i = 1, N do
					spots[i] = O:Lerp(P, i / N)
				end
				local tiles = {}
				for i = 1, N do
					tiles[i] = S.part({ size = Vector3.new(3.2, 0.12, 3.2), cf = CFrame.lookAt(spots[i] + UP * 0.07, spots[i] + UP * 0.07 + d), color = cS, transp = 0.2, life = L })
				end
				local soles, straps = {}, {}
				for i = 1, 2 do
					soles[i] = S.part({ size = Vector3.new(1.1, 0.3, 2.6), color = SOLE, life = L })
					straps[i] = S.part({ size = Vector3.new(1.0, 0.5, 0.15), color = cH, life = L })
				end
				local st = { pos = O + d * 1.5, lift = 0, run = false }
				S.loop(function(dt, t)
					if not soles[1].Parent then
						return false
					end
					for i = 1, 2 do
						local sx = (i == 1) and -0.8 or 0.8
						local bob = math.abs(math.sin(t * 16 + i * 1.6)) * (0.4 + st.lift)
						local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.new(sx, 0.2 + bob, 0)
						soles[i].CFrame = cf
						straps[i].CFrame = cf * CFrame.new(0, 0.35, -0.3) * CFrame.Angles(-0.4, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.say(O + UP * 5, "LA SABBIA SCOTTA!", cH, 0.7)
				for i = 1, N do
					local at = 0.15 + (i - 1) * 0.35
					G.after(at, function()
						if tiles[i].Parent then
							tiles[i].Color = cH
							S.part({ size = Vector3.new(3, 0.14, 3), cf = tiles[i].CFrame, color = cH, neon = true, transp = 0.3, life = 1.2 })
							S.warn(spots[i], 2, 0.5, c)
						end
					end, "sabbia rovente")
					G.after(at + 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.pos
						S.anim(0.22, function(a)
							st.pos = from:Lerp(spots[i], a)
							st.lift = math.sin(a * math.pi) * 1.5
						end, function()
							S.say(spots[i] + UP * 4, SAYS[i], cH, 0.4)
							S.show("smoke", spots[i], { c = Color3.fromRGB(255, 230, 200), n = 2 })
							S.hit(u, spots[i], 2, 3 * k, { knock = 6, up = 10, fx = item.fx, bag = rec })
						end)
					end, "infradito salto")
				end
				local T = P
				G.after(1.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					T = S.ground(e and e.alive and G.pos(e) or P)
					S.warn(T, 4.5, 0.85, c)
					S.show("glyphs", T + UP, { tx = "~", c = cH, mode = "rise", n = 6 })
				end, "colonna avviso")
				G.after(2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", T + UP * 7, { tx = "L'ARIA CALDA SALE!", c = cH, size = 1.3 })
					S.part({ shape = "Cylinder", size = Vector3.new(12, 6, 6), cf = CFrame.new(T + UP * 6) * CFrame.Angles(0, 0, math.pi / 2), color = cH, neon = true, transp = 0.7, life = 0.5 })
					S.show("smoke", T + UP * 2, { c = Color3.fromRGB(255, 200, 150), n = 6 })
					S.hit(u, T, 4.5, 8 * k, { knock = 4, up = 34, fx = item.fx, bag = rec })
					S.say(soles[1], "SI SALVI CHI PUO'!", SOLE, 0.6)
					local from = st.pos
					st.run = true
					S.anim(0.6, function(a)
						st.pos = from:Lerp(from + side * 10, a)
					end)
				end, "colonna calda")
				G.after(3.1, function()
					for i = 1, N do
						S.fade(tiles[i], 0.4)
					end
					for i = 1, 2 do
						S.fade(soles[i], 0.3)
						S.fade(straps[i], 0.3)
					end
				end, "fronte via")
			end, "fronte_caldo")
		end,
	}
end
