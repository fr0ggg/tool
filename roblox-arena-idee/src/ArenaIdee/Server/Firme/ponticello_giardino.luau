-- PONTICELLO DEL GIARDINO (stella Q, build): il ponticello rosso ad arco per salire sopra la mischia resta.
-- In piu' un secondo ponticello cala dal cielo a cavallo del nemico... ma e' tondo sotto come un DONDOLO!
-- Comincia a dondolare, "NIIC!... NOOC!", e a ogni dondolata un piede batte per terra e fa tremare chi c'e'
-- sotto (il cerchio e' l'avviso). Poi prende troppo slancio, "OPLA'!": fa una capriola in aria e ricade a
-- gambe all'aria proprio sopra il nemico, "TUMP!", e resta li' a dondolare come una culla: "DONDOLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 45, 40)
	local WOOD = Color3.fromRGB(150, 105, 65)
	local LAMP = Color3.fromRGB(255, 220, 120)
	local N = 7
	local R = 6.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cW = item.colors[2] or WOOD
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				-- il ponte va di traverso rispetto a te: lo vedi dondolare di lato
				local a = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local planks, posts, lamps = {}, {}, {}
				for i = 1, N do
					planks[i] = S.part({ size = Vector3.new(1.35, 0.35, 3.6), color = (i % 2 == 0) and cW or cR, mat = "Wood", life = L })
				end
				for i = 1, 2 do
					posts[i] = S.part({ size = Vector3.new(0.5, 2.2, 0.5), color = cR, life = L })
					lamps[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = LAMP, neon = true, life = L })
				end
				local st = { lift = 18, roll = 0 }
				local base = CFrame.fromMatrix(P - UP * 1, a, UP)
				local th = {}
				for i = 1, N do
					th[i] = -1.2 + 2.4 * (i - 1) / (N - 1)
				end
				S.loop(function(dt, t)
					if not planks[1].Parent then
						return false
					end
					local F = (base + UP * st.lift) * CFrame.Angles(0, 0, st.roll)
					for i = 1, N do
						planks[i].CFrame = F * CFrame.new(R * math.sin(th[i]), R * math.cos(th[i]), 0) * CFrame.Angles(0, 0, -th[i])
					end
					for i = 1, 2 do
						local ti = (i == 1) and th[1] or th[N]
						local cf = F * CFrame.new(R * math.sin(ti), R * math.cos(ti), 0) * CFrame.Angles(0, 0, -ti)
						posts[i].CFrame = cf * CFrame.new(0, 1.2, 1.5)
						lamps[i].CFrame = cf * CFrame.new(0, 2.5, 1.5)
					end
					return true
				end, L)
				S.anim(0.45, function(x)
					st.lift = 18 * (1 - S.ease.out(x))
				end, function()
					S.fx("thud", { pos = P, r = 4 })
					S.say(P + UP * 9, "UN PONTE TONDO?", cR, 0.6)
				end)
				local function foot(sign)
					local tip = P + a * sign * R * math.sin(1.2)
					S.fx("thud", { pos = S.ground(tip), r = 2.5 })
				end
				local function rock(to, time, sign, txt)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, 3.6, time, c)
					local r0 = st.roll
					S.anim(time, function(x)
						st.roll = r0 + (to - r0) * S.ease.inOut(x)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						foot(sign)
						S.show("label", P + UP * 8, { tx = txt, c = cR, size = 1 })
						S.shake(P, 0.4)
						S.hit(u, P, 3.6, 3 * k, { knock = 3, slow = 0.8, fx = item.fx, bag = rec })
					end)
				end
				S.seq({
					{ 0.5, function()
						rock(-0.35, 0.6, 1, "NIIC!")
					end },
					{ 1.15, function()
						rock(0.4, 0.6, -1, "NOOC!")
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 10, "OPLA'!", cR, 0.6)
						S.warn(P, 4, 0.8, c)
						local r0 = st.roll
						S.anim(0.8, function(x)
							st.roll = r0 + (math.pi * 3 - r0) * x
							st.lift = 8.2 * x + math.sin(x * math.pi) * 9
						end, function()
							st.roll = math.pi
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 9, { tx = "TUMP!", c = cR, size = 1.4 })
							S.fx("quake", { pos = P, r = 5 })
							S.hit(u, P, 4, 8 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec })
							S.say(P + UP * 11, "DONDOLO!", cW, 0.8)
							S.anim(0.9, function(x)
								st.roll = math.pi + math.sin(x * math.pi * 4) * 0.3 * (1 - x)
							end)
						end)
					end },
					{ 3.5, function()
						for i = 1, N do
							S.fade(planks[i], 0.4)
						end
						for i = 1, 2 do
							S.fade(posts[i], 0.4)
							S.fade(lamps[i], 0.4)
						end
					end },
				})
			end, "ponticello_giardino")
		end,
	}
end
