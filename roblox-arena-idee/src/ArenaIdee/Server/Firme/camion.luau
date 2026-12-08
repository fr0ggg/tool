-- CAMION (stella B): il camion arriva in retromarcia ("BIP BIP BIP") col muso verso i nemici, poi suona
-- il clacson a tromba: un cono d'urto (prima la sagoma a terra) spinge via chi ha davanti. Una frenata
-- di colpo e il cassone si ribalta in avanti sopra la cabina, rovesciando una montagna di sabbia (che
-- rallenta) e tre pneumatici giganti che rotolano sui nemici (ognuno con la sua corsia d'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HORN = Color3.fromRGB(255, 250, 200)
	local SAND = Color3.fromRGB(230, 200, 120)
	local TIRE = Color3.fromRGB(30, 30, 32)
	local SMOKE = Color3.fromRGB(70, 70, 70)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function sizeOf(model, h)
		local ok, _, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok and typeof(size) == "Vector3" then
			return math.clamp(math.max(size.X, size.Z), h, h * 4), math.clamp(math.min(size.X, size.Z), h * 0.5, h * 2)
		end
		return h * 2.2, h
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, HORN)
		local truck = S.model(item, { height = math.clamp(item.height * (item.size or 1) * 0.6, 4, 8) })
		rec.model = truck
		local h = math.clamp(S.height(truck), 3, 10)
		local L, W = sizeOf(truck, h)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		-- il camion guarda verso i nemici (davanti = dir)
		local P0 = S.ground(spot + dir * (L * 0.3))
		local face = S.face(P0, dir)
		local extra = {}
		rec.extra = extra

		-- 1) arriva in retromarcia
		local startP = P0 + dir * 14
		S.say(truck, "BIP BIP BIP", Color3.fromRGB(255, 160, 60), 1.1)
		S.anim(0.9, function(a)
			if truck.Parent then
				local p = startP:Lerp(P0, S.ease.out(a))
				S.place(truck, face + (S.ground(p) - face.Position))
			end
		end)

		-- cassone: un coperchio grosso dietro che si ribalta in avanti (cardine sul bordo alto davanti)
		local bed = S.lid(truck, {
			size = Vector3.new(W * 0.85, h * 0.35, L * 0.45),
			pos = Vector3.new(0, h * 0.62, L * 0.25),
			hinge = Vector3.new(0, h * 0.17, -L * 0.225),
			color = item.colors[2] or item.colors[1],
			mat = "Metal",
		})
		extra[#extra + 1] = bed.part

		S.seq({
			-- 2) clacson: sagoma del cono a terra (avviso), poi l'urto
			{ 1.0, function()
				if not okm(rec, truck) then
					return
				end
				local front = S.cf(truck).Position + dir * (L * 0.5)
				S.warn(S.ground(front + dir * 8), 7, 0.7, c)
				S.fx("line", { from = front + UP * 0.3, to = front + dir * 16 + UP * 0.3, c = c, w = 7 })
				S.say(truck, "...", c, 0.6)
			end },
			{ 1.7, function()
				if not okm(rec, truck) then
					return
				end
				local front = S.cf(truck).Position + dir * (L * 0.5) + UP * (h * 0.5)
				S.say(truck, "PAAAAAAARP!", c, 1.1)
				S.show("ring", front, { c = c, r = 9, n = 3 })
				S.fx("cone", { from = front, dir = dir, range = 16, c = c })
				S.show("shake", front, { r = 20, size = 1 })
				S.cone(u, front - UP * (h * 0.5), dir, 16, 70, 7 * k, { knock = 70, fx = item.fx, bag = rec })
			end },
			-- 3) frena di colpo (sobbalzo) e il cassone si ribalta verso il nemico
			{ 2.4, function()
				if not okm(rec, truck) then
					return
				end
				S.say(truck, "SKREEEE!", Color3.new(1, 1, 1), 0.7)
				local f0 = S.cf(truck)
				S.anim(0.35, function(a)
					if truck.Parent then
						S.place(truck, f0 * CFrame.Angles(math.rad(-7) * math.sin(a * math.pi), 0, 0))
					end
				end)
				S.fx("poof", { pos = P0 - dir * (L * 0.3), r = 3, c = SMOKE })
				S.fx("poof", { pos = P0 + dir * (L * 0.3), r = 3, c = SMOKE })
			end },
			{ 2.8, function()
				if not okm(rec, truck) then
					return
				end
				bed:open(0.6, -150)
				local tail = S.ground(S.cf(truck).Position + dir * (L * 0.75))
				S.say(bed.part, "SCARICO!", SAND, 0.9)
				-- montagna di sabbia
				local pile = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), cf = CFrame.new(tail), color = SAND, mat = "Sand", life = 6 })
				extra[#extra + 1] = pile
				S.anim(0.8, function(a)
					if pile.Parent then
						local r = 1 + 7 * S.ease.out(a)
						pile.Size = Vector3.new(r * 1.4, r * 0.6, r * 1.4)
						pile.CFrame = CFrame.new(tail + dir * (r * 0.3))
					end
				end)
				S.show("props", tail + UP * 2, { c = SAND, n = 10, mode = "ball", size = 0.5 })
				-- tre pneumatici che rotolano a ventaglio verso i nemici
				local list = G.targets(u.team, tail, 50)
				for i = 1, 3 do
					local t = list[((i - 1) % math.max(1, #list)) + 1]
					local goal = t and G.pos(t.u) or (tail + dir * 20)
					local d = G.flatDir(tail, goal)
					if d.Magnitude < 0.1 then
						d = dir
					end
					d = (d + side * ((i - 2) * 0.25)).Unit
					local rollTo = S.ground(tail + d * 26)
					S.warn(S.ground(tail + d * 13), 2.5, 0.7, SAND)
					S.fx("line", { from = tail + UP * 0.2, to = rollTo + UP * 0.2, c = SAND, w = 2 })
					local tire = S.prop("tire", "tire", { TIRE, Color3.fromRGB(150, 150, 150) }, 3)
					local th = math.clamp(S.height(tire), 2, 4)
					S.place(tire, CFrame.new(tail + UP * th * 0.5))
					S.seq({
						{ 0.7 + (i - 1) * 0.12, function()
							if not (S.alive(rec) and tire.Parent) then
								S.remove(tire)
								return
							end
							local seen = {}
							local last = tail + UP * 1.5
							S.anim(0.9, function(a)
								if not tire.Parent then
									return
								end
								local p = S.ground(tail:Lerp(rollTo, a)) + UP * (th * 0.5 + math.abs(math.sin(a * 9)) * 0.6)
								-- ruota in piedi che rotola lungo d
								S.place(tire, CFrame.lookAt(p, p + d) * CFrame.Angles(-a * 14, 0, 0) * CFrame.Angles(0, 0, math.pi / 2))
								local hits = S.sweep(u, last, p, th * 0.5 + 0.5, 8 * k, { knock = 45, up = 15, fx = item.fx, bag = rec }, seen)
								for j = 1, #hits do
									S.show("label", hits[j], { tx = "BOING!", c = SAND })
								end
								last = p
							end, function()
								if tire.Parent then
									S.fade(tire, 0.4)
								end
							end)
						end },
					})
				end
				-- la sabbia rallenta chi ci sta dentro
				local slowAt = 0
				S.loop(function(dt, t)
					if not (S.alive(rec) and pile.Parent) then
						return false
					end
					if t >= slowAt then
						slowAt = t + 0.3
						for _, o in ipairs(G.targets(u.team, tail, 6)) do
							S.status(o.u, "slow", 1, 0.5, u)
						end
					end
					return true
				end, 5)
			end },
			-- 4) riparte con fumo nero
			{ 4.8, function()
				if not okm(rec, truck) then
					return
				end
				bed:close(0.3)
				local f0 = S.cf(truck)
				S.say(truck, "BRUUUM!", Color3.new(1, 1, 1), 0.8)
				S.fx("poof", { pos = f0.Position + UP * h - dir * (L * 0.2), r = 3, c = SMOKE })
				S.anim(0.8, function(a)
					if truck.Parent then
						S.place(truck, f0 - dir * (28 * a * a))
					end
				end, function()
					if truck.Parent then
						S.fade(truck, 0.3)
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6.2
			rec.expires = G.now() + 6.2
			run(rec, spot or S.front(u, 8), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				S.remove(p)
			end
		end,
	}
end
