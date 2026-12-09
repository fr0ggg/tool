-- CLAVE DA GIOCOLIERE (stella P, throw): le clavette che rimbalzano da un nemico all'altro restano. In piu'
-- parte il NUMERO DEL BERSAGLIO: alle spalle del nemico sale una grande ruota di legno a cerchi bianchi e
-- rossi, "UN VOLONTARIO!". Le clave volano roteando e si piantano nella ruota tutt'attorno alla sua sagoma,
-- sfiorandolo: "TUNK! TUNK! TUNK! TUNK!" (un cerchio prima di ognuna). Poi "E ORA... IL CENTRO!": l'ultima
-- clava, gigante, lo centra in pieno ("BERSAGLIO!") e la ruota, piena di clave, gli si ribalta addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local RED = Color3.fromRGB(215, 40, 45)
	local WOOD = Color3.fromRGB(165, 115, 65)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cR = item.colors[2] or RED
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local s = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local B = P + d * 2.2
				local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 7, 7), color = cW, mat = "Wood", life = L })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 4.6, 4.6), color = cR, life = L })
				local bull = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.6, 1.6), color = cW, life = L })
				local leg = S.part({ size = Vector3.new(0.6, 1.4, 1.6), color = WOOD, mat = "Wood", life = L })
				local st = { rise = -8, tip = 0, spin = 0 }
				local stuck = {}
				local function wheelCF()
					-- perno in basso: la ruota si puo' ribaltare in avanti (verso -d)
					return S.face(B + UP * (0.7 + st.rise), d) * CFrame.Angles(st.tip * math.pi / 2, 0, 0) * CFrame.new(0, 3.6, 0)
				end
				S.loop(function(dt)
					if not wheel.Parent then
						return false
					end
					st.spin = st.spin + dt * 0.8
					local cf = wheelCF()
					local face = cf * CFrame.Angles(0, 0, st.spin * (1 - st.tip))
					wheel.CFrame = face * CFrame.Angles(0, math.pi / 2, 0)
					ring.CFrame = face * CFrame.new(0, 0, 0.05) * CFrame.Angles(0, math.pi / 2, 0)
					bull.CFrame = face * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, math.pi / 2, 0)
					leg.CFrame = S.face(B + UP * (0.7 + st.rise), d)
					for i = 1, #stuck do
						local m = stuck[i]
						if m.model.Parent then
							S.place(m.model, face * m.off)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.rise = -8 * (1 - S.ease.back(a))
				end)
				S.show("label", P + UP * 8, { tx = "UN VOLONTARIO!", c = cR, size = 1 })
				-- quattro clave attorno alla sagoma (posizioni sulla ruota)
				local slots = { Vector3.new(-1.9, 1.2, 0), Vector3.new(1.9, 1.2, 0), Vector3.new(-1.6, -1.6, 0), Vector3.new(1.6, -1.6, 0) }
				local function throw(at, slot, big, done)
					G.after(at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, big and 3.2 or 2.4, 0.6, c)
						local m = S.prop("sports", "bowling_pin", { cW, cR }, big and 3.2 or 1.8)
						S.remove(m, L - at)
						local from = G.pos(u) + UP * 2
						local face = wheelCF()
						local to = (face * CFrame.new(slot) * CFrame.new(0, 0, 0.9)).Position
						S.fly(m, from, to, 0.6, 1.2, function()
							if not (S.alive(rec) and u.alive and m.Parent) then
								return
							end
							local off = CFrame.new(slot) * CFrame.new(0, 0, 0.9) * CFrame.Angles(-math.pi / 2, 0, 0)
							stuck[#stuck + 1] = { model = m, off = off }
							done()
						end, 3)
					end, "clave lancio")
				end
				for i = 1, 4 do
					throw(0.4 + (i - 1) * 0.3, slots[i], false, function()
						S.show("label", P + UP * (5 + i * 0.4), { tx = "TUNK!", c = cW, size = 0.8 })
						S.hit(u, P, 2.4, 2 * k, { knock = 0, fx = item.fx, bag = rec })
					end)
				end
				G.after(1.6, function()
					if S.alive(rec) then
						S.say(P + UP * 7, "E ORA... IL CENTRO!", cR, 0.8)
					end
				end, "clave annuncio")
				throw(1.9, Vector3.new(0, 0, 0), true, function()
					S.show("label", P + UP * 7, { tx = "BERSAGLIO!", c = c, size = 1.3 })
					S.show("confetti", P + UP * 3, { c = cR, n = 14 })
					S.hit(u, P, 3.2, 6 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
				end)
				-- la ruota piena di clave si ribalta
				G.after(2.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local Q = B - d * 3.6
					S.warn(Q, 3.6, 0.6, c)
					S.say(wheel, "CRIC... CROC...", WOOD, 0.6)
					G.after(0.6, function()
						S.anim(0.25, function(a)
							st.tip = a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("thud", { pos = Q, r = 3.5 })
							S.show("label", Q + UP * 6, { tx = "PATAPUM!", c = WOOD, size = 1.2 })
							S.hit(u, Q, 3.6, 4 * k, { knock = 8, fx = item.fx, bag = rec })
						end)
					end, "clave ruota")
				end, "clave avviso")
				G.after(3.7, function()
					S.fade(wheel, 0.3)
					S.fade(ring, 0.3)
					S.fade(bull, 0.3)
					S.fade(leg, 0.3)
				end, "clave fine")
			end, "clave_giocoliere")
		end,
	}
end
