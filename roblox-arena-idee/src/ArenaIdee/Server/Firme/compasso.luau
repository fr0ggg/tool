-- COMPASSO (stella H, mischia): i giri di punture restano. Al primo colpo e poi ogni tre un compasso
-- gigante pianta la punta accanto al nemico e la gamba con la matita gli gira attorno disegnando un
-- cerchio luminoso: quando il tratto si chiude (il cerchio e' l'avviso) "CERCHIO PERFETTO!", il disco
-- di pavimento ritagliato salta in aria come una moneta con lui sopra, e ricade giu': "TAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAD = Color3.fromRGB(60, 60, 70)
	local N = 14
	local H = 8

	local function draw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local silver = item.colors[1] or Color3.fromRGB(200, 205, 215)
		local black = item.colors[2] or Color3.fromRGB(30, 30, 35)
		local fxc = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
		local P = S.ground(G.pos(e))
		local R = 4.5
		local apex = P + UP * H
		local needle = S.part({ size = Vector3.new(0.35, 0.35, H), color = silver, mat = "Metal", life = 3, cf = CFrame.lookAt((apex + P) / 2, P) })
		local leg = S.part({ size = Vector3.new(0.4, 0.4, 1), color = black, life = 3 })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = silver, mat = "Metal", life = 3, cf = CFrame.new(apex) })
		local st = { ang = 0 }
		local function tipAt(a)
			return P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 0.15
		end
		S.loop(function()
			if not leg.Parent then
				return false
			end
			local tip = tipAt(st.ang)
			leg.Size = Vector3.new(0.4, 0.4, (apex - tip).Magnitude)
			leg.CFrame = CFrame.lookAt((apex + tip) / 2, tip)
			return true
		end, 3)
		S.warn(P, R, 1.1, fxc)
		S.say(apex + UP * 2, "UN CERCHIO PERFETTO...", silver, 0.9)
		local marks = {}
		local seg = 2 * math.pi * R / N
		S.anim(1, function(a)
			st.ang = a * math.pi * 2
			local want = math.floor(a * N)
			for i = #marks + 1, want do
				local mid = tipAt((i - 0.5) / N * math.pi * 2)
				local tan = Vector3.new(-math.sin((i - 0.5) / N * math.pi * 2), 0, math.cos((i - 0.5) / N * math.pi * 2))
				marks[i] = S.part({ size = Vector3.new(0.3, 0.12, seg + 0.1), color = fxc, neon = true, life = 2.4, cf = CFrame.lookAt(mid, mid + tan) })
			end
		end)
		local disc
		G.after(1.1, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.show("label", P + UP * 7, { tx = "CERCHIO PERFETTO!", c = fxc, size = 1.2 })
			disc = S.part({ shape = "Cylinder", size = Vector3.new(0.6, R * 2, R * 2), color = LEAD, mat = "Slate", life = 1.6 })
			S.anim(0.7, function(a)
				if disc.Parent then
					local y = 0.3 + 7 * math.sin(a * math.pi)
					disc.CFrame = CFrame.new(P + UP * y) * CFrame.Angles(a * math.pi * 2, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end, function()
				S.remove(disc)
			end)
			S.fx("crater", { pos = P, r = R })
			S.hit(u, P, R, 8 * k, { knock = 5, up = 45, stun = 0.6, fx = item.fx, bag = w })
			S.warn(P, R, 0.65, fxc)
			for i = 1, #marks do
				S.fade(marks[i], 0.5)
			end
			S.fade(needle, 0.4)
			S.fade(leg, 0.4)
			S.fade(knob, 0.4)
		end, "compasso cerchio")
		G.after(1.8, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.show("label", P + UP * 5, { tx = "TAC!", c = silver, size = 1 })
			S.fx("thud", { pos = P, r = R })
			S.hit(u, P, R, 4 * k, { knock = 25, fx = item.fx, bag = w })
		end, "compasso tac")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			draw(ps, item, w)
		end,
	}
end
