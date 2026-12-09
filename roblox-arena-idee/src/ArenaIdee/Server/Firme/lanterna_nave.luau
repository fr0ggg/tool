-- LANTERNA DA NAVE (stella P, aura): la luce calda che tiene lontani i mostri del buio resta. In piu' ai due
-- lati del nemico si accendono le LUCI DI NAVIGAZIONE: una lanterna rossa a sinistra e una verde a destra,
-- "ROSSO A SINISTRA... VERDE A DRITTA!". Dondolano lampeggiando a turno, poi sbattono una contro l'altra
-- sul nemico come due piatti (il cerchio e' l'avviso): "CLANG!". Si allargano, prendono la rincorsa e la
-- seconda volta il colpo fa una luce bianca da faro di testa d'albero: "ROTTA GIUSTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 60)
	local GREEN = Color3.fromRGB(60, 235, 110)
	local BRONZE = Color3.fromRGB(180, 125, 60)
	local WHITE = Color3.fromRGB(255, 252, 235)

	local function navLights(ps, item)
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
		local cB = item.colors[1] or BRONZE
		local c = G.fxColor(item.fx, WHITE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.1
		local H = P + UP * 3
		local lamps = {}
		for i = 1, 2 do
			local col = (i == 1) and RED or GREEN
			lamps[i] = {
				s = (i == 1) and -1 or 1,
				col = col,
				glass = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.5, 1.5), color = col, neon = true, transp = 0.2, life = L }),
				cap = S.part({ size = Vector3.new(1.8, 0.5, 1.8), color = cB, mat = "Metal", life = L }),
				foot = S.part({ size = Vector3.new(1.7, 0.35, 1.7), color = cB, mat = "Metal", life = L }),
				ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cB, mat = "Metal", life = L }),
			}
		end
		local st = { gap = 0, fly = 0, swing = 1 }
		S.loop(function(dt, t)
			if not lamps[1].glass.Parent then
				return false
			end
			for i = 1, 2 do
				local lp = lamps[i]
				local home = H + side * lp.s * st.gap
				local pos = (G.pos(u) + UP * 3):Lerp(home, st.fly)
				local F = CFrame.fromMatrix(pos, side, UP) * CFrame.Angles(math.sin(t * 5 + i) * 0.25 * st.swing, 0, 0)
				lp.glass.CFrame = F * CFrame.Angles(0, 0, math.pi / 2)
				lp.cap.CFrame = F * CFrame.new(0, 1.1, 0)
				lp.foot.CFrame = F * CFrame.new(0, -1, 0)
				lp.ring.CFrame = F * CFrame.new(0, 1.7, 0)
				local on = (math.floor(t * 4) % 2) == (i - 1)
				lp.glass.Transparency = on and 0.05 or 0.55
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.fly = S.ease.out(a)
			st.gap = 5 * a
		end)
		S.say(H - side * 5 + UP * 2.5, "ROSSO A SINISTRA...", RED, 0.6)
		G.after(0.3, function()
			S.say(H + side * 5 + UP * 2.5, "...VERDE A DRITTA!", GREEN, 0.6)
		end, "lanterna verde")
		-- un colpo di piatti: si allargano per la rincorsa e sbattono sul nemico
		local function clap(t0, dmg, up, word, final)
			G.after(t0 - 0.6, function()
				if not u.alive then
					return
				end
				S.warn(P, 3.5, 0.6, c)
				S.anim(0.4, function(a)
					st.gap = 5 + 2 * S.ease.out(a)
				end)
			end, "lanterna rincorsa")
			G.after(t0 - 0.12, function()
				S.anim(0.12, function(a)
					st.gap = 7 - 6.2 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", H + UP * 4, { tx = word, c = final and c or BRONZE, size = final and 1.3 or 1 })
					S.flash(H, final and WHITE or Color3.fromRGB(255, 220, 120), final and 7 or 4)
					S.hit(u, P, 3.5, dmg * k, { knock = final and 12 or 0, up = up, stun = final and 0.4 or 0.7, fx = item.fx, bag = bag })
					if final then
						S.show("spot", P, { c = WHITE, r = 3.5 })
						S.show("sparkle", H, { c = WHITE, n = 10 })
					end
					S.anim(0.3, function(a)
						st.gap = 0.8 + 4.2 * S.ease.back(a)
					end)
				end)
			end, "lanterna clang")
		end
		clap(1.2, 5, nil, "CLANG!", false)
		clap(2.1, 8, 18, "ROTTA GIUSTA!", true)
		G.after(2.6, function()
			st.swing = 0
			for i = 1, 2 do
				local lp = lamps[i]
				S.fade(lp.glass, 0.4)
				S.fade(lp.cap, 0.4)
				S.fade(lp.foot, 0.4)
				S.fade(lp.ring, 0.4)
			end
		end, "lanterna via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				navLights(ps, item)
			end, "lanterna_nave")
		end,
	}
end
