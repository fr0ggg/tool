-- SPAZZINO (stella R, force): la scopata potente che spazza via i nemici come foglie resta. Al primo colpo e
-- poi ogni secondo lo spazzino fa il GIRO DELLA PIAZZA: una scopa gigante arriva da quattro lati, uno dopo
-- l'altro (ogni corsia si accende prima), e a ogni passata spinge foglie e cartacce dritte sul nemico,
-- "SWISH!", finche' lui sparisce sotto un bel mucchio: "TUTTO IN UN MUCCHIO!". Poi la scopa si infila sotto il
-- mucchio (il cerchio e' l'avviso) e con un colpo da campione "E VIA!" lancia in aria lui e tutte le foglie,
-- che ricadono come coriandoli: la piazza resta pulita e scintillante, "PULITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = { Color3.fromRGB(230, 140, 40), Color3.fromRGB(240, 200, 60), Color3.fromRGB(245, 245, 240) }
	local REACH = 9

	local function sweep(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		w.piazzaT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or Color3.fromRGB(255, 130, 30)
		local cW = item.colors[2] or Color3.fromRGB(170, 120, 70)
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local d0 = G.flatDir(G.pos(u), P)
		if d0.Magnitude < 0.1 then
			d0 = Vector3.new(0, 0, -1)
		end
		local L = 3.2
		local bristle = S.part({ size = Vector3.new(4, 1, 0.9), color = cO, mat = "Fabric", life = L })
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.4, 0.4), color = cW, mat = "Wood", life = L })
		local st = { pos = P + UP * 20, dir = d0, tilt = 0 }
		S.loop(function(dt, t)
			if not bristle.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.dir) * CFrame.Angles(st.tilt, 0, 0)
			bristle.CFrame = cf
			stick.CFrame = cf * CFrame.new(0, 2.6, 1.6) * CFrame.Angles(0.55, 0, 0) * CFrame.Angles(0, math.pi / 2, math.pi / 2)
			return u.alive
		end, L)
		local bits = {}
		for i = 1, 4 do
			local ang = math.atan2(d0.Z, d0.X) + (i - 1) * math.pi / 2 + math.pi
			local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
			local t0 = (i - 1) * 0.35
			G.after(t0, function()
				S.part({ size = Vector3.new(4, 0.1, REACH), cf = CFrame.lookAt(P + out * (REACH / 2) + UP * 0.1, P + UP * 0.1), color = c, neon = true, transp = 0.55, life = 0.55 })
				if i == 1 then
					S.say(P + UP * 6, "GIRO DELLA PIAZZA!", cO, 0.7)
				end
			end, "spazzino corsia")
			G.after(t0 + 0.5, function()
				if not (u.alive and bristle.Parent) then
					return
				end
				local pair = {}
				for j = 1, 2 do
					local n = #bits + 1
					local s = 0.9 + (n % 3) * 0.3
					bits[n] = S.part({ shape = (j == 1) and "Wedge" or "Ball", size = Vector3.new(s, s * 0.5, s), color = LEAF[(n % 3) + 1], life = L })
					pair[j] = bits[n]
				end
				st.dir = -out
				S.anim(0.3, function(a)
					st.pos = P + out * (REACH - (REACH - 1.8) * a) + UP * 0.5
					for j = 1, 2 do
						if pair[j].Parent then
							pair[j].CFrame = CFrame.new(st.pos - out * 1.1 + Vector3.new(-out.Z, 0, out.X) * (j - 1.5) * 1.4) * CFrame.Angles(0, i + j, 0)
						end
					end
				end, function()
					S.show("label", P + UP * 5, { tx = "SWISH!", c = LEAF[(i % 3) + 1], size = 0.7 })
					S.hit(u, P, 2.8, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = bag })
					for j = 1, 2 do
						local n = #bits - 2 + j
						pair[j].CFrame = CFrame.new(P + Vector3.new(math.cos(n), 0, math.sin(n)) * 1.2 + UP * (0.5 + n * 0.3))
					end
				end)
			end, "spazzino passata")
		end
		S.seq({
			{ 1.75, function()
				S.say(P + UP * 7, "TUTTO IN UN MUCCHIO!", cO, 0.6)
				S.warn(P, 3.6, 0.65, c)
				st.dir = d0
				S.anim(0.3, function(a)
					st.pos = P - d0 * (4 - 2.5 * a) + UP * 0.5
					st.tilt = -0.5 * a
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.tilt = -0.5 + 1.6 * a
					st.pos = P - d0 * 1.5 + UP * (0.5 + 2.5 * a)
				end)
				S.show("label", P + UP * 7, { tx = "E VIA!", c = cO, size = 1.3 })
				S.hit(u, P, 3.6, 7 * k, { knock = 8, up = 30, fx = item.fx, bag = bag })
				for n = 1, #bits do
					local b = bits[n]
					local to = S.ground(P + Vector3.new(math.cos(n * 1.7), 0, math.sin(n * 1.7)) * 5) + UP * 0.3
					S.fly(b, b.Position, to, 0.6, 9, function()
						S.fade(b, 0.2)
					end, 2)
				end
				S.show("confetti", P + UP * 6, { c = LEAF[1], c2 = LEAF[2], n = 10 })
			end },
			{ 2.9, function()
				S.show("sparkle", P + UP * 1, { c = Color3.new(1, 1, 1), n = 8 })
				S.say(P + UP * 4, "PULITO!", Color3.new(1, 1, 1), 0.4)
				S.fade(bristle, 0.3)
				S.fade(stick, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() < (w.piazzaT or 0) then
				return
			end
			sweep(ps, item, w)
		end,
	}
end
