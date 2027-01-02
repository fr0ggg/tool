-- LAMPADA DEL FARO (stella P, beam): il fascio accecante che inchioda resta. Al primo colpo e poi ogni tre,
-- sopra la tua testa si accende la grande lampada del faro con due sportelli: "MESSAGGIO IN ARRIVO...".
-- Gli sportelli si aprono e si chiudono e la luce parte in codice verso il nemico (il cerchio e'
-- l'avviso): un lampo corto "PUNTO!", un altro corto "PUNTO!" e poi il fascio lungo "LINEEEA!" che lo
-- inchioda. Per finire la lampada traduce: "MESSAGGIO: VAI A NANNA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 245, 190)
	local IRON = Color3.fromRGB(60, 65, 75)

	local function morse(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 60)
		if not (e and u.root) then
			return
		end
		w.faroT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LIGHT
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local L = 3
		local lens = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cL, neon = true, life = L })
		local cage = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.8, 2.8), color = IRON, mat = "Metal", life = L })
		local doors = { S.part({ size = Vector3.new(1.2, 2.4, 0.2), color = IRON, mat = "Metal", life = L }), S.part({ size = Vector3.new(1.2, 2.4, 0.2), color = IRON, mat = "Metal", life = L }) }
		local beam = S.part({ size = Vector3.new(1, 1, 1), color = c, neon = true, transp = 1, life = L })
		local st = { open = 0, beam = 0, w = 1 }
		local function lampPos()
			return G.pos(u) + UP * 7
		end
		S.loop(function(dt, t)
			if not lens.Parent then
				return false
			end
			local O = lampPos()
			local T = P + UP * 2.5
			local F = CFrame.lookAt(O, T)
			lens.CFrame = F
			lens.Transparency = 0.5 - 0.5 * st.open
			cage.CFrame = F * CFrame.new(0, -1.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				doors[i].CFrame = F * CFrame.new(s * 1.2, 0, -1.1) * CFrame.Angles(0, s * st.open * 1.5, 0) * CFrame.new(-s * 0.6, 0, 0)
			end
			local len = (T - O).Magnitude
			beam.Size = Vector3.new(st.w, st.w, math.max(0.1, len))
			beam.CFrame = CFrame.lookAt(O:Lerp(T, 0.5), T)
			beam.Transparency = 1 - 0.65 * st.beam
			return u.alive
		end, L)
		S.show("label", lampPos() + UP * 3, { tx = "MESSAGGIO IN ARRIVO...", c = cL, size = 0.8 })
		S.warn(P, 3.5, 1.2, c)
		-- un segnale: sportelli aperti, raggio acceso per "dur" secondi
		local function blink(t0, dur, dmg, word, stun)
			G.after(t0, function()
				if not (lens.Parent and u.alive) then
					return
				end
				st.open = 1
				st.beam = 1
				st.w = (dur > 0.3) and 2.2 or 1
				S.show("label", P + UP * 6, { tx = word, c = cL, size = (dur > 0.3) and 1.3 or 0.9 })
				S.flash(P + UP * 2, c, 4)
				S.hit(u, P, 3.5, dmg * k, { knock = 3, stun = stun, fx = item.fx, bag = bag })
				G.after(dur, function()
					st.open = 0
					st.beam = 0
				end, "faro spegni")
			end, "faro lampo")
		end
		blink(0.75, 0.15, 3, "PUNTO!", 0.3)
		blink(1.2, 0.15, 3, "PUNTO!", 0.3)
		G.after(1.45, function()
			S.warn(P, 4, 0.6, c)
		end, "faro avviso")
		blink(2.05, 0.55, 8, "LINEEEA!", 1.2)
		G.after(2.65, function()
			S.say(lampPos() + UP * 2, "MESSAGGIO: VAI A NANNA!", cL, 0.8)
			S.show("glyphs", P + UP * 4, { tx = "Zz", c = cL, n = 5, mode = "rise" })
		end, "faro fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.faroT or 0) then
				return
			end
			morse(ps, item, w)
		end,
	}
end
