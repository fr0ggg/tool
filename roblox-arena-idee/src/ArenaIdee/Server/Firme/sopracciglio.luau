-- SOPRACCIGLIO (stella O, strike): l'occhiata sospettosa che blocca chi hai davanti resta. In piu' sopra
-- il nemico compaiono due SOPRACCIGLIONI pelosi che lo squadrano: su e giu', su e giu' ("MMH?", "MMMH??").
-- Poi si aggrottano a V ("TI HO VISTO!") e gli piombano addosso (il cerchio e' l'avviso). Per finire
-- uno si alza tutto stupito, "EH?!", e i due si chiudono di lato come mani che applaudono: "CLAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROW = Color3.fromRGB(70, 45, 30)
	local GOLD = Color3.fromRGB(255, 205, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BROW
			local c = G.fxColor(item.fx, GOLD)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.3
				local brows = {}
				for i = 1, 2 do
					brows[i] = {
						s = (i == 1) and -1 or 1, lift = 0, tilt = 0,
						body = S.part({ shape = "Ball", size = Vector3.new(4.6, 1.1, 1.4), color = cB, mat = "Fabric", life = L }),
						tuft = S.part({ shape = "Ball", size = Vector3.new(1.8, 0.9, 1.2), color = cB, mat = "Fabric", life = L }),
					}
				end
				-- h = altezza, gap = distanza dal centro, spin = giro su se stessi
				local st = { h = 14, gap = 2.8, low = 0 }
				S.loop(function(dt, t)
					if not brows[1].body.Parent then
						return false
					end
					for i = 1, 2 do
						local b = brows[i]
						local p = P + UP * (st.h + b.lift - st.low) + side * b.s * st.gap
						local cf = CFrame.lookAt(p, p - d) * CFrame.Angles(0, 0, b.tilt * b.s)
						b.body.CFrame = cf * CFrame.Angles(0, 0, math.sin(t * 7 + i) * 0.05)
						b.tuft.CFrame = cf * CFrame.new(-b.s * 1.7, 0.25, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.h = 14 - 7 * S.ease.out(a)
				end)
				-- su e giu' sospettosi
				local words = { "MMH?", "MMMH??" }
				for i = 1, 2 do
					G.after(0.15 + i * 0.3, function()
						S.anim(0.28, function(a)
							local v = math.sin(a * math.pi) * 1.4
							brows[1].lift = v
							brows[2].lift = v
						end)
						S.show("label", P + UP * 11, { tx = words[i], c = cB, size = 0.7 })
					end, "sopracciglio su")
				end
				G.after(0.75, function()
					S.warn(P, 4.5, 0.75, c)
					S.say(P + UP * 10, "TI HO VISTO!", c, 0.8)
					S.anim(0.25, function(a)
						brows[1].tilt = -0.45 * a
						brows[2].tilt = -0.45 * a
					end)
				end, "sopracciglio aggrotta")
				G.after(1.3, function()
					S.anim(0.2, function(a)
						st.low = 5.5 * a * a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "ZAC!", c = c, size = 1.1 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 4.5, 8 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = rec })
					end)
				end, "sopracciglio piomba")
				-- "EH?!" e il clap di lato
				G.after(1.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local Q = S.ground(e and e.alive and G.pos(e) or P)
					P = Q
					S.anim(0.3, function(a)
						st.low = 5.5 * (1 - a)
						st.gap = 2.8 + 3 * a
						brows[1].tilt = -0.45 + 0.45 * a
						brows[2].tilt = -0.45 + 1.1 * a
						brows[2].lift = 2 * S.ease.back(a)
					end)
					S.say(P + UP * 10, "EH?!", cB, 0.7)
					S.warn(P, 4, 0.65, c)
				end, "sopracciglio eh")
				G.after(2.5, function()
					S.anim(0.12, function(a)
						st.gap = 5.8 - 5.6 * a
						st.h = 7 - 4 * a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CLAP!", c = c, size = 1.3 })
						S.show("glyphs", P + UP * 4, { tx = "?!", c = c, mode = "burst", n = 6 })
						local _, list = S.hit(u, P, 4, 7 * k, { knock = 20, up = 14, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.2, 1, u)
						end
					end)
				end, "sopracciglio clap")
				G.after(3, function()
					for i = 1, 2 do
						S.fade(brows[i].body, 0.3)
						S.fade(brows[i].tuft, 0.3)
					end
				end, "sopracciglio via")
			end, "sopracciglio")
		end,
	}
end
