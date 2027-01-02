-- ASCENSORISTA (stella K, move): "ultimo piano, si sale!" e ti spara in alto come sempre. Intanto accanto al
-- nemico si alza la pulsantiera d'ottone e sotto i suoi piedi si accende un pulsante rotondo gigante
-- (l'avviso). I numeri si illuminano uno dopo l'altro, "1... 2... 3...", poi dal cielo scende un dito col
-- guanto bianco e lo preme: "DING!". Il pulsante scatta come una molla e il nemico vola all'ultimo piano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(215, 170, 70)
	local GLOVE = Color3.fromRGB(250, 250, 250)
	local LIT = Color3.fromRGB(255, 225, 120)
	local DARKRED = Color3.fromRGB(120, 25, 30)

	local function press(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or BRASS
		local cB = item.colors[2] or DARKRED
		local c = G.fxColor(item.fx, LIT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local panel = S.part({ size = Vector3.new(1.8, 4.2, 0.4), color = cA, mat = "Metal", life = L })
		local lights = {}
		for i = 1, 3 do
			lights[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cB, life = L })
		end
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.4, 5.4), color = cA, mat = "Metal", life = L, cf = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4.2, 4.2), color = LIT, neon = true, life = L })
		local finger = S.part({ shape = "Cylinder", size = Vector3.new(5, 1.3, 1.3), color = GLOVE, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1.35, 1.35, 1.35), color = GLOVE, life = L })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.3, 2.3), color = GLOVE, life = L })
		local Q = P + side * 4.5
		local st = { py = -4.5, fy = 24, cy = 0.35 }
		S.loop(function()
			if not panel.Parent then
				return false
			end
			local pc = S.face(Q + UP * st.py, -d)
			panel.CFrame = pc * CFrame.new(0, 2.1, 0)
			for i = 1, 3 do
				lights[i].CFrame = pc * CFrame.new(0, 0.9 + i * 0.9, -0.25)
			end
			cap.CFrame = CFrame.new(P + UP * st.cy) * CFrame.Angles(0, 0, math.pi / 2)
			local f = P + UP * st.fy
			tip.CFrame = CFrame.new(f)
			finger.CFrame = CFrame.new(f + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2)
			cuff.CFrame = CFrame.new(f + UP * 5) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.py = -4.5 + 4.5 * S.ease.out(a)
		end)
		S.warn(P, 2.8, 1.65, c)
		S.say(panel, "SI SALE!", cA, 0.8)
		for i = 1, 3 do
			G.after(0.25 + i * 0.3, function()
				if lights[i].Parent then
					lights[i].Color = LIT
					lights[i].Material = Enum.Material.Neon
					S.show("label", Q + UP * (5 + i * 0.5), { tx = tostring(i), c = LIT, size = 0.7 })
				end
			end, "ascensorista")
		end
		S.seq({
			{ 1.05, function()
				S.anim(0.6, function(a)
					st.fy = 24 - (24 - 1.25) * a * a
				end, function()
					st.cy = 0.05
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "DING!", c = LIT, size = 1.5 })
					S.show("ring", P + UP * 0.5, { c = LIT, r = 4, dur = 0.35 })
					S.hit(u, P, 2.8, 9 * k, { knock = 6, up = 42, stun = 0.3, fx = item.fx, bag = bag })
					S.anim(0.2, function(a)
						st.cy = 0.05 + 0.9 * S.ease.back(a)
					end)
				end)
			end },
			{ 2.0, function()
				S.show("label", P + UP * 11, { tx = "ULTIMO PIANO!", c = cA, size = 1 })
				S.anim(0.5, function(a)
					st.fy = 1.25 + 20 * a * a
					st.py = -4.5 * a
				end)
				S.fade(cap, 0.5)
				S.fade(rim, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.05, function()
				press(ps, item)
			end, "ascensorista")
		end,
	}
end
