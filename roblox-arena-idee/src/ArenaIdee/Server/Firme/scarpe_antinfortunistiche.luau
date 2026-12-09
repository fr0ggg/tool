-- SCARPE ANTINFORTUNISTICHE (stella T, aura): il pestone con la punta d'acciaio che fa tremare tutto resta.
-- In piu' accanto a te compare uno SCARPONE gigante per la "PROVA DI SICUREZZA!": dal cielo gli cade sulla
-- punta un peso da 100 kg, "DONG!", che rimbalza via e atterra davanti al nemico con un tonfo che fa tremare
-- il terreno (ogni volta il cerchio avvisa). Poi un altro, "DING!": "NEANCHE UN GRAFFIO!". Al terzo, il
-- pesone da una tonnellata, lo scarpone si stufa e lo calcia di punta lungo il prato: "DI PUNTA!", che
-- scivola dritto addosso al nemico. "COLLAUDO SUPERATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(95, 60, 35)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local SOLE = Color3.fromRGB(40, 35, 30)
	local IRON = Color3.fromRGB(70, 72, 80)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LEATHER
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 150, 80))
		local U = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Bt = U + side * 4.5 + d * 1
		local toe = Bt + d * 2.2 + UP * 1.4
		local Q = P - d * 1.6
		local L = 3.6
		local bf = CFrame.lookAt(Bt, Bt + d)
		local sole = S.part({ size = Vector3.new(2.8, 0.7, 6), color = SOLE, mat = "Rubber", life = L, cf = bf * CFrame.new(0, 0.35, -0.5) })
		local upper = S.part({ size = Vector3.new(2.6, 4.2, 3), color = cL, mat = "Leather", life = L, cf = bf * CFrame.new(0, 2.6, 1) })
		local cap = S.part({ shape = "Ball", size = Vector3.new(2.8, 2.2, 3), color = cS, mat = "Metal", life = L, cf = CFrame.new(toe) })
		local w1 = S.part({ size = Vector3.new(2.4, 1.8, 2.4), color = IRON, mat = "Metal", life = L, cf = CFrame.new(toe + UP * 20) })
		local w2 = S.part({ size = Vector3.new(2.4, 1.8, 2.4), color = IRON, mat = "Metal", life = L, cf = CFrame.new(toe + UP * 20) })
		local w3 = S.part({ size = Vector3.new(3.6, 2.6, 3.6), color = IRON, mat = "Metal", life = L, cf = CFrame.new(toe + UP * 20) })
		local boot = { sole, upper, cap }
		S.say(upper, "PROVA DI SICUREZZA!", cS, 0.8)
		S.show("sparkle", toe, { c = cS, n = 6 })
		local function drop(wp, t0, tx, kg)
			S.seq({
				{ t0, function()
					S.say(wp, kg, IRON, 0.4)
					S.fly(wp, toe + UP * 16, toe + UP * 1.6, 0.35, 0)
				end },
				{ t0 + 0.35, function()
					S.show("label", toe + UP * 3, { tx = tx, c = cS, size = 1 })
					S.warn(Q, 3.8, 0.6, c)
					S.fly(wp, toe + UP * 1.6, Q + UP * 0.9, 0.6, 7, nil, 2)
				end },
				{ t0 + 0.95, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 5, { tx = "TUNF!", c = cL, size = 1 })
					S.fx("thud", { pos = Q, r = 4 })
					S.shake(Q, 0.5)
					S.hit(u, Q, 3.8, 4 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = bag })
					S.fade(wp, 0.4)
				end },
			})
		end
		drop(w1, 0.2, "DONG!", "100 KG")
		drop(w2, 0.75, "DING!", "100 KG")
		S.seq({
			{ 1.4, function()
				S.say(cap, "NEANCHE UN GRAFFIO!", cS, 0.6)
				S.say(w3, "1000 KG", IRON, 0.5)
				S.fly(w3, toe + UP * 18 - d * 2.5, toe + UP * 1.3 - d * 0.2 + d * 2.6, 0.4, 0)
			end },
			{ 1.85, function()
				S.shake(toe, 0.4)
				S.warn(P, 4, 0.85, c)
				-- lo scarpone prende la rincorsa: si tira indietro e calcia
				S.anim(0.35, function(a)
					local back = math.sin(a * math.pi) * 1.5
					local f = CFrame.lookAt(Bt - d * back, Bt - d * back + d) * CFrame.Angles(-0.3 * math.sin(a * math.pi), 0, 0)
					sole.CFrame = f * CFrame.new(0, 0.35, -0.5)
					upper.CFrame = f * CFrame.new(0, 2.6, 1)
					cap.CFrame = f * CFrame.new(0, 1.4, -2.2)
				end)
			end },
			{ 2.25, function()
				S.show("label", toe + UP * 3, { tx = "DI PUNTA!", c = cS, size = 1.2 })
				local A = w3.Position
				S.anim(0.45, function(a)
					w3.CFrame = CFrame.new(A:Lerp(P - d * 0.5 + UP * 1.3, a)) * CFrame.Angles(0, a * 3, 0)
				end)
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STONF!", c = cL, size = 1.3 })
				S.fx("quake", { pos = P, r = 5 })
				S.hit(u, P, 4, 8 * k, { knock = 28, up = 10, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				S.say(upper, "COLLAUDO SUPERATO!", cS, 0.5)
				for _, p in ipairs(boot) do
					S.fade(p, 0.4)
				end
				S.fade(w3, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "scarpe_antinfortunistiche")
		end,
	}
end
