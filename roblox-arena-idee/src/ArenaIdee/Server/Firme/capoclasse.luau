-- CAPOCLASSE (stella P, summon): il primo della classe ti segue e ti medica coi cerotti, come sempre. Ma
-- quando vede un nemico non resiste: alza la mano, "IO! IO! LO SO!", e il braccio si allunga come
-- un'antenna telescopica, sempre piu' su, con la mano che si sbraccia. Sotto il nemico si accende il
-- cerchio... e la mano gli cala addosso di colpo: "RISPOSTA ESATTA!". Per premio gli spunta sopra una
-- stellina d'oro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 100, 220)
	local SKIN = Color3.fromRGB(240, 200, 160)
	local GOLD = Color3.fromRGB(255, 210, 60)

	local function answer(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or BLUE
		local c = G.fxColor(item.fx, cA)
		local h = S.height(model)
		local f = G.flatDir(me.pos, G.pos(t))
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-f.Z, 0, f.X)
		local L = 2.6
		S.hold(me, 2.2)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(170), 0, 0), 0.2)
		S.say(model, "IO! IO! LO SO!", cA, 0.8)
		local arm = S.part({ size = Vector3.new(0.6, 0.6, 1), color = cA, life = L })
		local hand = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SKIN, life = L })
		local st = { len = 0.5, dir = UP, wave = 1, P = nil }
		S.loop(function(dt, tt)
			if not (arm.Parent and model.Parent) then
				return false
			end
			local sh = me.pos + UP * (h * 0.4) + side * 0.9
			local dv = (st.dir + side * (math.sin(tt * 14) * 0.15 * st.wave)).Unit
			local tip = sh + dv * st.len
			arm.Size = Vector3.new(0.6, 0.6, math.max(0.2, st.len))
			arm.CFrame = CFrame.lookAt((sh + tip) / 2, tip)
			hand.CFrame = CFrame.new(tip)
			return true
		end, L)
		-- il braccio si allunga verso l'alto e si sbraccia
		S.anim(0.5, function(a)
			st.len = 0.5 + 7.5 * S.ease.back(a)
		end)
		S.seq({
			{ 0.45, function()
				if not (t.alive and S.alive(rec)) then
					return
				end
				st.P = S.ground(G.pos(t))
				S.warn(st.P, 3.2, 0.75, c)
				S.say(hand, "IO! IO! IO!", cA, 0.5)
			end },
			{ 1.0, function()
				if not st.P then
					return
				end
				local sh = me.pos + UP * (h * 0.4) + side * 0.9
				local B = st.P + UP * 1.2
				local to = B - sh
				local len0 = st.len
				st.wave = 0
				S.anim(0.2, function(a)
					st.dir = UP:Lerp(to.Unit, a).Unit
					st.len = len0 + (to.Magnitude - len0) * a
				end, function()
					if not S.alive(rec) then
						return
					end
					S.show("label", st.P + UP * 5, { tx = "RISPOSTA ESATTA!", c = cA, size = 1.1 })
					S.hit(me, st.P, 3.2, 7 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = rec })
					local star = S.part({ size = Vector3.new(1.4, 1.4, 0.3), color = GOLD, neon = true, life = 1.2, cf = CFrame.new(st.P + UP * 6) * CFrame.Angles(0, 0, math.pi / 4) })
					S.spin(star, 2, 1)
					S.show("sparkle", st.P + UP * 6, { c = GOLD, n = 8 })
				end)
			end },
			{ 1.6, function()
				local len0 = st.len
				S.anim(0.3, function(a)
					st.len = len0 * (1 - a) + 0.2
				end, function()
					S.remove(arm)
					S.remove(hand)
				end)
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 22,
				pause = 2,
				fn = function(me, t)
					return answer(me, t, rec)
				end,
			}
		end,
	}
end
