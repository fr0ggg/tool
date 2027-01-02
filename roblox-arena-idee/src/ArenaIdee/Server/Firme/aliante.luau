-- ALIANTE (stella J, move): plani lunghissimo come sempre. In piu' sotto il nemico si accende una TERMICA:
-- una colonna d'aria calda che gira piena di foglie e polvere (il cerchio e' l'avviso) e lo solleva in
-- aria. Un aliante bianco ci entra e sale a spirale, giro dopo giro, "SI SALE!". In cima si ferma un
-- attimo senza un rumore ("...shhh..."), poi punta il muso in giu' e cala in PICCHIATA dritto al centro
-- della colonna: "FIUUU... TUMP!", con un'onda d'aria che spazza via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WARM = Color3.fromRGB(255, 200, 120)
	local LEAF = Color3.fromRGB(190, 140, 60)
	local WHITE = Color3.fromRGB(245, 245, 245)

	local function thermal(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, WARM)
		local T = S.ground(G.pos(e))
		local R = 4.5
		S.warn(T, R, 0.65, c)
		S.show("ring", T + UP * 0.2, { c = WARM, r = R, dur = 0.65 })
		-- la colonna: foglie e polvere che girano salendo
		local bits = {}
		for i = 1, 8 do
			bits[i] = S.part({ size = (i % 2 == 0) and Vector3.new(0.6, 0.1, 0.8) or Vector3.new(0.5, 0.5, 0.5), color = (i % 2 == 0) and LEAF or WARM,
				transp = (i % 2 == 0) and 0 or 0.5, shape = (i % 2 == 1) and "Ball" or nil, life = 3.2 })
		end
		local col = S.part({ shape = "Cylinder", size = Vector3.new(16, R * 1.6, R * 1.6), color = WARM, transp = 0.85, life = 3.2, shadow = false,
			cf = CFrame.new(T + UP * 8) * CFrame.Angles(0, 0, math.pi / 2) })
		S.loop(function(dt, t)
			if not bits[1].Parent then
				return false
			end
			for i = 1, #bits do
				local a = t * 4 + i * 0.8
				local h = ((t * 6 + i * 2) % 16)
				bits[i].CFrame = CFrame.new(T + Vector3.new(math.cos(a), 0, math.sin(a)) * (R * 0.6 + h * 0.08) + UP * h) * CFrame.Angles(a, a * 2, 0)
			end
			return u.alive
		end, 3.2)
		local ok, gl = pcall(S.model, item, { height = 3 })
		if not (ok and gl) then
			return
		end
		S.remove(gl, 3.3)
		S.place(gl, CFrame.new(T + Vector3.new(R * 2, 3, 0)))
		local st = {}
		S.seq({
			{ 0.65, function()
				if not u.alive then
					return
				end
				S.show("label", T + UP * 5, { tx = "WHOOSH!", c = WARM, size = 0.9 })
				S.hit(u, T, R, 3 * k, { knock = 2, up = 26, fx = item.fx, bag = bag })
				S.say(gl, "SI SALE!", cW, 0.9)
				-- spirale in salita dentro la colonna
				S.anim(1.05, function(a)
					if not gl.Parent then
						return
					end
					local ang = a * math.pi * 4
					local r = R * 2 - R * 0.8 * a
					local p = T + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r + UP * (3 + 14 * a)
					local tan = Vector3.new(-math.sin(ang), 0, math.cos(ang))
					S.place(gl, CFrame.lookAt(p, p + tan) * CFrame.Angles(0, 0, 0.5))
				end)
			end },
			{ 1.75, function()
				if not (u.alive and gl.Parent) then
					return
				end
				local tgt = S.enemy(u, 60)
				st.T = tgt and S.ground(G.pos(tgt)) or T
				S.say(gl, "...shhh...", Color3.fromRGB(200, 200, 210), 0.6)
				S.warn(st.T, 5, 0.7, c)
				local p0 = S.cf(gl).Position
				S.anim(0.3, function(a)
					if gl.Parent then
						S.place(gl, CFrame.lookAt(p0, st.T) * CFrame.Angles(0, 0, a * math.pi))
					end
				end)
			end },
			{ 2.15, function()
				if not (u.alive and gl.Parent and st.T) then
					return
				end
				local p0 = S.cf(gl).Position
				S.say(gl, "FIUUU...", cW, 0.4)
				S.anim(0.3, function(a)
					if gl.Parent then
						local p = p0:Lerp(st.T + UP * 1.5, a * a)
						S.place(gl, CFrame.lookAt(p, st.T) * CFrame.Angles(0, 0, a * 6))
						if a > 0.4 then
							S.part({ size = Vector3.new(0.3, 0.3, 2), color = WHITE, transp = 0.4, neon = true, life = 0.3, cf = CFrame.lookAt(p, st.T) })
						end
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", st.T + UP * 6, { tx = "TUMP!", c = cW, size = 1.4 })
					S.fx("nova", { c = WARM, pos = st.T + UP, r = 6 })
					S.shake(st.T, 0.7)
					S.hit(u, st.T, 5, 10 * k, { knock = 40, up = 10, fx = item.fx, bag = bag })
					S.fade(gl, 0.4)
					S.fade(col, 0.4)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			thermal(ps, item)
		end,
	}
end
