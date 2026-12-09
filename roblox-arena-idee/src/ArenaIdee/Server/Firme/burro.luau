-- BURRO (stella J, move): ti spalmi di burro e scivoli via come sempre. In piu' un panetto di burro
-- scivola fino al nemico e si scioglie in una pozza gialla, e sotto compare una PADELLA gigante che si
-- arroventa: "SFRIIII!", il nemico sfrigola e rallenta (il cerchio e' l'avviso). Poi "SALTA IN
-- PADELLA!": la padella da' il colpo di polso e lo lancia in aria come una frittata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BUTTER = Color3.fromRGB(255, 235, 140)
	local PAN = Color3.fromRGB(40, 40, 45)
	local HOT = Color3.fromRGB(255, 120, 40)

	local function fry(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cB = item.colors[1] or BUTTER
		local c = G.fxColor(item.fx, HOT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local R = 4 * sz
		local pat = S.part({ size = Vector3.new(1.6, 1, 2.4) * sz, color = cB, mat = "SmoothPlastic", life = 3.4 })
		S.fly(pat, G.pos(u) + UP, P + UP * 0.6, 0.45, 1, nil)
		S.say(pat, "SCIVOLO!", cB, 0.5)
		local st = { tilt = 0, y = 0.25, heat = 0 }
		local pan, rim, handle, puddle
		local function draw()
			if not pan.Parent then
				return false
			end
			-- cardine sul bordo vicino al manico: la padella ruota attorno a quello
			local hinge = S.face(P - d * R + UP * st.y, d) * CFrame.Angles(st.tilt, 0, 0)
			local mid = hinge * CFrame.new(0, 0, -R)
			pan.CFrame = mid * CFrame.Angles(0, 0, math.pi / 2)
			rim.CFrame = mid * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			handle.CFrame = hinge * CFrame.new(0, 0.3, 2.2 * sz)
			puddle.CFrame = mid * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			pan.Color = PAN:Lerp(HOT, st.heat * 0.6)
			return true
		end
		G.after(0.5, function()
			if not u.alive then
				return
			end
			S.remove(pat)
			pan = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2 * R, 2 * R), color = PAN, mat = "Metal", life = 3 })
			rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2 * R + 0.6, 2 * R + 0.6), color = PAN, mat = "Metal", transp = 0.5, life = 3 })
			handle = S.part({ size = Vector3.new(0.7, 0.4, 4.4 * sz), color = Color3.fromRGB(90, 50, 25), mat = "Wood", life = 3 })
			puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2 * R - 1, 2 * R - 1), color = cB, transp = 0.2, life = 3 })
			S.loop(function()
				return draw()
			end, 3)
			S.warn(P, R, 1.6, c)
			S.say(P + UP * 4, "SFRIIII!", HOT, 1)
			S.anim(1, function(a)
				st.heat = a
			end)
			S.show("smoke", P + UP, { c = Color3.fromRGB(230, 230, 230), n = 5, r = R * 0.6 })
		end, "burro padella")
		S.seq({
			{ 1.1, function()
				if u.alive then
					S.show("label", P + UP * 5, { tx = "SFRIGOLA!", c = HOT, size = 0.8 })
					S.hit(u, P, R, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				end
			end },
			{ 1.6, function()
				if u.alive then
					S.hit(u, P, R, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
					S.warn(P, R, 0.6, cB)
					S.say(P + UP * 6, "SALTA IN PADELLA!", cB, 0.7)
				end
			end },
			{ 2.2, function()
				if not (u.alive and pan and pan.Parent) then
					return
				end
				S.anim(0.25, function(a)
					st.tilt = 0.9 * math.sin(a * math.pi)
					st.y = 0.25 + 2.5 * math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 7, { tx = "HOP!", c = cB, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "cube", c = cB, n = 6, size = 0.5 })
				S.hit(u, P, R + 0.4, 7 * k, { knock = 10, up = 34, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				if pan and pan.Parent then
					S.fade(pan, 0.4)
					S.fade(rim, 0.4)
					S.fade(handle, 0.4)
					S.fade(puddle, 0.4)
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
			G.after(0.15, function()
				fry(ps, item)
			end, "burro")
		end,
	}
end
