-- INDEBOLIRE (stella T, beam): il raggio che rimpicciolisce e rallenta resta. Al primo colpo e poi ogni tre,
-- accanto al nemico si gonfia un BRACCIONE DI GOMMA tutto muscoli, come i gonfiabili delle feste, e fa il
-- bicipite: "GUARDA CHE FORZA!". E' la sua forza... ma ha un buchino. "PFFFFF!": si affloscia, e parte come
-- un palloncino lasciato andare, schizzando a zig zag: gli sbatte addosso, fa il giro della morte e torna a
-- sbattergli addosso (ogni passaggio ha il suo cerchio). Alla fine casca per terra floscio come un calzino
-- spaiato: "...MI SENTO DEBOLUCCIO.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(165, 165, 175)
	local LILAC = Color3.fromRGB(190, 150, 230)

	local function go(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[2] or LILAC
		local cB = item.colors[1] or GREY
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + sd * 4.5)
		local L = 3.6
		local upper = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.3, 1.3), color = cA, mat = "SmoothPlastic", life = L })
		local bicep = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cA, life = L })
		local fore = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.1, 1.1), color = cA, life = L })
		local fist = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cB, life = L })
		local valve = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.5, 0.5), color = cB, life = L })
		-- sc: quanto e' gonfio; flex: piega del gomito; fly: posizione in volo (nil = piantato per terra); flat: floscio
		local st = { sc = 0.05, flex = 0.3, fly = nil, flat = 0 }
		S.loop(function(dt, t)
			if not upper.Parent then
				return false
			end
			local s = math.max(0.05, st.sc)
			local AF
			if st.fly then
				AF = CFrame.new(st.fly) * CFrame.Angles(t * 9, t * 6, 0)
			else
				AF = S.face(Q, -sd) * CFrame.Angles(0, 0, st.flat * 1.45)
			end
			upper.Size = Vector3.new(3 * s, 1.3 * s, 1.3 * s)
			upper.CFrame = AF * CFrame.new(0, 1.5 * s, 0) * CFrame.Angles(0, 0, math.pi / 2)
			bicep.Size = Vector3.new(2, 2, 2) * s * (1 + 0.15 * math.sin(t * 12) * (1 - st.flat))
			bicep.CFrame = AF * CFrame.new(0, 1.8 * s, -0.5 * s)
			local elbow = AF * CFrame.new(0, 3 * s, 0) * CFrame.Angles(-st.flex * (1 - st.flat), 0, 0)
			fore.Size = Vector3.new(2.6 * s, 1.1 * s, 1.1 * s)
			fore.CFrame = elbow * CFrame.new(0, 0, -1.3 * s) * CFrame.Angles(0, math.pi / 2, 0)
			fist.Size = Vector3.new(1.6, 1.6, 1.6) * s
			fist.CFrame = elbow * CFrame.new(0, 0, -2.7 * s)
			valve.CFrame = AF * CFrame.new(0, 0.1, 0.6 * s) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.sc = S.ease.back(a)
		end)
		S.seq({
			{ 0.3, function()
				S.say(bicep, "GUARDA CHE FORZA!", cA, 0.7)
				S.anim(0.3, function(a)
					st.flex = 0.3 + 1.2 * math.sin(a * math.pi * 2) ^ 2
				end)
			end },
			{ 0.8, function()
				S.show("label", valve.Position + UP * 3, { tx = "PFFFFF!", c = cB, size = 1 })
				S.show("smoke", valve.Position, { c = cB, n = 4 })
				S.warn(P, 3.5, 0.75, c)
				S.anim(0.45, function(a)
					st.sc = 1 - 0.2 * a
				end)
			end },
		})
		-- volo a zig zag: tratti { inizio, durata, da, a, danno? }
		local seen1, seen2 = {}, {}
		local P2 = P
		local function leg(t0, dur, fromF, toF, dmg, seen, opts)
			G.after(t0, function()
				if not u.alive then
					return
				end
				local a0, b0 = fromF(), toF()
				local prev = a0
				S.anim(dur, function(a)
					local p = a0:Lerp(b0, a) + UP * math.sin(a * math.pi * 3) * 0.8
					st.fly = p
					if dmg then
						S.sweep(u, prev, p, 2.2, dmg, opts, seen)
					end
					prev = p
				end)
			end, "indebolire")
		end
		leg(1.3, 0.3, function()
			return Q + UP * 3
		end, function()
			return P + UP * 2.5
		end, 4 * k, seen1, { knock = 14, fx = item.fx, bag = w })
		leg(1.6, 0.4, function()
			return P + UP * 2.5
		end, function()
			return P + d * 6 - sd * 4 + UP * 8
		end)
		G.after(1.5, function()
			if e.alive and (G.pos(e) - P).Magnitude < 12 then
				P2 = S.ground(G.pos(e))
			end
			S.warn(P2, 3.5, 0.7, c)
			S.show("label", P + d * 6 + UP * 10, { tx = "PFFRRRT!", c = cA, size = 1 })
		end, "indebolire")
		leg(2.0, 0.35, function()
			return P + d * 6 - sd * 4 + UP * 8
		end, function()
			return P2 + UP * 2.5
		end, 6 * k, seen2, { knock = 22, up = 8, fx = item.fx, bag = w })
		G.after(2.35, function()
			S.show("label", P2 + UP * 6, { tx = "SBONF!", c = cA, size = 1.2 })
			local from = P2 + UP * 2.5
			local land = S.ground(P2 - sd * 3) + UP * 0.3
			S.anim(0.3, function(a)
				st.fly = from:Lerp(land, a)
				st.sc = 0.8 - 0.25 * a
			end, function()
				Q = land
				st.fly = nil
				st.flat = 1
			end)
		end, "indebolire")
		S.seq({
			{ 2.8, function()
				S.say(fist, "...MI SENTO DEBOLUCCIO.", cB, 0.8)
			end },
			{ 3.2, function()
				for _, p in ipairs({ upper, bicep, fore, fist, valve }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.debT or -10) < 3.8 then
				return
			end
			w.debT = G.now()
			go(ps, item, w)
		end,
	}
end
