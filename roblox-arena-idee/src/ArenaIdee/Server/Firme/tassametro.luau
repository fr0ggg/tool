-- TASSAMETRO (stella K, buff): come sempre ogni colpo che dai ti ripaga in vita. In piu' sopra il nemico
-- compare un tassametro all'antica con la BANDIERINA "LIBERO" alzata (il cerchio e' l'avviso). La
-- bandierina cala di colpo, "OCCUPATO!", e gli batte in testa. Il contatore parte: "1,00"... "2,00"...
-- "3,00", e a ogni scatto la corsa la paga lui (un po' di vita passa a te). Alla fine esce lo scontrino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local RED = Color3.fromRGB(255, 50, 50)
	local FLAG = Color3.fromRGB(240, 240, 240)

	local function ride(ps, item)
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
		local cB = item.colors[1] or BLACK
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local face = S.face(P + UP * 8, -d)
		local T = 3.6
		local st = { ang = 0, y = 14, wob = 0 }
		local box = S.part({ size = Vector3.new(3.4, 2.2, 1.6), color = cB, mat = "Metal", life = T })
		local screen = S.part({ size = Vector3.new(2.4, 0.8, 0.2), color = c, neon = true, life = T })
		local arm = S.part({ size = Vector3.new(0.3, 3, 0.3), color = Color3.fromRGB(190, 190, 195), mat = "Metal", life = T })
		local flag = S.part({ size = Vector3.new(2, 1, 0.15), color = FLAG, life = T })
		local stripe = S.part({ size = Vector3.new(2.05, 0.3, 0.18), color = c, life = T })
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local cf = face * CFrame.new(0, st.y - 8, 0) * CFrame.Angles(0, 0, math.sin(t * 30) * st.wob)
			box.CFrame = cf
			screen.CFrame = cf * CFrame.new(0, 0.3, -0.85)
			local hinge = cf * CFrame.new(1.7, 1.1, 0) * CFrame.Angles(0, 0, -st.ang)
			arm.CFrame = hinge * CFrame.new(0, 1.5, 0)
			flag.CFrame = hinge * CFrame.new(1.1, 2.4, 0)
			stripe.CFrame = hinge * CFrame.new(1.1, 2.4, -0.02)
			return true
		end, T)
		S.anim(0.35, function(a)
			st.y = 14 - 6 * S.ease.back(a)
		end)
		S.say(flag, "LIBERO", c, 0.8)
		S.warn(P, 3.5, 0.9, c)
		local function tick(n)
			if not u.alive then
				return
			end
			st.wob = 0.08
			G.after(0.15, function()
				st.wob = 0
			end, "tassametro")
			S.show("label", P + UP * 11, { tx = n .. ",00", c = c, size = 0.8 + n * 0.1 })
			local hit = S.hit(u, P, 3.5, 3 * k, { knock = 4, fx = item.fx, bag = bag })
			if hit > 0 then
				G.heal(u, 3 * k, u)
				S.fx("heal", { amt = math.floor(3 * k), pos = G.pos(u) + UP * 3 })
			end
		end
		S.seq({
			{ 0.7, function()
				S.anim(0.2, function(a)
					st.ang = (math.pi / 2) * a * a
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "OCCUPATO!", c = c, size = 1.2 })
				S.hit(u, P, 3.5, 6 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = bag })
				S.warn(P, 3.5, 2.0, c)
			end },
			{ 1.5, function() tick(1) end },
			{ 2.0, function() tick(2) end },
			{ 2.5, function() tick(3) end },
			{ 2.8, function()
				local slip = S.part({ size = Vector3.new(1.2, 0.05, 3), color = FLAG, life = 1.2, cf = face * CFrame.new(0, -1.5, 0) })
				S.say(P + UP * 9, "SCONTRINO!", c, 0.8)
				S.fly(slip, slip.Position, G.pos(u) + UP * 3, 0.7, 4, function()
					S.remove(slip)
				end, 2)
				for _, p in ipairs({ box, screen, arm, flag, stripe }) do
					S.fade(p, 0.5)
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
			ride(ps, item)
		end,
	}
end
