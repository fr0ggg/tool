-- POLVERE DI FATA (stella E, potere): il volo normale resta. In piu' una nuvoletta rosa ti piove addosso e ti
-- spuntano due alucce trasparenti che sbattono. Per tre volte un cerchio di brillantini si accende sotto il
-- nemico vicino e le ali fanno "FRRR!": un salto a mezz'aria e una pioggia di brillantini che punge e rende
-- di nuovo visibile chi si nasconde. Al terzo battito "PUFF!": chi e' nella nuvola resta a fluttuare per aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 210)
	local GOLD = Color3.fromRGB(255, 215, 90)

	-- i brillantini mostrano chi e' invisibile vicino a te
	local function reveal(u, pos, c)
		local list = S.targets(u.team, pos, 16)
		for i = 1, #list do
			local e = list[i].u
			if e.buffs then
				for j = 1, #e.buffs do
					if e.buffs[j].stat == "invis" then
						e.buffs[j].t = G.now()
						S.show("tint", e, { c = c, dur = 1 })
						S.say(e.model or G.pos(e), "TI VEDO!", c, 0.9)
					end
				end
			end
		end
	end

	local function sprinkle(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or PINK
		local gc = G.fxColor(item.fx, item.colors[2] or GOLD)
		S.fx("cloud", { c = c, pos = G.pos(u) + UP * 5, r = 3, time = 0.9 })
		S.show("sparkle", u, { c = c, c2 = gc, n = 18 })
		local wings = {}
		for i = 1, 2 do
			wings[i] = S.part({ size = Vector3.new(0.08, 2.4, 1.5), color = Color3.fromRGB(220, 240, 255), mat = "Glass", transp = 0.55, life = 4.6 })
		end
		local beat = { t = 0 }
		S.loop(function(dt, t)
			if not (u.alive and u.root and wings[1].Parent) or t > 4.4 then
				return false
			end
			local speed = (G.now() < beat.t) and 40 or 12
			local flap = math.sin(t * speed) * 0.6
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				wings[i].CFrame = u.root.CFrame * CFrame.new(s * 0.5, 1, 0.8) * CFrame.Angles(0, s * (0.5 + flap), 0) * CFrame.new(s * 0.8, 0, 0.3) * CFrame.Angles(0, math.pi / 2, s * 0.3)
			end
			return true
		end, 5)
		for n = 1, 3 do
			local last = (n == 3)
			local R = last and 9 or 7
			local at
			S.seq({
				{ 0.4 + (n - 1) * 1.0, function()
					if not (u.alive and u.root) then
						return
					end
					-- i brillantini cadono sul nemico vicino (o sotto di te)
					local e = S.enemy(u, 20)
					at = S.ground(e and G.pos(e) or G.pos(u))
					S.warn(at, R * 0.7, 0.6, gc)
				end },
				{ 1.0 + (n - 1) * 1.0, function()
					if not (u.alive and u.root and at) then
						return
					end
					beat.t = G.now() + 0.35
					S.show("label", G.pos(u) + UP * 4, { tx = last and "PUFF!" or "FRRR!", c = c, size = last and 1.2 or 0.8 })
					G.motion(u, "impulse", UP * 40)
					S.show("glyphs", at + UP * 2, { tx = "*+", c = gc, n = 6, mode = "rain" })
					S.fx("pulse", { c = c, pos = at + UP * 0.5, r = R * 0.7 })
					local _, list = S.hit(u, at, R * 0.7, (last and 6 or 4) * k, { knock = last and 5 or 18, fx = item.fx, bag = bag })
					reveal(u, at, gc)
					if last then
						S.fx("cloud", { c = c, pos = at + UP * 2, r = R, time = 1.2 })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "lift", 1.3, 1, u)
							S.hitOne(u, list[i].u, 0, { knock = 0, up = 35, bag = bag })
						end
					end
				end },
			})
		end
		S.seq({
			{ 4.0, function()
				for i = 1, 2 do
					if wings[i].Parent then
						S.fade(wings[i], 0.5)
					end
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
			sprinkle(ps, item)
		end,
	}
end
