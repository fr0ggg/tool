-- GHIACCIO SECCO (stella O, buff): sparisci nella nebbia bassa e corri via come sempre. In piu' la nebbia
-- non resta con te: sei sbuffi bianchi rotolano per terra fino al nemico ("FSSSS...") e lo avvolgono in una
-- BOLLA DI SAPONE GIGANTE piena di fumo, che si gonfia e balla "BLOB... BLOB..." (il cerchio e' l'avviso).
-- Poi "POP!": la bolla scoppia e il nebbione gelato lo spara via, intirizzito e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOG = Color3.fromRGB(240, 245, 250)
	local SOAP = Color3.fromRGB(200, 225, 255)
	local N = 6

	local function bubble(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or FOG
		local cS = item.colors[2] or SOAP
		local c = G.fxColor(item.fx, SOAP)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local L = 3.2
		local R = 4.5
		local puffs = {}
		for i = 1, N do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cF, transp = 0.25, life = L, cf = CFrame.new(O + UP * 0.6) })
		end
		local skin = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cS, mat = "Glass", transp = 1, life = L })
		local fog = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cF, transp = 1, life = L })
		-- roll[i] = sbuffo in viaggio (0..1), r = raggio della bolla, wob = ballonzolo, out = sbuffi che schizzano via
		local st = { roll = {}, r = 0, wob = 0, out = 0 }
		for i = 1, N do
			st.roll[i] = 0
		end
		S.loop(function(dt, t)
			if not puffs[1].Parent then
				return false
			end
			for i = 1, N do
				if puffs[i].Parent then
					local a = i / N * 2 * math.pi + t
					local ring = Vector3.new(math.cos(a), 0, math.sin(a))
					local f = st.roll[i]
					local pos = O:Lerp(P, f) + ring * (1.5 * (1 - f) + 1.2 * f) + UP * (0.6 + 0.3 * math.sin(t * 6 + i))
					pos = pos + ring * st.out * 9 + UP * st.out * 2
					puffs[i].CFrame = CFrame.new(pos)
					local s = 1.6 + 0.4 * math.sin(t * 5 + i)
					puffs[i].Size = Vector3.new(s, s * 0.8, s)
				end
			end
			if st.r > 0 and skin.Parent then
				local q = math.sin(t * 9) * 0.12 * st.wob
				local D = st.r * 2
				skin.Transparency = 0.7
				skin.Size = Vector3.new(D * (1 + q), D * (1 - q), D * (1 + q))
				skin.CFrame = CFrame.new(P + UP * (st.r * 0.8))
				fog.Transparency = 0.35
				fog.Size = skin.Size * 0.85
				fog.CFrame = skin.CFrame - UP * 0.2
			end
			return u.alive
		end, L)
		S.show("label", P + UP * 3, { tx = "FSSSS...", c = cF, size = 0.8 })
		for i = 1, N do
			G.after(0.05 * i, function()
				S.anim(0.5, function(a)
					st.roll[i] = S.ease.inOut(a)
				end)
			end, "ghiaccio sbuffo")
		end
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.warn(P, R, 1.4, c)
				st.wob = 1
				S.anim(0.8, function(a)
					st.r = R * S.ease.back(a)
				end)
				S.show("label", P + UP * 8, { tx = "BLOB...", c = cS, size = 0.9 })
			end },
			{ 1.3, function()
				S.show("label", P + UP * 9, { tx = "BLOB... BLOB...", c = cS, size = 1 })
				st.wob = 2.5
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "POP!", c = cS, size = 1.5 })
				S.show("smoke", P + UP * 2, { c = cF, n = 10 })
				S.fx("nova", { c = cF, pos = P + UP * 2, r = 6 })
				S.hit(u, P, R + 0.5, 9 * k, { knock = 24, up = 8, slow = 1.8, fx = item.fx, bag = bag })
				S.remove(skin)
				S.remove(fog)
				S.anim(0.5, function(a)
					st.out = S.ease.out(a)
				end)
				for i = 1, N do
					S.fade(puffs[i], 0.5)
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
			G.after(0.1, function()
				bubble(ps, item)
			end, "ghiaccio_secco")
		end,
	}
end
