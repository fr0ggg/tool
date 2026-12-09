-- ESTATE (stella J, aura): il caldo che toglie il fiato resta. In piu' sotto il nemico spunta una sdraio a
-- righe con l'ombrellone accanto: "RELAX... C'E' IL SOLLEONE!". Lui ci si stende per forza, si appisola e
-- si scotta tutto rosso ("SCOTTATURA!"). Poi la sdraio scricchiola (cerchio d'avviso) e si richiude di
-- colpo come un panino con lui dentro: "SNAP!"; infine si riapre di scatto e lo catapulta via: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local STRIPE = Color3.fromRGB(250, 245, 230)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local BURN = Color3.fromRGB(255, 70, 60)

	local function sdraio(ps, item)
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
		local c1 = item.colors[1] or ORANGE
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local sd = Vector3.new(-d.Z, 0, d.X)
		local st = { y = -2, back = -60, front = -20 }
		local seat = S.part({ size = Vector3.new(3, 0.3, 2.4), color = c1, life = 3.6 })
		local back = S.part({ size = Vector3.new(3, 0.3, 2.6), color = STRIPE, life = 3.6 })
		local front = S.part({ size = Vector3.new(3, 0.3, 2.2), color = item.colors[2] or c1, life = 3.6 })
		local legs = {}
		for i = 1, 2 do
			legs[i] = S.part({ size = Vector3.new(0.3, 1.4, 2.2), color = WOOD, mat = "Wood", life = 3.6 })
		end
		local umb = S.prop("umbrella", "", { c1, STRIPE }, 6)
		S.remove(umb, 3.6)
		local function put()
			local base = S.face(P + UP * (1.4 + st.y), -d)
			seat.CFrame = base
			back.CFrame = base * CFrame.new(0, 0, 1.2) * CFrame.Angles(math.rad(st.back), 0, 0) * CFrame.new(0, 0, 1.3)
			front.CFrame = base * CFrame.new(0, 0, -1.2) * CFrame.Angles(math.rad(st.front), 0, 0) * CFrame.new(0, 0, -1.1)
			for i = 1, 2 do
				legs[i].CFrame = base * CFrame.new((i == 1) and -1.35 or 1.35, -0.75, 0)
			end
			if umb.Parent then
				local q = P + sd * 3 + d * 1.5 + UP * (st.y + 3)
				S.place(umb, CFrame.new(q) * CFrame.Angles(0, 0, 0.2))
			end
		end
		put()
		S.warn(P, 4, 0.8, c)
		S.say(u.model, "RELAX... C'E' IL SOLLEONE!", c, 1)
		S.anim(0.4, function(a)
			st.y = -2 + 2 * S.ease.back(a)
			put()
		end)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SCOTTATURA!", c = BURN })
				local n, list = S.hit(u, P, 4, 3 * k, { knock = 0, burn = 2, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "sleep", 0.9)
					S.show("tint", list[i].u, { c = BURN, dur = 1.5 })
					S.show("glyphs", list[i].u, { tx = "Z", c = STRIPE, n = 3 })
				end
			end },
			{ 1.3, function()
				if not seat.Parent then
					return
				end
				S.warn(P, 4, 0.65, BURN)
				S.say(P + UP * 6, "CRIC... CRAC...", WOOD, 0.6)
				S.anim(0.6, function(a)
					st.back = -60 + math.sin(a * 30) * 6
					put()
				end)
			end },
			{ 1.95, function()
				if not (u.alive and seat.Parent) then
					return
				end
				S.anim(0.12, function(a)
					st.back = -60 - 115 * a
					st.front = -20 + 190 * a
					put()
				end, function()
					S.show("label", P + UP * 6, { tx = "SNAP!", c = c, size = 1.4 })
					S.shake(P, 0.8)
					S.hit(u, P, 4, 7 * k, { knock = 0, up = 3, stun = 0.9, fx = item.fx, bag = bag })
					S.warn(P, 4.5, 0.55, c)
				end)
			end },
			{ 2.65, function()
				if not (u.alive and seat.Parent) then
					return
				end
				S.anim(0.12, function(a)
					st.back = -175 + 175 * a
					st.front = 170 - 190 * a
					put()
				end, function()
					S.show("label", P + UP * 7, { tx = "BOING!", c = c, size = 1.2 })
					S.hit(u, P, 4.5, 5 * k, { knock = 22, up = 26, fx = item.fx, bag = bag })
					for _, p in ipairs({ seat, back, front, legs[1], legs[2] }) do
						S.fade(p, 0.6)
					end
					S.fade(umb, 0.6)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sdraio(ps, item)
		end,
	}
end
