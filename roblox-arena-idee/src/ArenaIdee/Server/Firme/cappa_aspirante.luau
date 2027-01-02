-- CAPPA ASPIRANTE (stella O, force): l'aspirazione a cono che tira i nemici resta. Al primo uso e poi ogni
-- tre sul nemico cala dall'alto una CAPPA DA LABORATORIO tutta intera, col suo vetro scorrevole e il camino
-- (il cerchio e' l'avviso). "CAPPA ACCESA!": la ventola parte e lo solleva, "SLUUURP!". Poi la regola del
-- laboratorio, "ABBASSARE IL VETRO!": il vetro scende piano piano... e gli casca addosso, "TUNK!". Alla fine
-- il filtro e' pieno, la cappa trema tutta e "FIUUU!": lo spara in alto su per il camino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local YEL = Color3.fromRGB(255, 210, 60)
	local FUME = Color3.fromRGB(150, 230, 140)

	local function hood(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.hoodT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(185, 190, 200)
		local cB = item.colors[2] or Color3.fromRGB(225, 228, 232)
		local c = G.fxColor(item.fx, YEL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.4
		local B = CFrame.lookAt(P, P + d)
		-- pezzi: pareti, tetto, camino, pale, vetro, maniglia (posa locale rispetto a B)
		local spec = {
			{ Vector3.new(6, 8, 0.4), CFrame.new(0, 4, -3), cA },
			{ Vector3.new(0.4, 8, 6), CFrame.new(-3, 4, 0), cA },
			{ Vector3.new(0.4, 8, 6), CFrame.new(3, 4, 0), cA },
			{ Vector3.new(6.6, 0.7, 6.6), CFrame.new(0, 8.3, 0), cB },
		}
		local parts = {}
		for i = 1, #spec do
			parts[i] = S.part({ size = spec[i][1], color = spec[i][3], mat = "Metal", life = L })
		end
		local chim = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2, 2), color = cA, mat = "Metal", life = L })
		local fan = {}
		for i = 1, 2 do
			fan[i] = S.part({ size = Vector3.new(1.8, 0.15, 0.4), color = c, neon = true, life = L })
		end
		local sash = S.part({ size = Vector3.new(5.6, 3.6, 0.2), color = GLASS, mat = "Glass", transp = 0.45, life = L })
		local handle = S.part({ size = Vector3.new(4, 0.3, 0.3), color = c, neon = true, life = L })
		local st = { y = 14, sash = 6.2, rpm = 1, ang = 0, shake = 0 }
		S.loop(function(dt, t)
			if not sash.Parent then
				return false
			end
			st.ang = st.ang + dt * st.rpm
			local j = st.shake * math.sin(t * 60) * 0.25
			local b = B * CFrame.new(j, st.y, 0)
			for i = 1, #spec do
				parts[i].CFrame = b * spec[i][2]
			end
			chim.CFrame = b * CFrame.new(0, 9.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				fan[i].CFrame = b * CFrame.new(0, 11.25, 0) * CFrame.Angles(0, st.ang + i * math.pi / 2, 0)
			end
			sash.CFrame = b * CFrame.new(0, st.sash, 3)
			handle.CFrame = b * CFrame.new(0, st.sash - 1.8, 3.2)
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = 14 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = P, r = 4 })
		end)
		S.warn(P, 3.5, 0.9, c)
		S.seq({
			{ 0.4, function()
				S.say(P + UP * 9, "CAPPA ACCESA!", c, 0.7)
				S.anim(0.5, function(a)
					st.rpm = 1 + 30 * a
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SLUUURP!", c = FUME, size = 1 })
				S.show("smoke", P + UP * 6, { c = FUME, n = 6, r = 2 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, up = 14, fx = item.fx, bag = bag })
			end },
			{ 1.1, function()
				S.say(P + UP * 9, "ABBASSARE IL VETRO!", GLASS, 0.8)
				S.warn(P, 3.5, 0.6, GLASS)
				S.anim(0.5, function(a)
					st.sash = 6.2 - 2 * a
				end)
			end },
			{ 1.65, function()
				S.anim(0.07, function(a)
					st.sash = 4.2 - 2.4 * a
				end)
			end },
			{ 1.72, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TUNK!", c = GLASS, size = 1.2 })
				S.hit(u, P, 3.5, 6 * k, { knock = 6, stun = 0.7, fx = item.fx, bag = bag })
			end },
			{ 2.0, function()
				S.say(P + UP * 10, "FILTRO PIENO!", Color3.fromRGB(255, 90, 60), 0.7)
				S.warn(P, 3.5, 0.7, c)
				S.anim(0.7, function(a)
					st.shake = a
					st.rpm = 31 + 30 * a
				end)
			end },
			{ 2.7, function()
				st.shake = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * 13, { tx = "FIUUU!", c = c, size = 1.3 })
				S.show("ring", P + UP * 11.5, { c = FUME, r = 3 })
				S.show("smoke", P + UP * 12, { c = FUME, n = 8, r = 2 })
				S.hit(u, P, 3.5, 6 * k, { knock = 6, up = 32, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				for i = 1, #spec do
					S.fade(parts[i], 0.4)
				end
				for _, p in ipairs({ chim, fan[1], fan[2], sash, handle }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.hoodT or 0) then
				return
			end
			hood(ps, item, w)
		end,
	}
end
