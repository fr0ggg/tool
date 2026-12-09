-- PANNO IN MICROFIBRA (stella R, shield): lucidi l'aria davanti a te finche' diventa uno specchio che
-- rimanda indietro i colpi, come sempre. In piu' accanto al nemico si alza una LASTRA DI VETRO piena di
-- ditate: "CHE IMPRONTE!". Il panno ci gira sopra, "SQUIK! SQUIK!", finche' il vetro e' cosi' pulito che non
-- si vede piu': "TING!". Poi la lastra invisibile si ribalta (il cerchio avvisa) e gli cade addosso: "TONC!",
-- rimbalza e lo ritocca: "TONC!". Il vecchio scherzo del vetro troppo pulito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local SMUDGE = Color3.fromRGB(150, 150, 160)
	local FRAME = Color3.fromRGB(235, 235, 240)

	local function glass(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or Color3.fromRGB(200, 160, 230)
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = P + side * 4.2
		local L = 3.6
		local pane = S.part({ size = Vector3.new(6, 8, 0.3), color = GLASS, mat = "Glass", transp = 0.3, life = L })
		local rim = S.part({ size = Vector3.new(6.4, 0.4, 0.5), color = FRAME, mat = "Metal", life = L })
		local cloth = S.part({ size = Vector3.new(2.2, 2.2, 0.15), color = cC, mat = "Fabric", transp = 1, life = L })
		local spots = {}
		for i = 1, 4 do
			spots[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 0.2), color = SMUDGE, transp = 0.4, life = L })
		end
		local OFF = { Vector2.new(-1.6, 1.8), Vector2.new(1.4, 0.6), Vector2.new(-0.8, -1.2), Vector2.new(1.5, -2.3) }
		-- st.tilt: 0 lastra in piedi, 1 sdraiata sul nemico; st.rise: esce dal pavimento
		local st = { tilt = 0, rise = 0, cl = 0, wipe = false }
		S.loop(function(dt, t)
			if not pane.Parent then
				return false
			end
			local hinge = CFrame.lookAt(H + UP * 0.2, H + UP * 0.2 + d) * CFrame.Angles(0, 0, -st.tilt * math.pi / 2)
			local cf = hinge * CFrame.new(0, 4 * st.rise, 0)
			pane.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			rim.CFrame = hinge * CFrame.new(0, 8 * st.rise, 0) * CFrame.Angles(0, math.pi / 2, 0)
			local face = cf * CFrame.new(-0.25, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 4 do
				spots[i].CFrame = face * CFrame.new(OFF[i].X, OFF[i].Y * st.rise, 0)
			end
			if st.wipe then
				st.cl = st.cl + dt * 9
			end
			cloth.CFrame = face * CFrame.new(math.cos(st.cl) * 1.7, math.sin(st.cl) * 2.2, -0.15)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(H + UP * 9, "CHE IMPRONTE!", SMUDGE, 0.7)
		S.seq({
			{ 0.35, function()
				cloth.Transparency = 0
				st.wipe = true
				S.show("label", H + UP * 6, { tx = "SQUIK!", c = cC, size = 0.8 })
			end },
			{ 0.75, function()
				S.show("label", H + UP * 7, { tx = "SQUIK! SQUIK!", c = cC, size = 0.9 })
			end },
		})
		-- le ditate spariscono una a una e il vetro diventa invisibile
		S.anim(1.0, function(a)
			pane.Transparency = 0.3 + 0.62 * a
			for i = 1, 4 do
				spots[i].Transparency = math.min(1, 0.4 + math.max(0, a * 4 - (i - 1)) * 0.6)
			end
		end)
		S.seq({
			{ 1.25, function()
				st.wipe = false
				cloth.Transparency = 1
				S.show("sparkle", H + UP * 5, { c = GLASS, n = 6 })
				S.say(H + UP * 9, "TING! INVISIBILE!", GLASS, 0.6)
				S.warn(P, 4.2, 0.75, c)
			end },
			{ 1.75, function()
				S.anim(0.3, function(a)
					st.tilt = a * a
				end, function()
					S.show("label", P + UP * 5, { tx = "TONC!", c = GLASS, size = 1.2 })
					S.shake(P, 0.25)
					if u.alive then
						S.hit(u, P, 4.2, 9 * k, { knock = 8, stun = 0.8, fx = item.fx, bag = bag })
					end
					-- rimbalza su e ricade
					S.warn(P, 4, 0.6, c)
					S.anim(0.3, function(a)
						st.tilt = 1 - 0.45 * S.ease.out(a)
					end, function()
						S.anim(0.3, function(a)
							st.tilt = 0.55 + 0.45 * a * a
						end, function()
							S.show("label", P + UP * 5, { tx = "TONC!", c = cC, size = 0.9 })
							if u.alive then
								S.hit(u, P, 4, 4 * k, { knock = 20, fx = item.fx, bag = bag })
							end
						end)
					end)
				end)
			end },
			{ 3.0, function()
				S.fade(pane, 0.4)
				S.fade(rim, 0.4)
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
				glass(ps, item)
			end, "panno_microfibra")
		end,
	}
end
