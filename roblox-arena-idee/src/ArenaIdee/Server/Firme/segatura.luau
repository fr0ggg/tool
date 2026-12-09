-- SEGATURA (stella S, aura): la nuvola di segatura dove non si vede niente resta. In piu' sotto il nemico si
-- stende un TAPPETO DI SEGATURA soffice: ogni passo che fa ci lascia un'impronta. "LE TUE ORME TI
-- SEGUONO!": le impronte si accendono una alla volta (ognuna col suo cerchietto) e, nell'ordine in cui le ha
-- lasciate, sbuffano su una dopo l'altra rincorrendolo, "PUF! PUF! PUF!". Poi tutte le impronte saltellano
-- fino ai suoi piedi, "TIP TAP", e scoppiano insieme in un polverone che lo rallenta: "NON VEDO PIU' NIENTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(230, 200, 150)
	local BEIGE = Color3.fromRGB(210, 185, 150)
	local PRINT = Color3.fromRGB(150, 105, 60)
	local NP = 5

	local function carpet(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or DUST
		local cB = item.colors[2] or BEIGE
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 150, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.9
		local mat = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1, 1), color = cD, mat = "Sand", life = L })
		local prints, at = {}, {}
		for i = 1, NP do
			prints[i] = S.part({ size = Vector3.new(0.9, 0.12, 1.5), color = PRINT, mat = "Sand", transp = 1, life = L })
		end
		local st = { r = 1 }
		mat.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
		S.anim(0.35, function(a)
			st.r = 1 + 15 * S.ease.out(a)
			mat.Size = Vector3.new(0.25, st.r, st.r)
		end)
		S.show("smoke", P, { c = cD, c2 = cB, n = 10, r = 6 })
		S.say(P + UP * 5, "TAPPETO DI SEGATURA!", cD, 0.8)
		-- impronte: dove sta il nemico ogni 0,2 s (alternando piede destro e sinistro)
		for i = 1, NP do
			G.after(0.15 + 0.2 * i, function()
				local p = P
				if e.alive then
					p = S.ground(G.pos(e))
					if (p - P).Magnitude > 7.5 then
						p = P + (p - P).Unit * 7.5
					end
				end
				local foot = side * (((i % 2 == 0) and 0.6 or -0.6)) + d * ((i - 3) * 0.5)
				at[i] = p + foot + UP * 0.25
				prints[i].CFrame = CFrame.lookAt(at[i], at[i] + d)
				prints[i].Transparency = 0
				S.show("label", at[i] + UP * 2, { tx = "pat", c = PRINT, size = 0.4 })
			end, "segatura orma")
		end
		G.after(1.25, function()
			S.say(P + UP * 6, "LE TUE ORME TI SEGUONO!", PRINT, 0.9)
		end, "segatura fumetto")
		for i = 1, NP do
			G.after(1.0 + 0.15 * i, function()
				if at[i] then
					prints[i].Color = c
					S.warn(at[i], 2.6, 0.6, c)
				end
			end, "segatura avviso")
			G.after(1.6 + 0.15 * i, function()
				if not (at[i] and u.alive) then
					return
				end
				prints[i].Color = PRINT
				S.show("smoke", at[i], { c = cD, n = 4, r = 1 })
				S.show("label", at[i] + UP * 3, { tx = "PUF!", c = cB, size = 0.6 })
				S.hit(u, at[i], 2.6, 2 * k, { knock = 6, up = 6, fx = item.fx, bag = bag })
			end, "segatura sbuffo")
		end
		G.after(2.5, function()
			if not u.alive then
				return
			end
			local T = e.alive and S.ground(G.pos(e)) or P
			if (T - P).Magnitude > 9 then
				T = P
			end
			S.warn(T, 4, 0.75, c)
			S.show("label", T + UP * 3, { tx = "TIP TAP", c = PRINT, size = 0.6 })
			for i = 1, NP do
				if at[i] then
					local a0 = at[i]
					local a1 = T + Vector3.new(math.cos(i * 1.25), 0, math.sin(i * 1.25)) * 1.4 + UP * 0.25
					S.anim(0.6, function(a)
						local p = a0:Lerp(a1, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 0.9
						prints[i].CFrame = CFrame.lookAt(p, p + (a1 - a0 + d * 0.01))
					end)
				end
			end
			G.after(0.75, function()
				for i = 1, NP do
					S.fade(prints[i], 0.1)
				end
				S.show("smoke", T, { c = cD, c2 = cB, n = 16, r = 5 })
				S.say(T + UP * 6, "NON VEDO PIU' NIENTE!", cB, 0.8)
				if u.alive then
					S.hit(u, T, 4, 7 * k, { knock = 14, slow = 2.5, stun = 0.4, fx = item.fx, bag = bag })
				end
				S.fade(mat, 0.5)
			end, "segatura polverone")
		end, "segatura finale")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				carpet(ps, item)
			end, "segatura")
		end,
	}
end
