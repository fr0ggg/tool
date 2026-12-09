-- PIROGRAFO (stella N, beam): il raggio rovente resta. Al primo colpo e poi uno si' e uno no sotto il
-- nemico scivola una grande TAVOLA di legno e la punta rovente ci disegna sopra, a puntini fumanti, una
-- FACCINA che sorride con lui in mezzo al naso: "UN SORRISO...". Il disegno diventa arancione (il cerchio
-- e' l'avviso), "...CHE SCOTTA!", e la tavola SFRIGOLA come una piastra. Alla fine la faccina fa
-- l'occhiolino e uno sbuffo caldo lo spinge via: "CIAO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(220, 180, 125)
	local BURNT = Color3.fromRGB(60, 35, 20)
	local HOT = Color3.fromRGB(255, 120, 30)

	-- i punti della faccina (in coordinate della tavola: x di lato, z avanti = in alto per chi guarda)
	local function facePoints(R)
		local pts = {}
		for i = 0, 11 do
			local a = i / 12 * math.pi * 2
			pts[#pts + 1] = { math.cos(a) * R, math.sin(a) * R }
		end
		pts[#pts + 1] = { -1.4, 1.5 }
		pts[#pts + 1] = { 1.4, 1.5 }
		for i = 0, 5 do
			local a = math.pi * (0.2 + 0.6 * i / 5)
			pts[#pts + 1] = { math.cos(a) * 2.4, 0.6 - math.sin(a) * 2.4 }
		end
		return pts
	end

	local function burn(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.piroT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local c = G.fxColor(item.fx, HOT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local pts = facePoints(4)
		local plank = S.part({ size = Vector3.new(10, 0.3, 10), color = cW, mat = "Wood", life = L })
		local body = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.7, 0.7), color = item.colors[2] or Color3.fromRGB(190, 50, 40), life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = L })
		local st = { off = -12, pen = G.pos(u) + UP * 3 }
		local function at(x, z)
			return P + side * x + d * z + UP * 0.32
		end
		S.loop(function()
			if not plank.Parent then
				return false
			end
			plank.CFrame = S.face(P + UP * 0.15 - d * st.off, d)
			local p = st.pen
			local back = p - d * 1.6 + UP * 3
			body.CFrame = CFrame.lookAt((p + back) / 2, back) * CFrame.Angles(0, math.pi / 2, 0)
			tip.CFrame = CFrame.new(p)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.off = -12 * (1 - S.ease.out(a))
		end)
		S.say(u.model, "UN SORRISO...", c, 0.7)
		local dots = {}
		G.after(0.3, function()
			if not (u.alive and plank.Parent) then
				return
			end
			local n = 0
			S.anim(0.9, function(a)
				local want = math.floor(a * #pts)
				local i = math.max(1, math.min(#pts, want + 1))
				st.pen = st.pen:Lerp(at(pts[i][1], pts[i][2]), 0.5)
				while n < want do
					n = n + 1
					dots[n] = S.part({ size = Vector3.new(0.7, 0.1, 0.7), cf = CFrame.new(at(pts[n][1], pts[n][2])), color = BURNT, life = L - 0.3 })
					if n % 3 == 0 then
						S.show("smoke", dots[n].Position, { c = Color3.fromRGB(120, 120, 120), n = 2 })
					end
				end
			end)
		end, "pirografo disegno")
		-- il disegno si scalda
		G.after(0.85, function()
			if u.alive and plank.Parent then
				S.warn(P, 4.5, 0.75, c)
			end
		end, "pirografo avviso")
		G.after(1.25, function()
			for i = 1, #dots do
				if dots[i].Parent then
					dots[i].Color = c
					dots[i].Material = Enum.Material.Neon
				end
			end
		end, "pirografo arancione")
		G.after(1.6, function()
			if not (u.alive and plank.Parent) then
				return
			end
			S.say(P + UP * 6, "...CHE SCOTTA!", c, 0.6)
			S.show("label", P + UP * 5, { tx = "SFRIGOLA!", c = c, size = 1.2 })
			S.show("smoke", P + UP, { c = c, n = 8, r = 4 })
			S.hit(u, P, 4.5, 8 * k, { knock = 4, burn = 2, fx = item.fx, bag = bag })
			S.anim(0.3, function(a)
				st.pen = st.pen + UP * 0.3
			end)
			S.warn(P, 4.5, 0.6, c)
		end, "pirografo sfrigola")
		-- occhiolino e sbuffo
		G.after(2.2, function()
			if not (u.alive and plank.Parent) then
				return
			end
			if dots[13] and dots[13].Parent then
				dots[13].Size = Vector3.new(1.4, 0.1, 0.25)
			end
			S.say(P + UP * 6, "CIAO!", c, 0.5)
			S.fx("cone", { c = c, dir = UP, from = P, range = 6 })
			S.hit(u, P, 4.5, 4 * k, { knock = 22, up = 10, fx = item.fx, bag = bag })
			S.fade(plank, 0.7)
			S.fade(body, 0.4)
			S.fade(tip, 0.4)
			for i = 1, #dots do
				if dots[i].Parent then
					S.fade(dots[i], 0.6)
				end
			end
		end, "pirografo ciao")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() < (w.piroT or 0) then
				return
			end
			burn(ps, item, w)
		end,
	}
end
