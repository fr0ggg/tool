-- GIORNALE (stella K, melee): le sberle col giornale arrotolato restano. Al primo colpo e poi ogni
-- quarto una MOSCHINA buffa ronza attorno alla testa del nemico e sopra compare un giornale arrotolato
-- gigante che la insegue (il cerchio e' l'avviso). "SCIAF!"... mancata, "SCIAF!"... mancata di nuovo! Poi la
-- mosca si posa proprio sulla sua testa: "FERMA LI'!", e "SPLAT!" il giornalone cala su di lui. La
-- moschina, ovviamente, se ne vola via illesa: "BZZ... CIAO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(235, 232, 220)
	local INK = Color3.fromRGB(35, 35, 40)
	local WING = Color3.fromRGB(220, 240, 255)

	local function swat(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PAPER
		local cI = item.colors[2] or INK
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 90, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local fly = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.5, 0.7), color = INK, life = L })
		local w1 = S.part({ size = Vector3.new(0.7, 0.05, 0.4), color = WING, transp = 0.4, life = L })
		local w2 = S.part({ size = Vector3.new(0.7, 0.05, 0.4), color = WING, transp = 0.4, life = L })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(7, 1.5, 1.5), color = cP, life = L })
		local band1 = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.55, 1.55), color = cI, life = L })
		local band2 = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.55, 1.55), color = cI, life = L })
		local st = { fly = P + UP * 4.5, orbit = 2, at = P, h = 9, gone = false }
		S.loop(function(dt, t)
			if not fly.Parent then
				return false
			end
			if not st.gone then
				local a = t * 9
				local p = st.fly + Vector3.new(math.cos(a), math.sin(t * 13) * 0.3, math.sin(a)) * st.orbit
				local flap = math.sin(t * 80) * 0.6
				local cf = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a)))
				fly.CFrame = cf
				w1.CFrame = cf * CFrame.new(-0.4, 0.25, 0) * CFrame.Angles(0, 0, flap)
				w2.CFrame = cf * CFrame.new(0.4, 0.25, 0) * CFrame.Angles(0, 0, -flap)
			end
			local rc = S.face(st.at + UP * st.h, d) * CFrame.Angles(0, math.pi / 2, 0)
			roll.CFrame = rc
			band1.CFrame = rc * CFrame.new(-2.4, 0, 0)
			band2.CFrame = rc * CFrame.new(2.4, 0, 0)
			return true
		end, L)
		S.warn(P, 5, 1.1, c)
		S.show("label", P + UP * 7, { tx = "ZZZ...", c = INK, size = 0.6 })
		local function slam(at, after)
			S.anim(0.1, function(a)
				st.h = 9 - 8 * a * a
			end, function()
				S.fx("thud", { pos = at, r = 2 })
				G.after(0.15, function()
					S.anim(0.3, function(a)
						st.h = 1 + 8 * S.ease.out(a)
					end)
				end, "giornale su")
				if after then
					after()
				end
			end)
		end
		local spots = { P + side * 3.4, P - side * 3.4 }
		for i = 1, 2 do
			local t0 = 0.45 + (i - 1) * 0.5
			G.after(t0, function()
				st.fly = spots[i] + UP * 1.2
				st.orbit = 0.6
				st.at = spots[i]
			end, "giornale posa")
			G.after(t0 + 0.3, function()
				if not (u.alive and fly.Parent) then
					return
				end
				slam(spots[i], function()
					S.show("label", spots[i] + UP * 3, { tx = "SCIAF!", c = cI, size = 0.8 })
					S.hit(u, spots[i], 3, 1.5 * k, { knock = 6, fx = item.fx, bag = w })
				end)
				st.fly = P + UP * 4.5
				st.orbit = 2
				S.say(fly, "ZIIP!", INK, 0.3)
			end, "giornale sciaf")
		end
		G.after(1.5, function()
			if not fly.Parent then
				return
			end
			st.fly = P + UP * 5.6
			st.orbit = 0.2
			st.at = P
			S.say(u.model, "FERMA LI'!", c, 0.5)
			S.warn(P, 3.4, 0.6, Color3.fromRGB(255, 70, 50))
		end, "giornale ferma")
		G.after(2.1, function()
			if not (u.alive and fly.Parent) then
				return
			end
			slam(P, function()
				S.show("label", P + UP * 7, { tx = "SPLAT!", c = c, size = 1.4 })
				S.show("props", P + UP * 3, { c = cP, n = 8, mode = "wedge" })
				S.hit(u, P, 3.4, 7 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = w })
			end)
			-- la mosca scappa illesa
			st.gone = true
			local p0 = fly.Position
			local away = p0 + UP * 7 - d * 4
			S.fly(fly, p0, away, 0.7, 2, function()
				S.say(fly, "BZZ... CIAO!", INK, 0.6)
				S.fade(fly, 0.5)
			end)
			S.fade(w1, 0.2)
			S.fade(w2, 0.2)
		end, "giornale splat")
		G.after(2.9, function()
			S.fade(roll, 0.3)
			S.fade(band1, 0.3)
			S.fade(band2, 0.3)
		end, "giornale via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.moscaBusy or 0) then
				return
			end
			w.moscaBusy = G.now() + 2.8
			swat(ps, item, w)
		end,
	}
end
