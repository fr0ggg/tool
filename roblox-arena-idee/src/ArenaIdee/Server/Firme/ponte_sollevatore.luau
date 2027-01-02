-- PONTE SOLLEVATORE (stella Q, trap): la pedana che scatta in alto resta a terra come sempre. In piu' sotto il
-- nemico spunta un ponte da officina con due colonne gialle (il cerchio e' l'avviso): "SU!", la pedana lo
-- alza di colpo. Ma a meta' strada si INCEPPA: "TRR-TRR-TRR!", trema su e giu' e lui balla sopra. Dal lato
-- arriva volando una chiave inglese che bussa sulla centralina, "TONK!", e il ponte si sblocca tutto
-- insieme: "SBLOCCATO!", schizza fino in cima e lo lancia in aria. Poi scende piano: "LAVORO FINITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 200, 30)
	local DARK = Color3.fromRGB(60, 62, 70)
	local RED = Color3.fromRGB(220, 40, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YEL
			local cD = item.colors[2] or DARK
			local c = G.fxColor(item.fx, cY)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				local posts, arms = {}, {}
				for i = 1, 2 do
					local sx = (i == 1) and -3.4 or 3.4
					posts[i] = S.part({ size = Vector3.new(0.9, 11, 0.9), color = cY, mat = "Metal", cf = CFrame.new(P + side * sx + UP * 5.5), life = L })
					arms[i] = S.part({ size = Vector3.new(3, 0.4, 0.5), color = cD, mat = "Metal", life = L })
				end
				local deck = S.part({ size = Vector3.new(6, 0.4, 5), color = cD, mat = "DiamondPlate", life = L })
				local box = S.part({ size = Vector3.new(1.2, 1.6, 0.8), color = cD, cf = S.face(P + side * 4.6 + UP * 3, -side), life = L })
				local btn = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = RED, neon = true, cf = CFrame.new(box.Position + UP * 0.5 - side * 0.45), life = L })
				local st = { y = 0.2, jig = 0 }
				S.loop(function(dt, t)
					if not (deck.Parent and S.alive(rec)) then
						return false
					end
					local y = st.y + math.sin(t * 40) * st.jig
					local f = S.face(P + UP * y, d)
					deck.CFrame = f
					arms[1].CFrame = f * CFrame.new(-1.9, -0.3, 0)
					arms[2].CFrame = f * CFrame.new(1.9, -0.3, 0)
					return true
				end, L)
				S.say(box, "PRONTO!", cY, 0.6)
				S.warn(P, 3.5, 0.75, c)
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 6, "SU!", cY, 0.5)
						S.anim(0.2, function(a)
							st.y = 0.2 + 4 * S.ease.out(a)
						end)
						S.hit(u, P, 3.5, 5 * k, { knock = 0, up = 26, fx = item.fx, bag = rec })
						S.warn(P, 3.5, 1.6, Color3.fromRGB(255, 120, 40))
					end },
					{ 1.15, function()
						st.jig = 0.45
						S.say(box, "TRR-TRR-TRR!", RED, 0.8)
						S.show("label", P + UP * 8, { tx = "INCEPPATO!", c = RED, size = 1 })
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 3.5, 3 * k, { knock = 0, up = 12, stun = 0.6, fx = item.fx, bag = rec })
						-- la chiave inglese vola dal fianco fino alla centralina
						local wr = S.prop("tool", "wrench", { Color3.fromRGB(180, 185, 195) }, 2.2)
						S.remove(wr, 1.2)
						local from = P + side * 14 + UP * 4
						S.fly(wr, from, box.Position + side * 0.8, 0.45, 4, function()
							if not (wr.Parent and S.alive(rec)) then
								return
							end
							S.show("label", box.Position + UP * 2.5, { tx = "TONK!", c = Color3.new(1, 1, 1), size = 0.9 })
							S.fly(wr, S.cf(wr).Position, S.ground(box.Position + side * 4), 0.4, 3, nil, 2)
						end, 3)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.jig = 0
						S.show("label", P + UP * 11, { tx = "SBLOCCATO!", c = c, size = 1.3 })
						S.anim(0.18, function(a)
							st.y = 4.2 + 5.5 * a
						end)
						S.fx("pulse", { c = c, pos = P + UP * 9, r = 4 })
						S.hit(u, P, 3.8, 9 * k, { knock = 12, up = 45, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						if not deck.Parent then
							return
						end
						S.say(box, "LAVORO FINITO!", cY, 0.8)
						S.anim(0.6, function(a)
							st.y = 9.7 - 9.5 * S.ease.inOut(a)
						end)
					end },
					{ 3.5, function()
						for _, p in ipairs({ posts[1], posts[2], arms[1], arms[2], deck, box, btn }) do
							if p.Parent then
								S.fade(p, 0.3)
							end
						end
					end },
				})
			end, "ponte sollevatore")
		end,
	}
end
