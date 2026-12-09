-- FARO DA CANTIERE (stella T, build): il faro da lavoro resta piantato come sempre. In piu' tra te e il
-- nemico si apre un treppiede giallo con un faro grosso che punta il fascio per terra sotto di lui (la
-- macchia di luce e' l'avviso): "QUESTA LUCE PESA!". Il fascio e' cosi' fitto che e' SOLIDO: il faro alza
-- la testa di scatto e la luce lo raccoglie come una pala, "SWOOSH!", su in aria. Poi la riabbassa di
-- piatto: "TUNF!", una sberla di luce che lo spinge via. Il treppiede si richiude: "SI SMONTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 200, 30)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local LIGHT = Color3.fromRGB(255, 245, 190)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cY = item.colors[1] or YEL
		local cK = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, LIGHT)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = S.ground(P - d * 9 + side * 2)
		local Lp = T + UP * 6.5
		local v0 = P - Lp
		local len = v0.Magnitude + 1
		local L = 3.3
		local legs = {}
		for i = 1, 3 do
			legs[i] = S.part({ size = Vector3.new(0.3, 7, 0.3), color = cK, mat = "Metal", life = L })
		end
		local head = S.part({ size = Vector3.new(2.6, 2, 1.4), color = cY, mat = "Metal", life = L })
		local lens = S.part({ size = Vector3.new(2.2, 1.6, 0.2), color = LIGHT, neon = true, transp = 1, life = L })
		local beam = S.part({ size = Vector3.new(3, 0.25, 1), color = LIGHT, neon = true, transp = 1, life = L })
		local spotp = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 5, 5), color = LIGHT, neon = true, transp = 1, life = L })
		-- open = treppiede aperto, tilt = 0 fascio sul nemico .. 1 fascio dritto in cielo, on = acceso
		local st = { open = 0, tilt = 0, on = 0 }
		S.loop(function()
			if not head.Parent then
				return false
			end
			for i = 1, 3 do
				local a = i * 2 * math.pi / 3
				local foot = T + Vector3.new(math.cos(a), 0, math.sin(a)) * (0.4 + 2.2 * st.open)
				local top = T + UP * (1 + 5.5 * st.open)
				local v = top - foot
				legs[i].Size = Vector3.new(0.3, v.Magnitude, 0.3)
				legs[i].CFrame = CFrame.lookAt((foot + top) / 2, top) * CFrame.Angles(math.pi / 2, 0, 0)
			end
			local H = T + UP * (1 + 5.5 * st.open)
			local dv = v0.Unit:Lerp(UP, st.tilt)
			if dv.Magnitude < 0.01 then
				dv = UP
			end
			dv = dv.Unit
			local ref = (math.abs(dv.Y) > 0.98) and d or UP
			head.CFrame = CFrame.lookAt(H, H + dv, ref)
			lens.CFrame = CFrame.lookAt(H + dv * 0.75, H + dv * 2, ref)
			lens.Transparency = 1 - 0.8 * st.on
			local l = len * st.on
			if l > 0.2 then
				beam.Transparency = 0.45
				beam.Size = Vector3.new(3, 0.25, l)
				beam.CFrame = CFrame.lookAt(H + dv * (0.8 + l / 2), H + dv * (0.8 + l), ref)
				spotp.Transparency = (st.tilt < 0.15) and 0.4 or 1
				spotp.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			else
				beam.Transparency = 1
				spotp.Transparency = 1
			end
			return S.alive(rec)
		end, L)
		S.anim(0.35, function(a)
			st.open = S.ease.back(a)
		end)
		S.say(Lp + UP * 3, "LUCE SUL CANTIERE!", cY, 0.7)
		S.warn(P, 3.6, 0.95, c)
		S.seq({
			{ 0.3, function()
				S.show("label", Lp + UP * 2, { tx = "CLAC!", c = cY, size = 0.7 })
				S.anim(0.25, function(a)
					st.on = a
				end)
			end },
			{ 0.6, function()
				S.say(P + UP * 6, "QUESTA LUCE PESA!", LIGHT, 0.6)
			end },
			{ 0.95, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.3, function(a)
					st.tilt = S.ease.out(a) * 0.85
				end)
				S.show("label", P + UP * 6, { tx = "SWOOSH!", c = LIGHT, size = 1.1 })
				S.hit(u, P, 3.6, 5 * k, { knock = 6, up = 34, fx = item.fx, bag = rec })
			end },
			{ 1.45, function()
				S.warn(P, 4, 0.75, c)
				S.say(head, "E ADESSO GIU'!", cY, 0.6)
			end },
			{ 1.9, function()
				S.anim(0.3, function(a)
					st.tilt = 0.85 * (1 - a * a)
				end)
			end },
			{ 2.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TUNF!", c = cY, size = 1.3 })
				S.show("ring", P + UP * 0.5, { c = LIGHT, r = 6 })
				S.shake(P, 0.6)
				S.hit(u, P, 4, 6 * k, { knock = 26, stun = 0.5, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				S.say(Lp + UP * 3, "SI SMONTA!", cK, 0.5)
				S.anim(0.3, function(a)
					st.on = 1 - a
					st.open = 1 - a * 0.8
				end)
			end },
			{ 2.9, function()
				for _, p in ipairs({ head, lens, beam, spotp, legs[1], legs[2], legs[3] }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "faro_da_cantiere")
		end,
	}
end
