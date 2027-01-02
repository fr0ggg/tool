-- STREGA (stella B): "IH IH IH!" Sotto la scopa le compare un calderone fumante. Gira in volo sopra
-- il nemico (cerchio verde a terra = avviso), inclina il calderone e versa la pozione: SPLASH!
-- Chi era sotto diventa una zucca arancione che rotola via barcollando, poi torna normale.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREW = Color3.fromRGB(120, 230, 60)
	local PUMPKIN = Color3.fromRGB(240, 130, 30)

	local function pumpkin(me, t, from, rec)
		if not (t and t.alive) or (t.pumpkinUntil and G.now() < t.pumpkinUntil) then
			return
		end
		t.pumpkinUntil = G.now() + 2.2
		local away = G.flatDir(from, G.pos(t))
		S.status(t, "confuse", 2, 1, me)
		G.knock(t, away * 55 + UP * 10)
		S.say(G.pos(t) + UP * 3, "ZUCCA!", PUMPKIN, 0.9)
		local ball = S.part({ size = Vector3.new(4.4, 3.8, 4.4), shape = "Ball", color = PUMPKIN, transp = 0.1, mat = "SmoothPlastic", life = 2.6 })
		local stalk = S.part({ size = Vector3.new(0.5, 1.1, 0.5), color = Color3.fromRGB(60, 120, 40), life = 2.6 })
		local roll = 0
		S.loop(function(dt, tt)
			if tt >= 2.2 or not t.alive or not ball.Parent then
				if ball.Parent then
					S.fx("poof", { pos = ball.Position, r = 2.5, c = PUMPKIN })
				end
				S.remove(ball)
				S.remove(stalk)
				return false
			end
			roll = roll + dt * 8
			local p = G.pos(t)
			local cf = S.face(p, away) * CFrame.Angles(-roll, 0, 0)
			ball.CFrame = cf
			stalk.CFrame = cf * CFrame.new(0, 2.2, 0)
			return true
		end, 3)
	end

	local function brew(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BREW)
		S.hold(me, 3.2)
		local P = S.ground(G.pos(t))
		local R = 6
		S.say(model, "IH IH IH!", c, 1.2)
		local pot = S.prop("container", "cauldron", { Color3.fromRGB(40, 40, 50), c }, 2)
		local stream = S.part({ size = Vector3.new(0.6, 1, 0.6), shape = "Cylinder", color = c, neon = true, transp = 1, life = 3 })
		local start = me.pos
		local a0 = math.atan2(start.Z - P.Z, start.X - P.X)
		S.seq({
			{ 0.3, function()
				if me.alive then
					S.warn(P, R, 1.0, c)
				end
			end },
		})
		-- giro in volo sopra il bersaglio, calderone appeso sotto la scopa
		S.anim(2.0, function(a)
			if not (me.alive and model.Parent) then
				return
			end
			local ang = a0 + a * math.pi * 3
			local p = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 6
			me.pos = S.ground(p)
			me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			local hov = me.hover or 8
			local top = me.pos + UP * (hov - 1.2)
			local tilt = 0
			if a > 0.25 and a < 0.7 then
				tilt = math.rad(70)
			end
			if pot.Parent then
				S.place(pot, CFrame.lookAt(top, Vector3.new(P.X, top.Y, P.Z)) * CFrame.Angles(-tilt, 0, 0))
			end
			-- la pozione cola durante l'avviso
			if stream.Parent then
				if tilt > 0 then
					local from = top + G.flatDir(top, P) * 1.2
					local to = S.ground(from)
					local len = math.max(0.5, (from - to).Magnitude)
					stream.Transparency = 0.3
					stream.Size = Vector3.new(len, 0.5, 0.5)
					stream.CFrame = CFrame.new((from + to) / 2) * CFrame.Angles(0, 0, math.pi / 2)
					if math.random() < 0.15 then
						S.fx("poof", { pos = to, r = 1.5, c = c })
					end
				else
					stream.Transparency = 1
				end
			end
		end, function()
			S.remove(stream)
			if pot.Parent then
				S.fade(pot, 0.5)
			end
		end)
		-- SPLASH: chi e' sotto diventa una zucca
		S.seq({
			{ 1.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("blast", { pos = P, r = R, c = c })
				S.show("smoke", P, { c = c, n = 8 })
				local caught = G.targets(me.team, P, R)
				S.hit(me, P, R, 7 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #caught do
					pumpkin(me, caught[i].u, P, rec)
				end
			end },
			{ 2.4, function()
				if me.alive and model.Parent then
					S.say(model, "IH IH IH IH!", c, 1)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 34,
				pause = 3,
				fn = function(me, t)
					return brew(me, t, rec)
				end,
			}
		end,
	}
end
