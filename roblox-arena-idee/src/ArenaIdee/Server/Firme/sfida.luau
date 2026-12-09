-- SFIDA (stella T, buff): sfida accettata, ogni colpo che dai ti ridà un po' di vita, come sempre. In piu'
-- davanti al nemico spunta da terra il tuo GUANTONE gigante col pollice alzato: "TI SFIDO: LOTTA DI
-- POLLICI!". Il pollice fa l'inchino a destra e a sinistra, "UNO! DUE! TRE!", gli balla sopra la testa e fa
-- una finta (il cerchio e' l'avviso)... poi lo schiaccia a terra: "PRESO!", e conta "1! 2! 3!" tenendolo
-- fermo. Alla fine lo lascia andare con un pollice in su che lo spinge via: "VINTO! RIVINCITA?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local NAIL = Color3.fromRGB(255, 225, 215)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local H = P - d * 3.6
		local L = 3.4
		local palm = S.part({ size = Vector3.new(3.4, 2.4, 3), color = c1, mat = "Fabric", life = L })
		local cuff = S.part({ size = Vector3.new(3.8, 1.6, 1.4), color = c2, mat = "Metal", life = L })
		local fingers = {}
		for i = 1, 4 do
			fingers[i] = S.part({ size = Vector3.new(0.75, 1.1, 1.2), color = c1, mat = "Fabric", life = L })
		end
		local thumb = S.part({ size = Vector3.new(1.1, 1.1, 3), color = c1, mat = "Fabric", life = L })
		local nail = S.part({ size = Vector3.new(0.8, 0.25, 0.7), color = NAIL, life = L })
		-- y = mano fuori da terra, tip = punta del pollice
		local st = { y = 0, tip = H + UP * 9, bob = true, idle = H + UP * 9 }
		S.loop(function(dt, t)
			if not palm.Parent then
				return false
			end
			local base = CFrame.lookAt(H, H + d) * CFrame.new(0, -4 + 4 * st.y, 0)
			palm.CFrame = base * CFrame.new(0, 2.2, 0)
			cuff.CFrame = base * CFrame.new(0, 2, 2)
			for i = 1, 4 do
				fingers[i].CFrame = base * CFrame.new(-1.2 + (i - 1) * 0.8, 2.8, -1.7) * CFrame.Angles(0.5, 0, 0)
			end
			local root = (base * CFrame.new(1.5, 3.4, -0.5)).Position
			local tip = st.tip
			if st.bob then
				tip = st.idle + sd * math.sin(t * 7) * 1.6 + UP * math.abs(math.cos(t * 7)) * 0.6
			end
			local len = math.max(1, (tip - root).Magnitude)
			thumb.Size = Vector3.new(1.1, 1.1, len)
			thumb.CFrame = CFrame.lookAt((root + tip) / 2, tip)
			nail.CFrame = CFrame.lookAt(tip, tip + (tip - root).Unit) * CFrame.new(0, 0.5, 0.3)
			st.cur = tip
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = S.ease.back(a)
			st.idle = H + UP * (4 + 5 * a)
		end)
		S.say(u.model, "TI SFIDO: LOTTA DI POLLICI!", c1, 0.9)
		local chant = { "UNO!", "DUE!", "TRE!" }
		for i = 1, 3 do
			G.after(0.25 + i * 0.25, function()
				S.show("label", H + UP * 10, { tx = chant[i], c = (i % 2 == 0) and c2 or c1, size = 0.9 })
			end, "sfida conta")
		end
		S.seq({
			{ 0.45, function()
				S.warn(P, 3.4, 1.15, c)
				local from = st.idle
				S.anim(0.4, function(a)
					st.idle = from:Lerp(P + UP * 6, a)
				end)
			end },
			{ 1.15, function()
				st.bob = false
				local from = st.cur or st.idle
				st.tip = from
				S.say(H + UP * 8, "FINTA!", c2, 0.4)
				S.anim(0.25, function(a)
					st.tip = from:Lerp(P + UP * 3, math.sin(a * math.pi))
				end)
			end },
			{ 1.45, function()
				local from = st.tip
				S.anim(0.15, function(a)
					st.tip = from:Lerp(P + UP * 6.5, a)
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.anim(0.08, function(a)
					st.tip = (P + UP * 6.5):Lerp(P + UP * 1.4, a)
				end)
				S.show("label", P + UP * 6, { tx = "PRESO!", c = c, size = 1.3 })
				S.shake(P, 0.4)
				S.hit(u, P, 3.4, 8 * k, { knock = 2, stun = 1, fx = item.fx, bag = bag })
				S.warn(P, 3.8, 0.85, c)
			end },
			{ 1.9, function()
				for i = 1, 3 do
					G.after((i - 1) * 0.2, function()
						if u.alive then
							S.show("label", P + UP * (4 + i), { tx = i .. "!", c = c2, size = 1 })
							S.hit(u, P, 3.4, 1 * k, { knock = 0, fx = item.fx, bag = bag })
						end
					end, "sfida tre")
				end
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.tip = (P + UP * 1.4):Lerp(H + UP * 9, S.ease.out(a))
				end)
				S.show("label", P + UP * 7, { tx = "VINTO!", c = c2, size = 1.4 })
				S.show("confetti", P + UP * 4, { c = c1, c2 = c2, n = 10 })
				S.hit(u, P, 3.8, 5 * k, { knock = 26, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.85, function()
				S.say(H + UP * 9, "RIVINCITA?", c1, 0.5)
				S.anim(0.4, function(a)
					st.y = 1 - a
					st.tip = (H + UP * 9) - UP * 4 * a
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
			G.after(0.2, function()
				go(ps, item)
			end, "sfida")
		end,
	}
end
