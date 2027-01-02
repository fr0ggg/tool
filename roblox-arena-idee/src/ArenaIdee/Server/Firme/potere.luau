-- POTERE (stella T, transform): si accendono tutti i superpoteri insieme, come sempre. In piu' sotto il nemico
-- si disegna una FRECCIA DORATA che punta in su, come quelle dei potenziamenti: "POTERE...". Poi dal terreno
-- spunta una freccia d'oro, "+1!", che lo spinge in alto; poi una piu' grande, "+2!", che lo spinge piu' su;
-- e infine la piu' grossa, "+3! AL MASSIMO!", che schizza in cielo come un razzo e lo lancia tra le stelle.
-- Le frecce restano in aria un attimo a brillare e poi spariscono in una pioggia di scintille.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local SKY = Color3.fromRGB(90, 190, 255)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cS = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.9
		-- freccia disegnata a terra (asta + punta a rombo)
		local g1 = S.part({ size = Vector3.new(1.2, 0.15, 4), color = cS, neon = true, transp = 0.3, life = L })
		local g2 = S.part({ size = Vector3.new(2.6, 0.15, 2.6), color = cS, neon = true, transp = 0.3, life = L })
		g1.CFrame = CFrame.lookAt(P + UP * 0.1 - d * 0.8, P + UP * 0.1 + d * 2)
		g2.CFrame = CFrame.lookAt(P + UP * 0.1 + d * 1.2, P + UP * 0.1 + d * 3) * CFrame.Angles(0, math.pi / 4, 0)
		-- le tre frecce che escono da terra, sempre piu' grandi, di faccia verso di te
		local ar = {}
		for i = 1, 3 do
			local s = 0.7 + i * 0.3
			ar[i] = {
				s = s, y = -6 * s,
				shaft = S.part({ size = Vector3.new(1.1 * s, 3 * s, 0.6 * s), color = cG, mat = "Neon", life = L }),
				head = S.part({ size = Vector3.new(2.1 * s, 2.1 * s, 0.6 * s), color = cG, mat = "Neon", life = L }),
			}
		end
		S.loop(function(dt, t)
			if not ar[1].shaft.Parent then
				return false
			end
			for i = 1, 3 do
				local a = ar[i]
				local b = P + UP * a.y + side * ((i - 2) * 0.4)
				local cf = CFrame.lookAt(b, b - d)
				a.shaft.CFrame = cf * CFrame.new(0, 1.5 * a.s, 0)
				a.head.CFrame = cf * CFrame.new(0, 3 * a.s, 0) * CFrame.Angles(0, 0, math.pi / 4)
			end
			return u.alive
		end, L)
		S.fx("aura", { c = cG, model = u.model, r = 4, time = 3 })
		S.say(u.model, "POTERE...", cG, 0.9)
		S.warn(P, 3, 1.1, c)
		-- una freccia sale: spinta verso l'alto a chi sta sopra
		local function rise(i, word, top, dmg, up)
			local a = ar[i]
			local from = a.y
			S.show("label", P + UP * (5 + i * 2), { tx = word, c = cG, size = 0.9 + i * 0.2 })
			S.anim(0.3, function(x)
				a.y = from + (top - from) * S.ease.back(x)
			end)
			if u.alive then
				S.hit(u, P, 3, dmg, { knock = 2, up = up, fx = item.fx, bag = bag })
			end
		end
		S.seq({
			{ 1.1, function()
				rise(1, "+1!", -1.5, 3 * k, 16)
			end },
			{ 1.2, function()
				S.warn(P, 3, 0.7, c)
			end },
			{ 1.9, function()
				rise(2, "+2!", -0.5, 4 * k, 22)
			end },
			{ 2.0, function()
				S.warn(P, 3.2, 0.7, c)
				S.say(u.model, "AL MASSIMO!", cG, 0.8)
			end },
			{ 2.7, function()
				rise(3, "+3!", 1, 8 * k, 38)
				S.show("sparkle", P + UP * 4, { c = cG, n = 14 })
			end },
			{ 3.0, function()
				local a = ar[3]
				local from = a.y
				S.anim(0.6, function(x)
					a.y = from + 18 * x * x
				end)
			end },
			{ 3.45, function()
				S.show("confetti", P + UP * 6, { c = cG, c2 = cS, n = 12 })
				for i = 1, 3 do
					S.fade(ar[i].shaft, 0.35)
					S.fade(ar[i].head, 0.35)
				end
				S.fade(g1, 0.35)
				S.fade(g2, 0.35)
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
			end, "potere")
		end,
	}
end
