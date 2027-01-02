-- OLIVA (stella J, shoot): le olive sullo stuzzicadenti restano. Al primo colpo e poi ogni quinto, attorno
-- al nemico si accende il cerchio del FRANTOIO: in mezzo cade un'oliva gigante "PLOF!" e spunta un paletto
-- con una grossa MACINA di pietra che gli gira attorno due volte schiacciando tutto ("CRIC! CROC!").
-- Alla fine l'oliva e' spremuta: "OLIO NUOVO!", resta una pozza d'olio dorata dove si scivola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OLIVE = Color3.fromRGB(110, 130, 40)
	local STONE = Color3.fromRGB(150, 145, 135)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local OIL = Color3.fromRGB(215, 190, 60)

	local function press(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cO = item.colors[1] or OLIVE
		local c = G.fxColor(item.fx, OIL)
		local P = S.ground(G.pos(e))
		local R = 2.3 * sz
		S.warn(P, R + 2.2, 0.9, c)
		S.show("ring", P + UP * 0.3, { c = c, r = R + 2.2, dur = 0.6 })
		-- l'oliva gigante cade nel mezzo
		local olive = S.part({ shape = "Ball", size = Vector3.new(2.4, 3, 2.4) * sz, color = cO, mat = "SmoothPlastic", life = 3.4 })
		local pole = S.part({ size = Vector3.new(0.5, 5, 0.5), color = WOOD, mat = "Wood", life = 3.4, cf = CFrame.new(P - UP * 3) })
		local axle = S.part({ size = Vector3.new(0.35, 0.35, R), color = WOOD, mat = "Wood", life = 3.4, cf = CFrame.new(P - UP * 3) })
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3.4, 3.4) * sz, color = STONE, mat = "Slate", life = 3.4, cf = CFrame.new(P - UP * 3) })
		S.fly(olive, P + UP * 22, P + UP * 1.5 * sz, 0.55, 0, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 5, { tx = "PLOF!", c = cO, size = 0.9 })
			S.fx("thud", { pos = P, r = 2.5 })
			S.hit(u, P, 2.6, 3 * k, { knock = 6, fx = item.fx, bag = w })
		end)
		local st = { ang = 0, rise = 0, lap = 0 }
		local seen = {}
		local last
		S.loop(function(dt, t)
			if not wheel.Parent then
				return false
			end
			local y = -3 + 3 * st.rise
			local dirA = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			local wp = P + dirA * R + UP * (1.7 * sz + y)
			pole.CFrame = CFrame.new(P + UP * (2.5 + y)) * CFrame.Angles(0, -st.ang, 0)
			axle.CFrame = CFrame.lookAt(P + dirA * R / 2 + UP * (1.7 * sz + y), P + dirA * R + UP * (1.7 * sz + y))
			-- la macina rotola sul suo bordo: asse del cilindro verso il paletto
			wheel.CFrame = CFrame.lookAt(wp, wp + dirA) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.ang * R / 1.7, 0, 0)
			if st.lap > 0 and u.alive then
				if last then
					local hit = S.sweep(u, last, wp, 2.2, 5 * k, { knock = 10, slow = 1, fx = item.fx, bag = w }, seen)
					if #hit > 0 then
						S.show("label", wp + UP * 3, { tx = st.lap == 1 and "CRIC!" or "CROC!", c = STONE, size = 0.9 })
					end
				end
				last = wp
			end
			return true
		end, 3.4)
		local function lap(n, t0)
			G.after(t0, function()
				if not wheel.Parent then
					return
				end
				st.lap = n
				seen = {}
				last = nil
				local a0 = st.ang
				if n == 1 then
					S.warn(P, R + 2.2, 1.3, c)
				end
				S.anim(0.6, function(a)
					st.ang = a0 + a * math.pi * 2
					if olive.Parent then
						local s = 1 - 0.25 * ((n - 1) + a)
						olive.Size = Vector3.new(2.4 / s, 3 * s, 2.4 / s) * sz
						olive.CFrame = CFrame.new(P + UP * (1.5 * s * sz))
					end
				end)
			end, "oliva giro")
		end
		S.seq({
			{ 0.4, function()
				S.anim(0.4, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(pole, "FRANTOIO!", OIL, 0.7)
			end },
			{ 2.18, function()
				st.lap = 0
			end },
			{ 2.3, function()
				st.lap = 0
				if not u.alive then
					return
				end
				-- spremuta: pozza d'olio
				S.remove(olive)
				S.show("label", P + UP * 5.5, { tx = "OLIO NUOVO!", c = OIL, size = 1.2 })
				S.show("sparkle", P + UP, { c = OIL, n = 6 })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 7 * sz, 7 * sz), color = OIL, transp = 0.25, mat = "Glass", life = 3, cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				local slid = {}
				S.loop(function(dt, t)
					if not pool.Parent or not u.alive then
						return false
					end
					local list = S.targets(u.team, P, 3.3 * sz)
					for i = 1, #list do
						local o = list[i].u
						if not slid[o] then
							slid[o] = true
							S.status(o, "slow", 1.5, 0.5, u)
							G.knock(o, Vector3.new(math.random() - 0.5, 0, math.random() - 0.5).Unit * 30 + UP * 8)
							S.say(G.pos(o) + UP * 4, "SCIVOLA!", OIL, 0.6)
						end
					end
					return t < 2.6
				end, 2.8)
				S.fade(wheel, 0.4)
				S.fade(axle, 0.4)
				S.fade(pole, 0.4)
			end },
		})
		lap(1, 0.9)
		lap(2, 1.55)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.frantoioT or -10) < 3.5 then
				return
			end
			w.frantoioT = G.now()
			press(ps, item, w)
		end,
	}
end
