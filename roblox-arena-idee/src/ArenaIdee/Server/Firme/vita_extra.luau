-- VITA EXTRA (stella E, potere): oltre alla cura normale, un cuoricino con le ali ti gira attorno per 9 s
-- e tutti lo vedono. Batte "BA-DUM!" tre volte: a ogni battito un cerchio d'avviso si accende sotto il nemico
-- vicino e il cuore ci vola addosso con un colpetto, poi torna a girarti attorno.
-- Se intanto scendi sotto un quarto di vita il cuore si spezza con un "TING!", ti rimette in piedi con meta' vita e i cocci esplodono attorno a te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 230, 120)
	local WING = Color3.fromRGB(250, 250, 255)
	local NAMES = { "burn", "poison", "slow", "stun", "freeze", "confuse" }

	local function guard(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local heart = S.model(item, { height = 1.5 })
		local wings = {}
		for i = 1, 2 do
			wings[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.9, 1.6), color = item.colors[2] or WING, mat = "Neon", life = 9.5 })
		end
		local st = { used = false, beats = 0, scale = 1 }
		S.say(u.model, "+1 VITA!", c, 1)
		S.show("sparkle", u, { c = c, n = 10 })
		local function burst()
			-- i cocci del cuore: anello d'avviso, poi esplodono
			local at = S.ground(G.pos(u))
			S.warn(at, 8, 0.55, c)
			G.after(0.55, function()
				if u.alive then
					S.show("props", at + UP * 2, { c = c, n = 10, mode = "wedge" })
					S.hit(u, S.ground(G.pos(u)), 8, 6 * k, { knock = 45, up = 15, fx = item.fx, bag = bag })
				end
			end, "firma")
		end
		S.loop(function(dt, t)
			if st.used or not (u.alive and u.root and heart.Parent) then
				S.remove(heart)
				S.remove(wings[1])
				S.remove(wings[2])
				return false
			end
			local ang = t * 2.4
			local p = G.pos(u) + Vector3.new(math.cos(ang) * 3.2, 2.2 + math.sin(t * 5) * 0.4, math.sin(ang) * 3.2)
			if st.swoop then
				p = st.swoop
			end
			local cf = CFrame.lookAt(p, p + Vector3.new(-math.sin(ang), 0, math.cos(ang)))
			S.place(heart, cf)
			local flap = math.sin(t * 22) * 0.6
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				wings[i].CFrame = cf * CFrame.new(s * 0.9, 0.3, 0.2) * CFrame.Angles(0, 0, s * (0.4 + flap))
			end
			-- la vita extra: sotto un quarto si spezza e ti rimette in piedi
			local hp, mx = G.getHp(u)
			if hp > 0 and hp < mx * 0.25 then
				st.used = true
				G.heal(u, mx * 0.5 - hp)
				for i = 1, #NAMES do
					if u.status and u.status[NAMES[i]] then
						G.clearStatus(u, NAMES[i])
					end
				end
				S.say(u.model, "TING!", c, 1)
				S.show("label", G.pos(u) + UP * 5, { tx = "DI NUOVO IN PIEDI!", c = c })
				S.show("spot", G.pos(u), { c = c, r = 3 })
				burst()
				return false
			end
			if t > 9 then
				S.say(u.model, "...ciao cuoricino", c, 0.8)
				S.fx("poof", { pos = p, r = 1.5, c = c })
				return false
			end
			return true
		end, 10)
		-- i battiti: il cuore punta il nemico vicino (cerchio d'avviso 0,6 s), ci vola addosso "DUM!" e torna
		for b = 1, 3 do
			G.after(0.4 + (b - 1) * 2.2, function()
				if st.used or not (u.alive and heart.Parent) then
					return
				end
				local e = S.enemy(u, 22)
				local at = e and S.ground(G.pos(e)) or S.ground(G.pos(u))
				local r = e and 3.5 or 7
				S.warn(at, r, 0.6, c)
				S.say(heart, "BA-", c, 0.4)
				local from = heart.PrimaryPart and heart.PrimaryPart.Position or G.pos(u)
				if e then
					st.swoop = from
					S.anim(0.6, function(a)
						st.swoop = from:Lerp(at + UP * 1.5, S.ease.inOut(a))
					end)
				end
				G.after(0.6, function()
					if st.used or not (u.alive and heart.Parent) then
						st.swoop = nil
						return
					end
					S.say(heart, "DUM!", c, 0.5)
					S.grow(heart, 1.6, 1, 0.3)
					S.show("ring", at, { c = c, r = r, n = 1 })
					S.hit(u, at, r, 4 * k, { knock = 35, fx = item.fx, bag = bag })
					local back = at + UP * 1.5
					S.anim(0.35, function(a)
						if st.swoop then
							st.swoop = back:Lerp(G.pos(u) + UP * 2.2, a)
						end
					end, function()
						st.swoop = nil
					end)
				end, "firma")
			end, "firma")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			guard(ps, item)
		end,
	}
end
