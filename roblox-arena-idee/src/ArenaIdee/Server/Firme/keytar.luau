-- KEYTAR (stella K, shoot): i due laser colorati a ogni accordo restano. Al primo colpo e poi ogni sesto,
-- sotto il nemico si accende una PISTA RETRO': una griglia di neon rosa e azzurro, e dietro di lui sorge un
-- grande sole al tramonto a strisce: "RETRO'!". Tu attacchi un arpeggio, "TI-TI-TIII...", e a ogni nota una
-- striscia del sole si stacca e sfreccia sulla griglia come un laser orizzontale. L'ultima, la piu'
-- grossa, "WAAAH!", lo travolge e lo spinge via; poi il sole tramonta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 70, 190)
	local CYAN = Color3.fromRGB(60, 230, 255)
	local SUN = Color3.fromRGB(255, 150, 60)
	local NOTES = { "TI!", "TI!", "TIII!" }

	local function retro(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local pink = G.fxColor(item.fx, item.colors[2] or PINK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = CFrame.lookAt(P + UP * 0.1, P + UP * 0.1 + d)
		-- la griglia: 4 righe lungo la corsia e 4 di traverso
		local grid = {}
		for i = 1, 8 do
			grid[i] = S.part({ size = Vector3.new(0.25, 0.1, 0.25), color = (i <= 4) and pink or CYAN, neon = true, life = 3.4 })
		end
		local S0 = P + d * 8
		local sun = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 9, 9), color = SUN, neon = true, life = 3.4 })
		local st = { g = 0, sunY = -5 }
		S.loop(function(dt, t)
			if not sun.Parent then
				return false
			end
			for i = 1, 4 do
				local x = (i - 2.5) * 3.2
				grid[i].Size = Vector3.new(0.25, 0.1, 13 * st.g)
				grid[i].CFrame = F * CFrame.new(x, 0, 0)
				grid[i + 4].Size = Vector3.new(13 * st.g, 0.1, 0.25)
				grid[i + 4].CFrame = F * CFrame.new(0, 0, (i - 2.5) * 3.2 + ((t * 3) % 3.2) - 1.6)
			end
			sun.CFrame = CFrame.lookAt(S0 + UP * st.sunY, S0 + UP * st.sunY + d) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, 3.4)
		S.anim(0.35, function(a)
			st.g = S.ease.out(a)
		end)
		S.anim(0.7, function(a)
			st.sunY = -5 + 6.5 * S.ease.out(a)
		end)
		S.say(S0 + UP * 7, "RETRO'!", pink, 1)
		S.warn(P, 5, 1.0, pink)
		local function stripe(i, at, big)
			S.seq({ { at, function()
				if not (u.alive and sun.Parent) then
					return
				end
				S.say(u.model, big and "WAAAH!" or NOTES[i], big and pink or CYAN, 0.4)
				local h = big and 1.6 or 0.6
				local y = big and 2.2 or (0.8 + i * 0.7)
				local bar = S.part({ size = Vector3.new(10, h, 0.5), color = big and pink or SUN, neon = true, life = 0.8 })
				local A = S0 + UP * y
				local B = P - d * 8 + UP * y
				S.anim(0.5, function(a)
					if bar.Parent then
						bar.CFrame = CFrame.lookAt(A:Lerp(B, a), B)
					end
				end, function()
					S.remove(bar)
				end)
				S.seq({ { 0.25, function()
					if not u.alive then
						return
					end
					if big then
						S.show("label", P + UP * 6, { tx = "ZWAAAM!", c = pink, size = 1.3 })
						S.hit(u, P + d * 1, 5, 6 * k, { knock = 35, up = 10, stun = 0.4, fx = item.fx, bag = w })
					else
						S.show("sparkle", P + UP * 2, { c = CYAN, n = 5 })
						S.hit(u, P, 5, 2.5 * k, { knock = 6, fx = item.fx, bag = w })
					end
				end } })
			end } })
		end
		stripe(1, 0.75, false)
		stripe(2, 1.05, false)
		stripe(3, 1.35, false)
		S.seq({ { 1.0, function()
			S.warn(P, 5, 1.2, pink)
		end } })
		stripe(4, 1.95, true)
		S.seq({ { 2.5, function()
			S.anim(0.6, function(a)
				st.sunY = 1.5 - 6.5 * a
				st.g = 1 - a
			end)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() - (w.retroT or -10) < 3 then
				return
			end
			w.retroT = G.now()
			retro(ps, item, w)
		end,
	}
end
