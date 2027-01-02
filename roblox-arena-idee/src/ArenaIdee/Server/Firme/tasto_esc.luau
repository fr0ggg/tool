-- TASTO ESC (stella O, move): esci da qualsiasi guaio con un balzo istantaneo, come sempre ("ME NE ESCO!").
-- Ma chi resta li' non e' cosi' fortunato: sotto i piedi del nemico spunta dal pavimento un TASTO ESC
-- gigante, rosso, con la scritta "PREMI ESC PER USCIRE" (il cerchio e' l'avviso). Il suo peso lo preme,
-- "CLIC...", poi la molla sotto il tasto scatta: "USCITA!" e il nemico viene sparato fuori dal gioco...
-- cioe' in aria. Il tasto fa una capriola e ricade a testa in giu': "OPS".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPRING = Color3.fromRGB(200, 205, 215)

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cK = item.colors[2] or Color3.fromRGB(230, 50, 50)
			local cL = item.colors[1] or Color3.fromRGB(235, 235, 240)
			local c = G.fxColor(item.fx, cK)
			S.say(u.model or G.pos(u), "ME NE ESCO!", cL, 0.6)
			local L = 3.2
			local cap = S.part({ size = Vector3.new(5, 1, 5), color = cK, life = L })
			local top = S.part({ size = Vector3.new(4, 0.2, 4), color = cL, life = L })
			local spring = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4, 1.4), color = SPRING, mat = "Metal", life = L })
			local st = { P = nil, h = -1.2, flip = 0, done = false }
			S.loop(function()
				if st.done or not (cap.Parent and u.alive) then
					return false
				end
				if not st.P then
					cap.CFrame = CFrame.new(G.pos(u) + UP * -20)
					top.CFrame = cap.CFrame
					spring.CFrame = cap.CFrame
					return true
				end
				local base = CFrame.new(st.P + UP * st.h) * CFrame.Angles(st.flip, 0, 0)
				cap.CFrame = base
				top.CFrame = base * CFrame.new(0, 0.55, 0)
				local sl = math.max(0.1, st.h + 0.5)
				spring.Size = Vector3.new(sl, 1.4, 1.4)
				spring.CFrame = CFrame.new(st.P + UP * (sl / 2 - 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
				return true
			end, L)
			local P
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				st.P = P
				S.anim(0.25, function(a)
					st.h = -1.2 + 1.5 * S.ease.back(a)
				end)
				S.warn(P, 3.5, 0.8, c)
				S.say(P + UP * 6, "PREMI ESC PER USCIRE", cK, 0.8)
				S.show("label", P + UP * 2.5, { tx = "ESC", c = cL, size = 0.9 })
			end, "esc spunta")
			G.after(1.0, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.12, function(a)
					st.h = 0.3 - 0.6 * a
				end)
				S.show("label", P + UP * 5, { tx = "CLIC...", c = cL, size = 0.8 })
				S.hit(u, P, 3.5, 4 * k, { knock = 1, stun = 0.6, fx = item.fx, bag = bag })
				S.warn(P, 3.5, 0.6, c)
			end, "esc clic")
			G.after(1.6, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.15, function(a)
					st.h = -0.3 + 6.3 * S.ease.out(a)
				end)
				S.show("label", P + UP * 8, { tx = "USCITA!", c = cK, size = 1.3 })
				S.fx("jump", { c = c, pos = P })
				S.show("ring", P + UP * 0.5, { c = cK, r = 4 })
				S.hit(u, P, 3.5, 8 * k, { knock = 8, up = 34, fx = item.fx, bag = bag })
			end, "esc uscita")
			G.after(1.9, function()
				if not P then
					return
				end
				S.anim(0.6, function(a)
					st.h = 6 - 5.8 * a * a
					st.flip = a * math.pi
				end, function()
					S.say(P + UP * 3, "OPS", cL, 0.5)
					S.fx("thud", { pos = P, r = 3 })
				end)
			end, "esc capriola")
			G.after(2.8, function()
				st.done = true
				S.fade(cap, 0.3)
				S.fade(top, 0.3)
				S.fade(spring, 0.3)
			end, "esc fine")
		end,
	}
end
