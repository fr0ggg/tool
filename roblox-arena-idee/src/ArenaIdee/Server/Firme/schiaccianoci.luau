-- SCHIACCIANOCI (stella F, evocazione): il soldatino di legno afferra come sempre. Ogni tanto si mette
-- sull'attenti, spalanca la mascella "UNA NOCE!" e sputa i due mezzi gusci di una noce gigante: volano
-- ai lati del nemico e si chiudono su di lui "CLAC!" (cerchio d'avviso), lasciandolo bloccato dentro.
-- Il soldatino marcia fino alla noce battendo i denti, il guscio trema... e "CRAC!": si spacca in pezzi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(150, 100, 55)

	local function crack(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 60))
		local gold = item.colors[3] or Color3.fromRGB(255, 200, 60)
		local at = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, at)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.hold(me, 3)
		me.facing = dir
		S.say(model, "UNA NOCE!", gold, 0.9)
		S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.15)
		S.warn(at, 3.5, 0.9, c)
		local mouth = me.pos + UP * (S.height(model) * 0.8) + dir
		local halves = {}
		for i = 1, 2 do
			local sgn = (i == 1) and 1 or -1
			local h = S.part({ shape = "Ball", size = Vector3.new(3.2, 5.4, 5.4), cf = CFrame.new(mouth), color = SHELL, mat = "Wood", life = 3.2 })
			halves[i] = { p = h, sgn = sgn }
			S.fly(h, mouth, at + UP * 2.7 + side * (sgn * 4), 0.55, 4)
		end
		local function shut(gap, wob)
			for i = 1, 2 do
				local hv = halves[i]
				if hv.p.Parent then
					hv.p.CFrame = S.face(at + UP * 2.7 + side * (hv.sgn * gap), side) * CFrame.Angles(0, math.pi / 2, wob)
				end
			end
		end
		S.seq({
			{ 0.6, function()
				S.anim(0.3, function(a)
					shut(4 - 2.8 * S.ease.back(a), 0)
				end)
			end },
			{ 0.9, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", at + UP * 6, { tx = "CLAC!", c = SHELL })
				S.hit(me, at, 3.5, 4 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
				S.pose(model, "Jaw", CFrame.new(), 0.15)
				-- marcia fino alla noce battendo i denti
				local from = me.pos
				local goal = S.ground(at - dir * 4)
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = from:Lerp(goal, a)
						me.facing = dir
					end
				end)
				for i = 0, 3 do
					S.seq({ { i * 0.14, function()
						if model.Parent then
							S.pose(model, "Jaw", CFrame.Angles(math.rad((i % 2 == 0) and 25 or 0), 0, 0), 0.07)
						end
					end } })
				end
			end },
			-- il guscio trema (secondo avviso)
			{ 1.4, function()
				S.warn(at, 4, 0.6, c)
				S.say(model, "TIC TIC TIC...", gold, 0.6)
				S.anim(0.6, function(a)
					shut(1.2, math.sin(a * 50) * 0.08)
				end)
			end },
			{ 2.05, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", at + UP * 6, { tx = "CRAC!", c = gold })
				S.show("props", at + UP * 2, { c = SHELL, n = 10, mode = "wedge" })
				S.shake(at, 1.2)
				S.hit(me, at, 4, 9 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
				for i = 1, 2 do
					local hv = halves[i]
					if hv.p.Parent then
						local from = hv.p.Position
						S.fly(hv.p, from, S.ground(from + side * (hv.sgn * 7)) + UP, 0.5, 4, function()
							S.fade(hv.p, 0.4)
						end, 1)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3,
				fn = function(me, t)
					return crack(me, t, rec)
				end,
			}
		end,
	}
end
