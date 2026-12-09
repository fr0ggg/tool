-- SHURIKEN (stella C, arma): i lanci normali restano. Ogni quarto lancio fai una piroetta e lanci
-- CINQUE shuriken grandi a ventaglio che girano fischiando. Dove si piantano (per terra o addosso a un
-- nemico, e allora restano attaccati a lui) lampeggiano rossi per mezzo secondo, poi uno dopo l'altro,
-- da sinistra a destra, scoppiano in sbuffi di fumo: "POF! POF! POF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 190)
	local BLINK = Color3.fromRGB(255, 50, 50)
	local SMOKE = Color3.fromRGB(80, 80, 90)

	local function rotY(v, ang)
		local c, s = math.cos(ang), math.sin(ang)
		return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
	end

	local function handPos(u, dir)
		local chest = u.root.Position + UP * 0.8
		local m = G.muzzle and G.muzzle(u)
		if not m or (m - chest).Magnitude > 8 then
			m = chest + dir * 1.8
		end
		return m
	end

	local function fan(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or STEEL)
		local dir = S.dir(u, ps.aim)
		local range = 20
		item.ready = math.max(item.ready or 0, G.now() + 1.2)
		S.fx("swing", { model = u.model, c = c, arc = 360, reach = 3, n = 1, spin = true })
		S.say(u.model, "HYAA!", c, 0.6)
		local from = handPos(u, dir)
		local stars = {}
		for i = 1, 5 do
			local d = rotY(dir, math.rad((i - 3) * 14))
			local star = S.part({ size = Vector3.new(0.15, 1.6, 1.6), shape = "Cylinder", color = c, mat = "Metal", life = 3 })
			local st = { part = star, stuck = nil, at = nil }
			stars[i] = st
			local prev = from
			local seen = {}
			S.anim(0.35, function(a)
				if not star.Parent or st.at then
					return
				end
				local p = from + d * range * a
				star.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 40, math.pi / 2)
				-- in volo non fa male (nessun avviso ancora): si pianta solo addosso
				local got = S.sweep(u, prev, p, 1, 0, { knock = 0, bag = w }, seen)
				prev = p
				if got[1] then
					st.stuck = got[1]
					st.at = p
				end
			end, function()
				if not star.Parent then
					return
				end
				st.at = st.at or S.ground(from + d * range) + UP * 0.4
				-- lampeggia rosso (avviso), poi scoppia; quelli piantati addosso seguono il nemico
				local base = 0.5 + (i - 1) * 0.15
				S.anim(base, function(a)
					if not star.Parent then
						return
					end
					local p = st.at
					if st.stuck and st.stuck.alive then
						p = G.pos(st.stuck) + UP * 0.5
					end
					star.CFrame = CFrame.new(p) * CFrame.Angles(0.6, 0, math.pi / 2)
					star.Color = (math.floor(a * base * 8) % 2 == 0) and BLINK or c
				end, function()
					local p = star.Position
					S.remove(star)
					if not u.alive then
						return
					end
					S.fx("poof", { pos = p, r = 3, c = SMOKE })
					S.show("smoke", p, { c = SMOKE, n = 3 })
					S.say(p + UP * 2, "POF!", Color3.new(1, 1, 1), 0.5)
					S.hit(u, p, 3, 5 * k, { knock = 20, fx = item.fx, bag = w })
				end)
			end)
		end
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 4 ~= 0 then
				return false
			end
			return fan(ps, item, w)
		end,
	}
end
