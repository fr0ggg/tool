-- MANUBRIO (stella F, potere): i colpi piu' forti di sempre restano. In piu' ti compare in mano un
-- manubrio e fai tre ripetizioni contando "UNO! DUE! TRE!", con le gocce di sudore che schizzano e la
-- barra "REPS" che si riempie. Poi lo alzi sopra la testa "HNNGH!", sotto il nemico si accende il
-- cerchio e glielo tiri come un peso: "TUD!" e il manubrio rimbalza ancora una volta piu' in la'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SWEAT = Color3.fromRGB(140, 210, 255)
	local IRON = Color3.fromRGB(70, 70, 75)

	local function lift(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 60))
		local bag = { item = item }
		local db = S.model(item, { height = 1.4 * math.clamp(item.size or 1, 0.8, 1.8) })
		S.remove(db, 3.2)
		local curl = 0
		local held = true
		-- il manubrio segue la tua mano destra
		S.loop(function()
			if not (held and db.Parent and u.alive) then
				return false
			end
			local d = S.dir(u, ps.aim)
			local right = Vector3.new(-d.Z, 0, d.X)
			local p = G.pos(u) + right * 1.8 + UP * (0.2 + curl * 2.2)
			S.place(db, CFrame.lookAt(p, p + right))
			return true
		end, 3)
		S.show("meter", u, { tx = "REPS", c = IRON, c2 = c, dur = 1 })
		local words = { "UNO!", "DUE!", "TRE!" }
		for i = 1, 3 do
			S.seq({ { (i - 1) * 0.35, function()
				if not u.alive then
					return
				end
				S.say(u.model, words[i], Color3.new(1, 1, 1), 0.4)
				S.anim(0.32, function(a)
					curl = math.sin(a * math.pi)
				end)
				for j = 1, 2 do
					local from = G.pos(u) + UP * 2.5
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), cf = CFrame.new(from), color = SWEAT, transp = 0.2, life = 0.6 })
					S.fly(drop, from, S.ground(from + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4))), 0.5, 2)
				end
			end } })
		end
		local t = nil
		local at, dir = nil, nil
		S.seq({
			{ 1, function()
				if not u.alive then
					return
				end
				t = S.enemy(u, 60)
				at = t and S.ground(G.pos(t)) or S.front(u, 14, ps.aim)
				dir = G.flatDir(G.pos(u), at)
				S.say(u.model, "HNNGH!", c, 0.6)
				S.warn(at, 4, 0.85, c)
				S.warn(S.ground(at + dir * 5), 3, 1.25, c)
				S.anim(0.25, function(a)
					curl = 1 + a * 0.6
				end)
			end },
			{ 1.3, function()
				if not (u.alive and db.Parent and at) then
					return
				end
				held = false
				local from = S.cf(db).Position
				S.fly(db, from, at + UP * 0.7, 0.55, 7, function()
					if not u.alive then
						return
					end
					S.show("label", at + UP * 4, { tx = "TUD!", c = IRON })
					S.fx("crater", { pos = at, r = 3 })
					S.shake(at, 1.2)
					S.hit(u, at, 4, 10 * k, { knock = 14, fx = item.fx, bag = bag })
					local bounce = S.ground(at + dir * 5)
					S.fly(db, at + UP * 0.7, bounce + UP * 0.7, 0.4, 3, function()
						if not u.alive then
							return
						end
						S.fx("thud", { pos = bounce, r = 3 })
						S.hit(u, bounce, 3, 4 * k, { knock = 8, slow = 1, fx = item.fx, bag = bag })
						S.fade(db, 0.6)
					end, 1)
				end, 2)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item)
			lift(ps, item)
		end,
	}
end
