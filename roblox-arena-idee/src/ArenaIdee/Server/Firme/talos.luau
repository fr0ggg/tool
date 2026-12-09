-- TALOS (stella I, evocazione): il gigante di bronzo diventa rovente e combatte come sempre. Ogni tanto
-- pesta il tallone: "TINC!", il chiodo di bronzo salta via e dalla caviglia esce un fiume di BRONZO FUSO
-- che corre per terra lungo la striscia arancione fino al nemico. Li' il bronzo si alza in sei lastre
-- e lo chiude in uno stampo ("FUSIONE!"). Talos batte le mani, "CLANG!": lo stampo va in pezzi
-- e chi era dentro viene sbalzato via, bruciacchiato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MOLTEN = Color3.fromRGB(255, 130, 30)
	local BRONZE = Color3.fromRGB(190, 120, 55)
	local N = 8
	local M = 6

	local function cast(me, t, rec)
		local model = me.model
		if me.fusione or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local hot = G.fxColor(item.fx, item.colors[3] or MOLTEN)
		local bronze = item.colors[1] or BRONZE
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = d:Cross(UP)
		local D = math.max(4, Vector3.new(P.X - O.X, 0, P.Z - O.Z).Magnitude)
		me.fusione = true
		S.hold(me, 3.2)
		me.facing = d
		S.pose(model, "LegR", CFrame.Angles(math.rad(50), 0, 0), 0.25)
		S.say(model, "BRONZO FUSO!", hot, 1)
		S.show("tint", model, { c = hot, dur = 2.6 })
		local lane = S.part({ size = Vector3.new(2.4, 0.1, D), cf = S.face(O + d * (D / 2) + UP * 0.07, d), color = hot, neon = true, transp = 0.6, life = 1.6 })
		S.warn(P, 3.5, 1.2, hot)
		local river = {}
		for i = 1, N do
			river[i] = S.part({ size = Vector3.new(1.4, 0.25, D / N + 0.4), color = hot, neon = true, transp = 1, life = 3.4 })
		end
		local slabs = {}
		for i = 1, M do
			slabs[i] = S.part({ size = Vector3.new(2.4, 6, 0.6), color = bronze, mat = "Metal", transp = 1, life = 3.4 })
		end
		local function slabAt(i, rise, out)
			local a = i * math.pi * 2 / M
			local v = Vector3.new(math.cos(a), 0, math.sin(a))
			local p = P + v * (2.2 + out) + UP * (6 * rise - 3)
			slabs[i].CFrame = CFrame.lookAt(p, p + v)
		end
		for i = 1, M do
			slabAt(i, 0, 0)
		end
		S.seq({
			{ 0.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "LegR", CFrame.new(), 0.1)
				S.shake(O, 0.3)
				local heel = O + UP * 1 - d * 1
				S.show("label", heel + UP * 3, { tx = "TINC!", c = bronze, size = 0.8 })
				local nail = S.part({ size = Vector3.new(0.3, 1.2, 0.3), color = bronze, mat = "Metal", life = 1 })
				S.fly(nail, heel, S.ground(heel - d * 4 + side * 2) + UP * 0.3, 0.6, 4, nil, 3)
				-- il fiume di bronzo corre fino al nemico, serpeggiando un po'
				local shown = 0
				S.anim(0.55, function(a)
					local n = math.min(N, math.floor(a * N) + 1)
					for i = shown + 1, n do
						local p = O + d * ((i - 0.5) * D / N) + side * (math.sin(i * 1.7) * 0.6) + UP * 0.15
						river[i].CFrame = S.face(p, d)
						river[i].Transparency = 0.05
						if i % 3 == 0 then
							S.show("smoke", p, { c = Color3.fromRGB(80, 70, 60), n = 1 })
						end
					end
					shown = n
				end)
			end },
			{ 0.9, function()
				if me.alive and S.alive(rec) then
					S.line(me, O + d * 2, P, 1.4, 2 * k, { knock = 0, burn = 1.2, fx = item.fx, bag = rec })
				end
			end },
			{ 1.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 8, { tx = "FUSIONE!", c = hot, size = 1.2 })
				S.hit(me, P, 3, 6 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
				for i = 1, M do
					slabs[i].Transparency = 0
				end
				S.anim(0.3, function(a)
					for i = 1, M do
						if slabs[i].Parent then
							slabAt(i, S.ease.back(a), 0)
						end
					end
				end)
				S.pose(model, "ArmL", CFrame.Angles(0, 0, math.rad(-70)), 0.4)
				S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(70)), 0.4)
				S.warn(P, 4.5, 0.7, hot)
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmL", CFrame.Angles(0, 0, math.rad(20)), 0.12)
				S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(-20)), 0.12)
				S.show("label", P + UP * 8, { tx = "CLANG!", c = bronze, size = 1.3 })
				S.fx("boom", { c = hot, pos = P + UP * 2, r = 4.5 })
				S.hit(me, P, 4.5, 9 * k, { knock = 30, up = 20, burn = 1.5, fx = item.fx, bag = rec })
				S.anim(0.5, function(a)
					for i = 1, M do
						if slabs[i].Parent then
							slabAt(i, 1 - a * 0.6, a * 6)
							slabs[i].Transparency = a
						end
					end
				end)
				for i = 1, N do
					S.fade(river[i], 0.8)
				end
				S.remove(lane)
			end },
			{ 2.6, function()
				if model.Parent then
					S.pose(model, "ArmL", CFrame.new(), 0.3)
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
				me.fusione = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3,
				next = G.now() + 0.3,
				fn = function(me, t)
					return cast(me, t, rec)
				end,
			}
		end,
	}
end
