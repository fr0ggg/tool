-- ANGURIA (stella B): l'anguria cade davanti a te e si spacca in due. Una meta' si gira verso il
-- nemico e spara i semi a raffica come una mitragliatrice (prima la riga d'avviso); l'altra meta'
-- si rovescia e diventa una slitta di buccia: ci sali e scivoli travolgendo i nemici.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RIND = Color3.fromRGB(40, 130, 50)
	local FLESH = Color3.fromRGB(240, 60, 70)
	local SEED = Color3.fromRGB(25, 20, 20)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local D = 3 * sz
		local flesh = item.colors[3] or FLESH
		local rind = item.colors[1] or RIND
		local home = G.pos(u)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local P = S.ground(home + dir * 4)
		local melon = S.model(item, { height = D })
		rec.model = melon
		rec.bits = {}
		S.fly(melon, P + UP * 10, P, 0.45, 0, function()
			S.fx("thud", { pos = P, r = 3 })
			S.shake(P, 0.8)
		end)
		S.say(u.model, "SPACCO TUTTO!", flesh, 1)

		-- due meta': polpa rossa davanti, buccia verde dietro
		local function half()
			local f = S.part({ shape = "Cylinder", size = Vector3.new(0.4, D * 0.9, D * 0.9), color = flesh, life = 7 })
			local r = S.part({ shape = "Cylinder", size = Vector3.new(D * 0.45, D, D), color = rind, life = 7 })
			rec.bits[#rec.bits + 1] = f
			rec.bits[#rec.bits + 1] = r
			return { f = f, r = r }
		end
		local A, B
		local function put(h, cf)
			-- cf guarda verso la polpa (asse X del cilindro = davanti)
			h.r.CFrame = cf * CFrame.new(0, 0, D * 0.22) * CFrame.Angles(0, math.pi / 2, 0)
			h.f.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
		end
		S.seq({
			{ 0.6, function()
				if not S.alive(rec) then
					return
				end
				if melon.Parent then
					melon:Destroy()
				end
				S.fx("pop", { pos = P + UP * D * 0.5, r = 3, c = flesh })
				S.show("label", P + UP * 4, { tx = "CRACK!", c = flesh })
				A, B = half(), half()
				local c0 = P + UP * D * 0.5
				S.anim(0.3, function(a)
					put(A, S.face(c0 - side * 2.2 * a, dir))
					put(B, S.face(c0 + side * 2.2 * a, -dir))
				end)
			end },
			-- 1) mitragliatrice di semi
			{ 0.95, function()
				if not (S.alive(rec) and A and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local tp = e and G.pos(e) or (P + dir * 18)
				local muzzle = A.f.Position
				S.fx("line", { from = muzzle, to = tp, c = SEED, w = 0.4 })
				S.warn(S.ground(tp), 3, 0.6, flesh)
				S.say(A.f, "RATATA' DI SEMI!", flesh, 1)
				for i = 1, 12 do
					G.after(0.6 + (i - 1) * 0.1, function()
						if not (S.alive(rec) and A.f.Parent) then
							return
						end
						local aim = (e and e.alive) and G.pos(e) or tp
						local from = A.f.Position
						local d = G.flatDir(from, aim)
						put(A, S.face(from, d))
						local to = aim + Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 1.5
						local seed = S.part({ size = Vector3.new(0.3, 0.3, 0.6), color = SEED, life = 1 })
						local seen = {}
						local last = from
						local time = math.max(0.12, (to - from).Magnitude / 75)
						S.anim(time, function(a)
							if not seed.Parent then
								return
							end
							local p = from:Lerp(to, a)
							seed.CFrame = CFrame.lookAt(p, to)
							if #S.sweep(u, last, p, 1, 2 * k, { fx = item.fx, knock = 4, bag = rec }, seen) > 0 then
								S.fx("hit", { pos = p, c = flesh })
								seed:Destroy()
							end
							last = p
						end, function()
							S.remove(seed)
						end)
					end, "anguria semi")
				end
			end },
			-- 2) la slitta di buccia
			{ 2.9, function()
				if not (S.alive(rec) and B and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local start = S.ground(G.pos(u))
				local road = e and G.flatDir(start, G.pos(e)) or dir
				local finish = S.ground(start + road * 26)
				S.say(u.model, "IN SLITTA!", rind, 0.9)
				S.fx("line", { from = start + UP * 0.3, to = finish + UP * 0.3, c = flesh, w = 2.5 })
				for i = 1, 3 do
					S.warn(S.ground(start + road * (26 * i / 3.5)), 3, 0.6, flesh)
				end
				-- la meta' si rovescia sotto di te (buccia in giu')
				local b0 = B.r.Position
				S.anim(0.4, function(a)
					local p = b0:Lerp(start + UP * 0.6, a)
					B.r.CFrame = CFrame.lookAt(p, p + road) * CFrame.Angles(0, 0, math.pi / 2)
					B.f.CFrame = B.r.CFrame * CFrame.new(D * 0.24, 0, 0)
				end)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and B.r.Parent) then
							return
						end
						local seen = {}
						local last = start
						local nextPush = 0
						S.anim(1.0, function(a)
							if not B.r.Parent then
								return
							end
							local p = start:Lerp(finish, a)
							B.r.CFrame = CFrame.lookAt(p + UP * 0.6, p + UP * 0.6 + road) * CFrame.Angles(0, 0, math.pi / 2 + math.sin(a * 25) * 0.08)
							B.f.CFrame = B.r.CFrame * CFrame.new(D * 0.24, 0, 0)
							local hit = S.sweep(u, last + UP, p + UP, 3, 10 * k, { fx = item.fx, knock = 55, up = 15, slow = 3, bag = rec }, seen)
							for j = 1, #hit do
								S.show("glyphs", hit[j], { tx = "~", c = flesh, mode = "rain", dur = 2 })
								if hit[j].model then
									S.say(hit[j].model, "CHE SUCCO!", flesh, 0.9)
								end
							end
							last = p
							if u.alive and a >= nextPush then
								nextPush = a + 0.1
								local want = start:Lerp(finish, math.min(1, a + 0.12)) + UP * 3
								local v = (want - G.pos(u)) / 0.12
								if v.Magnitude > 80 then
									v = v.Unit * 80
								end
								G.motion(u, "dash", v, 0.14)
							end
						end, function()
							if not S.alive(rec) then
								return
							end
							S.show("props", finish, { c = flesh, c2 = rind, mode = "ball", n = 8 })
							S.show("label", finish + UP * 5, { tx = "SUCCO OVUNQUE!", c = flesh })
							S.fx("poof", { pos = finish, r = 4, c = flesh })
							for _, p in ipairs(rec.bits) do
								if p.Parent then
									S.fade(p, 0.6)
								end
							end
						end)
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.remove(rec.model)
			end
		end,
	}
end
