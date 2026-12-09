-- SPILLATRICE (stella H, sparo): la raffica di punti metallici resta. Al primo colpo e poi ogni cinque,
-- sotto il nemico si apre la piastra di una spillatrice gigante e sopra la sua testa si alza il braccio
-- (cerchio d'avviso). "CIAC!": il braccio si chiude e lo pinza a terra con una graffetta enorme a ponte.
-- Il braccio si rialza tremando, "RIPINZA!"... e il secondo colpo lo stacca e lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ARML = 9

	local function staple(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		if (item.spillaFino or 0) > G.now() then
			return
		end
		item.spillaFino = G.now() + 2.5
		local k = S.mul(item)
		local black = item.colors[1] or Color3.fromRGB(30, 30, 35)
		local silver = item.colors[2] or Color3.fromRGB(200, 205, 215)
		local fxc = G.fxColor(item.fx, silver)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 3
		local hinge = P + d * (ARML - 2) + UP * 1.2
		local plate = S.part({ size = Vector3.new(2.6, 0.4, ARML), color = black, mat = "Metal", life = 3, cf = CFrame.lookAt(P + d * (ARML / 2 - 2) + UP * 0.2, P + d * ARML) })
		local arm = S.part({ size = Vector3.new(2.6, 1.2, ARML), color = black, mat = "Metal", life = 3 })
		local st = { ang = 0.05, shake = 0 }
		S.loop(function(dt, t)
			if not arm.Parent then
				return false
			end
			local a = st.ang + math.sin(t * 60) * 0.03 * st.shake
			local dv = -d * math.cos(a) + UP * math.sin(a)
			local c = hinge + dv * (ARML / 2) + UP * 0.6
			arm.CFrame = CFrame.lookAt(c, c + dv)
			return true
		end, 3)
		S.anim(0.35, function(a)
			st.ang = 0.05 + 0.75 * S.ease.back(a)
		end)
		S.warn(P, R, 0.9, fxc)
		S.say(P + UP * 9, "FERMO LI'...", silver, 0.7)
		local bits = {}
		G.after(0.9, function()
			if not (u.alive and w.item == item and arm.Parent) then
				return
			end
			S.anim(0.08, function(a)
				st.ang = 0.8 - 0.62 * a
			end)
			S.show("label", P + UP * 6, { tx = "CIAC!", c = silver, size = 1.2 })
			S.shake(P, 0.7)
			local _, list = S.hit(u, P, R, 7 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = w })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "glue", 1.2)
			end
			-- la graffetta a ponte sopra il nemico
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				bits[i] = S.part({ size = Vector3.new(0.35, 4.5, 0.35), color = silver, mat = "Metal", life = 1.6, cf = CFrame.new(P + side * (1.6 * s) + UP * 2) })
			end
			bits[3] = S.part({ size = Vector3.new(3.55, 0.35, 0.35), color = silver, mat = "Metal", life = 1.6, cf = CFrame.lookAt(P + UP * 4.3, P + UP * 4.3 + d) })
			S.show("bubble", P + UP * 8, { tx = "PINZATO!", c = fxc })
			G.after(0.25, function()
				S.anim(0.4, function(a)
					st.ang = 0.18 + 0.7 * a
					st.shake = a
				end)
				S.warn(P, R, 0.75, fxc)
				S.say(arm, "RIPINZA!", silver, 0.6)
			end, "spillatrice")
		end, "spillatrice ciac")
		G.after(1.9, function()
			if not (u.alive and w.item == item and arm.Parent) then
				return
			end
			st.shake = 0
			S.anim(0.08, function(a)
				st.ang = 0.88 - 0.7 * a
			end)
			for i = 1, #bits do
				local b = bits[i]
				if b and b.Parent then
					S.fly(b, b.Position, b.Position + UP * 6 + side * ((i - 2) * 4), 0.4, 2, nil, 2)
					S.remove(b, 0.45)
				end
			end
			S.show("label", P + UP * 6, { tx = "CIAC-CIAC!", c = fxc, size = 1.3 })
			S.fx("blast", { c = fxc, pos = P + UP, r = R })
			S.hit(u, P, R, 6 * k, { knock = 40, up = 15, slow = 1, fx = item.fx, bag = w })
			G.after(0.3, function()
				S.fade(arm, 0.4)
				S.fade(plate, 0.4)
			end, "spillatrice")
		end, "spillatrice ripinza")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			staple(ps, item, w)
		end,
	}
end
