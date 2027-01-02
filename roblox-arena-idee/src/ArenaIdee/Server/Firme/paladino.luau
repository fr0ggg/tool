-- PALADINO (stella H, summon): il cavaliere della luce para e picchia come sempre, ma ogni tanto pianta la
-- spada in terra ("RESTA LI'!"): sotto il nemico si disegna una rosa dei venti dorata che gira (l'avviso)
-- e ai suoi quattro punti si alzano quattro pilastri di luce. I pilastri si guardano e sparano i raggi uno
-- verso l'altro, a croce sul centro: "LUCE!". Chi e' in mezzo viene abbagliato e spinto in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 220, 110)
	local WHITE = Color3.fromRGB(255, 252, 235)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function rose(me, t, rec)
		if me.oath or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		me.oath = true
		S.hold(me, 2.4)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 7 * math.clamp(item.size or 1, 0.8, 1.4)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.2)
		S.say(me.model, "RESTA LI'!", c, 0.9)
		G.after(0.3, function()
			if me.model and me.model.Parent then
				S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-40), 0, 0), 0.12)
				S.fx("thud", { pos = me.pos + d * 2, r = 2 })
			end
		end, "paladino")
		-- la rosa dei venti a terra: un anello e quattro punte che girano
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 2, R * 2), color = c, neon = true, transp = 0.55, life = 2.3, cf = CFrame.new(P + UP * 0.06) * FLAT })
		local tips = {}
		for i = 1, 4 do
			tips[i] = S.part({ shape = "Wedge", size = Vector3.new(0.1, 1.4, R * 0.9), color = WHITE, neon = true, life = 2.3 })
		end
		S.warn(P, R, 1.4, c)
		local spin = 0
		S.loop(function(dt)
			if not tips[1].Parent then
				return false
			end
			spin = spin + dt * 2.2
			for i = 1, 4 do
				local a = spin + i * math.pi / 2
				local v = Vector3.new(math.cos(a), 0, math.sin(a))
				tips[i].CFrame = CFrame.lookAt(P + UP * 0.12 + v * R * 0.45, P + UP * 0.12 + v * R) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, 2.3)
		-- quattro pilastri ai punti cardinali (rispetto al paladino)
		local dirs = { d, -d, side, -side }
		local pillars = {}
		for i = 1, 4 do
			local base = P + dirs[i] * R
			pillars[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.6, 1.6), color = c, neon = true, transp = 0.2, life = 2.3, cf = CFrame.new(base) * CFrame.Angles(0, 0, math.pi / 2) })
			local p = pillars[i]
			S.anim(0.6, function(a)
				if p.Parent then
					local h = 0.2 + 7 * S.ease.back(a)
					p.Size = Vector3.new(h, 1.6, 1.6)
					p.CFrame = CFrame.new(base + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end)
		end
		-- i raggi a croce
		G.after(1.4, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			local seen = {}
			for i = 1, 3, 2 do
				local a = P + dirs[i] * R + UP * 3
				local b = P + dirs[i + 1] * R + UP * 3
				S.fx("line", { big = true, c = WHITE, from = a, to = b, w = 1.2 })
				S.sweep(me, a - UP * 2.5, b - UP * 2.5, 1.8, 8 * k, { knock = 5, fx = item.fx, bag = rec }, seen)
			end
			S.flash(P + UP * 3, WHITE, R)
			S.show("label", P + UP * 6, { tx = "LUCE!", c = c, size = 1.2 })
			S.show("sparkle", P + UP * 2, { c = c, n = 18 })
			S.hit(me, P, 3, 5 * k, { knock = 10, up = 25, stun = 0.6, fx = item.fx, bag = rec })
			for i = 1, 4 do
				S.fade(pillars[i], 0.5)
				S.fade(tips[i], 0.5)
			end
			S.fade(ring, 0.5)
			S.pose(me.model, "ArmR", CFrame.new(), 0.3)
		end, "paladino")
		G.after(2.4, function()
			me.oath = nil
		end, "paladino")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 1.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return rose(me, t, rec)
				end,
			}
		end,
	}
end
