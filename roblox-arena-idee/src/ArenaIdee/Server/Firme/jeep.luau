-- JEEP (stella E, cavalcatura): la jeep carica come sempre, ma dietro c'e' in piedi il navigatore, un
-- omino col cappello che si tiene al rollbar e urla le note. "GOBBA!": la jeep salta in avanti e dove
-- atterra (cerchio marrone: l'avviso) schizza fango a cerchio che rallenta. "TIRA!": dal muso parte il
-- gancio del verricello sulla corda (linea e cerchio d'avviso): chi viene agganciato e' trascinato fino al
-- paraurti, e lo prende pure in faccia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(110, 75, 40)
	local KHAKI = Color3.fromRGB(190, 170, 110)
	local STEEL = Color3.fromRGB(150, 150, 155)

	local function length(model, h)
		local ok, _, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok and typeof(size) == "Vector3" then
			return math.clamp(math.max(size.X, size.Z), h, h * 4)
		end
		return h * 2.2
	end

	local function mudRing(me, spot, k, item, rec)
		S.hit(me, spot, 6, 5 * k, { knock = 20, slow = 2, fx = item.fx, bag = rec })
		S.fx("pop", { pos = spot, r = 6, c = MUD })
		S.show("label", spot + UP * 4, { tx = "SPLASH!", c = MUD })
		for i = 1, 6 do
			local ang = i / 6 * math.pi * 2
			local blob = S.part({ shape = "Ball", size = Vector3.new(1, 0.7, 1), color = MUD, mat = "Mud", life = 1.6 })
			S.fly(blob, spot + UP, S.ground(spot + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 6) + UP * 0.2, 0.45, 3)
		end
	end

	local function rally(me, t, rec, crew)
		if me.busy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(S.height(me.model), 2, 8)
		local L = length(me.model, h)
		me.busy = true
		me.dash = nil
		S.hold(me, 3.2)
		-- 1) la gobba: salto in avanti e schizzo di fango
		local A = me.pos
		local dir = G.flatDir(A, G.pos(t))
		local land = S.ground(A + dir * 7)
		S.say(crew.head, "GOBBA!", KHAKI, 0.7)
		S.warn(land, 6, 0.7, MUD)
		S.anim(0.7, function(a)
			if me.alive then
				me.pos = S.ground(A:Lerp(land, a))
				me.facing = dir
				me.hover = 5 * 4 * a * (1 - a)
			end
		end, function()
			if me.alive and S.alive(rec) then
				me.hover = 0
				S.shake(land, 0.6)
				mudRing(me, land, k, item, rec)
			end
		end)
		-- 2) il verricello: gancio sulla corda, poi trascina
		S.seq({
			{ 1.0, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				local spot = S.ground(G.pos(t))
				local nose = me.pos + G.flatDir(me.pos, spot) * (L * 0.5) + UP * (h * 0.4)
				S.say(crew.head, "TIRA!", KHAKI, 0.7)
				S.fx("line", { from = nose, to = spot + UP, c = STEEL, w = 0.4 })
				S.warn(spot, 3, 0.65, STEEL)
				local hook = S.part({ size = Vector3.new(0.6, 0.6, 0.9), color = STEEL, mat = "Metal", life = 2 })
				local rope = S.part({ size = Vector3.new(0.15, 0.15, 1), color = Color3.fromRGB(60, 50, 40), life = 2 })
				local function stretch(p)
					local start = me.pos + G.flatDir(me.pos, p) * (L * 0.5) + UP * (h * 0.4)
					hook.CFrame = CFrame.lookAt(p, p + (p - start))
					rope.Size = Vector3.new(0.15, 0.15, math.max(0.2, (p - start).Magnitude))
					rope.CFrame = CFrame.lookAt((p + start) / 2, p)
				end
				S.anim(0.65, function(a)
					if hook.Parent and me.alive then
						stretch(nose:Lerp(spot + UP, a))
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					local n, list = S.hit(me, spot, 3, 6 * k, { knock = 0, fx = item.fx, bag = rec })
					local caught = list[1] and list[1].u
					if caught then
						S.show("label", spot + UP * 4, { tx = "TI RIMORCHIO!", c = STEEL })
						G.knock(caught, G.flatDir(spot, me.pos) * 55 + UP * 14)
					end
					-- la corda si riavvolge
					S.anim(0.5, function(a)
						if hook.Parent and me.alive then
							local p = caught and caught.alive and G.pos(caught) or spot + UP
							stretch(p:Lerp(me.pos + UP * h * 0.4, a * (caught and 0.3 or 1)))
						end
					end, function()
						S.remove(hook)
						S.remove(rope)
						if caught and me.alive and S.alive(rec) then
							S.hitOne(me, caught, 4 * k, { knock = 25, bag = rec })
							S.show("label", G.pos(caught) + UP * 4, { tx = "BONK!", c = KHAKI })
						end
					end)
				end)
			end },
			{ 2.9, function()
				me.busy = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			-- il navigatore in piedi dietro (busto, testa, cappello) che segue la jeep
			local h = math.clamp(S.height(u.model), 2, 8)
			local L = length(u.model, h)
			local crew = {
				body = S.part({ size = Vector3.new(0.9, 1.3, 0.6), color = KHAKI }),
				head = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(240, 200, 160) }),
				hat = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.3, 1.3), color = Color3.fromRGB(120, 100, 60) }),
			}
			S.loop(function(dt, time)
				if not (S.alive(rec) and u.alive and u.model and u.model.Parent) then
					S.remove(crew.body)
					S.remove(crew.head)
					S.remove(crew.hat)
					return false
				end
				local cf = S.cf(u.model) * CFrame.new(0, h * 0.75, L * 0.32) * CFrame.Angles(0, 0, math.sin(time * 6) * 0.08)
				crew.body.CFrame = cf * CFrame.new(0, 0.65, 0)
				crew.head.CFrame = cf * CFrame.new(0, 1.7, 0)
				crew.hat.CFrame = cf * CFrame.new(0, 2.15, 0) * CFrame.Angles(0, 0, math.pi / 2)
				return true
			end, 30)
			S.say(crew.head, "SI PARTE!", KHAKI, 1)
			u.special = { every = 7, range = 35, pause = 1, next = G.now() + 0.3, fn = function(me, target)
				return rally(me, target, rec, crew)
			end }
		end,
	}
end
