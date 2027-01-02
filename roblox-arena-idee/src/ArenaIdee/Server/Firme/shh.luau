-- SILENZIO IN BIBLIOTECA (stella P, strike): il cono di silenzio che addormenta resta. In piu' sopra il nemico
-- chiacchierone ("BLA BLA BLA") compare una MANOPOLA DEL VOLUME gigante: "SSST!" e lei gira da sola, CLIC
-- "3"... CLIC "2"... CLIC "1": a ogni scatto un anello azzurro lo zittisce e lo rallenta. A zero si addormenta
-- e russa, "RONF... RONF...", ma russa cosi' forte che la manopola torna su da sola fino a MAX: "OPS!", e
-- un'onda rosa enorme lo fa saltare via (il cerchio grande avvisa prima).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 190)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or Color3.fromRGB(245, 245, 245)
			local cB = item.colors[2] or Color3.fromRGB(80, 140, 240)
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local K = P + UP * 8.5
				-- la manopola guarda verso di te: l'asse del cilindro e' la direzione d
				local face = CFrame.lookAt(K, K - d) * CFrame.Angles(0, math.pi / 2, 0)
				local knob = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 4.4, 4.4), color = cW, life = 3.3, cf = face })
				local tick = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = cB, neon = true, life = 3.3 })
				local st = { ang = -2.2, go = true }
				S.loop(function()
					if not (st.go and knob.Parent) then
						return false
					end
					tick.CFrame = CFrame.lookAt(K, K - d) * CFrame.Angles(0, 0, st.ang) * CFrame.new(0, 1.3, -0.7)
					return true
				end, 3.3)
				if e then
					S.show("glyphs", e, { tx = "BLA", c = cW, n = 5, mode = "rise" })
				end
				S.say(K + UP * 3.2, "SSST!", cB, 0.6)
				S.warn(P, 3.8, 1.75, c)
				local vols = { "3", "2", "1" }
				for i = 1, 3 do
					G.after(0.6 + (i - 1) * 0.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.ang
						S.anim(0.12, function(a)
							st.ang = from + 0.75 * a
						end)
						S.show("label", K + UP * 3, { tx = "CLIC! " .. vols[i], c = cB, size = 0.8 })
						S.show("ring", P + UP * 0.5, { c = cB, r = 4 })
						S.hit(u, P, 3.8, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					end, "shh clic")
				end
				G.after(1.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t = S.enemy(u, 60)
					if t and (G.pos(t) - P).Magnitude < 5 then
						S.status(t, "sleep", 0.8)
					end
					S.show("glyphs", P + UP * 4, { tx = "ZZZ", c = cW, n = 4, mode = "rise" })
					S.say(P + UP * 5, "RONF... RONF...", cW, 0.6)
					S.warn(P, 5, 0.8, PINK)
				end, "shh dorme")
				G.after(2.25, function()
					if not S.alive(rec) then
						return
					end
					tick.Color = PINK
					local from = st.ang
					S.anim(0.25, function(a)
						st.ang = from - 4.4 * S.ease.out(a)
					end)
					S.show("label", K + UP * 3, { tx = "MAX", c = PINK, size = 1.1 })
				end, "shh max")
				G.after(2.6, function()
					st.go = false
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "OPS!", c = PINK, size = 1.4 })
					S.show("ring", P + UP * 0.5, { c = PINK, r = 8 })
					S.boom(u, P + UP, 5, 8 * k, { knock = 30, up = 12, c = PINK, fx = item.fx, bag = rec })
					S.fade(knob, 0.4)
					S.fade(tick, 0.4)
				end, "shh ops")
			end, "shh")
		end,
	}
end
