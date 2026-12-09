-- MUCCA ROBOT (stella R, summon): la mucca di latta che spruzza latte resta. Ogni tanto pero' annuncia
-- "ORA DI COLAZIONE!": spara tre schizzi di latte che fanno una bella POZZA bianca sotto il nemico (la pozza
-- e' l'avviso). Sopra di lui scende girando un BISCOTTONE con le gocce di cioccolato, si ferma un attimo...
-- e "PLUF! INZUPPATO!": cade dritto nella pozza, l'onda di latte lo sbalza via e lo lascia lento e
-- appiccicoso. Uno schizzo vola fino a te: il latte fa bene alle ossa. "MUUU-NAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MILK = Color3.fromRGB(250, 250, 245)
	local COOKIE = Color3.fromRGB(205, 150, 80)
	local CHOCO = Color3.fromRGB(80, 45, 25)

	local function dunk(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, MILK)
		S.hold(me, 3)
		local A = me.pos
		local P = S.ground(G.pos(t))
		me.facing = G.flatDir(A, P)
		local h = S.height(model)
		local mouth = A + me.facing * (h * 0.6) + UP * (h * 0.7)
		S.say(model, "ORA DI COLAZIONE!", MILK, 0.7)
		S.pose(model, "Tail", CFrame.Angles(0, 0.7, 0), 0.2)
		S.warn(P, 5, 1.6, c)
		for i = 1, 3 do
			G.after(0.1 + i * 0.12, function()
				local drop = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = MILK, life = 0.8 })
				local off = Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 1.8
				S.fly(drop, mouth, P + off, 0.4, 5, function()
					S.remove(drop)
				end)
			end, "mucca_robot schizzo")
		end
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = MILK, mat = "SmoothPlastic", life = 2.9, cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		S.anim(0.5, function(a)
			if pool.Parent then
				local r = 1 + 9 * S.ease.out(a)
				pool.Size = Vector3.new(0.15, r, r)
			end
		end)
		local cookie = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 6, 6), color = COOKIE, mat = "Sand", life = 2.4 })
		local chips = {}
		for i = 1, 4 do
			chips[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = CHOCO, life = 2.4 })
		end
		local st = { y = 22, spin = 0 }
		S.loop(function(dt, tt)
			if not (cookie.Parent and S.alive(rec)) then
				return false
			end
			st.spin = st.spin + (dt or 0.03) * 3
			local cf = CFrame.new(P + UP * st.y) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(math.rad(35), 0, math.pi / 2)
			cookie.CFrame = cf
			for i = 1, 4 do
				local a = i * math.pi / 2
				chips[i].CFrame = cf * CFrame.new(0.5, math.cos(a) * 1.7, math.sin(a) * 1.7)
			end
			return tt < 2.4
		end, 2.4)
		S.anim(0.7, function(a)
			st.y = 22 - 12 * S.ease.out(a)
		end)
		S.seq({
			{ 0.8, function()
				if me.alive and model.Parent then
					S.say(model, "UN BISCOTTONE...", COOKIE, 0.7)
				end
			end },
			{ 1.35, function()
				S.anim(0.25, function(a)
					st.y = 10 - 9.5 * a * a
				end)
			end },
			{ 1.6, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 7, { tx = "PLUF! INZUPPATO!", c = COOKIE, size = 1.3 })
				S.show("props", P + UP, { mode = "ball", c = MILK, c2 = COOKIE, n = 10, size = 0.5 })
				S.show("ring", P + UP * 0.4, { c = MILK, r = 6, n = 2 })
				local _, list = S.hit(me, P, 5, 10 * k, { knock = 12, up = 6, slow = 1.5, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sticky", 1.5)
				end
				local o = S.owner(rec)
				if o and o.alive then
					local gift = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = MILK, life = 1 })
					S.fly(gift, P + UP * 2, G.pos(o), 0.5, 4, function()
						S.remove(gift)
						if o.alive then
							G.heal(o, 5 * math.min(k, 1.5), o)
						end
					end)
				end
			end },
			{ 1.9, function()
				S.fade(cookie, 0.4)
				for i = 1, 4 do
					S.fade(chips[i], 0.4)
				end
				if me.alive and model.Parent then
					S.say(model, "MUUU-NAM!", MILK, 0.7)
					S.pose(model, "Tail", CFrame.new(), 0.3)
				end
			end },
			{ 2.4, function()
				S.fade(pool, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 32, pause = 3, next = G.now() + 0.4, fn = function(me, t)
				return dunk(me, t, rec)
			end }
		end,
	}
end
