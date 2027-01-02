-- CHAT DI GRUPPO (stella O, summon): arriva tutto il gruppo ad aiutarti, come sempre. Ogni tanto uno
-- grida "CATENA!": un messaggio piegato ad aeroplanino passa di mano in mano tra quelli del gruppo,
-- "INOLTRA!", e ogni volta vola piu' veloce: "x2!", "x4!", "x8!". Poi sotto il nemico si accende il
-- cerchio e l'ultimo lo inoltra dritto a lui, a tutta velocita': "INOLTRATO A TE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 200, 120)
	local WHITE = Color3.fromRGB(245, 248, 250)
	local AZURE = Color3.fromRGB(120, 190, 255)
	local TAGS = { "INOLTRA!", "x2!", "x4!", "x8!" }
	local DUR = { 0.36, 0.28, 0.2, 0.14 }

	local function chain(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		if G.now() < (rec.chatT or 0) then
			return false
		end
		rec.chatT = G.now() + 7
		local item = rec.item
		local k = S.mul(item)
		local cols = { item.colors[1] or GREEN, item.colors[2] or WHITE, item.colors[3] or AZURE }
		local c = G.fxColor(item.fx, cols[1])
		local mates = {}
		for i = 1, #(rec.units or {}) do
			local m = rec.units[i]
			if m and m.alive and m.model then
				mates[#mates + 1] = m
			end
		end
		if #mates == 0 then
			mates[1] = me
		end
		local function hand(i)
			local m = mates[(i - 1) % #mates + 1]
			local p = (m and m.alive) and G.pos(m) or G.pos(me)
			if #mates == 1 and i % 2 == 0 then
				p = p + Vector3.new(4, 0, 0)
			end
			return p + UP * 3.5
		end
		S.hold(me, 2.2)
		S.say(me.model, "CATENA!", cols[1], 0.7)
		local L = 2.6
		local plane = S.part({ size = Vector3.new(1.8, 0.2, 2.4), color = cols[2], life = L })
		local fold = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.6, 2.4), color = cols[3], life = L })
		local st = { pos = hand(1), dir = Vector3.new(0, 0, -1), roll = 0 }
		S.loop(function(dt, tt)
			if not (plane.Parent and me.alive) then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.dir) * CFrame.Angles(0, 0, st.roll + math.sin(tt * 14) * 0.15)
			plane.CFrame = cf
			fold.CFrame = cf * CFrame.new(0, -0.35, 0) * CFrame.Angles(0, 0, math.pi)
			return true
		end, L)
		-- un passaggio da una mano all'altra, ad arco
		local function pass(a0, b0, dur, fin)
			local dd = b0 - a0
			if dd.Magnitude > 0.1 then
				st.dir = dd.Unit
			end
			S.anim(dur, function(a)
				st.pos = a0:Lerp(b0, a) + UP * (2.5 * 4 * a * (1 - a))
				st.roll = a * math.pi * 2
			end, fin)
		end
		local tt = 0.2
		for i = 1, 4 do
			local n = i
			G.after(tt, function()
				if not (plane.Parent and me.alive) then
					return
				end
				pass(hand(n), hand(n + 1), DUR[n], function()
					S.say(hand(n + 1) + UP * 1.5, TAGS[n], cols[(n % 3) + 1], 0.45)
				end)
			end, "chat passaggio")
			tt = tt + DUR[i] + 0.05
		end
		local P
		G.after(tt - 0.5, function()
			if not (me.alive and t.alive) then
				return
			end
			P = S.ground(G.pos(t))
			S.warn(P, 3.6, 0.65, c)
			S.say(P + UP * 6, "NUOVO MESSAGGIO...", cols[3], 0.6)
		end, "chat mira")
		G.after(tt + 0.15, function()
			if not (P and plane.Parent and me.alive and S.alive(rec)) then
				return
			end
			pass(st.pos, P + UP * 1.2, 0.12, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "INOLTRATO A TE!", c = c, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "cube", c = cols[2], c2 = cols[3], n = 10, size = 0.4 })
				S.fx("pop", { c = cols[3], pos = P + UP, r = 4 })
				S.hit(me, P, 3.6, 9 * k, { knock = 16, stun = 0.5, fx = item.fx, bag = rec })
				S.fade(plane, 0.3)
				S.fade(fold, 0.3)
			end)
		end, "chat inoltra")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 4,
				range = 30,
				pause = 2.4,
				fn = function(me, t)
					return chain(me, t, rec)
				end,
			}
		end,
	}
end
