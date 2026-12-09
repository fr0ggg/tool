-- AVVOLGITUBO (stella N, shoot): il tubo che acchiappa e tira resta. Al primo colpo e poi ogni tre accanto
-- a te arriva il CARRELLO AVVOLGITUBO: il tubo vola fino al nemico e gli si attorciglia attorno in tre
-- giri ("ATTORCIGLIATO!"). Poi la manovella parte da sola come impazzita, "ZZZZZIP!": il tubo torna
-- indietro di scatto, trascina il nemico verso di te e la lancia d'ottone in punta schiocca: "SCIOCC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOSE = Color3.fromRGB(60, 170, 70)
	local BRASS = Color3.fromRGB(220, 175, 70)
	local N = 7

	local function reel(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cH = item.colors[1] or HOSE
		local cY = item.colors[2] or Color3.fromRGB(240, 210, 60)
		local c = G.fxColor(item.fx, Color3.fromRGB(110, 195, 255))
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = S.ground(G.pos(u) + side * 3 + d * 1)
		local st = { out = 0, coil = 0, crank = 0, spin = 0, P = S.ground(G.pos(e)) }
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 3, 3), color = cY, life = 3, cf = CFrame.lookAt(R + UP * 1.8, R + UP * 1.8 + d) })
		local crank = S.part({ size = Vector3.new(0.3, 1.4, 0.3), color = Color3.fromRGB(200, 40, 40), life = 3 })
		local segs, rings = {}, {}
		for i = 1, N do
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cH, life = 3 })
		end
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1, 1), color = cH, transp = 1, life = 3 })
		end
		local tip = S.part({ size = Vector3.new(0.5, 0.5, 1.2), color = BRASS, mat = "Metal", life = 3 })
		S.loop(function()
			if not wheel.Parent then
				return false
			end
			local A = R + UP * 1.8
			local Bp = st.P + UP * 1.5
			crank.CFrame = CFrame.lookAt(A, A + d) * CFrame.new(0.6, 0, 0) * CFrame.Angles(st.crank, 0, 0) * CFrame.new(0, 0.7, 0)
			for i = 1, N do
				local f = (i / N) * st.out
				local p = A:Lerp(Bp, f) + UP * (math.sin(f * math.pi) * 3 * st.out)
				segs[i].CFrame = CFrame.new(p)
			end
			tip.CFrame = CFrame.lookAt(A:Lerp(Bp, st.out), A:Lerp(Bp, st.out) + d)
			for i = 1, 3 do
				local r = st.coil * 3.2
				rings[i].Transparency = (st.coil > 0.05) and 0 or 1
				rings[i].Size = Vector3.new(0.5, r, r)
				rings[i].CFrame = CFrame.new(st.P + UP * (0.6 + i * 0.9)) * CFrame.Angles(0, st.spin + i, math.pi / 2)
			end
			return true
		end, 3)
		-- il tubo vola fino al nemico (cerchio d'avviso) e si attorciglia
		S.warn(st.P, 2.8, 0.6, c)
		S.say(wheel, "VAI, TUBO!", cY, 0.6)
		S.anim(0.5, function(a)
			st.out = S.ease.out(a)
		end)
		G.after(0.6, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.anim(0.25, function(a)
				st.coil = 1 - 0.3 * a
			end)
			S.show("label", st.P + UP * 5, { tx = "ATTORCIGLIATO!", c = cH })
			S.hit(u, st.P, 2.8, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = w })
		end, "avvolgitubo giri")
		-- la manovella impazzisce (avviso: il cerchio sul nemico e la manovella che gira)
		G.after(0.9, function()
			if not (u.alive and w.item == item) then
				return
			end
			if e.alive then
				st.P = S.ground(G.pos(e))
			end
			S.warn(st.P, 3.2, 0.6, cY)
			S.say(wheel, "ZZZZZIP!", cY, 0.8)
			S.anim(1, function(a)
				st.crank = a * a * 50
				st.spin = a * 20
			end)
		end, "avvolgitubo manovella")
		G.after(1.5, function()
			if not (u.alive and w.item == item) then
				return
			end
			local P = st.P
			S.hit(u, P + d * 3, 4.6, 7 * k, { knock = 55, up = 10, stun = 0.4, fx = item.fx, bag = w })
			S.show("label", P + UP * 5, { tx = "SCIOCC!", c = BRASS, size = 1.3 })
			S.show("ring", P + UP, { c = cH, r = 3 })
			S.anim(0.3, function(a)
				st.out = 1 - a
				st.coil = 0.7 * (1 - a)
				st.P = P:Lerp(R + d * 2, a)
			end, function()
				S.show("label", R + UP * 4, { tx = "TONK!", c = cY })
				S.fade(wheel, 0.4)
				S.fade(crank, 0.4)
				S.fade(tip, 0.4)
				for i = 1, N do
					S.remove(segs[i])
				end
				for i = 1, 3 do
					S.remove(rings[i])
				end
			end)
		end, "avvolgitubo strappo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			reel(ps, item, w)
		end,
	}
end
