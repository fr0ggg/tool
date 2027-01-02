-- CAROVANA DELLE SPEZIE (stella T, mount): il cammello carico di spezie che corre e lascia la scia che
-- pizzica resta. In piu' si tira dietro una piccola CAROVANA: quattro sacchetti colorati legati in fila a una
-- corda (paprica, curcuma, zafferano, cardamomo). Ogni tanto inchioda, "IN FILA!", e fa una curva secca: la
-- fila di sacchetti gira come una frusta e l'ultimo atterra dritto sul nemico (il cerchio e' l'avviso),
-- "OPLA'!". Poi i sacchetti si tamponano uno dietro l'altro, "TAMPONAMENTO!", e sbuffano nuvolette colorate.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(150, 110, 60)
	local SPICE = {
		Color3.fromRGB(200, 55, 40),
		Color3.fromRGB(240, 190, 40),
		Color3.fromRGB(245, 130, 30),
		Color3.fromRGB(120, 165, 60),
	}
	local N = 4

	local function caravan(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SPICE[1])
		S.hold(me, 2.8)
		local O = S.ground(me.pos)
		local T = S.ground(G.pos(t))
		local d = G.flatDir(O, T)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = math.clamp(Vector3.new(T.X - O.X, 0, T.Z - O.Z).Magnitude, 8, 22)
		local P = S.ground(O + d * R)
		local A = O + UP * 2.6
		local L = 2.9
		local sacks, knots, ropes = {}, {}, {}
		for i = 1, N do
			sacks[i] = S.part({ shape = "Ball", size = Vector3.new(2.2, 2, 2.2), color = SPICE[i], mat = "Fabric", life = L })
			knots[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.6, 0.9), color = ROPE, mat = "Fabric", life = L })
			ropes[i] = S.part({ size = Vector3.new(0.18, 0.18, 1), color = ROPE, mat = "Fabric", life = L })
		end
		-- th = angolo della fila (pi = dietro al cammello, 0 = verso il nemico), ext = quanto e' tesa, bump = tamponamento
		local st = { th = math.pi, ext = 0.35, bump = 0 }
		local spots = {}
		S.loop(function(dt, tt)
			if not sacks[1].Parent then
				return false
			end
			local prev = A
			for i = 1, N do
				local th = math.min(math.pi, st.th * (1 + (i - 1) * 0.12))
				local r = R * (i / N) * st.ext
				r = r + (R - (N - i) * 1.9 - r) * st.bump
				local dir = d * math.cos(th) + side * math.sin(th)
				local p = O + dir * r + UP * (1.1 + 3 * math.sin(th) + math.abs(math.sin(tt * 9 + i)) * 0.25)
				spots[i] = p
				sacks[i].CFrame = CFrame.new(p) * CFrame.Angles(0, tt * 2 + i, 0)
				knots[i].CFrame = CFrame.new(p + UP * 1.1)
				local top = p + UP * 1.2
				local v = top - prev
				ropes[i].Size = Vector3.new(0.18, 0.18, math.max(0.3, v.Magnitude))
				if v.Magnitude > 0.05 then
					ropes[i].CFrame = CFrame.lookAt((prev + top) / 2, top)
				end
				prev = top
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "IN FILA!", SPICE[2], 0.8)
		S.anim(0.5, function(a)
			st.ext = 0.35 + 0.65 * S.ease.out(a)
		end)
		S.warn(P, 4, 1.15, c)
		S.seq({
			{ 0.55, function()
				S.anim(0.6, function(a)
					st.th = math.pi * (1 - a * a)
				end)
			end },
			{ 1.15, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "OPLA'!", c = SPICE[3], size = 1.1 })
				S.shake(P, 1)
				S.hit(me, P, 4, 9 * k, { knock = 12, up = 12, fx = item.fx, bag = rec })
				S.warn(P, 5, 0.85, c)
			end },
			{ 1.35, function()
				if model.Parent then
					S.say(model, "TAMPONAMENTO!", SPICE[1], 0.9)
				end
				S.anim(0.6, function(a)
					st.bump = S.ease.bounce(a)
				end)
			end },
			{ 1.5, function()
				for i = 1, N do
					G.after((i - 1) * 0.15, function()
						if spots[i] then
							S.show("smoke", spots[i], { c = SPICE[i], n = 5 })
						end
					end, "carovana sbuffo")
				end
			end },
			{ 2.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("confetti", P + UP * 2, { c = SPICE[2], c2 = SPICE[4], n = 18 })
				local _, list = S.hit(me, P, 5, 6 * k, { knock = 18, up = 6, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5)
				end
			end },
			{ 2.5, function()
				for i = 1, N do
					S.fade(sacks[i], 0.3)
					S.fade(knots[i], 0.3)
					S.fade(ropes[i], 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 24,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return caravan(me, t, rec)
				end,
			}
		end,
	}
end
