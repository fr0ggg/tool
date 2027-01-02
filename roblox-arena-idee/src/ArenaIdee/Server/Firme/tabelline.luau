-- TABELLINE (stella K, shoot): le sette carte in fila restano. Al primo colpo e poi ogni quattro sotto il
-- nemico si stende una TAVOLA PITAGORICA di nove caselle a scacchi: "TRE PER TRE?". Si accende la riga
-- (avviso) e salta su come una fila di tasti, poi la colonna; dove si incrociano, proprio sotto di lui, la
-- casella centrale schizza in alto come un pistone: "FA NOVE!". Poi la tavola si sparpaglia come carte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(245, 245, 235)
	local INK = Color3.fromRGB(35, 35, 40)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local GAP = 2.8

	local function tavola(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.tabBusy = G.now() + 3.2
		local k = S.mul(item)
		local cA = item.colors[1] or INK
		local cB = item.colors[2] or CHALK
		local c = G.fxColor(item.fx, GOLD)
		S.say(u.model, "TRE PER TRE?", c, 0.8)
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local rt = Vector3.new(-d.Z, 0, d.X)
			local tiles, row, colm = {}, {}, {}
			for r = -1, 1 do
				for q = -1, 1 do
					local base = P + rt * (q * GAP) + d * (r * GAP)
					local col = ((r + q) % 2 == 0) and cA or cB
					local t = { base = base, p = S.part({ size = Vector3.new(2.6, 0.4, 2.6), color = col, mat = "SmoothPlastic", life = 3.3, cf = S.face(base + UP * 0.2, d) }) }
					tiles[#tiles + 1] = t
					if r == 0 then
						row[#row + 1] = t
					end
					if q == 0 then
						colm[#colm + 1] = t
					end
				end
			end
			S.show("label", P + UP * 6, { tx = "3 x 3 = ?", c = cB, size = 1 })
			local function light(sel, time)
				for i = 1, #sel do
					sel[i].p.Color = c
					S.warn(sel[i].base, 1.6, time, c)
				end
			end
			local function pop(sel, h, dur)
				for i = 1, #sel do
					local t = sel[i]
					S.anim(dur, function(a)
						if t.p.Parent then
							t.p.CFrame = S.face(t.base + UP * (0.2 + h * math.sin(a * math.pi)), d)
						end
					end)
				end
			end
			S.seq({
				{ 0.1, function()
					light(row, 0.65)
				end },
				{ 0.75, function()
					if not u.alive then
						return
					end
					pop(row, 1.6, 0.35)
					S.show("label", P + UP * 5, { tx = "TRE!", c = c, size = 0.8 })
					S.line(u, P - rt * 4.2, P + rt * 4.2, 1.3, 3 * k, { knock = 4, up = 6, fx = item.fx, bag = w })
				end },
				{ 0.55, function()
					light(colm, 0.65)
				end },
				{ 1.05, function()
					S.warn(P, 2.4, 0.65, GOLD)
				end },
				{ 1.2, function()
					if not u.alive then
						return
					end
					pop(colm, 1.6, 0.35)
					S.show("label", P + UP * 5.5, { tx = "SEI!", c = c, size = 0.9 })
					S.line(u, P - d * 4.2, P + d * 4.2, 1.3, 3 * k, { knock = 4, up = 6, fx = item.fx, bag = w })
				end },
				{ 1.7, function()
					if not u.alive then
						return
					end
					local mid = tiles[5]
					mid.p.Color = GOLD
					pop({ mid }, 4.5, 0.5)
					S.show("label", P + UP * 8, { tx = "FA NOVE!", c = GOLD, size = 1.4 })
					S.show("confetti", P + UP * 4, { c = cA, c2 = cB, n = 12 })
					S.hit(u, P, 2.4, 8 * k, { knock = 6, up = 24, stun = 0.6, fx = item.fx, bag = w })
				end },
				{ 2.4, function()
					for i = 1, #tiles do
						local t = tiles[i]
						if t.p.Parent then
							local a = i * 0.7
							local to = t.base + Vector3.new(math.cos(a), 0, math.sin(a)) * 5 + UP * 1.5
							S.fly(t.p, t.p.Position, to, 0.45, 3, nil, 1)
							S.fade(t.p, 0.5)
						end
					end
				end },
			})
		end, "tabelline")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tabBusy or 0) then
				return
			end
			tavola(ps, item, w)
		end,
	}
end
