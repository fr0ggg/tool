-- MEDUSA (stella D, trappola): una medusa enorme fluttua a mezz'aria ("BLUB... BLUB...") e scivola piano verso
-- il nemico, con sei tentacoli luminosi che ondeggiano. Due volte il cerchio si accende sotto di lei e i
-- tentacoli si allargano di scatto: "BZZZT!", chi e' dentro prende la scossa e balla a scatti. Poi si chiude
-- come un ombrello e si abbassa... e con una spinta schizza in alto: tutti i nemici sotto volano su.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 170, 220)
	local LILAC = Color3.fromRGB(190, 150, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.7, 1.8)
			local c = G.fxColor(item.fx, item.colors[2] or LILAC)
			local jelly = S.model(item, { height = 4 * sz })
			rec.model = jelly
			local tent = {}
			for i = 1, 6 do
				tent[i] = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.3, 0.3), color = c, neon = true, transp = 0.3, life = 7.2 })
			end
			local st = { pos = S.ground(spot + (dir or S.dir(u)) * 3), goal = nil, hover = 4.5, spread = 0.25, len = 3 * sz, glow = 0.3 }
			S.loop(function(dt, t)
				if not (S.alive(rec) and jelly.Parent) then
					return false
				end
				if st.goal then
					local d = Vector3.new(st.goal.X - st.pos.X, 0, st.goal.Z - st.pos.Z)
					if d.Magnitude > 0.5 then
						st.pos = S.ground(st.pos + d.Unit * math.min(d.Magnitude, 9 * dt))
					end
				end
				local base = st.pos + UP * (st.hover + math.sin(t * 2.2) * 0.5)
				S.place(jelly, CFrame.new(base) * CFrame.Angles(0, t * 0.6, 0))
				for i = 1, 6 do
					local a = i * math.pi / 3 + t * 0.6
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					local sway = math.sin(t * 4 + i) * 0.15
					local tdir = (-UP * math.cos(st.spread + sway) + out * math.sin(st.spread + sway)).Unit
					local root = base + UP * (1.2 * sz) + out * 0.6 * sz
					local L = st.len
					tent[i].Size = Vector3.new(L, 0.3, 0.3)
					tent[i].CFrame = CFrame.lookAt(root + tdir * L / 2, root + tdir * L) * CFrame.Angles(0, math.pi / 2, 0)
					tent[i].Transparency = st.glow
				end
				return true
			end, 7)
			S.say(jelly, "BLUB... BLUB...", PINK, 1.2)
			local shocked = {}
			local function sting()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.15, function(a)
					st.spread = 0.25 + 1.1 * a
					st.len = (3 + 4 * a) * sz
					st.glow = 0.3 * (1 - a)
				end)
				S.show("label", st.pos + UP * 6, { tx = "BZZZT!", c = c })
				S.show("bolt", st.pos, { c = c })
				local _, list = S.hit(u, st.pos, 6.5 * sz, 5 * k, { knock = 5, stun = 0.6, fx = item.fx, bag = rec })
				for j = 1, #(list or {}) do
					local t = list[j].u
					shocked[t] = true
					S.show("glyphs", t, { tx = "ZZT", c = c, n = 4, mode = "spin", dur = 0.8 })
					-- balla a scatti
					S.anim(0.8, function(a)
						if t.alive and t.isNpc then
							local q = math.floor(a * 8) * 1.7
							t.facing = Vector3.new(math.cos(q), 0, math.sin(q))
						end
					end)
				end
				S.seq({ { 0.4, function()
					S.anim(0.3, function(a)
						st.spread = 1.35 - 1.1 * a
						st.len = (7 - 4 * a) * sz
						st.glow = 0.3 * a
					end)
				end } })
			end
			local function aimWarn(time)
				local e = S.enemy(u, 45)
				if e then
					st.goal = S.ground(G.pos(e))
				end
				S.warn(st.pos, 6.5 * sz, time, c)
				-- durante l'avviso sta ferma (il cerchio non si sposta)
				local g = st.goal
				st.goal = nil
				return g
			end
			local nextGoal
			S.seq({
				{ 0.3, function()
					local e = S.enemy(u, 45)
					st.goal = e and S.ground(G.pos(e)) or S.ground(st.pos + (dir or S.dir(u)) * 8)
				end },
				{ 1.3, function() nextGoal = aimWarn(0.7) end },
				{ 2.0, function() sting(); st.goal = nextGoal end },
				{ 2.9, function() nextGoal = aimWarn(0.7) end },
				{ 3.6, function() sting(); st.goal = nextGoal end },
				-- si chiude come un ombrello e si abbassa
				{ 4.4, function()
					if not S.alive(rec) then
						return
					end
					st.goal = nil
					S.say(jelly, "...", PINK, 0.8)
					S.warn(st.pos, 8 * sz, 0.8, PINK)
					S.anim(0.7, function(a)
						st.spread = 0.25 - 0.2 * a
						st.hover = 4.5 - 2.5 * a
					end)
				end },
				{ 5.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.35, function(a)
						st.hover = 2 + 9 * S.ease.out(a)
					end)
					S.show("ring", st.pos + UP * 0.5, { c = PINK, r = 8 * sz, n = 2 })
					local _, list = S.hit(u, st.pos, 8 * sz, 6 * k, { knock = 10, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						local t = list[j].u
						G.knock(t, UP * (shocked[t] and 95 or 55))
						if shocked[t] then
							S.show("label", G.pos(t) + UP * 4, { tx = "SU!", c = PINK })
						end
					end
				end },
				{ 6.2, function()
					if jelly.Parent then
						S.fade(jelly, 0.6)
					end
					for i = 1, 6 do
						if tent[i].Parent then
							S.fade(tent[i], 0.5)
						end
					end
				end },
			})
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.remove(rec.model, 0.7)
			end
		end,
	}
end
