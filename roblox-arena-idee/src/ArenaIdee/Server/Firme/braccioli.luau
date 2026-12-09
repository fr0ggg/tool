-- BRACCIOLI (stella G, potere): galleggi e salti lungo come sempre. In piu' i due braccioli ti scivolano
-- dalle braccia ("PFFT!") e volano verso il nemico (cerchio d'avviso). Se lo prendono gli si infilano
-- alle braccia e si gonfiano, si gonfiano, si gonfiano ("FFFSSSS!") finche' lui si stacca da terra
-- appeso come un palloncino... poi "PAM! PAM!": scoppiano tutti e due e lui ricade giu' di botto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function floaties(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local orange = item.colors[1] or Color3.fromRGB(255, 130, 30)
		local yellow = item.colors[2] or Color3.fromRGB(255, 220, 60)
		local fxc = G.fxColor(item.fx, orange)
		local P = S.ground(G.pos(e))
		local bands = {}
		for i = 1, 2 do
			local s = (i == 1) and -1 or 1
			bands[i] = {
				ring = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1.4, 1.4), color = orange, life = 3 }),
				stripe = S.part({ shape = "Cylinder", size = Vector3.new(0.85, 0.5, 1.45), color = yellow, life = 3 }),
				s = s,
			}
		end
		local st = { scale = 1, mode = "fly", pos = G.pos(u) + UP * 1, victim = nil }
		S.loop(function(dt, t)
			if not bands[1].ring.Parent then
				return false
			end
			local base, side = st.pos, Vector3.new(1, 0, 0)
			if st.victim then
				if not st.victim.alive then
					st.victim = nil
				else
					base = G.pos(st.victim) + UP * 0.8
					local vr = st.victim.root
					if vr then
						side = vr.CFrame.RightVector
					end
				end
			end
			for i = 1, 2 do
				local b = bands[i]
				local p = base + side * ((1.2 + 0.4 * st.scale) * b.s)
				local cf = CFrame.lookAt(p, p + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, math.sin(t * 10 + i) * 0.1)
				b.ring.Size = Vector3.new(0.8, 1.4, 1.4) * st.scale
				b.stripe.Size = Vector3.new(0.85, 0.5, 1.45) * st.scale
				b.ring.CFrame = cf
				b.stripe.CFrame = cf
			end
			return true
		end, 3.1)
		S.say(u.model, "PFFT!", orange, 0.6)
		S.warn(P, 3, 0.8, fxc)
		local from = st.pos
		S.anim(0.8, function(a)
			if st.mode == "fly" then
				st.pos = from:Lerp(P + UP * 1, a) + UP * (7 * 4 * a * (1 - a))
			end
		end)
		S.seq({
			{ 0.8, function()
				if not (u.alive and bands[1].ring.Parent) then
					return
				end
				st.mode = "on"
				local _, list = S.hit(u, P, 3, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				local v = list and list[1] and list[1].u
				if not v then
					S.say(P + UP * 3, "BOING... MANCATO", yellow, 0.7)
					for i = 1, 2 do
						S.fade(bands[i].ring, 0.5)
						S.fade(bands[i].stripe, 0.5)
					end
					return
				end
				st.victim = v
				S.say(P + UP * 5, "FFFSSSS!", yellow, 0.9)
				S.status(v, "slow", 1.2, 0.5, u)
				S.anim(0.9, function(a)
					st.scale = 1 + 1.8 * a
				end)
				G.after(0.4, function()
					if v.alive and u.alive then
						S.hitOne(u, v, 1, { knock = 0, up = 22, bag = bag })
					end
				end, "braccioli su")
			end },
			{ 1.8, function()
				local v = st.victim
				if not (u.alive and v and v.alive and bands[1].ring.Parent) then
					return
				end
				local at = G.pos(v)
				S.show("label", at + UP * 5, { tx = "PAM! PAM!", c = orange, size = 1.3 })
				S.show("props", at + UP * 2, { mode = "wedge", c = orange, c2 = yellow, n = 10, size = 0.4 })
				S.fx("pop", { c = orange, pos = at + UP * 2, r = 3 })
				S.hitOne(u, v, 9 * k, { knock = 25, fx = item.fx, bag = bag })
				S.status(v, "stun", 0.5, 1, u)
				st.victim = nil
				for i = 1, 2 do
					S.remove(bands[i].ring)
					S.remove(bands[i].stripe)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			floaties(ps, item)
		end,
	}
end
