-- SCHEGGE DI CRISTALLO (stella M, shoot): le tre schegge che trapassano restano. Al primo colpo e poi ogni
-- tre le schegge si piantano per terra attorno al nemico e crescono in tre CALICI di cristallo, "TING TING
-- TING!". Un dito invisibile ne accarezza il bordo e i calici cominciano a cantare, sempre piu' acuti:
-- "UUUuuu... IIIiii..." (gli anelli e il cerchio sono l'avviso). Alla nota piu' alta non resistono:
-- "IIIIII-CRASH!", si frantumano tutti insieme e le schegge volano al centro; il nemico resta stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(205, 175, 255)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)
	local SONG = { "UUUuuu...", "OOOooo...", "IIIiii..." }

	local function goblets(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 24)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or LILAC)
		local R = 3.6 * math.clamp(item.size or 1, 0.8, 1.3)
		local from = u.root.Position + UP
		local cups = {}
		for i = 1, 3 do
			local a = i * math.pi * 2 / 3
			local spot = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
			local shard = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.9, 0.6), color = c, mat = "Glass", life = 0.35 })
			S.fly(shard, from, spot + UP * 0.4, 0.3, 1.5, nil, 2)
			local g = {
				spot = spot,
				base = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.3, 1.3), color = c, mat = "Glass", transp = 0.3, life = 2.4 }),
				stem = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.3, 0.3), color = c, mat = "Glass", transp = 0.3, life = 2.4 }),
				bowl = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = c, mat = "Glass", transp = 0.5, life = 2.4 }),
			}
			cups[i] = g
		end
		local st = { h = -3, buzz = 0 }
		local function put(t)
			for i = 1, 3 do
				local g = cups[i]
				if g.bowl.Parent then
					local wob = Vector3.new(math.sin(t * 60 + i) * st.buzz, 0, math.cos(t * 55 + i) * st.buzz)
					local b = g.spot + UP * st.h + wob
					g.base.CFrame = CFrame.new(b + UP * 0.1) * ROT
					g.stem.CFrame = CFrame.new(b + UP * 0.9) * ROT
					g.bowl.CFrame = CFrame.new(b + UP * 2.3)
				end
			end
		end
		put(0)
		S.loop(function(dt, t)
			if not cups[1].bowl.Parent then
				return false
			end
			put(t)
			return true
		end, 2.4)
		S.seq({
			{ 0.3, function()
				S.anim(0.3, function(a)
					st.h = -3 + 3 * S.ease.back(a)
				end)
				S.show("label", P + UP * 5, { tx = "TING TING TING!", c = c, size = 0.8 })
				S.warn(P, R + 0.8, 1.2, c)
			end },
		})
		for n = 1, 3 do
			S.seq({ { 0.55 + n * 0.25, function()
				st.buzz = 0.04 * n
				for i = 1, 3 do
					S.show("ring", cups[i].spot + UP * 2.6, { c = WHITE, r = 0.9 + n * 0.3 })
				end
				S.show("label", P + UP * (5 + n), { tx = SONG[n], c = c, size = 0.6 + n * 0.2 })
			end } })
		end
		S.seq({ { 1.55, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 8, { tx = "IIIIII-CRASH!", c = WHITE, size = 1.3 })
			S.show("sparkle", P + UP * 2, { c = c, n = 18, r = R })
			S.shake(P, 0.6)
			for i = 1, 3 do
				local g = cups[i]
				local p0 = g.spot + UP * 2.3
				S.remove(g.base)
				S.remove(g.stem)
				S.remove(g.bowl)
				for j = 1, 2 do
					local sh = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.8, 0.6), color = c, mat = "Glass", life = 0.5 })
					S.fly(sh, p0 + UP * (j - 1), P + UP * 1.5, 0.25, 0.5, function()
						S.remove(sh)
					end, 2)
				end
			end
			S.hit(u, P, R + 0.8, 9 * k, { knock = 8, stun = 0.7, fx = item.fx, bag = w })
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			goblets(ps, item, w)
		end,
	}
end
