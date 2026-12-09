-- MACCHININA A RETROCARICA (stella O, throw): tiri indietro, lasci andare e VROOM, come sempre. Al primo
-- lancio e poi ogni quattro arriva anche la sorella grande, che per caricarsi usa i PIEDI DEL NEMICO:
-- gli sale sulle punte e va avanti e indietro, "RRR-RRR-RRR!" (il cerchio avvisa), mentre sopra si
-- riempie la barra della carica. Ma si carica troppo: "TROPPO CARICA!", parte dritta in cielo come un
-- razzo... e ricade giu' sul cerchio rosso: "CRASH!", con le quattro ruote che scappano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(200, 200, 200)
	local count = setmetatable({}, { __mode = "k" })

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 1
			rec.expires = G.now() + 1
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local ps = rec.ps or u
			count[ps] = (count[ps] or 0) + 1
			if count[ps] % 4 ~= 1 then
				return
			end
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local c = G.fxColor(item.fx, cR)
			local L = 3.3
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u)) + dir * 2
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local ok, car = pcall(S.model, item, { height = 1.6 })
				if not ok or not car then
					car = S.part({ size = Vector3.new(1.6, 1, 3), color = cR })
				end
				S.remove(car, L)
				local st = { pos = O, pitch = 0, look = d }
				S.loop(function()
					if not car.Parent then
						return false
					end
					S.place(car, S.face(st.pos + UP * 0.6, st.look) * CFrame.Angles(st.pitch, 0, 0))
					return true
				end, L)
				S.warn(P, 2.8, 1.3, c)
				local toe = P - d * 1.2
				S.anim(0.35, function(a)
					st.pos = O:Lerp(toe, a)
				end, function()
					S.say(P + UP * 7, "RRR-RRR-RRR!", cR, 1)
					S.show("meter", P + UP * 9, { tx = "CARICA", c = cR, dur = 1.1 })
					-- avanti e indietro sulle punte dei piedi
					S.anim(1.1, function(a)
						st.pos = toe + d * math.sin(a * math.pi * 8) * 1.2 + UP * 0.6
						st.pitch = math.sin(a * math.pi * 8) * 0.15
					end)
				end)
				for i = 1, 2 do
					G.after(0.45 + i * 0.4, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, 2.8, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
							S.show("glyphs", P + UP * 2, { tx = "!", c = cR, n = 3 })
						end
					end, "macchinina punte")
				end
				-- troppo carica: parte in verticale come un razzo
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive and car.Parent) then
						return
					end
					S.say(P + UP * 6, "TROPPO CARICA!", cR, 0.6)
					S.show("smoke", st.pos, { c = SMOKE, n = 6 })
					local from = st.pos
					st.pitch = -math.pi / 2
					S.anim(0.4, function(a)
						st.pos = from + UP * 34 * a * a
					end)
				end, "macchinina razzo")
				G.after(1.85, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					if e and e.alive then
						P = S.ground(G.pos(e))
					end
					S.warn(P, 3.4, 0.7, Color3.fromRGB(255, 60, 50))
				end, "macchinina avviso")
				G.after(2.55, function()
					if not (S.alive(rec) and u.alive and car.Parent) then
						return
					end
					local top = P + UP * 30
					st.pitch = math.pi / 2
					S.anim(0.15, function(a)
						st.pos = top:Lerp(P + UP * 0.4, a)
					end, function()
						S.show("label", P + UP * 5, { tx = "CRASH!", c = cR, size = 1.3 })
						S.hit(u, P, 3.4, 8 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
						S.fx("boom", { c = c, pos = P + UP, r = 3 })
						S.show("props", P + UP, { mode = "cyl", c = Color3.fromRGB(30, 30, 30), c2 = cR, n = 4, size = 0.8 })
						S.shake(P, 0.6)
						S.fade(car, 0.4)
					end)
				end, "macchinina crash")
			end, "macchinina sorella")
		end,
	}
end
