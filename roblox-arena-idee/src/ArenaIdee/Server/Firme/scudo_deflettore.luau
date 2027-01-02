-- SCUDO DEFLETTORE (stella R, shield): lo scudo che rimanda i colpi al mittente resta. In piu' sopra la tua
-- testa si accende un disco deflettore inclinato e passa uno sciame di sassolini spaziali (micrometeoriti
-- da cartone, grigi e innocui): "TIC! TIC! TIC!", ti piovono addosso, il deflettore li fa rimbalzare tutti
-- dalla stessa parte... verso il nemico. Dove cadranno si accende il cerchio (l'avviso) e giu' la
-- grandinata: "RISPEDITI!". Per ultimo arriva il sasso piu' grosso: "E QUESTO E' TUO!", "BONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(80, 230, 255)
	local ROCK = Color3.fromRGB(140, 135, 130)
	local N = 6

	local function deflect(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CYAN
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(e))
		local L = 3.4
		local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), color = cC, neon = true, transp = 0.4, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 7.6, 7.6), color = Color3.fromRGB(240, 250, 255), transp = 0.6, life = L })
		local function plateTop()
			return (u.alive and G.pos(u) or P) + UP * 7
		end
		S.loop(function()
			if not plate.Parent then
				return false
			end
			local o = plateTop()
			local dv = G.flatDir(o, P)
			if dv.Magnitude < 0.1 then
				dv = Vector3.new(0, 0, -1)
			end
			-- il disco guarda in su, inclinato verso il nemico
			local nrm = (UP * 2 + dv).Unit
			local cf = CFrame.lookAt(o, o + nrm) * CFrame.Angles(0, math.pi / 2, 0)
			plate.CFrame = cf
			rim.CFrame = cf
			return u.alive
		end, L)
		S.say(plate, "DEFLETTORE ATTIVO!", cC, 0.7)
		S.warn(P, 3.8, 1.6, c)
		local function pebble(i, at, big)
			G.after(at, function()
				if not u.alive then
					return
				end
				local sz = big and 2.6 or 0.9
				local rock = S.part({ shape = "Ball", size = Vector3.new(sz, sz, sz), color = ROCK, mat = "Slate", life = 2.2 })
				local o = plateTop()
				local sky = o + UP * 18 + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4))
				S.fly(rock, sky, o, 0.35, 0, function()
					S.show("label", o + UP * 2, { tx = big and "TONK!" or "TIC!", c = cC, size = big and 1.1 or 0.6 })
					local land = big and P or (P + Vector3.new(math.random(-25, 25) / 10, 0, math.random(-25, 25) / 10))
					local from = plateTop()
					S.fly(rock, from, land + UP * (sz / 2), big and 0.85 or 0.7, big and 12 or 8, function()
						if not u.alive then
							return
						end
						if big then
							S.show("label", P + UP * 5, { tx = "BONK!", c = cC, size = 1.4 })
							S.show("glyphs", P + UP * 4, { tx = "*", c = Color3.fromRGB(255, 230, 90), mode = "spin", n = 5 })
							S.hit(u, P, 3.8, 8 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = bag })
						else
							S.show("props", land + UP, { mode = "ball", c = ROCK, n = 3, size = 0.3 })
							S.hit(u, P, 3.8, 2 * k, { knock = 3, fx = item.fx, bag = bag })
						end
						S.fade(rock, 0.3)
					end, 2)
				end)
			end, "deflettore sasso")
		end
		for i = 1, N do
			pebble(i, 0.3 + (i - 1) * 0.12, false)
		end
		S.seq({
			{ 0.6, function()
				S.say(plate, "TIC! TIC! TIC!", cC, 0.6)
			end },
			{ 1.45, function()
				S.show("label", P + UP * 6, { tx = "RISPEDITI!", c = cC, size = 1.1 })
			end },
			{ 1.6, function()
				S.say(plate, "E QUESTO E' TUO!", cC, 0.7)
				S.warn(P, 3.8, 0.95, c)
			end },
		})
		pebble(N + 1, 1.25, true)
		G.after(3.0, function()
			S.fade(plate, 0.3)
			S.fade(rim, 0.3)
		end, "deflettore fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				deflect(ps, item)
			end, "scudo deflettore")
		end,
	}
end
