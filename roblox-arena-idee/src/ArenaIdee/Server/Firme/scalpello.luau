-- SCALPELLO (stella I, throw): i lanci di punta che si piantano restano. Al primo lancio e poi ogni quarto lo
-- scalpello si pianta per terra davanti al nemico come in un blocco di marmo, e un martello fantasma lo batte:
-- "TIC!" "TIC!" "TIC!". A ogni colpo dal pavimento parte una crepa (prima si accende dove correra'). Al
-- quarto colpo, "CAPOLAVORO!": il pavimento sotto al nemico salta in lastre di marmo che lo lanciano su.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MARBLE = Color3.fromRGB(240, 238, 232)
	local CRACK = Color3.fromRGB(60, 55, 60)

	local function carve(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local wood = item.colors[1] or Color3.fromRGB(150, 100, 60)
		local steel = item.colors[2] or Color3.fromRGB(190, 195, 205)
		local c = G.fxColor(item.fx, steel)
		local from = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 24))
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local A = P - d * 5
		-- lo scalpello che vola e si pianta di punta
		local blade = S.part({ size = Vector3.new(0.5, 1.6, 0.25), color = steel, mat = "Metal", life = 2.8 })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.6, 0.6), color = wood, mat = "Wood", life = 2.8 })
		local hammer = S.part({ size = Vector3.new(1.2, 1.2, 2), color = steel, transp = 0.5, neon = true, life = 2.8 })
		local st = { tip = from + UP * 3, tilt = 0, ham = 1 }
		S.loop(function(dt, t)
			if not blade.Parent then
				return false
			end
			local cf = S.face(st.tip, d) * CFrame.Angles(-0.35 + st.tilt, 0, 0)
			blade.CFrame = cf * CFrame.new(0, 0.8, 0)
			grip.CFrame = cf * CFrame.new(0, 2.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			hammer.CFrame = cf * CFrame.new(0, 3.6 + st.ham * 2, 0)
			return t < 2.7
		end, 2.8)
		S.anim(0.3, function(a)
			st.tip = (from + UP * 3):Lerp(A, a)
		end, function()
			S.fx("thud", { pos = A, r = 1.5 })
			S.say(A + UP * 4, "TAC!", steel, 0.5)
		end)
		local dirs = { -0.5, 0.5, 0 }
		for i = 1, 3 do
			local ca, sa = math.cos(dirs[i]), math.sin(dirs[i])
			local cd = Vector3.new(d.X * ca - d.Z * sa, 0, d.X * sa + d.Z * ca).Unit
			local B = A + cd * 10
			local at = 0.6 + (i - 1) * 0.4
			S.warn(A + cd * 6, 2.5, at, c)
			G.after(at - 0.15, function()
				S.anim(0.15, function(a)
					st.ham = 1 - a
				end, function()
					st.ham = 1
					if not (u.alive and blade.Parent) then
						return
					end
					st.tilt = (i % 2 == 0) and 0.05 or -0.05
					S.show("label", A + UP * 5, { tx = "TIC!", c = steel, size = 0.8 })
					local crack = S.part({ size = Vector3.new(0.35, 0.1, 0.2), color = CRACK, life = 1.6 })
					S.anim(0.15, function(a)
						if crack.Parent then
							local L = math.max(0.2, 10 * a)
							crack.Size = Vector3.new(0.35, 0.1, L)
							crack.CFrame = CFrame.lookAt(A + cd * (L / 2) + UP * 0.06, B + UP * 0.06)
						end
					end)
					S.line(u, A, B, 2, 2 * k, { knock = 6, fx = item.fx, bag = w })
				end)
			end, "scalpello tic")
		end
		-- il colpo finale: CAPOLAVORO!
		S.warn(P, 4.5, 1.9, MARBLE)
		G.after(1.9, function()
			if not (u.alive and blade.Parent) then
				return
			end
			S.show("label", P + UP * 7, { tx = "CAPOLAVORO!", c = MARBLE, size = 1.3 })
			S.shake(P, 0.8)
			S.fx("spikes", { c = MARBLE, pos = P, r = 4.5 })
			for j = 1, 4 do
				local a = j * (math.pi / 2) + 0.4
				local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2
				local slab = S.part({ size = Vector3.new(2.4, 0.6, 2.4), cf = CFrame.new(q), color = MARBLE, mat = "Marble", life = 1.2 })
				S.fly(slab, q, q + Vector3.new(math.cos(a), 0, math.sin(a)) * 4, 0.7, 5, function()
					S.fade(slab, 0.3)
				end, 2)
			end
			S.hit(u, P, 4.5, 7 * k, { knock = 12, up = 18, fx = item.fx, bag = w })
			S.fade(blade, 0.5)
			S.fade(grip, 0.5)
			S.fade(hammer, 0.3)
		end, "scalpello capolavoro")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.carveBusy or 0) then
				return
			end
			w.carveBusy = G.now() + 2.8
			carve(ps, item, w)
		end,
	}
end
