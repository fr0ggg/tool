-- VAPORETTO (stella N, beam): il getto di vapore che lucida e scotta resta. Al primo uso e poi ogni due,
-- sotto i piedi del nemico si allarga una GOMMA DA MASTICARE rosa spiaccicata: "BLEAH, CHE SCHIFO!", lui
-- resta attaccato. Il vaporetto ti vola accanto, "VAPORE PRONTO!", e la spara col getto bollente
-- "FSSSSS!" per staccarla. La gomma si ammorbidisce, si gonfia in una bollona rosa tutta attorno a lui
-- (il cerchio avvisa) e "PLOP!": scoppia e lo stacca dal pavimento lanciandolo in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local STEAM = Color3.fromRGB(240, 245, 255)

	local function steam(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.gommaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(250, 250, 250)
		local cA = item.colors[2] or Color3.fromRGB(80, 170, 240)
		local c = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local splat = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = PINK, life = L })
		local bub = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = PINK, transp = 1, mat = "Glass", life = L })
		local tank = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.6, 1.6), color = cB, life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cA, life = L })
		local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 0.45, 0.45), color = cA, life = L })
		local jet = S.part({ size = Vector3.new(0.6, 0.6, 1), color = STEAM, neon = true, transp = 1, life = L })
		-- r = raggio della gomma; b = bolla; v = dove sta il vaporetto; puff = sbuffi del getto
		local st = { r = 0.5, b = 0, v = G.pos(u) + UP * 2, jet = false }
		local V = G.pos(u) + side * 3 + UP * 3
		S.loop(function(dt, t)
			if not splat.Parent then
				return false
			end
			splat.Size = Vector3.new(0.2, st.r * 2, st.r * 2)
			splat.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
			if st.b > 0 then
				local wob = 1 + math.sin(t * 20) * 0.04
				bub.Size = Vector3.new(st.b * wob, st.b / wob, st.b * wob)
				bub.CFrame = CFrame.new(P + UP * st.b * 0.4)
			end
			local aim = (P + UP * 1.5 - st.v)
			local cf = CFrame.lookAt(st.v, st.v + aim)
			tank.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			cap.CFrame = cf * CFrame.new(0, 1.4, 0)
			nozzle.CFrame = cf * CFrame.new(0, -0.4, -1.6) * CFrame.Angles(0, math.pi / 2, 0)
			if st.jet then
				local a = st.v + aim.Unit * 2.7
				local b = P + UP * 1.5
				jet.Size = Vector3.new(0.5 + math.sin(t * 40) * 0.2, 0.5, (b - a).Magnitude)
				jet.CFrame = CFrame.lookAt((a + b) / 2, b)
				jet.Transparency = 0.35
			else
				jet.Transparency = 1
			end
			return true
		end, L)
		S.warn(P, 3.5, 0.6, c)
		S.anim(0.6, function(a)
			st.r = 0.5 + 3 * S.ease.out(a)
		end)
		local v0 = st.v
		S.anim(0.6, function(a)
			st.v = v0:Lerp(V, S.ease.out(a))
		end)
		S.seq({
			{ 0.6, function()
				if not (u.alive and splat.Parent) then
					return
				end
				S.show("label", P + UP * 4, { tx = "SPLAT!", c = PINK, size = 0.9 })
				S.say(P + UP * 6, "BLEAH, CHE SCHIFO!", PINK, 0.7)
				local _, list = S.hit(u, P, 3.5, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.6)
				end
				S.warn(P, 3.5, 0.95, c)
				S.show("meter", tank, { tx = "VAPORE", c = cA, dur = 0.5 })
				S.say(tank, "VAPORE PRONTO!", cA, 0.5)
			end },
			{ 1.0, function()
				st.jet = true
				S.show("label", st.v + UP * 2, { tx = "FSSSSS!", c = STEAM, size = 0.9 })
			end },
			{ 1.15, function()
				if u.alive then
					S.show("smoke", P + UP, { c = STEAM, n = 5 })
					S.hit(u, P, 3.5, 2.5 * k, { knock = 0, fx = item.fx, bag = bag })
				end
			end },
			{ 1.5, function()
				if u.alive then
					S.show("smoke", P + UP, { c = STEAM, n = 5 })
					S.hit(u, P, 3.5, 2.5 * k, { knock = 0, fx = item.fx, bag = bag })
				end
				S.warn(P, 5, 0.75, c)
				bub.Transparency = 0.35
				S.anim(0.75, function(a)
					st.b = 2 + 7 * a
					st.r = 3.5 * (1 - a)
				end)
			end },
			{ 1.75, function()
				st.jet = false
			end },
			{ 2.25, function()
				if not (u.alive and splat.Parent) then
					return
				end
				S.show("label", P + UP * 8, { tx = "PLOP!", c = PINK, size = 1.4 })
				S.show("props", P + UP * 3, { c = PINK, n = 10, mode = "ball", size = 0.5 })
				S.fx("pop", { c = PINK, pos = P + UP * 2, r = 5 })
				S.hit(u, P, 5, 7 * k, { knock = 12, up = 16, fx = item.fx, bag = bag })
				S.remove(bub)
				S.fade(splat, 0.3)
				S.fade(tank, 0.6)
				S.fade(cap, 0.6)
				S.fade(nozzle, 0.6)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() < (w.gommaT or 0) then
				return
			end
			steam(ps, item, w)
		end,
	}
end
