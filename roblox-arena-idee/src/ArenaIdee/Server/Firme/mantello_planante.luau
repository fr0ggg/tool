-- MANTELLO PLANANTE (stella Q, move): apri il mantello e plani come sempre. In piu' un secondo mantello,
-- grande come un lenzuolo, si stacca e sale in alto sopra il nemico, poi scende ondeggiando come una FOGLIA
-- SECCA: a destra, a sinistra, sempre piu' giu' ("FRUUU... FRUUU..."), e la sua ombra a terra gli fa da
-- avviso. Atterra di piatto e lo copre tutto: "FLOP!", e lui resta li' sotto stordito ("MMMF!"). Poi il
-- mantello si gonfia d'aria come una vela e riparte in volo con una folata che lo sbalza via: "FRUSH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 50)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local SHADOW = Color3.fromRGB(30, 30, 40)

	local function act(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.9
		local cape = S.part({ size = Vector3.new(4.6, 0.15, 5.6), color = cR, mat = "Fabric", life = L })
		local lining = S.part({ size = Vector3.new(4.3, 0.1, 5.3), color = cG, mat = "Fabric", life = L })
		local collar = S.part({ size = Vector3.new(4.8, 0.35, 0.35), color = cG, mat = "Metal", life = L })
		local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = SHADOW, transp = 1, life = L })
		local st = { pos = G.pos(u) + UP * 4, roll = 0, pitch = 0, bulge = 0, shade = 0 }
		S.loop(function(dt, t)
			if not cape.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(st.pitch, 0, st.roll)
			local ripple = math.sin(t * 10) * 0.08
			cape.Size = Vector3.new(4.6, 0.15 + st.bulge, 5.6)
			cape.CFrame = cf * CFrame.Angles(ripple, 0, 0)
			lining.CFrame = cf * CFrame.new(0, -0.12 - st.bulge / 2, 0) * CFrame.Angles(ripple, 0, 0)
			collar.CFrame = cf * CFrame.new(0, 0.1, -2.8)
			local g = S.ground(st.pos)
			local sz = 3 + st.shade * 3
			shadow.Size = Vector3.new(0.1, sz, sz)
			shadow.Transparency = 1 - st.shade * 0.55
			shadow.CFrame = CFrame.new(g + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		-- sale sopra il nemico
		local top = P + UP * 14
		local from = st.pos
		S.say(from, "VOLA, MANTELLO!", cG, 0.6)
		S.anim(0.4, function(a)
			st.pos = from:Lerp(top, S.ease.out(a))
			st.pitch = -0.6 * (1 - a)
		end)
		-- cade come una foglia secca
		G.after(0.45, function()
			if not (u.alive and cape.Parent) then
				return
			end
			S.warn(P, 3.6, 1.25, c)
			S.say(top, "FRUUU... FRUUU...", Color3.new(1, 1, 1), 0.9)
			S.anim(1.25, function(a)
				local ph = a * math.pi * 3
				st.pos = P + side * math.sin(ph) * 4.5 * (1 - a) + UP * (14 * (1 - a) + 4.6 * a)
				st.roll = math.cos(ph) * 0.55 * (1 - a)
				st.shade = a
			end, function()
				if not u.alive then
					return
				end
				st.roll = 0
				S.show("label", P + UP * 7, { tx = "FLOP!", c = cR, size = 1.2 })
				S.hit(u, P, 3.6, 7 * k, { knock = 0, stun = 1, fx = item.fx, bag = bag })
				S.say(P + UP * 5.5, "MMMF!", cG, 0.7)
			end)
		end, "mantello foglia")
		-- si gonfia come una vela e riparte
		G.after(1.85, function()
			if not (u.alive and cape.Parent) then
				return
			end
			-- il mantello resta appiccicato al nemico e si gonfia sopra di lui (l'avviso e' il mantello stesso)
			local Q = e.alive and S.ground(G.pos(e)) or P
			local p1 = st.pos
			S.warn(Q, 4.5, 0.6, c)
			S.anim(0.6, function(a)
				if e.alive then
					Q = S.ground(G.pos(e))
				end
				st.bulge = a * 1.6
				st.pos = p1:Lerp(Q + UP * 4.6, math.min(1, a * 4)) + UP * (math.sin(a * 30) * 0.15)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 7.5, { tx = "FRUSH!", c = cG, size = 1.3 })
				S.show("ring", Q + UP, { c = Color3.new(1, 1, 1), r = 5, n = 2 })
				S.hit(u, Q, 4.5, 5 * k, { knock = 22, up = 8, fx = item.fx, bag = bag })
				st.shade = 0
				local p0 = st.pos
				S.anim(0.6, function(a)
					st.bulge = 1.6 * (1 - a)
					if u.alive then
						st.pos = p0:Lerp(G.pos(u) + UP * 4, a) + UP * (6 * math.sin(a * math.pi))
					end
				end, function()
					for _, p in ipairs({ cape, lining, collar, shadow }) do
						S.fade(p, 0.3)
					end
				end)
			end)
		end, "mantello vela")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				act(ps, item)
			end, "mantello_planante")
		end,
	}
end
