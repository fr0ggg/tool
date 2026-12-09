-- VOLANTINO (stella K, shoot): il ventaglio di volantini resta. Al primo colpo e poi ogni quarto sei
-- volantini si mettono a girare in tondo sopra il nemico come una giostra (il cerchio e' l'avviso), sempre
-- piu' veloci mentre i prezzi scendono: "-10%", "-20%", "-30%", "-50%!". Poi picchiano su di lui uno dopo
-- l'altro come uccellini affamati, e per finire "SVENDITA!": botto di coriandoli che lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 40)
	local RED = Color3.fromRGB(230, 40, 40)
	local PRICES = { "-10%", "-20%", "-30%", "-50%!" }

	local function sale(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[1] or YELLOW
		local cB = item.colors[2] or RED
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local L = 2.8
		local fl, free = {}, {}
		for i = 1, 6 do
			fl[i] = S.part({ size = Vector3.new(1.6, 0.08, 2.2), color = (i % 2 == 0) and cB or cA, life = L })
			free[i] = false
		end
		local st = { r = 5.5, h = 8, spin = 0, ang = 0 }
		S.loop(function(dt, t)
			if not fl[1].Parent then
				return false
			end
			st.ang = st.ang + dt * st.spin
			for i = 1, 6 do
				if not free[i] and fl[i].Parent then
					local a = st.ang + i * math.pi / 3
					local p = P + UP * (st.h + math.sin(t * 6 + i) * 0.4) + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
					local tang = Vector3.new(-math.sin(a), 0, math.cos(a))
					fl[i].CFrame = CFrame.lookAt(p, p + tang) * CFrame.Angles(0, 0, 0.5 + math.sin(t * 14 + i) * 0.3)
				end
			end
			return true
		end, L)
		S.anim(1.2, function(a)
			st.spin = 2 + 8 * a
			st.r = 5.5 - 2 * a
			st.h = 8 - 2.5 * a
		end)
		S.warn(P, 3.6, 1.4, c)
		for i = 1, 4 do
			G.after(0.15 + (i - 1) * 0.3, function()
				if fl[1].Parent then
					S.show("label", P + UP * (9 + i * 0.4), { tx = PRICES[i], c = (i == 4) and cB or cA, size = 0.6 + i * 0.15 })
				end
			end, "volantino prezzo")
		end
		-- picchiata
		for i = 1, 6 do
			G.after(1.25 + (i - 1) * 0.09, function()
				local f = fl[i]
				if not (f and f.Parent) then
					return
				end
				free[i] = true
				S.fly(f, f.Position, P + UP * 1.5, 0.15, 0, function()
					S.fade(f, 0.2)
				end, 2)
				if i % 2 == 0 and u.alive then
					G.after(0.15, function()
						if u.alive then
							S.hit(u, P, 3.6, 1.6 * k, { knock = 2, fx = item.fx, bag = w })
						end
					end, "volantino becca")
				end
			end, "volantino picchiata")
		end
		G.after(1.45, function()
			if u.alive then
				S.warn(P, 4, 0.55, YELLOW)
			end
		end, "volantino avviso")
		G.after(2.0, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "SVENDITA!", c = c, size = 1.4 })
			S.show("confetti", P + UP * 3, { c = cA, c2 = cB, n = 14 })
			S.fx("pop", { c = cA, pos = P + UP * 2, r = 4 })
			S.hit(u, P, 4, 5 * k, { knock = 22, up = 10, fx = item.fx, bag = w })
		end, "volantino svendita")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.saldiBusy or 0) then
				return
			end
			w.saldiBusy = G.now() + 2.4
			sale(ps, item, w)
		end,
	}
end
