-- POP ART (stella P, strike): lo SBAM! a fumetto dai colori sparati resta. In piu' attorno al nemico il
-- pavimento si stampa di PUNTINI da fumetto gialli, rossi e azzurri, in cerchio come una stampa a colori (il
-- cerchio e' l'avviso). I puntini si gonfiano a onda, prima quelli fuori e poi quelli dentro, "POP! POP!", e
-- saltano su come coriandoli giganti. Al centro resta l'ultimo, enorme: si apre in una STELLA A PUNTE
-- gialla col bordo nero, ritta come in una vignetta, "KA-PAU!", e lo scaraventa via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(20, 20, 25)
	local RINGS = { { 10, 5.5 }, { 6, 3 } }
	-- la punta: il triangolo del cuneo ritto verso chi guarda, la punta verso fuori
	local ROT = CFrame.fromMatrix(Vector3.new(), Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(0, -1, 0))

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local pal = {
				item.colors[1] or Color3.fromRGB(255, 220, 40),
				item.colors[2] or Color3.fromRGB(235, 40, 50),
				item.colors[3] or Color3.fromRGB(40, 200, 235),
			}
			local c = G.fxColor(item.fx, pal[1])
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
				local L = 3.4
				local flat = CFrame.Angles(0, 0, math.pi / 2)
				-- i puntini: { parte, posizione, anello, salto }
				local dots = {}
				for r = 1, #RINGS do
					local n, rad = RINGS[r][1], RINGS[r][2]
					for i = 1, n do
						local a = (i + r * 0.5) * 2 * math.pi / n
						local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * rad
						local part = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.1, 0.1), color = pal[(i + r) % 3 + 1], neon = true, life = L })
						dots[#dots + 1] = { part, p, r, { h = 0, s = 0, spin = 0 } }
					end
				end
				local core = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.1, 0.1), color = pal[1], neon = true, life = L })
				local spikes = {}
				for i = 1, 8 do
					spikes[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.1, 1.6), color = (i % 2 == 1) and pal[1] or pal[2], life = L })
				end
				local back = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.1, 0.1), color = BLACK, life = L })
				local st = { core = 0, star = 0 }
				local C = P + UP * 3.2
				local face = CFrame.lookAt(C, C - d)
				S.loop(function(dt, t)
					if not core.Parent then
						return false
					end
					for i = 1, #dots do
						local o = dots[i]
						local s = o[4].s
						o[1].Size = Vector3.new(0.15, 1.8 * s + 0.05, 1.8 * s + 0.05)
						o[1].CFrame = CFrame.new(o[2] + UP * (0.1 + o[4].h)) * CFrame.Angles(o[4].spin, 0, 0) * flat
					end
					local cs = 3 * st.core + 0.05
					core.Size = Vector3.new(0.15, cs, cs)
					core.CFrame = CFrame.new(P + UP * 0.1) * flat
					local len = 4.5 * st.star + 0.05
					for i = 1, 8 do
						local a = i * math.pi / 4 + math.sin(t * 20) * 0.03
						spikes[i].Size = Vector3.new(0.3, 1.4 * st.star + 0.05, len)
						spikes[i].CFrame = face * CFrame.Angles(0, 0, a) * CFrame.new(0, 1 + len / 2, 0) * ROT
					end
					local bs = 3.4 * st.star + 0.05
					back.Size = Vector3.new(0.2, bs, bs)
					back.CFrame = face * CFrame.new(0, 0, 0.2) * CFrame.Angles(0, math.pi / 2, 0)
					return S.alive(rec)
				end, L)
				-- 1) la stampa: i puntini compaiono
				S.say(P + UP * 7, "STAMPA A COLORI!", pal[3], 0.7)
				S.warn(P, 6, 1.0, c)
				S.anim(0.35, function(a)
					for i = 1, #dots do
						dots[i][4].s = S.ease.back(a)
					end
					st.core = S.ease.back(a) * 0.6
				end)
				local function wave(ring, dmg, rad)
					local list = {}
					for i = 1, #dots do
						if dots[i][3] == ring then
							list[#list + 1] = dots[i][4]
						end
					end
					for i = 1, #list do
						local o = list[i]
						G.after(i * 0.03, function()
							S.anim(0.45, function(a)
								o.s = 1 + 0.5 * a
								o.h = 6 * a * (1 - a) * 2
								o.spin = a * 4
							end, function()
								o.s = 0
							end)
						end, "pop_art onda")
					end
					S.show("label", P + UP * 6, { tx = "POP! POP!", c = pal[ring + 1], size = 1 })
					if u.alive then
						S.hit(u, P, rad, dmg * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
					end
				end
				S.seq({
					{ 0.95, function()
						wave(1, 3, 6)
						S.warn(P, 4, 0.55, c)
					end },
					{ 1.5, function()
						wave(2, 3, 4)
						S.warn(P, 3.6, 0.7, c)
						S.anim(0.6, function(a)
							st.core = 0.6 + 0.8 * a
						end)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.core = 0
						S.anim(0.18, function(a)
							st.star = S.ease.back(a)
						end)
						S.show("label", C + UP * 5, { tx = "KA-PAU!", c = pal[2], size = 1.5 })
						S.shake(P, 0.6)
						S.hit(u, P, 3.6, 9 * k, { knock = 22, up = 10, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						for i = 1, 8 do
							S.fade(spikes[i], 0.3)
						end
						S.fade(back, 0.3)
						S.fade(core, 0.3)
					end },
				})
			end, "pop_art")
		end,
	}
end
