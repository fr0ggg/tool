-- PROIETTORE (stella I, beam): le diapositive noiose normali restano. Al primo colpo e poi ogni terzo, dietro
-- il nemico si srotola uno SCHERMO bianco e sopra di te si accende un proiettore che lo inquadra: "CLIC!
-- SLIDE 1", "CLIC! SLIDE 2", e a ogni lampo il nemico resta abbagliato e confuso. La terza slide e' un
-- GRAFICO: dal pavimento sotto di lui schizzano su tre barre colorate che lo lanciano in aria. "DOMANDE?"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 250, 215)
	local SCREEN = Color3.fromRGB(245, 245, 245)

	local function present(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cG = item.colors[1] or Color3.fromRGB(120, 120, 130)
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 90, 255))
		local P = S.ground(G.pos(e))
		local O = G.pos(u)
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Sw, Sh = 9 * sz, 6 * sz
		local top = P + d * 5 + UP * (Sh + 2)
		-- lo schermo che si srotola dall'alto
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(Sw + 0.6, 0.6, 0.6), cf = S.face(top, d), color = cG, mat = "Metal", life = 3.2 })
		local screen = S.part({ size = Vector3.new(Sw, 0.2, 0.15), color = SCREEN, life = 3.2 })
		S.anim(0.4, function(a)
			if screen.Parent then
				local h = 0.2 + (Sh - 0.2) * S.ease.out(a)
				screen.Size = Vector3.new(Sw, h, 0.15)
				screen.CFrame = S.face(top - UP * h / 2, d)
			end
		end)
		-- il proiettore sopra di te, con il fascio di luce
		local proj = S.part({ size = Vector3.new(2, 1.2, 2), cf = S.face(O + UP * 7, d), color = cG, mat = "Metal", life = 3.2 })
		local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.9, 0.9), color = Color3.fromRGB(30, 30, 40), life = 3.2 })
		lens.CFrame = CFrame.lookAt(proj.Position, proj.Position + d) * CFrame.new(0, 0, -1.2) * CFrame.Angles(0, math.pi / 2, 0)
		local A = proj.Position + d * 1.3
		local B = top - UP * Sh / 2
		local beam = S.part({ size = Vector3.new(0.6, 0.6, (B - A).Magnitude), cf = CFrame.lookAt((A + B) / 2, B), color = LIGHT, neon = true, transp = 0.75, life = 3.2 })
		S.warn(P, 3.5 * sz, 0.85, c)
		S.say(proj, "BRZZZ...", LIGHT, 0.6)
		local function slide(n)
			if not (u.alive and beam.Parent) then
				return
			end
			beam.Transparency = 0.2
			G.after(0.15, function()
				if beam.Parent then
					beam.Transparency = 0.75
				end
			end, "proiettore lampo")
			S.show("label", B + UP * (Sh / 2 + 1.5), { tx = "CLIC! SLIDE " .. n, c = LIGHT, size = 1 })
			S.show("screen", screen, { tx = "SLIDE_NOIA_ZZZ_BLA", c = c, dur = 0.5 })
			S.flash(P + UP * 3, LIGHT, 4)
			S.hit(u, P, 3.5 * sz, 4 * k, { knock = 0, fx = item.fx, bag = w })
			if e.alive then
				S.status(e, "confuse", 0.8, 1, u)
			end
		end
		local bars = {}
		local cols = { item.colors[2] or Color3.fromRGB(80, 160, 255), c, Color3.fromRGB(255, 180, 60) }
		S.seq({
			{ 0.85, function()
				slide(1)
			end },
			{ 1.3, function()
				slide(2)
				S.warn(P, 3.8 * sz, 0.8, cols[3])
				S.say(screen, "GRAFICO!", cols[3], 0.7)
			end },
			-- tre barre del grafico schizzano dal pavimento
			{ 2.1, function()
				if not u.alive then
					return
				end
				for i = 1, 3 do
					local base = P + side * (i - 2) * 1.8 * sz
					local hMax = (2 + i * 2.5) * sz
					bars[i] = S.part({ size = Vector3.new(1.6 * sz, 0.2, 1.6 * sz), cf = CFrame.new(base), color = cols[i], neon = true, life = 1.2 })
					local bar = bars[i]
					S.anim(0.2 + i * 0.05, function(a)
						if bar.Parent then
							local h = 0.2 + hMax * S.ease.back(a)
							bar.Size = Vector3.new(1.6 * sz, h, 1.6 * sz)
							bar.CFrame = CFrame.new(base + UP * h / 2)
						end
					end, function()
						S.fade(bar, 0.6)
					end)
				end
				S.show("label", P + UP * 9, { tx = "+300%!", c = cols[3], size = 1.2 })
				S.hit(u, P, 3.8 * sz, 8 * k, { knock = 12, up = 40, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				S.say(screen, "DOMANDE?", SCREEN, 0.6)
				S.fade(beam, 0.3)
				S.fade(proj, 0.4)
				S.fade(lens, 0.4)
				S.anim(0.4, function(a)
					if screen.Parent then
						local h = 0.2 + (Sh - 0.2) * (1 - a)
						screen.Size = Vector3.new(Sw, h, 0.15)
						screen.CFrame = S.face(top - UP * h / 2, d)
					end
				end, function()
					S.remove(screen)
					S.fade(roll, 0.2)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			present(ps, item, w)
		end,
	}
end
