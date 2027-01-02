-- RAVANELLO (stella N, throw): il ravanello piccante che rimbalza da un nemico all'altro resta. In piu'
-- sopra il nemico compare un MAZZETTO di cinque ravanelli legati con l'elastico: "TIRA... TIRA...",
-- l'elastico si allunga e trema mentre a terra si accendono i cerchietti. "TAC!": l'elastico salta, i
-- ravanelli schizzano ai quattro lati, rimbalzano e tornano tutti insieme sul nemico, "TOC TOC TOC TOC!".
-- Per ultimo gli ricade in testa l'elastico: "SCHIOCC!"... e la bocca brucia: "PICCANTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 70)
	local LEAF = Color3.fromRGB(70, 160, 60)
	local BAND = Color3.fromRGB(230, 190, 120)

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
			local cR = item.colors[1] or RED
			local c = G.fxColor(item.fx, cR)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.2, function()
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
				local L = 3.2
				local top = P + UP * 9
				local spots = { P + d * 4, P + side * 4, P - d * 4, P - side * 4, P }
				local rp, rad, leaf = {}, {}, {}
				for i = 1, 5 do
					local off = (i < 5) and ((spots[i] - P).Unit * 0.9) or Vector3.new()
					rp[i] = top + off - UP * 1.2
					local s = ((i == 5) and 2 or 1.5) * sz
					rad[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = cR, life = L })
					leaf[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.4, 0.8), color = LEAF, life = L })
				end
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.2, 2.2), color = BAND, life = L })
				local st = { band = top, stretch = 0 }
				S.loop(function(dt, t)
					if not band.Parent then
						return false
					end
					for i = 1, 5 do
						rad[i].CFrame = CFrame.new(rp[i])
						leaf[i].CFrame = CFrame.lookAt(rp[i] + UP * 1.1, rp[i] + UP * 1.1 + d) * CFrame.Angles(0, 0, math.sin(t * 9 + i) * 0.3)
					end
					local s = 2.2 + 1.6 * st.stretch + math.sin(t * 30) * 0.3 * st.stretch
					band.Size = Vector3.new(0.35, s, s * (1 + 0.4 * st.stretch))
					band.CFrame = CFrame.new(st.band) * CFrame.Angles(0, 0, math.pi / 2)
					return S.alive(rec)
				end, L)
				S.say(top + UP * 2, "TIRA... TIRA...", BAND, 0.9)
				S.anim(0.8, function(a)
					st.stretch = a
				end)
				for i = 1, 5 do
					S.warn(spots[i], (i == 5) and 3 or 2.2, 0.9, c)
				end
				-- TAC: l'elastico salta e i ravanelli schizzano ai lati
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", top + UP * 2, { tx = "TAC!", c = BAND, size = 1.2 })
					local b0 = st.band
					S.anim(0.4, function(a)
						st.band = b0 + UP * 5 * math.sin(a * math.pi * 0.5)
						st.stretch = 1 - a
					end)
					for i = 1, 5 do
						local from, to = rp[i], spots[i] + UP * 0.8
						S.anim(0.35, function(a)
							rp[i] = from:Lerp(to, a) + UP * 3 * math.sin(a * math.pi)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("props", to, { mode = "ball", c = cR, n = 3, size = 0.3 })
							S.hit(u, spots[i], (i == 5) and 3 or 2.2, 2 * k, { knock = 8, fx = item.fx, bag = rec })
						end)
					end
				end, "ravanello tac")
				-- rimbalzano tutti insieme sul nemico
				G.after(1.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, 3, 0.55, c)
					for i = 1, 4 do
						local from = rp[i]
						S.anim(0.5, function(a)
							rp[i] = from:Lerp(P + UP * (1.2 + i * 0.7), a) + UP * 5 * math.sin(a * math.pi)
						end)
					end
				end, "ravanello rimbalzo")
				G.after(1.95, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "TOC TOC TOC TOC!", c = cR, size = 1.1 })
					S.fx("pop", { pos = P + UP * 2, r = 3, c = cR })
					S.hit(u, P, 3, 8 * k, { knock = 18, up = 14, fx = item.fx, bag = rec })
					S.warn(P, 3, 0.5, BAND)
					local b0 = st.band
					S.anim(0.5, function(a)
						st.band = b0:Lerp(P + UP * 2, a * a)
					end)
				end, "ravanello toc")
				G.after(2.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "SCHIOCC!", c = BAND, size = 1 })
					S.hit(u, P, 3, 4 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = rec })
					S.say(P + UP * 7, "PICCANTE!", c, 0.8)
					S.show("smoke", P + UP * 4, { c = Color3.fromRGB(255, 120, 90), n = 6, r = 1.5, dur = 0.6 })
				end, "ravanello schiocc")
				G.after(2.75, function()
					S.fade(band, 0.3)
					for i = 1, 5 do
						S.fade(rad[i], 0.3)
						S.fade(leaf[i], 0.3)
					end
				end, "ravanello via")
			end, "ravanello")
		end,
	}
end
