-- SPALLINE (stella R, move): la spallata larghissima che manda tutti a gambe all'aria resta. In piu' le tue
-- SPALLINE imbottite si staccano, volano dal nemico e gli si posano sulle spalle: adesso e' larghissimo
-- anche lui, "TROPPO LARGO!", e si muove a fatica. Le spalline si gonfiano sempre di piu' (il cerchio e'
-- l'avviso)... e poi fanno spallucce da sole: "BOH!", un'alzata di spalle cosi' forte che lo lancia in aria.
-- Le spalline cadono a terra e si sgonfiano: "PFFF...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(235, 60, 160)
	local GOLD = Color3.fromRGB(240, 200, 80)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or FUCHSIA
		local c2 = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local pads = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			pads[i] = {
				s = s,
				cush = S.part({ size = Vector3.new(2.4, 0.9, 2.6), color = c1, mat = "Fabric", life = L }),
				roll = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.3, 1.3), color = c1, mat = "Fabric", life = L }),
				trim = S.part({ size = Vector3.new(0.25, 0.5, 2.7), color = c2, neon = true, life = L }),
				pos = u.root.Position + side * s * 1.4 + UP * 1.5,
			}
		end
		-- sc = gonfiore, tilt = spallucce (rotazione verso l'alto delle spalline)
		local st = { sc = 1, tilt = 0 }
		S.loop(function(dt, t)
			if not pads[1].cush.Parent then
				return false
			end
			for i = 1, 2 do
				local pd = pads[i]
				local cf = CFrame.lookAt(pd.pos, pd.pos + d) * CFrame.Angles(0, 0, pd.s * st.tilt)
				local sc = st.sc
				pd.cush.Size = Vector3.new(2.4 * sc, 0.9 * sc, 2.6 * sc)
				pd.cush.CFrame = cf
				pd.roll.Size = Vector3.new(2.6 * sc, 1.3 * sc, 1.3 * sc)
				pd.roll.CFrame = cf * CFrame.new(pd.s * 1.2 * sc, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
				pd.trim.CFrame = cf * CFrame.new(pd.s * 1.9 * sc, -0.2, 0)
			end
			return true
		end, L)
		S.say(u.root, "VOLATE, SPALLINE!", c1, 0.6)
		for i = 1, 2 do
			local pd = pads[i]
			local from = pd.pos
			local to = P + side * pd.s * 1.9 + UP * 4.6
			S.anim(0.6, function(a)
				pd.pos = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
			end)
		end
		S.warn(P, 3.8, 1.6, c)
		S.seq({
			{ 0.6, function()
				S.say(P + UP * 8, "TROPPO LARGO!", c2, 0.7)
				S.status(e, "slow", 1.6)
				S.anim(0.9, function(a)
					st.sc = 1 + 0.8 * a + 0.08 * math.sin(a * 30)
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "BOH!", c = c1, size = 1.4 })
				S.anim(0.15, function(a)
					st.tilt = 0.6 * a
					for i = 1, 2 do
						pads[i].pos = P + side * pads[i].s * 1.9 + UP * (4.6 + 2.5 * a)
					end
				end)
				S.fx("pulse", { c = c, pos = P + UP * 4, r = 3.5 })
				S.hit(u, P, 3.8, 10 * k, { knock = 4, up = 40, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				st.tilt = 0
				for i = 1, 2 do
					local pd = pads[i]
					local from = pd.pos
					local to = S.ground(P + side * pd.s * 4) + UP * 0.6
					S.anim(0.4, function(a)
						pd.pos = from:Lerp(to, a * a)
					end)
				end
			end },
			{ 2.35, function()
				S.say(P + UP * 4, "PFFF...", c2, 0.5)
				S.anim(0.4, function(a)
					st.sc = 1.8 - 1.4 * a
				end)
			end },
			{ 2.75, function()
				for i = 1, 2 do
					S.fade(pads[i].cush, 0.2)
					S.fade(pads[i].roll, 0.2)
					S.fade(pads[i].trim, 0.2)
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
			G.after(0.25, function()
				go(ps, item)
			end, "spalline")
		end,
	}
end
