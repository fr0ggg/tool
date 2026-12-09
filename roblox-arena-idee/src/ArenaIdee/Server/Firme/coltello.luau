-- COLTELLO (stella D, arma): le coltellate normali restano. Al primo colpo e poi ogni 8, "CHI HA
-- FAME?": davanti a te spunta una pagnotta gigante e il coltello la affetta in quattro fette alte come
-- porte, in fila verso la mira. Sotto la fila il coltello spalma una striscia di burro lucido (e' anche
-- l'avviso). Poi tocchi la prima fetta e cadono a domino "TUMP! TUMP! TUMP!": chi sta sul burro
-- scivola a sedere e resta schiacciato sotto le fette.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CRUST = Color3.fromRGB(200, 140, 70)
	local CRUMB = Color3.fromRGB(250, 230, 185)
	local BUTTER = Color3.fromRGB(255, 230, 110)

	local function sandwich(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BUTTER)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local start = S.ground(G.pos(u) + dir * 4)
		local gap = 3.6 * math.clamp(item.size or 1, 0.8, 1.4)
		local H = 6 * math.clamp(item.size or 1, 0.8, 1.4)
		S.say(u.model, "CHI HA FAME?", BUTTER, 1)
		-- la striscia di burro (avviso lungo tutta la fila)
		local len = gap * 4 + H
		local butter = S.part({ size = Vector3.new(4.5, 0.12, len), cf = S.face(start + dir * (len / 2) + UP * 0.07, dir), color = c, transp = 0.15, mat = "Glass", life = 3.4 })
		S.fade(butter, 3.3)
		S.line(u, start, start + dir * len, 0, 0, { bag = w }) -- (nessun danno: solo per coerenza dei bersagli)
		for i = 1, 4 do
			S.warn(start + dir * (gap * (i - 1) + H * 0.6), 3, 1.2, c)
		end
		-- le fette spuntano una alla volta (il coltello "affetta")
		local slices = {}
		for i = 1, 4 do
			local base = start + dir * (gap * (i - 1))
			local s = S.part({ size = Vector3.new(H * 0.85, H, 0.7), color = CRUMB, life = 3.2 })
			local crust = S.part({ size = Vector3.new(H * 0.9, H * 1.05, 0.5), color = CRUST, life = 3.2 })
			slices[i] = { s = s, crust = crust, base = base, ang = 0 }
			S.seq({
				{ (i - 1) * 0.12, function()
					S.show("label", base + UP * (H + 1), { tx = "ZAC!", c = Color3.fromRGB(220, 220, 230), size = 0.6 })
				end },
			})
		end
		local function place(sl)
			-- ruota sul bordo davanti alla fetta
			local cf = S.face(sl.base, dir) * CFrame.new(0, 0, -0.35) * CFrame.Angles(-sl.ang, 0, 0) * CFrame.new(0, H / 2, 0.35)
			if sl.s.Parent then
				sl.s.CFrame = cf
				sl.crust.CFrame = cf * CFrame.new(0, 0, 0.45)
			end
		end
		for i = 1, 4 do
			place(slices[i])
		end
		-- domino: ogni fetta cade 0,18 s dopo la precedente
		for i = 1, 4 do
			S.seq({
				{ 1.2 + (i - 1) * 0.18, function()
					if not u.alive then
						return
					end
					local sl = slices[i]
					S.anim(0.25, function(a)
						sl.ang = (math.pi / 2) * a * a
						place(sl)
					end, function()
						local at = sl.base + dir * (H * 0.6)
						S.show("label", at + UP * 3, { tx = "TUMP!", c = CRUST, size = 0.8 })
						S.fx("thud", { pos = at, r = 3 })
						S.hit(u, at, 3, (i == 4 and 6 or 3) * k, { knock = 15, stun = 0.5, fx = item.fx, bag = w })
						S.fade(sl.s, 0.6)
						S.fade(sl.crust, 0.6)
					end)
				end },
			})
		end
		item.ready = G.now() + 2
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 8 ~= 1 then
				return false
			end
			return sandwich(ps, item, w)
		end,
	}
end
