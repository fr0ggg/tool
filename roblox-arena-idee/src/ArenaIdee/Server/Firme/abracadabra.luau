-- ABRACADABRA (stella E, arma): le stelline normali restano. Al primo colpo e poi ogni quattro agiti le
-- dita (scintille attorno a te) e un cerchio viola si accende sotto il nemico: una scintilla viola parte a
-- spirale e lo raggiunge. "PUFF!": per 2 s diventa una cosa buffa a caso (un coniglio, un vaso o una
-- paperella) che gli sta addosso, va piano e non puo' attaccare. Poi un altro sbuffo e torna com'era.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(170, 80, 255)
	local YELLOW = Color3.fromRGB(255, 225, 90)
	local FORMS = {
		{ "quad", "rabbit", Color3.fromRGB(245, 240, 235), "CONIGLIO!" },
		{ "container", "vase", Color3.fromRGB(210, 120, 70), "VASO!" },
		{ "toy", "duck", Color3.fromRGB(255, 220, 60), "PAPERELLA!" },
	}

	local function hex(target, u, item, w, c)
		local f = FORMS[math.random(1, #FORMS)]
		local obj = S.prop(f[1], f[2], { f[3], f[3] }, 3)
		S.show("label", G.pos(target) + UP * 4, { tx = "PUFF! " .. f[4], c = c })
		S.fx("poof", { pos = G.pos(target), r = 3, c = c })
		S.status(target, "stun", 2, 1, u)
		S.status(target, "slow", 2.4, 1, u)
		S.show("tint", target, { c = c, dur = 2 })
		S.loop(function(dt, t)
			if not (obj.Parent and target.alive) or t > 2 then
				return false
			end
			S.place(obj, CFrame.new(S.ground(G.pos(target)) + UP * (0.2 + math.abs(math.sin(t * 6)) * 0.4)) * CFrame.Angles(0, t * 2, 0))
			return true
		end, 2.2)
		G.after(2, function()
			if obj.Parent then
				S.fx("poof", { pos = S.cf(obj).Position, r = 2.5, c = YELLOW })
				S.remove(obj)
			end
			if target.alive and target.model then
				S.say(target.model, "...EH?", Color3.new(1, 1, 1), 0.8)
			end
		end, "firma abracadabra")
	end

	local function spell(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, (item.colors or {})[1] or PURPLE)
		local e = S.enemy(u, 40)
		local from = G.pos(u) + UP * 1.5
		local goal = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 30)
		item.ready = math.max(item.ready or 0, G.now() + 1.4)
		S.say(u.model, "ABRA... CADABRA!", c, 1)
		S.show("sparkle", u, { c = c, n = 10 })
		S.show("glyphs", u, { tx = "✦★", c = YELLOW, n = 6, mode = "orbit", r = 2, dur = 0.7 })
		S.warn(goal, 3.5, 0.75, c)
		local spark = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, cf = CFrame.new(from), life = 1.2 })
		local fwd = G.flatDir(from, goal)
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		S.anim(0.75, function(a)
			if spark.Parent then
				local r = 1.5 * (1 - a)
				local base = from:Lerp(goal + UP * 1.5, a)
				spark.CFrame = CFrame.new(base + side * math.cos(a * 18) * r + UP * math.sin(a * 18) * r)
			end
		end, function()
			S.remove(spark)
			if not u.alive then
				return
			end
			local _, list = S.hit(u, goal, 3.5, 6 * k, { knock = 5, fx = item.fx, bag = w })
			local t = list and list[1] and list[1].u
			if t then
				hex(t, u, item, w, c)
			else
				S.fx("poof", { pos = goal, r = 2, c = c })
			end
		end)
		return true
	end

	return {
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 4 ~= 1 then
				return false
			end
			return spell(ps, item, w)
		end,
	}
end
