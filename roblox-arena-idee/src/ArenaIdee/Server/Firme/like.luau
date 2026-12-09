-- LIKE (stella E, potere): la cura normale resta. In piu' dalla tua mano spunta un POLLICE BLU gigante che
-- ti fluttua accanto per 6 s. Tre volte sceglie il nemico piu' vicino: sopra di lui si accende un cerchio
-- azzurro (0,6 s), il pollice ci vola sopra e preme giu' come un bottone ("MI PIACE!"). Da ogni nemico
-- colpito vola verso di te un cuoricino che ti cura, e anche gli amici vicini a te ne ricevono uno.
-- Alla fine il pollice si gira, fa "GRAZIE!" e scoppia in cuoricini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 140, 255)
	local HEART = Color3.fromRGB(255, 80, 120)

	local function heart(from, to, done)
		local h = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = HEART, neon = true, cf = CFrame.new(from), life = 1.5 })
		S.fly(h, from, to, 0.6, 3, function()
			S.remove(h)
			done()
		end)
	end

	local function thumbsUp(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or BLUE)
		local thumb = S.prop("glove", "thumb", { c, item.colors[2] or Color3.new(1, 1, 1) }, 3)
		S.remove(thumb, 7)
		local tpos = G.pos(u) + UP * 1.5
		local goal = nil
		local press = 0
		S.grow(thumb, 0.3, 1, 0.4)
		S.say(thumb, "MI PIACE!", c, 0.8)
		S.loop(function(dt, t)
			if not (u.alive and thumb.Parent) or t > 6.6 then
				return false
			end
			local f = S.dir(u)
			local rest = G.pos(u) + Vector3.new(f.Z, 0, -f.X) * 2.5 + UP * (3 + math.sin(t * 3) * 0.3)
			tpos = tpos:Lerp(goal or rest, math.min(1, dt * 9))
			S.place(thumb, CFrame.new(tpos - UP * press) * CFrame.Angles(0, t * 1.5, 0))
			return true
		end, 7)

		local function tap(n)
			if not (u.alive and thumb.Parent) then
				return
			end
			local t = S.enemy(u, 30)
			if not t then
				return
			end
			local P = S.ground(G.pos(t))
			S.warn(P, 3, 0.6, c)
			goal = P + UP * 5
			G.after(0.6, function()
				if not (u.alive and thumb.Parent) then
					goal = nil
					return
				end
				S.anim(0.25, function(a)
					press = 3 * math.sin(a * math.pi)
				end, function()
					press = 0
					goal = nil
				end)
				local _, list = S.hit(u, P, 3, 5 * k, { knock = 10, fx = item.fx, bag = bag })
				if #list > 0 then
					S.show("label", P + UP * 4, { tx = "+" .. tostring(n), c = c, size = 1.2 })
				end
				for i = 1, #list do
					local from = G.pos(list[i].u) + UP * 2
					heart(from, G.pos(u) + UP * 2, function()
						G.heal(u, 4 * math.min(k, 1.5), u)
					end)
					local friends = G.allies(u.team, G.pos(u), 14)
					for j = 1, #friends do
						local f = friends[j].u
						if f ~= u then
							heart(from, G.pos(f) + UP * 2, function()
								G.heal(f, 3, u)
							end)
						end
					end
				end
			end, "like")
		end

		S.seq({
			{ 0.5, function()
				tap(1)
			end },
			{ 2.2, function()
				tap(2)
			end },
			{ 3.9, function()
				tap(3)
			end },
			{ 5.9, function()
				if thumb.Parent then
					S.say(thumb, "GRAZIE!", c, 0.7)
					S.show("glyphs", thumb, { tx = "♥", c = HEART, n = 8, mode = "burst" })
					S.fade(thumb, 0.6)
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
			thumbsUp(ps, item)
		end,
	}
end
