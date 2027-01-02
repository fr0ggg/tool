-- IDEA (stella R, strike): sopra la tua testa compare una lampadina spenta, "HMM...", finche' "DING!":
-- si accende tutta dorata. L'ideona e' cosi' grande che non ti sta piu' in testa: vola dal nemico,
-- diventa GIGANTE e si AVVITA nel terreno proprio su di lui come in un portalampada, girando "CRIC...
-- CRIC... CRIC..." (il cerchio e' l'avviso), e intanto lo tiene li' rallentato. Avvitata fino in fondo:
-- "DING!", si accende di colpo e scoppia in una pioggia di coriandoli luminosi e tre anelli di luce che
-- si allargano uno dopo l'altro, "POP! POP! POP!", e lo sbalzano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(255, 235, 110)
	local OFF = Color3.fromRGB(200, 200, 190)
	local METAL = Color3.fromRGB(170, 170, 180)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cG = item.colors[1] or GLOW
			-- niente elettricita': si tengono i modificatori tranne la scossa
			local fx = {}
			for name, v in pairs(item.fx or {}) do
				if name ~= "shock" then
					fx[name] = v
				end
			end
			local c = G.fxColor(fx, cG)
			local L = 3.2
			local glass = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = OFF, mat = "Glass", transp = 0.3, life = L })
			local rings = {}
			for i = 1, 3 do
				rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.9, 0.9), color = METAL, mat = "Metal", life = L })
			end
			-- st.pos = centro del vetro, st.s = grandezza, st.spin = giro della vite
			local st = { pos = G.pos(u) + UP * 5, s = 1, spin = 0 }
			S.loop(function()
				if not glass.Parent then
					return false
				end
				local s = st.s
				glass.Size = Vector3.new(1.6, 1.8, 1.6) * s
				glass.CFrame = CFrame.new(st.pos)
				for i = 1, 3 do
					local p = st.pos - UP * (0.75 + 0.3 * i) * s
					rings[i].Size = Vector3.new(0.28 * s, (0.95 - i * 0.08) * s, (0.95 - i * 0.08) * s)
					rings[i].CFrame = CFrame.new(p) * CFrame.Angles(0, st.spin + i * 0.6, math.pi / 2)
				end
				return true
			end, L)
			S.say(u.model, "HMM...", OFF, 0.5)
			S.seq({
				{ 0.4, function()
					glass.Color = cG
					glass.Material = Enum.Material.Neon
					S.show("label", st.pos + UP * 2, { tx = "DING!", c = cG, size = 1 })
					S.show("ring", st.pos, { c = cG, r = 2 })
				end },
				{ 0.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or spot)
					st.P = P
					S.warn(P, 4, 1.35, c)
					local from = st.pos
					S.anim(0.4, function(a)
						st.pos = from:Lerp(P + UP * 11, S.ease.out(a)) + UP * math.sin(a * math.pi) * 3
						st.s = 1 + 2 * a
					end)
				end },
				{ 1.0, function()
					if not st.P then
						return
					end
					S.say(st.P + UP * 10, "CRIC... CRIC... CRIC...", METAL, 1)
					local top = st.pos
					S.anim(0.85, function(a)
						st.pos = top:Lerp(st.P + UP * (0.9 * 3 + 1.2), a)
						st.spin = a * 14
					end)
				end },
				{ 1.4, function()
					if st.P and u.alive then
						S.hit(u, st.P, 3, 3 * k, { knock = 0, slow = 1, fx = fx, bag = rec })
						S.show("ring", st.P + UP * 0.3, { c = METAL, r = 3 })
					end
				end },
				{ 1.95, function()
					if not (st.P and u.alive) then
						return
					end
					S.show("label", st.P + UP * 9, { tx = "DING!", c = cG, size = 1.6 })
					S.show("confetti", st.P + UP * 4, { c = cG, c2 = Color3.fromRGB(255, 255, 230), n = 16 })
					S.hit(u, st.P, 4, 10 * k, { knock = 26, up = 14, fx = fx, bag = rec })
					-- tre anelli di luce che si allargano uno dopo l'altro
					for i = 1, 3 do
						G.after((i - 1) * 0.12, function()
							S.show("ring", st.P + UP * (1 + i), { c = cG, r = 3 + i * 2 })
							S.show("label", st.P + UP * (5 + i), { tx = "POP!", c = cG, size = 0.7 + i * 0.15 })
						end, "idea")
					end
				end },
				{ 2.5, function()
					local p0 = st.pos
					S.anim(0.4, function(a)
						st.pos = p0 + UP * 6 * a
						st.spin = 14 - a * 8
					end)
					S.fade(glass, 0.45)
					for i = 1, 3 do
						S.fade(rings[i], 0.45)
					end
				end },
			})
		end,
	}
end
