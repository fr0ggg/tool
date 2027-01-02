-- SASSO (stella D, lancio): "RIMBALZELLO!". Prendi un sasso piatto e lo lanci basso, come sull'acqua di un lago.
-- Prima compaiono i cinque cerchi dove tocchera': il sasso cerca un nemico diverso a ogni salto (se ce n'e' uno
-- vicino), altrimenti salta sull'acqua finta in direzione dell'ultimo. A ogni rimbalzo "TIC!" e cerchi d'acqua
-- che si allargano. L'ultimo salto, il piu' basso, finisce tra i piedi del bersaglio: "TOC!" e inciampa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 190, 255)
	local GREY = Color3.fromRGB(140, 140, 135)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, WATER)
			local sz = math.clamp(item.size or 1, 0.7, 2)
			local stone = S.model(item, { height = 0.9 * sz })
			S.place(stone, CFrame.new(G.pos(u) + UP * 1.5 + S.dir(u) * 1.5))
			S.say(u.model, "RIMBALZELLO!", item.colors[1] or GREY, 1)
			local pts = {}
			S.seq({
				-- la mira: catena di nemici diversi (al massimo 4), il resto sono salti sull'acqua
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local start = S.ground(G.pos(u))
					local chain, used, prev = {}, {}, start
					for i = 1, 4 do
						local best, bd = nil, 999
						for _, e in ipairs(S.targets(u.team, prev, 30)) do
							local dd = (G.pos(e.u) - prev).Magnitude
							if not used[e.u] and dd < bd then
								best, bd = e.u, dd
							end
						end
						if not best then
							break
						end
						used[best] = true
						chain[#chain + 1] = S.ground(G.pos(best))
						prev = chain[#chain]
					end
					local first = chain[1] or S.ground(start + S.dir(u) * 26)
					local fill = 5 - math.max(1, #chain)
					for i = 1, fill do
						pts[#pts + 1] = S.ground(start:Lerp(first, i / (fill + 1)))
					end
					if #chain == 0 then
						pts[#pts + 1] = first
					end
					for i = 1, #chain do
						pts[#pts + 1] = chain[i]
					end
					for i = 1, #pts do
						S.warn(pts[i], (i == #pts) and 3.2 or 2.6, 0.8 + i * 0.2, c)
					end
				end },
			})
			local hitBy = {}
			local function bounce(i)
				local p = pts[i]
				local last = i == #pts
				S.show("ring", p + UP * 0.2, { c = c, r = last and 4 or 3, n = 2 })
				S.show("label", p + UP * 2.5, { tx = last and "TOC!" or "TIC!", c = last and Color3.new(1, 1, 1) or c, size = last and 1.2 or 0.8 })
				if not u.alive then
					return
				end
				local _, list = S.hit(u, p, last and 3.2 or 2.6, (last and 10 or 6) * k, { knock = last and 10 or 18, fx = item.fx, bag = rec, skip = hitBy })
				for j = 1, #(list or {}) do
					local t = list[j].u
					hitBy[t] = true
					if last then
						-- inciampa: cade in avanti e resta a terra un attimo
						S.status(t, "stun", 1, 1, u)
						G.knock(t, UP * 35)
						S.say(t.model or p, "AHIA!", Color3.new(1, 1, 1), 0.8)
					end
				end
			end
			local function leg(i)
				if i > #pts or not (S.alive(rec) and stone.Parent) then
					if stone.Parent then
						S.fade(stone, 0.4)
					end
					return
				end
				local from = (i == 1) and S.cf(stone).Position or pts[i - 1] + UP * 0.3
				S.fly(stone, from, pts[i] + UP * 0.3, 0.2, math.max(0.8, 3.4 - i * 0.6), function()
					bounce(i)
					leg(i + 1)
				end, 1)
			end
			-- parte quando tutti i cerchi sono a terra da almeno mezzo secondo
			S.seq({ { 1.0, function()
				if #pts > 0 then
					leg(1)
				end
			end } })
		end,
	}
end
