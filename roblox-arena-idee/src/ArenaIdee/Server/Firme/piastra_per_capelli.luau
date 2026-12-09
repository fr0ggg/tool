-- PIASTRA PER CAPELLI (stella J, melee): i colpi che scottano restano. Al primo colpo e poi ogni quarto,
-- sul nemico cala dall'alto un ARRICCIACAPELLI gigante che si scalda fino all'arancione ("200 GRADI!").
-- "ARRICCIA!": un nastro rosa gli si avvolge attorno a spirale, salendo, e lo tiene fermo scottandolo.
-- Poi il ferro trema ("TOING...") e il ricciolo scatta come una molla: "MESSA IN PIEGA!", lo fa volare via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(35, 30, 40)
	local PINK = Color3.fromRGB(255, 120, 190)
	local HOT = Color3.fromRGB(255, 140, 40)

	local function curl(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local R = 3.5 * sz
		local cRod = item.colors[1] or BLACK
		local cRib = item.colors[2] or PINK
		local c = G.fxColor(item.fx, HOT)
		local P = S.ground(G.pos(e))
		local H = 9 * sz
		local rod = S.part({ shape = "Cylinder", size = Vector3.new(H, 1.2, 1.2), color = cRod, mat = "Metal", life = 3.2 })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.6, 1.6), color = cRib, life = 3.2 })
		local N = 9
		local rib = {}
		for i = 1, N do
			rib[i] = S.part({ size = Vector3.new(1.6, 0.35, 0.5), color = cRib, life = 3.2, transp = 1 })
		end
		-- st.y = altezza del ferro, st.wind = quanti pezzi di nastro, st.open = raggio della spirale, st.heat 0..1
		local st = { y = 14, wind = 0, open = 1.6, heat = 0, shake = 0, spin = 0 }
		S.loop(function(dt, t)
			if not rod.Parent then
				return false
			end
			st.spin = st.spin + dt * (2 + st.open)
			local jig = Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * 0.15 * st.shake
			local C = P + jig + UP * (st.y + H / 2)
			rod.CFrame = CFrame.new(C) * CFrame.Angles(0, 0, math.pi / 2)
			rod.Color = cRod:Lerp(c, st.heat)
			grip.CFrame = CFrame.new(C + UP * (H / 2 + 1.3)) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, N do
				local a = i * 0.9 + st.spin
				local r = st.open
				local seg = rib[i]
				seg.Transparency = (i <= st.wind) and 0 or 1
				seg.CFrame = CFrame.new(P + Vector3.new(math.cos(a) * r, 0.6 + i * 0.75 * sz, math.sin(a) * r)) * CFrame.Angles(0, -a, 0.3)
			end
			return t < 3.2
		end, 3.2)
		S.anim(0.35, function(a)
			st.y = 14 * (1 - S.ease.out(a))
		end)
		S.anim(0.9, function(a)
			st.heat = a
		end)
		S.say(grip, "200 GRADI!", c, 0.8)
		S.warn(P, R, 0.9, c)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (H + 3), { tx = "ARRICCIA!", c = cRib, size = 1.1 })
				S.hit(u, P, R, 4 * k, { knock = 0, stun = 1.1, burn = 1, fx = item.fx, bag = w })
				S.anim(0.5, function(a)
					st.wind = math.floor(a * N + 0.5)
				end)
			end },
			{ 1.5, function()
				st.shake = 1
				S.say(grip, "TOING...", cRib, 0.6)
				S.warn(P, R + 2, 0.7, cRib)
			end },
			{ 2.2, function()
				st.shake = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * (H + 3), { tx = "MESSA IN PIEGA!", c = cRib, size = 1.3 })
				S.show("sparkle", P + UP * 3, { c = cRib, n = 12 })
				S.fx("pulse", { c = c, pos = P, r = R + 2 })
				S.hit(u, P, R + 2, 8 * k, { knock = 35, up = 24, fx = item.fx, bag = w })
				S.anim(0.4, function(a)
					st.open = 1.6 + a * 7
				end)
			end },
			{ 2.65, function()
				S.fade(rod, 0.4)
				S.fade(grip, 0.4)
				st.wind = 0
				S.show("props", P + UP * 4, { mode = "wedge", c = cRib, n = 6, size = 0.5 })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			curl(ps, item, w)
		end,
	}
end
