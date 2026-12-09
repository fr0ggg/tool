-- PALA DEL PIZZAIOLO (stella Q, melee): le palate che infornano e sfornano i nemici restano. Al primo colpo e
-- poi ogni quarto sopra il nemico compare una PALA gigante: "UN PO' DI FARINA!", la scuote e per terra si
-- stende un cerchio di farina (l'avviso). "SPIANATA!": la pala gli cade addosso di piatto. Poi si mette a terra
-- dietro di lui, "E ORA... SOTTO!", gli scivola sotto i piedi e con un colpo di polso lo sforna: "SFORNATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(205, 160, 105)
	local FLOUR = Color3.fromRGB(250, 248, 240)

	local function peel(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.peelT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cH = item.colors[2] or Color3.fromRGB(140, 95, 55)
		local c = G.fxColor(item.fx, FLOUR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local blade = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.8, 4.8), color = cW, mat = "Wood", life = L })
		local handle = S.part({ size = Vector3.new(0.4, 0.4, 6), color = cH, mat = "Wood", life = L })
		local flour = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = FLOUR, mat = "Sand", life = L })
		local st = { q = P + UP * 8, pitch = 0.5, roll = 0, fl = 0 }
		S.loop(function(dt, t)
			if not blade.Parent then
				return false
			end
			local F = CFrame.fromMatrix(st.q, side, UP) * CFrame.Angles(st.pitch, 0, st.roll)
			blade.CFrame = F * CFrame.Angles(0, 0, math.pi / 2)
			handle.CFrame = F * CFrame.new(0, 0, 5.2)
			local r = 0.5 + 6.5 * st.fl
			flour.Size = Vector3.new(0.1, r, r)
			flour.CFrame = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(P + UP * 10, "UN PO' DI FARINA!", cW, 0.8)
		S.warn(P, 3.4, 0.9, c)
		S.anim(0.8, function(a)
			st.roll = math.sin(a * math.pi * 8) * 0.25
			st.fl = S.ease.out(a)
		end)
		for i = 0, 2 do
			G.after(0.1 + i * 0.25, function()
				S.show("smoke", P + UP * 6, { c = FLOUR, n = 3 })
			end, "pala farina")
		end
		S.seq({
			{ 0.85, function()
				st.roll = 0
				S.anim(0.12, function(a)
					st.q = P + UP * (8 - 7.6 * a * a)
					st.pitch = 0.5 * (1 - a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "SPIANATA!", c = cW, size = 1.2 })
					S.show("smoke", P + UP, { c = FLOUR, n = 6 })
					S.hit(u, P, 3.4, 5 * k, { knock = 2, slow = 1.5, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "E ORA... SOTTO!", cW, 0.7)
				local from = st.q
				local back = P - d * 5 + UP * 0.3
				S.anim(0.35, function(a)
					st.q = from:Lerp(back, a) + UP * math.sin(a * math.pi) * 3
				end)
				S.warn(P, 3.6, 0.8, c)
			end },
			{ 2.0, function()
				local from = st.q
				S.anim(0.14, function(a)
					st.q = from:Lerp(P + UP * 0.3, a)
				end, function()
					S.anim(0.18, function(a)
						st.pitch = 0.9 * a
						st.q = P + UP * (0.3 + 2.5 * a)
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SFORNATA!", c = Color3.fromRGB(255, 150, 60), size = 1.4 })
					S.show("props", P + UP * 2, { mode = "ball", c = FLOUR, n = 6, size = 0.4 })
					S.hit(u, P, 3.6, 8 * k, { knock = 22, up = 20, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.6, function()
				S.fade(blade, 0.3)
				S.fade(handle, 0.3)
				S.fade(flour, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.peelT or 0) then
				return
			end
			G.after(0.1, function()
				peel(ps, item, w)
			end, "pala_pizza")
		end,
	}
end
