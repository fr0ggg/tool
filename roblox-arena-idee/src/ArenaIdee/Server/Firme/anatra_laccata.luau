-- ANATRA LACCATA (stella T, summon): l'anatra laccata torna a volare e ti aiuta dall'alto, come sempre. Ogni
-- tanto pero' si ferma in aria: "UNA MANO DI LACCA!". Un pennellone d'ambra vola giu' e dipinge per terra una
-- spirale lucidissima attorno al nemico (il cerchio e' l'avviso): "LUCIDO!", e lui comincia a scivolare. Poi
-- l'anatra sbatte le ali, "FLAP FLAP!", e il ventaccio lo fa pattinare via sul pavimento laccato: "WHEEE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AMBER = Color3.fromRGB(205, 120, 40)
	local GLOSS = Color3.fromRGB(240, 165, 60)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local N = 8

	local function glaze(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or AMBER
		local c = G.fxColor(item.fx, GLOSS)
		local P = S.ground(G.pos(t))
		local M = me.pos
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local L = 3.2
		S.hold(me, 2.8)
		S.say(me.model, "UNA MANO DI LACCA!", cA, 0.9)
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.35, 0.35), color = WOOD, life = L })
		local brush = S.part({ size = Vector3.new(1.4, 0.9, 0.5), color = cA, life = L })
		local dots = {}
		for i = 1, N do
			dots[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.4, 2.4), color = GLOSS, mat = "Glass", transp = 1, life = L })
		end
		-- pos = punta del pennello; nella spirale lascia una macchia lucida ogni tanto
		local st = { pos = M, gone = false }
		S.loop(function(dt, tt)
			if st.gone or not brush.Parent then
				return false
			end
			local p = st.pos
			brush.CFrame = CFrame.new(p + UP * 0.45) * CFrame.Angles(0, tt * 4, 0)
			handle.CFrame = CFrame.new(p + UP * 2) * CFrame.Angles(0, tt * 4, math.pi / 2)
			return true
		end, L)
		S.warn(P, 3.8, 1.0, c)
		S.anim(0.3, function(a)
			st.pos = M:Lerp(P + d * -3.5, a) + UP * math.sin(a * math.pi) * 2
		end, function()
			local placed = 0
			S.anim(0.65, function(a)
				local an = a * math.pi * 4 + math.atan2(-d.Z, -d.X)
				local r = 3.5 - 2.6 * a
				st.pos = P + Vector3.new(math.cos(an), 0, math.sin(an)) * r
				local want = math.floor(a * N + 0.5)
				while placed < want and placed < N do
					placed = placed + 1
					dots[placed].CFrame = CFrame.new(st.pos + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
					dots[placed].Transparency = 0.15
				end
			end)
		end)
		local lk = { Q = P }
		S.seq({
			{ 1.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("sparkle", P + UP * 1, { c = GLOSS, n = 14 })
				S.show("label", P + UP * 6, { tx = "LUCIDO!", c = GLOSS, size = 1.1 })
				S.hit(me, P, 3.8, 5 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
				S.fly(brush, st.pos, me.pos, 0.4, 3)
				st.gone = true
				S.fade(handle, 0.3)
			end },
			{ 1.3, function()
				if not me.model then
					return
				end
				S.say(me.model, "FLAP FLAP!", cA, 0.7)
				S.warn(P, 3.8, 0.7, c)
				S.anim(0.7, function(a)
					local f = math.sin(a * math.pi * 8)
					S.pose(me.model, "WingL", CFrame.Angles(0, 0, 0.9 * f), 0.05)
					S.pose(me.model, "WingR", CFrame.Angles(0, 0, -0.9 * f), 0.05)
				end)
			end },
			{ 2.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.fx("cone", { c = Color3.fromRGB(235, 240, 255), dir = d, from = me.pos, range = 12 })
				S.show("label", P + UP * 7, { tx = "WHEEE!", c = cA, size = 1.3 })
				local n, list = S.hit(me, P - d * 1.5, 3.8, 7 * k, { knock = 34, up = 6, fx = item.fx, bag = rec })
				for i = 1, n do
					S.status(list[i].u, "confuse", 1)
				end
			end },
			{ 2.5, function()
				if me.model then
					S.pose(me.model, "WingL", CFrame.new(), 0.2)
					S.pose(me.model, "WingR", CFrame.new(), 0.2)
				end
				S.fade(brush, 0.3)
				for i = 1, N do
					S.fade(dots[i], 0.5)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.6,
				fn = function(me, t)
					return glaze(me, t, rec)
				end,
			}
		end,
	}
end
