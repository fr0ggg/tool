-- DETTATO (stella K, beam): la voce che detta e stordisce resta. Al primo colpo e poi ogni tre sopra il
-- nemico arriva una grande PENNA STILOGRAFICA: "SCRIVETE!". Scrive in corsivo per terra un ricciolo
-- d'inchiostro che gira attorno a lui sempre piu' stretto (il cerchio avvisa) e lo rallenta: "CORSIVO!".
-- Poi la penna si alza, prende la mira e preme il pennino proprio al centro: "SPLOT!", una MACCHIA blu.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 70, 190)
	local GOLD = Color3.fromRGB(235, 190, 70)
	local NDOT = 14

	local function penna(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.detBusy = G.now() + 3
		local k = S.mul(item)
		local cP = item.colors[1] or BLUE
		local c = G.fxColor(item.fx, BLUE)
		S.say(u.model, "SCRIVETE!", cP, 0.7)
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local barrel = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.7, 0.7), color = cP, mat = "SmoothPlastic", life = 2.9 })
			local nib = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1, 0.5), color = GOLD, mat = "Metal", life = 2.9 })
			local st = { pos = P + Vector3.new(5, 0, 0), h = 0.8, lean = 0.5 }
			S.loop(function(dt, t)
				if not barrel.Parent then
					return false
				end
				local tip = st.pos + UP * st.h
				local cf = CFrame.new(tip) * CFrame.Angles(st.lean, 0, -st.lean * 0.6)
				nib.CFrame = cf * CFrame.new(0, 0.5, 0) * CFrame.Angles(math.pi, 0, 0)
				barrel.CFrame = cf * CFrame.new(0, 2.7, 0) * CFrame.Angles(0, 0, math.pi / 2)
				return true
			end, 2.9)
			S.warn(P, 5, 1.05, c)
			-- il ricciolo in corsivo: gocce d'inchiostro lungo una spirale che si stringe
			local dots = {}
			S.anim(1, function(a)
				local ang = a * math.pi * 5
				local r = 5 - 3.8 * a
				st.pos = P + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
				local n = math.floor(a * NDOT)
				while #dots < n do
					dots[#dots + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = cP, mat = "SmoothPlastic", life = 2.7, cf = CFrame.new(S.ground(st.pos) + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				end
			end)
			S.seq({
				{ 1.05, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "CORSIVO!", c = cP, size = 1 })
					S.hit(u, P, 5, 3 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = w })
					local from = st.pos
					S.anim(0.35, function(a)
						st.pos = from:Lerp(P, a)
						st.h = 0.8 + 6 * S.ease.out(a)
						st.lean = 0.5 * (1 - a)
					end)
					S.warn(P, 3, 0.75, c)
					S.say(nib, "...E PUNTO.", GOLD, 0.6)
				end },
				{ 1.8, function()
					if not u.alive then
						return
					end
					S.anim(0.1, function(a)
						st.h = 6.8 - 6.2 * a
					end)
					S.part({ shape = "Cylinder", size = Vector3.new(0.15, 6.5, 6.5), color = cP, mat = "Glass", transp = 0.15, life = 1.1, cf = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2) })
					S.show("label", P + UP * 7, { tx = "SPLOT!", c = c, size = 1.4 })
					S.show("props", P + UP * 1.5, { c = cP, c2 = c, n = 10, mode = "ball" })
					S.hit(u, P, 3.2, 9 * k, { knock = 10, up = 8, stun = 0.6, fx = item.fx, bag = w })
				end },
				{ 2.4, function()
					S.fade(barrel, 0.4)
					S.fade(nib, 0.4)
					for i = 1, #dots do
						if dots[i].Parent then
							S.fade(dots[i], 0.3)
						end
					end
				end },
			})
		end, "dettato")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.detBusy or 0) then
				return
			end
			penna(ps, item, w)
		end,
	}
end
