-- SCHEDA VIDEO (stella O, beam): il raggio rovente resta. Al primo raggio e poi ogni quattro ti spunta
-- accanto la scheda video con le sue due ventole che girano a palla: "RENDERING...". Dalle ventole volano
-- fuori dei triangoli che si incastrano sopra il nemico in un macigno a poligoni (il cerchio e' l'avviso):
-- "25%"... "100%"... il macigno diventa rovente, "ULTRA DETTAGLI!", e gli piomba in testa: "POLIGONI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local GREY = Color3.fromRGB(120, 125, 135)
	local HOT = Color3.fromRGB(255, 70, 50)

	local function render(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		w.gpuT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLACK
		local cH = item.colors[2] or HOT
		local c = G.fxColor(item.fx, cH)
		local P = S.ground(G.pos(e))
		local L = 3
		local card = S.part({ size = Vector3.new(4.2, 1.4, 0.5), color = cB, mat = "Metal", life = L })
		local strip = S.part({ size = Vector3.new(4.2, 0.15, 0.55), color = cH, neon = true, life = L })
		local fans = {}
		for i = 1, 2 do
			fans[i] = {
				S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.2, 1.2), color = GREY, life = L }),
				S.part({ size = Vector3.new(0.1, 1.1, 0.25), color = cB, life = L }),
				S.part({ size = Vector3.new(0.1, 0.25, 1.1), color = cB, life = L }),
			}
		end
		local st = { rpm = 4, ang = 0, cy = 9, rot = 0, drop = false }
		S.loop(function(dt)
			if not (card.Parent and u.alive) then
				return false
			end
			st.ang = st.ang + dt * st.rpm
			local C = CFrame.lookAt(G.pos(u) + UP * 4.5, P + UP * 4.5) * CFrame.new(2.6, 0, 0)
			card.CFrame = C
			strip.CFrame = C * CFrame.new(0, 0.75, 0)
			for i = 1, 2 do
				local F = C * CFrame.new((i - 1.5) * 2, 0, -0.35) * CFrame.Angles(0, math.pi / 2, 0)
				fans[i][1].CFrame = F
				fans[i][2].CFrame = F * CFrame.Angles(st.ang, 0, 0)
				fans[i][3].CFrame = F * CFrame.Angles(st.ang, 0, 0)
			end
			return true
		end, L)
		S.anim(0.8, function(a)
			st.rpm = 4 + 36 * a
		end)
		S.say(card, "RENDERING...", cH, 0.8)
		-- i triangoli del macigno: posizione e rotazione rispetto al centro
		local offs = {}
		local tris = {}
		for i = 1, 8 do
			local yaw = i * math.pi / 4
			local up = (i % 2 == 0) and 0.7 or -0.7
			offs[i] = CFrame.Angles(0, yaw, 0) * CFrame.new(0, up, -0.9) * CFrame.Angles(up > 0 and 0 or math.pi, 0, 0)
			tris[i] = S.part({ shape = "Wedge", size = Vector3.new(2.2, 1.6, 2), color = GREY, mat = "SmoothPlastic", transp = 1, life = L })
		end
		local placed = {}
		S.loop(function(dt)
			if not tris[1].Parent then
				return false
			end
			st.rot = st.rot + dt * (st.drop and 6 or 1.5)
			local C = CFrame.new(P + UP * st.cy) * CFrame.Angles(0, st.rot, 0)
			for i = 1, 8 do
				if placed[i] and tris[i].Parent then
					tris[i].CFrame = C * offs[i]
				end
			end
			return true
		end, L)
		for i = 1, 8 do
			G.after(0.25 + i * 0.1, function()
				if not (u.alive and card.Parent) then
					return
				end
				tris[i].Transparency = 0
				S.fly(tris[i], card.Position, P + UP * 9, 0.25, 3, function()
					placed[i] = true
				end)
				if i == 2 or i == 4 or i == 8 then
					S.show("label", P + UP * 12, { tx = (i == 8) and "100%" or ((i == 2) and "25%" or "50%"), c = cH, size = 0.7 })
				end
			end, "scheda_video triangolo")
		end
		S.seq({
			{ 1.3, function()
				S.warn(P, 4.5, 0.75, c)
				S.say(P + UP * 12, "ULTRA DETTAGLI!", c, 0.7)
				for i = 1, 8 do
					tris[i].Color = c
					tris[i].Material = Enum.Material.Neon
				end
			end },
			{ 2.05, function()
				st.drop = true
				S.anim(0.14, function(a)
					st.cy = 9 - 7.5 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "POLIGONI!", c = c, size = 1.3 })
					S.fx("blast", { c = c, pos = P, r = 4.5 })
					S.shake(P, 0.6)
					S.hit(u, P, 4.5, 12 * k, { knock = 22, up = 6, fx = item.fx, bag = bag })
					for i = 1, 8 do
						placed[i] = false
						local a = i * math.pi / 4
						S.fly(tris[i], tris[i].Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6) + UP * 0.5, 0.4, 2, function()
							S.fade(tris[i], 0.3)
						end)
					end
					S.say(card, "FPS AL MASSIMO!", cH, 0.6)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.gpuT or 0) then
				return
			end
			render(ps, item, w)
		end,
	}
end
