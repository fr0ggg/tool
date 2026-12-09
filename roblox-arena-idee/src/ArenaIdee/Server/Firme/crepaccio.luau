-- CREPACCIO (stella K, trappola): la crepa blu nel ghiaccio che congela chi ci cade resta. In piu' sul
-- terreno sotto il nemico compare una CERNIERA LAMPO gigante di ghiaccio (il cerchio azzurro e' l'avviso):
-- il cursore corre "ZIIIIP!", i dentini si aprono e lui sprofonda nel crepaccio gelato fino alla vita.
-- Poi il cursore si ferma, "E ORA...", torna indietro di scatto, "ZIP!", e richiudendo la cerniera lo
-- sputa fuori in alto come un tappo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(190, 235, 255)
	local DEEP = Color3.fromRGB(30, 90, 200)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local NT = 6
	local LEN = 11

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or ICE
			local c = G.fxColor(item.fx, cI)
			local L = 3.2
			local HIDE = CFrame.new(spot - UP * 30)
			local teeth = {}
			for i = 1, NT * 2 do
				teeth[i] = S.part({ size = Vector3.new(0.7, 0.35, 0.9), color = (i % 2 == 0) and cI or STEEL, mat = "Ice", life = L, cf = HIDE })
			end
			local crack = S.part({ size = Vector3.new(0.1, 0.12, 0.1), color = DEEP, neon = true, life = L, cf = HIDE })
			local slider = S.part({ size = Vector3.new(1.6, 0.6, 1.6), color = STEEL, mat = "Metal", life = L, cf = HIDE })
			local tab = S.part({ size = Vector3.new(0.9, 0.25, 1.8), color = STEEL, mat = "Metal", life = L, cf = HIDE })
			-- st.s = posizione del cursore lungo la cerniera (0 = inizio, 1 = fine), st.open = fin dove e' aperta
			local st = { P = nil, d = dir, s = 0, open = 0 }
			S.loop(function(dt, t)
				if not slider.Parent then
					return false
				end
				if not st.P then
					return true
				end
				local d = st.d
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = st.P - d * (LEN / 2)
				for i = 1, NT do
					local f = (i - 0.5) / NT
					local gap = (f <= st.open) and 1.6 or 0.35
					local p = A + d * (LEN * f) + UP * 0.2
					teeth[i].CFrame = S.face(p + side * gap, d)
					teeth[NT + i].CFrame = S.face(p - side * gap + d * (LEN / NT / 2), d)
				end
				local ol = math.max(0.1, LEN * st.open)
				crack.Size = Vector3.new(2.6 * math.min(1, st.open * 3), 0.12, ol)
				crack.CFrame = S.face(A + d * (ol / 2) + UP * 0.08, d)
				local sp = A + d * (LEN * st.s) + UP * 0.4
				slider.CFrame = S.face(sp, d)
				tab.CFrame = S.face(sp - d * 1.2 + UP * (0.3 + math.abs(math.sin(t * 9)) * 0.2), d)
				return true
			end, L)
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.P, st.d = P, Vector3.new(-d.Z, 0, d.X)
					S.warn(P, 3.4, 0.75, c)
					S.fx("spawn", { c = cI, pos = P, r = 3 })
				end },
				{ 0.35, function()
					if not st.P then
						return
					end
					S.say(st.P + UP * 6, "ZIIIIP!", cI, 0.7)
					S.anim(0.6, function(a)
						st.s = a
						st.open = a
					end)
				end },
				{ 0.95, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.show("label", st.P + UP * 5, { tx = "GIU'!", c = DEEP, size = 1.1 })
					S.fx("pit", { pos = st.P, r = 2.5 })
					S.hit(u, st.P, 3.4, 4 * k, { stun = 1, freeze = 1, fx = item.fx, bag = rec })
				end },
				{ 1.35, function()
					if not st.P then
						return
					end
					S.say(slider, "E ORA...", STEEL, 0.6)
					S.warn(st.P, 3.8, 0.75, Color3.fromRGB(255, 255, 255))
				end },
				{ 1.8, function()
					S.anim(0.3, function(a)
						st.s = 1 - a
						st.open = 1 - a
					end)
				end },
				{ 2.1, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.show("label", st.P + UP * 6, { tx = "ZIP!", c = cI, size = 1.4 })
					S.fx("pop", { c = cI, pos = st.P + UP, r = 3 })
					S.show("props", st.P + UP, { c = cI, n = 6, mode = "wedge" })
					S.hit(u, st.P, 3.8, 7 * k, { up = 26, knock = 6, fx = item.fx, bag = rec })
				end },
				{ 2.7, function()
					for i = 1, #teeth do
						S.fade(teeth[i], 0.4)
					end
					S.fade(crack, 0.4)
					S.fade(slider, 0.4)
					S.fade(tab, 0.4)
				end },
			})
		end,
	}
end
