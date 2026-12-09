-- PRIGIONE D'ACQUA (stella M, trap): la sfera d'acqua a terra che chiude dentro chi la tocca resta. In piu'
-- sul nemico cala un BOCCIONE d'acqua gigante (cerchio d'avviso) che lo chiude dentro: "ACQUA FRESCA!".
-- Accanto spunta il distributore dell'ufficio col bicchierino di carta: ogni volta che si riempie il
-- bicchiere, nel boccione sale una bollona, "GLUG!", che lo sballottola. Al terzo "GLUG" il boccione si
-- stappa e parte verso il cielo come un razzo: "PAUSA FINITA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 190, 245)
	local WHITE = Color3.fromRGB(240, 240, 245)
	local BLUE = Color3.fromRGB(60, 120, 220)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or WATER)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local jug = S.part({ shape = "Ball", size = Vector3.new(6.5, 6.5, 6.5), cf = CFrame.new(P + UP * 25), color = c, mat = "Glass", transp = 0.55, life = L })
				local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.6, 1.6), color = c, mat = "Glass", transp = 0.4, life = L })
				local Q = S.ground(P + side * 4.6)
				local cooler = S.part({ size = Vector3.new(2.2, 4.2, 2.2), cf = S.face(Q + UP * 2.1 - UP * 5, -d), color = WHITE, life = L })
				local tap = S.part({ size = Vector3.new(0.4, 0.4, 0.7), color = BLUE, life = L })
				local cup = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.6, 0.6), color = WHITE, life = L })
				local st = { jug = P + UP * 25, rise = 0, fill = 0, cooler = -5 }
				S.loop(function(dt, t)
					if not jug.Parent then
						return false
					end
					jug.CFrame = CFrame.new(st.jug + UP * 3.2)
					if neck.Parent then
						neck.CFrame = CFrame.new(st.jug + UP * 3.2 + side * 3.3)
					end
					local ccf = S.face(Q + UP * (2.1 + st.cooler), -d)
					if cooler.Parent then
						cooler.CFrame = ccf
						tap.CFrame = ccf * CFrame.new(0, 0.6, -1.3)
						cup.CFrame = ccf * CFrame.new(0, -0.6, -1.5) * CFrame.Angles(0, 0, math.pi / 2)
						cup.Color = WHITE:Lerp(c, st.fill)
					end
					return true
				end, L)
				S.warn(P, 3.6, 0.8, c)
				S.anim(0.8, function(a)
					st.jug = (P + UP * 25):Lerp(P, a * a)
					st.cooler = -5 + 5 * S.ease.out(a)
				end)
				G.after(0.82, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "ACQUA FRESCA!", c = c, size = 1.1 })
					S.fx("pop", { c = c, pos = P + UP * 3, r = 3.5 })
					local _, list = S.hit(u, P, 3.6, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.8, 1, u)
					end
					S.warn(P, 3.6, 1.85, c)
				end, "boccione chiuso")
				for i = 1, 3 do
					G.after(0.9 + i * 0.42, function()
						if not (S.alive(rec) and u.alive and jug.Parent) then
							return
						end
						st.fill = i / 3
						local b = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), cf = CFrame.new(P + UP * 0.5), color = WHITE, transp = 0.5, life = 0.5 })
						S.fly(b, P + UP * 0.5, P + UP * 6.5, 0.45)
						S.show("label", P + UP * (7 + i * 0.5), { tx = "GLUG!", c = c, size = 0.8 + i * 0.1 })
						S.hit(u, P, 3.6, 2.5 * k, { knock = 0, up = 5, fx = item.fx, bag = rec })
					end, "boccione glug")
				end
				G.after(2.65, function()
					if not (S.alive(rec) and u.alive and jug.Parent) then
						return
					end
					S.say(Q + UP * 6, "PAUSA FINITA!", BLUE, 0.7)
					S.fx("geyser", { c = c, pos = P, r = 3.6 })
					S.hit(u, P, 3.6, 7 * k, { knock = 6, up = 24, fx = item.fx, bag = rec })
					local from = st.jug
					S.anim(0.5, function(a)
						st.jug = from + UP * (30 * a * a)
					end)
					S.fade(neck, 0.2)
				end, "boccione razzo")
				G.after(3.1, function()
					S.fade(cooler, 0.3)
					S.fade(tap, 0.3)
					S.fade(cup, 0.3)
				end, "boccione fine")
			end, "prigione d acqua")
		end,
	}
end
