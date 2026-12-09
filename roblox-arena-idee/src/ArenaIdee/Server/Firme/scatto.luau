-- SCATTO (stella T, move): scatti in avanti e lasci solo una nuvoletta di polvere, come sempre. Ma la
-- nuvoletta resta li' sbigottita, apre due occhietti: "EHI! E IO?!". Mette fuori due gambette, scalda i
-- motori con le gambe che girano a ruota sul posto ("ZIIIP!", la riga per terra e' l'avviso) e ti corre
-- dietro... solo che non sa frenare: ti sorpassa, travolge chi trova davanti a te, "SCUSATE!", e in fondo
-- inchioda e si sfalda in uno sbuffo che lascia tutti tossicchianti e confusi: "PUFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(235, 232, 225)
	local DARK = Color3.fromRGB(40, 40, 45)

	local function puff(ps, item, S0, look)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or DUST
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(180, 180, 190))
		local L = 3.2
		local blobs, eyes, legs = {}, {}, {}
		for i = 1, 3 do
			blobs[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.2), color = cD, life = L })
		end
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.6, 0.45), color = DARK, life = L, transp = 1 })
			legs[i] = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = DARK, life = L, transp = 1 })
		end
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6, 2.6), color = cD, transp = 1, life = L })
		local strip = S.part({ size = Vector3.new(1.4, 0.1, 1), color = c, neon = true, transp = 1, life = L })
		-- pos: punto a terra della nuvola; spin: giro delle gambe; shake: tremolio; sc: grandezza
		local st = { pos = S0, spin = 0, spd = 0, shake = 0, sc = 0.3 }
		S.loop(function(dt, t)
			if not blobs[1].Parent then
				return false
			end
			st.spin = st.spin + st.spd * dt
			local base = st.pos + UP * 2.6 + Vector3.new(math.sin(t * 40), 0, math.cos(t * 37)) * 0.15 * st.shake
			local F = S.face(base, look)
			for i = 1, 3 do
				blobs[i].Size = Vector3.new(2.6, 2.2, 2.2) * st.sc
				blobs[i].CFrame = F * CFrame.new((i - 2) * 1.3 * st.sc, (i == 2) and 0.5 * st.sc or 0, 0)
			end
			for i = 1, 2 do
				local sx = (i == 1) and 1 or -1
				eyes[i].CFrame = F * CFrame.new(0.5 * sx, 0.6, -1)
				legs[i].CFrame = F * CFrame.new(0.5 * sx, -1.6, 0) * CFrame.Angles(math.sin(st.spin + i * math.pi) * 1.1, 0, 0) * CFrame.new(0, -0.5, 0)
			end
			wheel.CFrame = F * CFrame.new(0, -1.9, 0) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.sc = 0.3 + 0.7 * S.ease.back(a)
		end)
		S.seq({
			{ 0.4, function()
				eyes[1].Transparency = 0
				eyes[2].Transparency = 0
				S.say(blobs[2], "EHI! E IO?!", cD, 0.7)
			end },
			{ 0.75, function()
				if not u.alive then
					return
				end
				legs[1].Transparency = 0
				legs[2].Transparency = 0
				-- dove sei arrivato tu, e poi oltre: la nuvola non sa frenare
				local F = S.ground(G.pos(u) + look * 20)
				st.F = F
				local len = math.max(1, (F - S0).Magnitude)
				strip.Size = Vector3.new(1.4, 0.1, len)
				strip.CFrame = CFrame.lookAt((S0 + F) / 2 + UP * 0.08, (S0 + F) / 2 + UP * 0.08 + look)
				strip.Transparency = 0.45
				local e = S.enemy(u, 45)
				if e then
					S.warn(S.ground(G.pos(e)), 3.5, 0.8, c)
				end
				st.spd = 30
				st.shake = 1
				S.show("label", S0 + UP * 6, { tx = "ZIIIP!", c = c, size = 1 })
			end },
			{ 1.45, function()
				if not (u.alive and st.F) then
					return
				end
				wheel.Transparency = 0.5
				st.shake = 0
				local seen, last = {}, st.pos
				S.anim(0.5, function(a)
					st.pos = S0:Lerp(st.F, a)
					local hit = S.sweep(u, last, st.pos, 3.5, 8 * k, { knock = 22, up = 8, fx = item.fx, bag = bag }, seen)
					if #hit > 0 then
						S.show("label", st.pos + UP * 6, { tx = "SCUSATE!", c = cD, size = 0.9 })
					end
					last = st.pos
				end, function()
					st.spd = 0
					wheel.Transparency = 1
					strip.Transparency = 1
				end)
			end },
			{ 2.05, function()
				if not (u.alive and st.F) then
					return
				end
				S.show("label", st.F + UP * 5, { tx = "PUFF!", c = cD, size = 1.2 })
				S.fx("poof", { c = cD, pos = st.F + UP * 2, r = 5 })
				S.show("smoke", st.F + UP * 2, { c = cD, n = 8, r = 4 })
				local n, list = S.hit(u, st.F, 5, 3 * k, { knock = 6, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 1.2)
				end
				local all = { blobs[1], blobs[2], blobs[3], eyes[1], eyes[2], legs[1], legs[2], wheel, strip }
				for i = 1, #all do
					S.fade(all[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			-- la nuvoletta resta dove sei partito
			local lv = u.root.CFrame.LookVector
			local look = Vector3.new(lv.X, 0, lv.Z)
			if look.Magnitude < 0.1 then
				look = S.dir(u, ps.aim)
			end
			puff(ps, item, S.ground(G.pos(u)), look.Unit)
		end,
	}
end
