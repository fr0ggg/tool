-- CARTA D'IMBARCO (stella P, shoot): le carte d'imbarco che trovano da sole il passeggero restano. Al
-- primo tiro e poi ogni cinque una CARTA D'IMBARCO GIGANTE plana e si stende per terra sotto il nemico. Un
-- lettore rosso la scorre col suo raggio, "BIP... BIP...", e "BIIIP!": le righe del codice a barre saltano su
-- come sbarre e lo chiudono in mezzo, "POSTO 0Z: NON VALIDO!". Poi la linea tratteggiata sotto di lui si
-- accende, "STRAPPARE QUI...", e la carta si strappa in due: "STRAP!", le meta' scattano su e lo sbalzano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local SKY = Color3.fromRGB(60, 140, 230)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local RED = Color3.fromRGB(255, 40, 40)
	local BARS = { -4, -3.2, -2.5, -1.6, -0.9, 0.9, 1.6, 2.4, 3.1 }

	local function gate(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		w.cartaT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or SKY
		local c = G.fxColor(item.fx, RED)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local F = S.face(P + UP * 0.1, d)
		-- due meta' unite dalla linea tratteggiata in x = 0 (sotto il nemico)
		local left = S.part({ size = Vector3.new(5, 0.15, 5), color = cW, life = L })
		local right = S.part({ size = Vector3.new(4, 0.15, 5), color = cB, life = L })
		local laser = S.part({ size = Vector3.new(0.25, 0.25, 5.4), color = RED, neon = true, transp = 1, life = L })
		local dots = {}
		for i = 1, 5 do
			dots[i] = S.part({ size = Vector3.new(0.2, 0.2, 0.5), color = RED, neon = true, transp = 1, life = L })
		end
		local bars = {}
		for i = 1, #BARS do
			bars[i] = S.part({ size = Vector3.new((i % 3 == 0) and 0.6 or 0.35, 1, 3.4), color = BLACK, life = L })
		end
		local st = { h = 0.05, tip = 0, scan = -5, on = false, bars = true }
		S.loop(function(dt, t)
			if not (left.Parent and u.alive) then
				return false
			end
			if not st.on then
				return true
			end
			-- ogni meta' gira sul suo bordo esterno: il bordo dello strappo sale
			local FL = F * CFrame.new(-5, 0, 0) * CFrame.Angles(0, 0, st.tip)
			local FR = F * CFrame.new(4, 0, 0) * CFrame.Angles(0, 0, -st.tip)
			left.CFrame = FL * CFrame.new(2.5, 0, 0)
			right.CFrame = FR * CFrame.new(-2, 0, 0)
			laser.CFrame = F * CFrame.new(st.scan, 0.4, 0)
			for i = 1, 5 do
				dots[i].CFrame = F * CFrame.new(0, 0.1, -2 + (i - 1))
			end
			if st.bars then
				for i = 1, #BARS do
					local b = bars[i]
					b.Size = Vector3.new(b.Size.X, st.h, 3.4)
					local half = (BARS[i] < 0) and FL * CFrame.new(5 + BARS[i], 0, 0.4) or FR * CFrame.new(BARS[i] - 4, 0, 0.4)
					b.CFrame = half * CFrame.new(0, st.h / 2, 0)
				end
			end
			return true
		end, L)
		local from = G.pos(u) + UP * 5
		S.fly(left, from, P + UP * 0.1, 0.45, 6, function()
			st.on = true
			S.fx("thud", { pos = P, r = 3 })
		end, 1)
		S.fly(right, from, P + UP * 0.1, 0.45, 6, nil, 1)
		S.say(from, "CARTA D'IMBARCO!", cB, 0.6)
		S.warn(P, 4.2, 1.2, c)
		S.seq({
			{ 0.5, function()
				laser.Transparency = 0
				S.show("label", P + UP * 7, { tx = "BIP...", c = RED, size = 0.6 })
				S.anim(0.75, function(a)
					st.scan = -5 + 9 * a
				end)
			end },
			{ 0.9, function()
				S.show("label", P + UP * 8, { tx = "BIP...", c = RED, size = 0.7 })
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				laser.Transparency = 1
				S.anim(0.15, function(a)
					st.h = 0.05 + 5.5 * S.ease.back(a)
				end)
				S.show("label", P + UP * 9, { tx = "BIIIP!", c = RED, size = 1.1 })
				S.say(P + UP * 7, "POSTO 0Z: NON VALIDO!", cB, 1)
				S.hit(u, P, 4.2, 5 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
			end },
			{ 1.6, function()
				-- avviso: la linea tratteggiata lampeggia
				S.say(P + UP * 5, "STRAPPARE QUI...", RED, 0.7)
				S.warn(P, 4.5, 0.8, Color3.fromRGB(255, 120, 40))
				S.anim(0.8, function(a)
					for i = 1, 5 do
						dots[i].Transparency = (math.floor(a * 8) % 2 == 0) and 0 or 0.8
					end
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				st.bars = false
				for i = 1, #bars do
					S.fade(bars[i], 0.2)
				end
				for i = 1, 5 do
					S.remove(dots[i])
				end
				S.anim(0.2, function(a)
					st.tip = 1.1 * S.ease.back(a)
				end)
				S.show("label", P + UP * 6, { tx = "STRAP!", c = c, size = 1.4 })
				S.show("props", P + UP * 1, { mode = "cube", c = cW, n = 6, size = 0.4 })
				S.shake(P, 0.6)
				S.hit(u, P, 4.5, 8 * k, { knock = 24, up = 14, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				S.fade(left, 0.3)
				S.fade(right, 0.3)
				S.fade(laser, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.cartaT or 0) then
				return
			end
			gate(ps, item, w)
		end,
	}
end
