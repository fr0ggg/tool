-- RAMEN (stella D, potere): dopo il brodo bollente normale, la ciotola fumante sale sopra di te ("SCOTTA!"),
-- vola sopra il nemico piu' vicino (cerchio arancio) e si rovescia: "SPLASH!". Chi e' sotto si ritrova
-- avvolto dagli spaghetti che gli girano attorno a spirale, su e giu', come serpenti gialli. Dalla ciotola
-- cade l'uovo sodo, che rotola via lungo la sua corsia come una palla da bowling e travolge chi trova.
-- Alla fine il vapore copre la vista ai nemici avvolti e tu fai "SLURP!" (un po' di cura).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROTH = Color3.fromRGB(240, 200, 120)
	local NOODLE = Color3.fromRGB(250, 225, 120)
	local HOT = Color3.fromRGB(255, 140, 50)

	local function spill(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or BROTH
		local fxc = G.fxColor(item.fx, HOT)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local R = 4.5 * sz
		local bowl = S.prop("food_dish", "noodlebowl", { c1, item.colors[2] or NOODLE }, 1.8 * sz)
		S.remove(bowl, 3.2)
		local top = G.pos(u) + UP * 4
		S.place(bowl, CFrame.new(top))
		S.say(bowl, "SCOTTA!", fxc, 0.6)
		S.show("smoke", top, { c = Color3.new(1, 1, 1), n = 4, dur = 1 })
		G.after(0.25, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 30)
			local tp = S.ground(e and G.pos(e) or S.front(u, 10, ps.aim))
			local dir = G.flatDir(G.pos(u), tp)
			S.warn(tp, R, 0.8, fxc)
			S.fly(bowl, top, tp + UP * 5, 0.55, 3, function()
				-- si rovescia
				S.anim(0.2, function(a)
					if bowl.Parent then
						S.place(bowl, S.face(tp + UP * 5, dir) * CFrame.Angles(-a * math.pi, 0, 0))
					end
				end)
			end)
			G.after(0.8, function()
				if not u.alive then
					return
				end
				S.show("label", tp + UP * 5, { tx = "SPLASH!", c = fxc })
				S.fx("geyser", { c = c1, pos = tp, r = R })
				local n, list = S.hit(u, tp, R, 6 * k, { knock = 8, slow = 1.6, fx = item.fx, bag = bag })
				-- spaghetti a spirale attorno a chi e' sotto
				for i = 1, math.min(#list, 2) do
					local t = list[i].u
					S.status(t, "sticky", 1.6, 0.6, u)
					S.say(G.pos(t) + UP * 4, "AVVOLTO!", NOODLE, 0.8)
					local coils = {}
					for j = 1, 5 do
						coils[j] = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.3, 0.3), color = NOODLE, life = 1.8 })
					end
					S.anim(1.7, function(a)
						if not t.alive then
							return
						end
						local p = G.pos(t)
						for j = 1, 5 do
							local ang = j * 1.26 + a * 14
							local y = (j - 3) * 0.7 + math.sin(a * 10 + j) * 0.4
							coils[j].CFrame = CFrame.new(p + Vector3.new(math.cos(ang) * 1.3, y, math.sin(ang) * 1.3)) * CFrame.Angles(0, -ang, 0.3)
						end
					end, function()
						for j = 1, 5 do
							S.fade(coils[j], 0.3)
						end
						if t.alive and u.alive then
							S.show("tint", t, { c = Color3.new(1, 1, 1), dur = 1 })
							S.status(t, "blind", 1, 1, u)
						end
					end)
				end
				-- l'uovo rotola lungo la corsia
				local o = G.nearestEnemy(u.team, tp + dir * 10, 12)
				local other = o and not (list[1] and list[1].u == o)
				local goal = S.ground(other and G.pos(o) or (tp + dir * 14))
				local edir = G.flatDir(tp, goal)
				goal = tp + edir * math.max(8, (goal - tp).Magnitude + 3)
				S.warn(S.ground(tp:Lerp(goal, 0.5)), 2.5, 0.6, Color3.new(1, 1, 1))
				S.warn(S.ground(goal), 2.5, 0.6, Color3.new(1, 1, 1))
				local egg = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = Color3.new(1, 1, 1), life = 1.8 })
				local yolk = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8) * sz, color = Color3.fromRGB(255, 190, 30), life = 1.8 })
				local seen = {}
				for i = 1, #list do
					seen[list[i].u] = true
				end
				S.anim(1.2, function(a)
					if not egg.Parent then
						return
					end
					local b = math.max(0, (a - 0.5) * 2)
					local p = S.ground(tp:Lerp(goal, b)) + UP * 0.8
					egg.CFrame = CFrame.new(p) * CFrame.Angles(b * 20, 0, 0)
					yolk.CFrame = egg.CFrame * CFrame.new(0, 0, -0.35 * sz)
					if b > 0 and u.alive then
						S.sweep(u, p - edir * 1.5, p, 1.8, 5 * k, { knock = 35, fx = item.fx, bag = bag }, seen)
					end
				end, function()
					S.fade(egg, 0.3)
					S.fade(yolk, 0.3)
				end)
			end, "ramen splash")
			-- SLURP finale
			G.after(2.7, function()
				if u.alive then
					S.say(u.model, "SLURP!", c1, 0.8)
					G.heal(u, 6, u)
					S.fx("heal", { amt = 6, pos = G.pos(u) + UP * 2 })
				end
			end, "ramen slurp")
		end, "ramen")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			spill(ps, item)
		end,
	}
end
