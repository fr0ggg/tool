-- CESTINO DA PICNIC (stella P, buff): panini e frutta che curano te e gli amici vicini restano. In piu' il
-- cestino apre il coperchio e sotto il nemico si stende la TOVAGLIA A QUADRETTI (e' l'avviso), piena di
-- briciole. "FINE DEL PICNIC!": due angoli si alzano e la tovaglia viene sbattuta come si fa sul prato,
-- "SBAT! SBAT!": a ogni onda lui salta in aria con le briciole. Poi "SBATTUTONE!" e la tovaglia si
-- ripiega da sola, bella in ordine: "PIEGATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local WICKER = Color3.fromRGB(205, 160, 95)
	local N = 7

	local function shake(ps, item)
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
		local cR = item.colors[2] or RED
		local cW = item.colors[1] or WICKER
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local W = 1.3
		local A = P - d * (N * W / 2)
		local basket = S.part({ size = Vector3.new(2.6, 1.8, 1.8), color = cW, mat = "Wood", life = L })
		local lid = S.part({ size = Vector3.new(2.7, 0.3, 1.9), color = cW, mat = "Wood", life = L })
		local strips = {}
		for i = 1, N do
			strips[i] = S.part({ size = Vector3.new(6, 0.2, W), color = (i % 2 == 0) and WHITE or cR, mat = "Fabric", life = L })
		end
		local st = { amp = 0, ph = 0, spd = 0, open = 0, spread = 0, fold = 0 }
		local B = S.ground(A - d * 2) + UP * 0.9
		S.loop(function(dt, t)
			if not basket.Parent then
				return false
			end
			st.ph = st.ph + st.spd * dt
			local bc = S.face(B, d)
			basket.CFrame = bc
			lid.CFrame = bc * CFrame.new(0, 0.9, 0.9) * CFrame.Angles(st.open, 0, 0) * CFrame.new(0, 0, -0.95)
			for i = 1, N do
				local f = i / N
				local along = (i - 0.5) * W * st.spread * (1 - st.fold * f)
				local y = 0.15 + math.max(0, math.sin(st.ph - i * 0.9)) * st.amp * (0.4 + f)
				local p = A + d * along + UP * (y + st.fold * i * 0.22)
				strips[i].CFrame = S.face(p, d) * CFrame.Angles(math.cos(st.ph - i * 0.9) * st.amp * 0.08, 0, 0)
			end
			return u.alive
		end, L)
		S.anim(0.25, function(a)
			st.open = 1.8 * S.ease.back(a)
		end)
		S.anim(0.45, function(a)
			st.spread = S.ease.out(a)
		end)
		S.say(B + UP * 3, "TUTTI SULLA TOVAGLIA!", cR, 0.6)
		S.warn(P, 4.5, 0.9, c)
		S.seq({
			{ 0.6, function()
				S.say(A + UP * 4, "FINE DEL PICNIC!", cR, 0.6)
				st.spd = 9
				S.anim(0.3, function(a)
					st.amp = 0.6 * a
				end)
			end },
		})
		-- tre sbattute: tempo, danno, testo, salto
		local beats = { { 1.0, 3, "SBAT!", 14 }, { 1.6, 3, "SBAT!", 18 }, { 2.3, 7, "SBATTUTONE!", 30 } }
		for j = 1, 3 do
			local b = beats[j]
			G.after(b[1] - 0.5, function()
				if not u.alive then
					return
				end
				S.warn(P, 4.5, 0.5, c)
				S.anim(0.4, function(a)
					st.amp = 0.6 + (j * 1.4) * a
					st.spd = 9 + j * 3 * a
				end)
			end, "picnic carica")
			G.after(b[1], function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (5 + j), { tx = b[3], c = cR, size = 0.9 + j * 0.2 })
				S.show("props", P + UP, { mode = "cube", c = Color3.fromRGB(225, 180, 110), c2 = WHITE, n = 4 + j * 2 })
				S.hit(u, P, 4.5, b[2] * k, { knock = 4 + j * 4, up = b[4], fx = item.fx, bag = bag })
				st.amp = 0.5
			end, "picnic sbatti")
		end
		G.after(2.75, function()
			st.spd = 0
			st.amp = 0
			S.anim(0.45, function(a)
				st.fold = S.ease.inOut(a)
			end, function()
				S.say(A + UP * 3, "PIEGATA!", WHITE, 0.5)
				S.anim(0.2, function(a)
					st.open = 1.8 * (1 - a)
				end)
			end)
		end, "picnic piega")
		G.after(3.45, function()
			S.fade(basket, 0.3)
			S.fade(lid, 0.3)
			for i = 1, N do
				S.fade(strips[i], 0.3)
			end
		end, "picnic fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				shake(ps, item)
			end, "cestino_picnic")
		end,
	}
end
