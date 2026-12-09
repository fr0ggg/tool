-- AQUILONE A DRAGO (stella M, summon): l'aquilone di carta dipinto a drago vola e soffia scintille come
-- sempre, legato alla tua mano da un filo bianco e con la sua lunga coda di fiocchi colorati. Ogni tanto
-- si ferma controvento, "CODA DI CARTA!": i fiocchi si staccano e scendono svolazzando a zig-zag come
-- foglie fino al nemico, "FLAP!", e lo rallentano (il cerchio e' l'avviso). Poi arriva una "RAFFICA!" che
-- li fa risalire tutti di colpo, portandolo in aria con loro. Intanto la coda ricresce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRING = Color3.fromRGB(245, 245, 240)
	local BOWS = { Color3.fromRGB(230, 40, 40), Color3.fromRGB(250, 200, 40), Color3.fromRGB(60, 170, 90), Color3.fromRGB(60, 130, 230), Color3.fromRGB(240, 120, 200) }
	local N = 5

	local function setup(me, rec)
		local u = S.owner(rec)
		local life = math.max(1, (rec.expires or G.now() + 20) - G.now())
		me.kiteBows = {}
		local pts = {}
		for i = 1, N do
			me.kiteBows[i] = S.part({ size = Vector3.new(0.9, 0.9, 0.12), color = BOWS[i], life = life })
			pts[i] = G.pos(me)
		end
		local line = S.part({ size = Vector3.new(0.06, 0.06, 1), color = STRING, transp = 0.2, life = life })
		S.loop(function(dt, t)
			if not (me.alive and S.alive(rec)) then
				for i = 1, N do
					S.remove(me.kiteBows[i])
				end
				S.remove(line)
				return false
			end
			local K = G.pos(me)
			local prev = K - UP * 0.8
			for i = 1, N do
				local goal = prev - UP * 1.3 + Vector3.new(math.sin(t * 3 + i), 0, math.cos(t * 2 + i)) * 0.4
				pts[i] = pts[i]:Lerp(goal, math.min(1, (dt or 0.03) * 7))
				me.kiteBows[i].CFrame = CFrame.new(pts[i]) * CFrame.Angles(0, t * 2 + i, math.pi / 4)
				prev = pts[i]
			end
			if u and u.alive then
				local a = G.pos(u) + UP * 1.5
				line.Size = Vector3.new(0.06, 0.06, (K - a).Magnitude)
				line.CFrame = CFrame.lookAt((a + K) / 2, K)
			end
			return true
		end, life)
	end

	local function tail(me, t, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.kiteBows) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or BOWS[2])
		local P = S.ground(G.pos(t))
		S.hold(me, 2.4)
		S.say(me.model or G.pos(me), "CODA DI CARTA!", item.colors[1] or BOWS[1], 0.8)
		S.warn(P, 3.6, 1.3, c)
		local fall = {}
		for i = 1, N do
			local src = me.kiteBows[i]
			src.Transparency = 1
			local b = S.part({ size = Vector3.new(0.9, 0.9, 0.12), color = BOWS[i], life = 2.4 })
			fall[i] = b
			local from = src.Position
			local a0 = i * 2 * math.pi / N
			local to = P + Vector3.new(math.cos(a0), 0, math.sin(a0)) * ((i == N) and 0 or 1.8) + UP * 0.5
			G.after((i - 1) * 0.1, function()
				S.anim(0.9, function(a)
					if b.Parent then
						local p = from:Lerp(to, a) + Vector3.new(math.sin(a * 14), 0, math.cos(a * 11)) * 1.3 * (1 - a)
						b.CFrame = CFrame.new(p) * CFrame.Angles(math.sin(a * 14) * 0.8, a * 6, 0)
					end
				end, function()
					if i == N and S.alive(rec) and u.alive then
						S.show("label", P + UP * 4, { tx = "FLAP!", c = BOWS[i], size = 1 })
						S.hit(me, P, 3.6, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
					end
				end)
			end, "aquilone fiocco")
		end
		G.after(1.4, function()
			S.warn(P, 4.2, 0.6, c)
			S.show("smoke", P + UP, { c = STRING, r = 4 })
		end, "aquilone vento")
		G.after(2.0, function()
			if S.alive(rec) and u.alive then
				S.show("label", P + UP * 6, { tx = "RAFFICA!", c = c, size = 1.3 })
				S.hit(me, P, 4.2, 5 * k, { knock = 4, up = 22, fx = item.fx, bag = rec })
			end
			for i = 1, N do
				local b = fall[i]
				if b.Parent then
					S.fly(b, b.Position, b.Position + UP * 12 + Vector3.new(math.cos(i), 0, math.sin(i)) * 3, 0.5, 0, function()
						S.remove(b)
					end, 2)
				end
			end
			-- la coda ricresce
			if me.alive and me.kiteBows then
				for i = 1, N do
					local src = me.kiteBows[i]
					if src.Parent then
						S.anim(0.4, function(a)
							src.Transparency = 1 - a
						end)
					end
				end
			end
		end, "aquilone raffica")
		return true
	end

	return {
		onUnit = function(u, rec)
			setup(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 2.2,
				next = G.now() + 0.5,
				fn = function(me, t)
					return tail(me, t, rec)
				end,
			}
		end,
	}
end
