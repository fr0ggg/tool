-- FARAONE (stella D, creature): le servitrici combattono come al solito; la prima porta uno scettro
-- d'oro. Ogni tanto lo alza ("SORGETE, SCARABEI!"): sotto di lei la terra diventa sabbia dorata e ne
-- escono quattro scarabei che corrono a zig-zag verso il nemico e gli fanno un cerchio attorno ("CRIC
-- CRIC", avviso). Poi gli saltano addosso tutti insieme, lo pizzicano e lo trascinano verso il faraone.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local SAND = Color3.fromRGB(235, 205, 130)
	local SHELL = Color3.fromRGB(30, 110, 120)

	local function scarabs(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) or rec.scarabBusy then
			return false
		end
		rec.scarabBusy = true
		G.after(4, function()
			rec.scarabBusy = nil
		end, "scarabei")
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 3.4)
		local home = me.pos
		me.facing = G.flatDir(home, G.pos(t))
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.3)
		if rec.rod then
			rec.rod:open(0.3, -60)
		end
		S.say(model, "SORGETE, SCARABEI!", c, 1.2)
		S.show("sparkle", me, { c = c, n = 10 })
		local disk = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = SAND, mat = "Sand", life = 4 })
		S.anim(0.5, function(a)
			if disk.Parent then
				disk.Size = Vector3.new(0.15, 12 * a + 0.5, 12 * a + 0.5)
				disk.CFrame = CFrame.new(S.ground(home) + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end)
		local bugs = {}
		local lock = S.ground(G.pos(t))
		S.seq({
			-- gli scarabei escono e corrono verso il nemico, a zig-zag
			{ 0.5, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				lock = t.alive and S.ground(G.pos(t)) or lock
				for i = 1, 4 do
					local b = S.prop("bug", "beetle", { SHELL, c }, 0.8)
					S.remove(b, 3.5)
					local a = i * math.pi / 2
					local from = S.ground(home + Vector3.new(math.cos(a), 0, math.sin(a)) * 3)
					local to = S.ground(lock + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.6)
					bugs[i] = { m = b, to = to }
					S.anim(1, function(x)
						if b.Parent then
							local d = G.flatDir(from, to)
							local zig = Vector3.new(-d.Z, 0, d.X) * math.sin(x * math.pi * 6) * 1.2 * (1 - x)
							local p = S.ground(from:Lerp(to, x) + zig)
							S.place(b, S.face(p, d))
						end
					end)
				end
			end },
			-- cerchio attorno al nemico: avviso
			{ 1.5, function()
				if S.alive(rec) and me.alive then
					S.warn(lock, 3.5, 0.7, c)
					S.say(lock + UP * 3, "CRIC CRIC", SHELL, 0.7)
				end
			end },
			-- tutti addosso: pizzico e trascinata verso il faraone
			{ 2.2, function()
				for i = 1, #bugs do
					local b = bugs[i]
					if b.m.Parent then
						S.fly(b.m, b.to, lock + UP * 1.5, 0.25, 2)
					end
				end
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", lock + UP * 4, { tx = "PIZZICO!", c = c })
				local n, list = S.hit(me, lock, 3.5, 9 * k, { fx = item.fx, knock = 0, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					S.status(o, "slow", 2, 0.5, me)
					local d = G.flatDir(G.pos(o), me.pos)
					G.knock(o, d * 40 + UP * 18)
				end
			end },
			-- spariscono nella sabbia
			{ 2.7, function()
				for i = 1, #bugs do
					if bugs[i].m.Parent then
						S.fx("poof", { pos = lock, r = 2, c = SAND })
						S.fade(bugs[i].m, 0.4)
					end
				end
				if disk.Parent then
					S.fade(disk, 0.6)
				end
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
				if rec.rod then
					rec.rod:close(0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if rec.hasScepter then
				return
			end
			rec.hasScepter = true
			if u.model then
				local h = S.height(u.model)
				local rod = S.lid(u.model, { size = Vector3.new(0.25, h * 0.7, 0.25), pos = Vector3.new(h * 0.32, h * 0.45, -0.3), color = GOLD, hinge = Vector3.new(0, -h * 0.35, 0) })
				rod.part.Material = Enum.Material.Metal
				rec.rod = rod
			end
			u.special = { every = 7, range = 32, pause = 1, fn = function(me, target, dist)
				return scarabs(me, target, rec)
			end }
		end,
	}
end
