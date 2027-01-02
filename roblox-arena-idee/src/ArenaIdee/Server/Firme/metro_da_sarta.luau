-- METRO DA SARTA (stella S, melee): le frustate lunghissime restano. Al primo colpo e poi ogni quattro il
-- metro giallo della sarta PRENDE LE MISURE al nemico: si tende in orizzontale davanti a lui e schiocca
-- attraverso, "MANICA!", poi si drizza in verticale sopra la sua testa e cala giu', "ORLO!" (ogni volta il
-- cerchio avvisa). Alla fine si arrotola per terra sotto i suoi piedi come una molla a spirale, "TUTTO
-- ARROTOLATO...", e "TOING!" lo sbalza in alto. Il cartellino della sarta conclude: "SU MISURA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 215, 60)
	local BLK = Color3.fromRGB(30, 30, 30)
	local WHITE = Color3.fromRGB(250, 248, 240)

	-- nastro in piedi da a a b (up = verso del lato largo, per i tratti verticali)
	local function lay(p, a, b, up)
		local L = math.max((b - a).Magnitude, 0.1)
		p.Size = Vector3.new(0.12, 0.7, L)
		p.CFrame = CFrame.lookAt((a + b) / 2, b, up or UP)
	end

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 32)
		if not e then
			return
		end
		w.metroT = G.now() + 3.2
		local k = S.mul(item)
		local cY = item.colors[1] or YEL
		local cB = item.colors[2] or BLK
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local tape = S.part({ size = Vector3.new(0.12, 0.7, 1), color = cY, life = L })
		local tip = S.part({ size = Vector3.new(0.5, 0.9, 0.3), color = cB, mat = "Metal", life = L })
		local function show(a, b, up)
			lay(tape, a, b, up)
			tip.CFrame = CFrame.lookAt(b, b + (b - a), up or UP)
		end
		-- 1) MANICA: orizzontale davanti a lui, poi schiocca attraverso
		local H = UP * 3
		show(P - d * 5 - sd * 7 + H, P - d * 5 + sd * 7 + H)
		S.say(P + UP * 7, "PRENDO LE MISURE!", cY, 0.7)
		S.warn(P, 3.5, 0.65, c)
		S.seq({
			{ 0.65, function()
				S.anim(0.14, function(a)
					local o = P + d * (-5 + 9 * a) + H
					show(o - sd * 7, o + sd * 7)
				end, function()
					if u.alive then
						S.show("label", P + UP * 5, { tx = "MANICA!", c = cY, size = 1 })
						S.hit(u, P, 3.5, 4 * k, { knock = 12, fx = item.fx, bag = w })
					end
				end)
			end },
			-- 2) ORLO: in verticale sopra la testa, poi giu'
			{ 1.0, function()
				show(P + UP * 9, P + UP * 22, d)
				S.warn(P, 3, 0.6, c)
			end },
			{ 1.6, function()
				S.anim(0.12, function(a)
					local y = 9 * (1 - a)
					show(P + UP * y, P + UP * (y + 13), d)
				end, function()
					if u.alive then
						S.show("label", P + UP * 5, { tx = "ORLO!", c = cY, size = 1 })
						S.fx("thud", { pos = P, r = 2 })
						S.hit(u, P, 3, 4 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = w })
					end
					S.fade(tape, 0.2)
					S.fade(tip, 0.2)
				end)
			end },
		})
		-- 3) la molla a spirale sotto i piedi
		local coil = {}
		local st = { h = 0 }
		G.after(1.85, function()
			if not u.alive then
				return
			end
			for i = 1, 4 do
				coil[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 6.4 - i * 1.2, 6.4 - i * 1.2), color = (i % 2 == 1) and cY or cB, life = 1.4 })
			end
			S.loop(function()
				if not coil[1].Parent then
					return false
				end
				for i = 1, 4 do
					coil[i].CFrame = CFrame.new(P + UP * (0.15 + (i - 1) * (0.25 + st.h))) * CFrame.Angles(0, 0, math.pi / 2)
				end
				return true
			end, 1.4)
			S.say(P + UP * 6, "TUTTO ARROTOLATO...", cB, 0.6)
			S.warn(P, 3.2, 0.6, c)
		end, "metro molla")
		G.after(2.45, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				st.h = 1.6 * S.ease.back(a)
			end)
			S.show("label", P + UP * 6, { tx = "TOING!", c = c, size = 1.2 })
			S.hit(u, P, 3.2, 7 * k, { knock = 6, up = 34, fx = item.fx, bag = w })
			local card = S.part({ size = Vector3.new(2.4, 1.4, 0.1), color = WHITE, life = 1, cf = CFrame.lookAt(P + UP * 9, P + UP * 9 - d) })
			S.say(card, "SU MISURA!", cY, 0.8)
			for i = 1, #coil do
				S.fade(coil[i], 0.5)
			end
		end, "metro toing")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.metroT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
