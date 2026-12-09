-- LINEA DEL TEMPO (stella M, move): il salto in avanti nella storia resta. Appena ricompari, dai tuoi piedi
-- si srotola fino al nemico una lunga striscia di carta con le tacche delle epoche: "PREISTORIA",
-- "ANTICHITA'", "MEDIOEVO", "OGGI", "FUTURO". "AVANTI VELOCE!": il rotolo di carta corre lungo la linea e
-- travolge chi c'e' sopra. In fondo si ferma in piedi, "IL FUTURO E'...", e scoppia in coriandoli: "SORPRESA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(240, 225, 185)
	local INK = Color3.fromRGB(110, 70, 40)
	local ERAS = { "PREISTORIA", "ANTICHITA'", "MEDIOEVO", "OGGI", "FUTURO" }

	local function timeline(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PAPER
		local cI = item.colors[2] or INK
		local c = G.fxColor(item.fx, cI)
		local O = S.ground(G.pos(u))
		local e = S.enemy(u, 50)
		local P = e and S.ground(G.pos(e)) or (O + S.dir(u, ps.aim) * 18)
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local dist = Vector3.new(P.X - O.X, 0, P.Z - O.Z).Magnitude
		local len = math.clamp(dist + 5, 10, 40)
		local E = O + d * math.min(dist, len)
		local L = 3
		local strip = S.part({ size = Vector3.new(3, 0.1, 0.5), color = cP, mat = "Fabric", life = L })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 2.2, 2.2), color = cP, mat = "Fabric", life = L })
		local st = { len = 0.5, rx = 0, spin = 0, stand = 0 }
		S.loop(function(dt, t)
			if not roll.Parent then
				return false
			end
			strip.Size = Vector3.new(3, 0.1, st.len)
			strip.CFrame = S.face(O + d * (st.len / 2) + UP * 0.1, d)
			local rp = O + d * st.rx + UP * (1.1 + st.stand * 0.6)
			roll.CFrame = S.face(rp, d) * CFrame.Angles(-st.spin, 0, 0) * CFrame.Angles(0, 0, st.stand * math.pi / 2)
			return true
		end, L)
		S.say(u.model, "LINEA DEL TEMPO!", cP, 0.6)
		S.warn(P, 3.5, 1.0, c)
		S.anim(0.45, function(a)
			st.len = 0.5 + (len - 0.5) * a
			st.spin = -a * 8
		end)
		for i = 1, #ERAS do
			G.after(0.1 + i * 0.09, function()
				if not u.alive then
					return
				end
				local at = O + d * (len * (i - 0.5) / #ERAS)
				S.part({ size = Vector3.new(3.2, 0.15, 0.3), color = cI, life = L - 0.3, cf = S.face(at + UP * 0.15, d) })
				S.say(at + UP * 1.5, ERAS[i], cI, 0.9)
			end, "linea epoca")
		end
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", O + d * 4 + UP * 5, { tx = "AVANTI VELOCE!", c = cI, size = 1.1 })
				local seen = {}
				local prev = O + UP
				S.anim(0.45, function(a)
					st.rx = (E - O).Magnitude * a
					st.spin = a * len / 1.1
					local now = O + d * st.rx + UP
					S.sweep(u, prev, now, 3, 7 * k, { knock = 16, up = 5, fx = item.fx, bag = bag }, seen)
					prev = now
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.stand = S.ease.back(a)
				end)
				S.say(roll, "IL FUTURO E'...", cI, 0.6)
				S.warn(E, 4.5, 0.7, c)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", E + UP * 5, { tx = "SORPRESA!", c = cI, size = 1.3 })
				S.show("confetti", E + UP * 3, { c = cP, n = 30 })
				local _, list = S.hit(u, E, 4.5, 4 * k, { knock = 10, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5)
				end
				S.remove(roll)
			end },
			{ 2.5, function()
				S.fade(strip, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				timeline(ps, item)
			end, "linea del tempo")
		end,
	}
end
