-- BOLLONA DI SAPONE (stella M, shield): ti chiudi nella bolla che fa rimbalzare i colpi, come sempre. In
-- piu' accanto a te compare il SECCHIO del sapone: l'anello gigante ci si tuffa ("SCIAC!") e si alza
-- tirandosi dietro un BOLLONE LUNGO come un bruco trasparente, che striscia fino al nemico (il cerchio e'
-- l'avviso). Poi il bruco si strozza in tante bolle e scoppia a catena verso di lui: "PLOP! PLOP! PLOP!"...
-- e l'ultima, la piu' grossa, gli scoppia addosso: "SPLASH!", resta tutto insaponato e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BUCKET = Color3.fromRGB(90, 140, 230)
	local RING = Color3.fromRGB(255, 200, 60)
	local N = 6

	local function bubbler(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(170, 220, 255)
		local cB = item.colors[2] or Color3.fromRGB(255, 190, 220)
		local c = G.fxColor(item.fx, cA)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = O + side * 4 + d * 2
		local L = 3.6
		local bucket = S.part({ shape = "Cylinder", size = Vector3.new(2, 2.4, 2.4), color = BUCKET, life = L, cf = CFrame.new(B + UP) * CFrame.Angles(0, 0, math.pi / 2) })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4, 4), color = RING, neon = true, life = L })
		local balls = {}
		for i = 1, N do
			local sz = 2.2 + i * 0.35
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(sz, sz, sz), color = (i % 2 == 0) and cB or cA, transp = 0.55, mat = "Glass", life = L })
			balls[i].CFrame = CFrame.new(B + UP * -6)
		end
		S.say(bucket, "SCIAC!", cA, 0.6)
		S.anim(0.4, function(a)
			if ring.Parent then
				ring.CFrame = CFrame.new(B + UP * (1 + a * 4)) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(a * 3, 0, 0)
			end
		end)
		-- il bruco di bolle striscia verso il nemico
		G.after(0.4, function()
			S.warn(P, 4.5, 1.3, c)
			S.anim(0.8, function(a)
				local head = (B + UP * 3):Lerp(P + UP * 2.5, S.ease.out(a))
				if ring.Parent then
					ring.CFrame = CFrame.lookAt(head, head + d) * CFrame.Angles(0, math.pi / 2, 0)
				end
				for i = 1, N do
					local f = (i - 1) / (N - 1)
					local p = (B + UP * 2):Lerp(head, f) + UP * math.sin(a * 9 + i) * 0.5
					if balls[i].Parent then
						balls[i].CFrame = CFrame.new(p)
					end
				end
			end)
			S.say(ring, "STRIIISC...", cB, 0.8)
		end, "bolla bruco")
		-- scoppi a catena
		for i = 1, N - 1 do
			G.after(1.2 + i * 0.11, function()
				local b = balls[i]
				if not (b and b.Parent) then
					return
				end
				if i % 2 == 1 then
					S.show("label", b.Position + UP * 2, { tx = "PLOP!", c = cA, size = 0.7 })
				end
				S.fx("pop", { c = cA, pos = b.Position, r = 1.5 })
				S.remove(b)
			end, "bolla plop")
		end
		G.after(1.75, function()
			if not u.alive then
				return
			end
			S.remove(balls[N])
			S.fade(ring, 0.3)
			S.fade(bucket, 0.5)
			S.show("label", P + UP * 6, { tx = "SPLASH!", c = cB, size = 1.3 })
			S.fx("pop", { c = cA, pos = P + UP * 2, r = 4.5 })
			S.show("props", P + UP * 2, { c = cA, n = 8, mode = "ball" })
			S.hit(u, P, 4.5, 11 * k, { knock = 14, up = 8, slow = 2.5, fx = item.fx, bag = bag })
		end, "bolla splash")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.25, function()
				bubbler(ps, item)
			end, "bolla di sapone")
		end,
	}
end
