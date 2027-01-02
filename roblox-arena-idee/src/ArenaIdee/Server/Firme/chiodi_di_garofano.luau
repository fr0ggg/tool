-- CHIODI DI GAROFANO (stella T, trap): i chiodini di spezia sparpagliati che pungono e profumano restano.
-- In piu' sopra il nemico scende appesa a un nastro un'ARANCIA tutta puntinata di chiodi di garofano, come
-- quelle profumate per le feste. Gira sempre piu' svelta e i chiodini schizzano via uno alla volta, "PLIC!",
-- e si piantano in cerchio attorno al nemico (il cerchio e' l'avviso). Ma i chiodi di garofano sono boccioli
-- di fiore! "SBOCCIANO!": si aprono tutti insieme in fiori rosa che lo fanno saltare su, poi sbuffo di profumo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(250, 145, 30)
	local CLOVE = Color3.fromRGB(95, 55, 30)
	local BUD = Color3.fromRGB(70, 40, 25)
	local PINK = Color3.fromRGB(255, 150, 190)
	local RIBBON = Color3.fromRGB(200, 40, 50)
	local N = 6

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cC = item.colors[2] or CLOVE
		local c = G.fxColor(item.fx, PINK)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local L = 3.3
		local orange = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = ORANGE, life = L })
		local ribbon = S.part({ size = Vector3.new(0.3, 1, 0.1), color = RIBBON, mat = "Fabric", life = L })
		local stems, heads = {}, {}
		for i = 1, N do
			stems[i] = S.part({ size = Vector3.new(0.35, 1.4, 0.35), color = cC, life = L })
			heads[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = BUD, life = L })
		end
		-- y = altezza dell'arancia, spin = rotazione, out[i] = 0 sull'arancia, 1 piantato a terra, bloom = fiore
		local st = { y = 20, spin = 0, bloom = 0, out = {} }
		for i = 1, N do
			st.out[i] = 0
		end
		local R = 3.6
		S.loop(function(dt, tt)
			if not orange.Parent then
				return false
			end
			st.spin = st.spin + dt * (1 + 8 * math.min(1, tt / 1.2))
			local O = P + UP * st.y
			orange.CFrame = CFrame.new(O) * CFrame.Angles(0, st.spin, 0)
			ribbon.Size = Vector3.new(0.3, 30, 0.1)
			ribbon.CFrame = CFrame.new(O + UP * 16.6)
			for i = 1, N do
				local an = i * math.pi * 2 / N
				local ring = Vector3.new(math.cos(an), 0, math.sin(an))
				local an2 = an + st.spin
				local onO = O + Vector3.new(math.cos(an2), 0.4 * math.sin(i * 1.3), math.sin(an2)) * 1.8
				local onG = P + ring * R + UP * 0.7
				local a = st.out[i]
				local p = onO:Lerp(onG, a) + UP * (4 * a * (1 - a))
				local tip = (a < 1) and (onO - O).Unit or UP
				if a < 1 then
					stems[i].CFrame = CFrame.lookAt(p, p + tip) * CFrame.Angles(-math.pi / 2, 0, 0)
				else
					stems[i].CFrame = CFrame.new(p)
				end
				local s = 0.7 + 2.2 * st.bloom
				heads[i].Size = Vector3.new(s, s * 0.55, s)
				local lean = -ring * st.bloom * 0.6
				heads[i].CFrame = CFrame.new(p + tip * 0.9 + UP * 0.3 * st.bloom + lean)
			end
			return S.alive(rec)
		end, L)
		S.anim(0.4, function(a)
			st.y = 20 - 13 * S.ease.out(a)
		end)
		S.say(P + UP * 10, "CHE PROFUMO!", ORANGE, 0.8)
		S.warn(P, 4.3, 1.15, c)
		for i = 1, N do
			G.after(0.35 + i * 0.08, function()
				S.anim(0.3, function(a)
					st.out[i] = a
				end)
				if i % 2 == 1 then
					S.show("label", P + UP * 5 + Vector3.new(math.cos(i), 0, math.sin(i)) * 3, { tx = "PLIC!", c = cC, size = 0.6 })
				end
			end, "garofano plic")
		end
		S.seq({
			{ 1.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SBOCCIANO!", c = PINK, size = 1.2 })
				S.anim(0.25, function(a)
					st.bloom = S.ease.back(a)
				end)
				for i = 1, N do
					heads[i].Color = PINK
					heads[i].Material = Enum.Material.Neon
				end
				S.show("sparkle", P + UP * 1.5, { c = PINK, n = 10 })
				S.hit(u, P, 4.3, 9 * k, { knock = 4, up = 24, fx = item.fx, bag = rec })
				S.warn(P, 7, 0.7, c)
			end },
			{ 1.3, function()
				S.anim(0.6, function(a)
					st.y = 7 + 16 * a * a
				end)
			end },
			{ 1.85, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("confetti", P + UP * 2, { c = PINK, c2 = Color3.fromRGB(255, 220, 235), n = 20 })
				S.show("label", P + UP * 6, { tx = "FFFUM!", c = cC, size = 1 })
				S.hit(u, P, 7, 5 * k, { knock = 24, up = 4, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				S.fade(orange, 0.3)
				S.fade(ribbon, 0.3)
				for i = 1, N do
					S.fade(stems[i], 0.3)
					S.fade(heads[i], 0.3)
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
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "chiodi_di_garofano")
		end,
	}
end
