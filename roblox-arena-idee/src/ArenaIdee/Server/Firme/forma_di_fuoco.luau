-- FORMA DI FIAMMA (stella J, transform): il tuo corpo diventa fuoco vivo, come sempre. In piu' sul nemico
-- piove dal cielo un PALLONE AEROSTATICO sgonfio che lo copre tutto ("FLOP!"). Tu, fatto di fuoco, ci
-- soffi sotto una lingua di fiamma: il pallone si gonfia "FUUUSH!" e si porta via il nemico in cielo
-- dentro la sua cesta ("SU SU SU!")... finche' si buca con un "PAM!" e lui ricade giu' tutto bruciacchiato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 60, 40)
	local YEL = Color3.fromRGB(255, 200, 50)
	local WICKER = Color3.fromRGB(170, 120, 60)

	local function balloon(ps, item)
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
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 30))
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or YEL
		local P = S.ground(G.pos(e))
		local R = 4
		S.warn(P, R, 0.8, c)
		S.say(u.model, "TI PORTO IN GITA!", c, 0.8)
		-- il pallone sgonfio: due spicchi colorati e una fascia
		local env = S.part({ shape = "Ball", size = Vector3.new(7, 1.6, 7), color = c1, life = 3.6 })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 7.2, 7.2), color = c2, life = 3.6 })
		local st = { y = 16, h = 1.6, w = 7 }
		local function put()
			if env.Parent then
				local p = P + UP * (st.y + st.h / 2)
				env.Size = Vector3.new(st.w, st.h, st.w)
				env.CFrame = CFrame.new(p)
				band.Size = Vector3.new(0.5, st.w * 1.02, st.w * 1.02)
				band.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end
		put()
		S.anim(0.6, function(a)
			st.y = 16 - 14 * a * a
			put()
		end)
		local basket
		S.seq({
			-- FLOP: il telo copre il nemico
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "FLOP!", c = c1, size = 1 })
				S.hit(u, P, R, 5 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = bag })
				S.warn(P, R, 0.8, c)
				basket = S.part({ size = Vector3.new(3.4, 1.8, 3.4), cf = CFrame.new(P + UP * 0.9), color = WICKER, mat = "WoodPlanks", life = 3 })
			end },
			-- la lingua di fuoco dal tuo corpo: il pallone si gonfia
			{ 0.85, function()
				if not u.alive then
					return
				end
				S.say(u.model, "FUUUSH!", c, 0.7)
				for i = 0, 3 do
					G.after(i * 0.18, function()
						if u.alive and u.root then
							S.fx("line", { big = true, c = c, from = G.pos(u) + UP * 1.5, to = P + UP * 2.5, w = 0.8 })
						end
					end, "fiamma soffio")
				end
				S.anim(0.6, function(a)
					st.h = 1.6 + 7 * S.ease.out(a)
					st.w = 7 - 0.5 * a
					st.y = 2 + 2.5 * a
					put()
				end)
			end },
			-- SU SU SU: il pallone parte con la cesta
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SU SU SU!", c = c2, size = 1.1 })
				local _, list = S.hit(u, P, R, 7 * k, { knock = 0, up = 45, burn = 1.5, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "lift", 1, 1, u)
				end
				S.warn(P, R + 1, 0.85, c)
				S.anim(0.85, function(a)
					st.y = 4.5 + 9 * S.ease.inOut(a)
					put()
					if basket and basket.Parent then
						basket.CFrame = CFrame.new(P + UP * (0.9 + 9 * S.ease.inOut(a))) * CFrame.Angles(0, a * 2, math.sin(a * 12) * 0.1)
					end
				end)
			end },
			-- PAM: si buca e tutto ricade
			{ 2.35, function()
				local top = P + UP * (13.5 + st.h / 2)
				S.show("label", top + UP * 3, { tx = "PAM!", c = c1, size = 1.4 })
				S.show("props", top, { c = c1, c2 = c2, n = 12, mode = "wedge", r = 6 })
				S.show("smoke", top, { c = Color3.fromRGB(80, 70, 70), n = 8 })
				S.fx("boom", { c = c, pos = top, r = 5 })
				S.remove(env)
				S.remove(band)
				if basket and basket.Parent then
					S.fly(basket, basket.Position, P + UP * 0.9, 0.5, 0, function()
						S.fade(basket, 0.4)
					end, 1)
				end
				if u.alive then
					S.hit(u, P + UP * 6, R + 1, 6 * k, { knock = 20, burn = 1.5, fx = item.fx, bag = bag })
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
			balloon(ps, item)
		end,
	}
end
