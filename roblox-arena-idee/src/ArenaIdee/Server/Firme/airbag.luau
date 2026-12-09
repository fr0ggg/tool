-- AIRBAG (stella I, shield): il cuscinone che assorbe le botte resta. In piu' davanti a te compare un
-- volante con la spia rossa che lampeggia ("URTO RILEVATO!") e per terra si segna la corsia fino al
-- nemico. Poi "PAF!": dal volante esplode un airbag enorme che si gonfia di colpo lungo la corsia come un
-- pugno di cuscino e spedisce lontano chi trova; infine si affloscia sbuffando ("fsssss...").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local DARK = Color3.fromRGB(40, 40, 45)
	local RED = Color3.fromRGB(255, 40, 40)

	local function punch(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local cBag = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, RED)
		local e = S.enemy(u, 40)
		local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		local W0 = S.ground(G.pos(u) + d * 3) + UP * 2.2
		local dist = 16
		if e then
			local v = G.pos(e) - G.pos(u)
			dist = math.clamp(Vector3.new(v.X, 0, v.Z).Magnitude + 2, 6, 22)
		end
		local P = S.ground(W0 + d * (dist - 5))
		local F = S.face(W0, d)
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6) * sz, color = DARK, life = 3, cf = F * CFrame.Angles(0, math.pi / 2, 0) })
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4) * sz, color = Color3.fromRGB(70, 70, 75), life = 3, cf = F * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, math.pi / 2, 0) })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, neon = true, life = 1.2, cf = F * CFrame.new(0, 0.3, -0.4) })
		S.say(rim, "URTO RILEVATO!", c, 0.9)
		S.loop(function(dt, t)
			if not lamp.Parent then
				return false
			end
			lamp.Transparency = (math.floor(t * 8) % 2 == 0) and 0 or 0.8
			return t < 0.95
		end, 1)
		local lane = S.part({ size = Vector3.new(4 * sz, 0.1, dist - 1), color = c, neon = true, transp = 0.6, life = 1.2, shadow = false,
			cf = S.face(S.ground(W0) + UP * 0.08 + d * (dist / 2), d) })
		S.fade(lane, 1.1)
		S.warn(P, 3.5 * sz, 0.9, c)
		local cyl = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cBag, mat = "Fabric", life = 2.6 })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cBag, mat = "Fabric", life = 2.6 })
		local st = { len = 0, D = 0.1 }
		local function put()
			if cyl.Parent then
				local L = math.max(0.2, st.len)
				cyl.Size = Vector3.new(L, st.D, st.D)
				cyl.CFrame = F * CFrame.new(0, 0, -L / 2 - 0.3) * CFrame.Angles(0, math.pi / 2, 0)
				cap.Size = Vector3.new(st.D * 1.15, st.D * 1.15, st.D * 1.15)
				cap.CFrame = F * CFrame.new(0, 0, -L - 0.3)
			end
		end
		put()
		G.after(0.95, function()
			if not (u.alive and cyl.Parent) then
				return
			end
			S.show("label", W0 + d * (dist / 2) + UP * 5, { tx = "PAF!", c = cBag, size = 1.5 })
			S.shake(W0, 0.7)
			S.fx("poof", { c = cBag, pos = W0, r = 2 })
			local seen = {}
			local prev = W0
			S.anim(0.2, function(a)
				st.len = (dist - 2) * S.ease.out(a)
				st.D = (1 + 3.5 * a) * sz
				put()
				local tip = F * CFrame.new(0, 0, -st.len - 0.3)
				if u.alive then
					S.sweep(u, prev, tip.Position, st.D * 0.6, 12 * k, { knock = 55, up = 12, fx = item.fx, bag = bag }, seen)
				end
				prev = tip.Position
			end)
		end, "airbag paf")
		G.after(1.6, function()
			if not cyl.Parent then
				return
			end
			S.say(cap, "fsssss...", Color3.fromRGB(180, 180, 190), 0.8)
			S.show("smoke", cap, { c = cBag, n = 5 })
			local L0, D0 = st.len, st.D
			S.anim(0.7, function(a)
				st.len = L0 * (1 - 0.6 * a)
				st.D = D0 * (1 - 0.85 * a)
				put()
			end, function()
				S.fade(cyl, 0.2)
				S.fade(cap, 0.2)
				S.fade(rim, 0.2)
				S.fade(hub, 0.2)
			end)
		end, "airbag sgonfio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			punch(ps, item)
		end,
	}
end
