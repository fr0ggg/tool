-- BOMBOLETTA D'ARIA COMPRESSA (stella N, shoot): gli spruzzi gelati a coppie restano. Al primo colpo e poi
-- ogni sei una BOMBOLETTA GIGANTE con la sua cannuccina rossa atterra accanto al nemico e lo spolvera come
-- una tastiera: "PFF! PFF!", due sbuffi d'aria (cerchio) che lo spostano. A furia di soffiare pero' si
-- ghiaccia tutta, "BRRR!", si capovolge, "AL CONTRARIO!", e sotto il nemico fiorisce un fiocco di brina.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AIR = Color3.fromRGB(220, 240, 255)
	local FROST = Color3.fromRGB(170, 225, 255)
	local STRAW = Color3.fromRGB(230, 40, 40)

	local function duster(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(50, 90, 200)
		local cW = item.colors[2] or Color3.fromRGB(245, 245, 250)
		local c = G.fxColor(item.fx, FROST)
		local L = 3.2
		local can = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.8, 1.8), color = cB, mat = "Metal", life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.85, 1.85), color = cW, life = L })
		local cap = S.part({ size = Vector3.new(1, 0.6, 1), color = Color3.fromRGB(30, 30, 35), life = L })
		local straw = S.part({ size = Vector3.new(0.15, 0.15, 2.2), color = STRAW, life = L })
		local st = { P = G.pos(e), flip = 0, shiver = 0, frost = 0, d = Vector3.new(0, 0, -1) }
		S.loop(function(dt, t)
			if not can.Parent then
				return false
			end
			if e.alive then
				st.P = G.pos(e)
			end
			local d = G.flatDir(G.pos(u), st.P)
			if d.Magnitude > 0.1 then
				st.d = d
			end
			local side = Vector3.new(-st.d.Z, 0, st.d.X)
			local base = S.face(S.ground(st.P) - side * 3.6 + UP * 3.2, side)
			base = base * CFrame.Angles(st.flip * math.pi, 0, math.sin(t * 50) * 0.05 * st.shiver)
			can.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			band.CFrame = base * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			cap.CFrame = base * CFrame.new(0, 2.3, 0)
			straw.CFrame = base * CFrame.new(0, 2.3, -1.2)
			can.Color = cB:Lerp(FROST, st.frost)
			return true
		end, L)
		S.say(can, "SPOLVERATINA?", cW, 0.6)
		-- due sbuffi: cerchio, poi PFF che sposta
		for n = 1, 2 do
			local T
			G.after(0.1 + (n - 1) * 0.55, function()
				if not (u.alive and w.item == item) then
					return
				end
				T = S.ground(st.P)
				S.warn(T, 2.6, 0.55, AIR)
			end, "aria mira")
			G.after(0.65 + (n - 1) * 0.55, function()
				if not (u.alive and w.item == item and T) then
					return
				end
				local side = Vector3.new(-st.d.Z, 0, st.d.X)
				st.frost = n * 0.35
				S.fx("cone", { c = AIR, dir = side, from = straw.Position, range = 5 })
				S.show("label", T + UP * 5, { tx = "PFF!", c = AIR, size = 0.9 })
				S.show("smoke", T + UP * 2, { c = Color3.fromRGB(170, 165, 160), n = 4, r = 1.5 })
				S.hit(u, T - side * 2, 4, 2 * k, { knock = 28, fx = item.fx, bag = w })
			end, "aria pff")
		end
		-- si ghiaccia e si capovolge: fiocco di brina
		local Q
		G.after(1.45, function()
			if not (u.alive and w.item == item) then
				return
			end
			st.shiver = 1
			st.frost = 1
			S.say(can, "BRRR!", FROST, 0.5)
			Q = S.ground(st.P)
			S.warn(Q, 3.4, 0.65, c)
		end, "aria brr")
		G.after(1.75, function()
			if can.Parent then
				S.anim(0.3, function(a)
					st.flip = S.ease.back(a)
				end)
				S.say(can, "AL CONTRARIO!", cW, 0.5)
			end
		end, "aria flip")
		G.after(2.1, function()
			if not (u.alive and w.item == item and Q) then
				return
			end
			st.shiver = 0
			S.fx("nova", { c = c, pos = Q + UP, r = 3.4 })
			for i = 1, 6 do
				S.part({ size = Vector3.new(0.4, 0.1, 3), color = FROST, mat = "Ice", transp = 0.2, life = 1.6, cf = CFrame.new(Q + UP * 0.1) * CFrame.Angles(0, i * math.pi / 6, 0) })
			end
			S.show("label", Q + UP * 5, { tx = "BRINA!", c = c, size = 1.2 })
			S.hit(u, Q, 3.4, 6 * k, { knock = 6, freeze = 0.9, fx = item.fx, bag = w })
			G.after(0.6, function()
				for _, p in ipairs({ can, band, cap, straw }) do
					S.fade(p, 0.3)
				end
			end, "aria via")
		end, "aria brina")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			duster(ps, item, w)
		end,
	}
end
