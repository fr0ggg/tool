-- ENTUSIASMO (stella O, buff): saltelli dall'entusiasmo e contagi tutta la squadra, come sempre. In piu'
-- attorno al nemico spuntano quattro PON PON saltellanti che tengono tesa una coperta rotonda sotto i suoi
-- piedi: lo festeggiano come un campione, anche se non ha vinto niente! "HIP HIP... URRA'!": tre lanci
-- in aria, ognuno piu' alto (il cerchio e' l'avviso). All'ultimo coriandoli e razzetti, e i pon pon fanno
-- l'inchino: "CHE TIFO, RAGAZZI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local YELLOW = Color3.fromRGB(255, 225, 70)
	local CLOTH = Color3.fromRGB(240, 70, 110)

	local function toss(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or ORANGE
		local c2 = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, c1)
		local L = 3.5
		local st = { P = S.ground(G.pos(e)), y = 0, bow = 0, grow = 0 }
		local blanket = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), color = CLOTH, mat = "Fabric", life = L })
		local star = S.part({ shape = "Cylinder", size = Vector3.new(0.32, 2.4, 2.4), color = c2, mat = "Fabric", life = L })
		local poms = {}
		for i = 1, 4 do
			poms[i] = {
				ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = (i % 2 == 1) and c1 or c2, mat = "Fabric", life = L }),
				stick = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = Color3.fromRGB(250, 250, 250), life = L }),
			}
		end
		S.loop(function(dt, t)
			if not blanket.Parent then
				return false
			end
			local g = st.grow
			local B = st.P + UP * (0.6 + st.y)
			blanket.Size = Vector3.new(0.3, 7 * g + 0.1, 7 * g + 0.1)
			blanket.CFrame = CFrame.new(B) * CFrame.Angles(0, 0, math.pi / 2)
			star.Size = Vector3.new(0.32, 2.4 * g + 0.1, 2.4 * g + 0.1)
			star.CFrame = blanket.CFrame * CFrame.new(0.05, 0, 0)
			for i = 1, 4 do
				local a = i * math.pi / 2 + t * 0.6
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local hop = math.abs(math.sin(t * 9 + i)) * 0.8 * (1 - st.bow)
				local p = st.P + out * 4.4 * g + UP * (1.6 + st.y * 0.6 + hop)
				local cf = CFrame.lookAt(p, Vector3.new(st.P.X, p.Y, st.P.Z)) * CFrame.Angles(-st.bow * 0.9, 0, 0)
				poms[i].ball.CFrame = cf * CFrame.new(0, 0.6, 0)
				poms[i].stick.CFrame = cf * CFrame.new(0, -0.8, -0.3)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.show("confetti", st.P + UP * 3, { c = c1, c2 = c2, n = 10 })
		S.say(st.P + UP * 8, "EVVIVA IL CAMPIONE!", c1, 0.7)
		-- tre lanci: cerchio, la coperta si abbassa (HIP HIP...) e poi lancia (URRA'!)
		local times = { 0.35, 1.15, 1.95 }
		local ups = { 26, 36, 55 }
		local dmg = { 4, 4, 7 }
		for n = 1, 3 do
			local T
			G.after(times[n], function()
				if not (u.alive and blanket.Parent) then
					return
				end
				T = S.ground(e.alive and G.pos(e) or st.P)
				local from = st.P
				S.anim(0.25, function(a)
					st.P = from:Lerp(T, a)
				end)
				S.warn(T, 3.5 + (n == 3 and 1 or 0), 0.6, c)
				S.say(T + UP * 7, (n == 3) and "HIP HIP HIP..." or "HIP HIP...", c2, 0.5)
				S.anim(0.45, function(a)
					st.y = -0.45 * math.sin(a * math.pi / 2)
				end)
			end, "entusiasmo pronti")
			G.after(times[n] + 0.62, function()
				if not (u.alive and blanket.Parent and T) then
					return
				end
				S.anim(0.3, function(a)
					st.y = -0.45 + 2.6 * math.sin(a * math.pi)
				end)
				S.show("label", T + UP * 6, { tx = (n == 3) and "URRAAA'!" or "URRA'!", c = c1, size = 0.9 + n * 0.15 })
				S.hit(u, T, 3.5 + (n == 3 and 1 or 0), dmg[n] * k, { knock = (n == 3) and 14 or 2, up = ups[n], fx = item.fx, bag = bag })
				if n == 3 then
					S.show("confetti", T + UP * 4, { c = c1, c2 = c2, n = 18 })
					S.show("firework", T + UP * 2, { c = c1, c2 = c2, n = 3 })
				end
			end, "entusiasmo urra")
		end
		G.after(3.0, function()
			if not blanket.Parent then
				return
			end
			S.say(st.P + UP * 6, "CHE TIFO, RAGAZZI!", c2, 0.5)
			S.anim(0.3, function(a)
				st.bow = a
			end)
			S.fade(blanket, 0.4)
			S.fade(star, 0.4)
			for i = 1, 4 do
				S.fade(poms[i].ball, 0.45)
				S.fade(poms[i].stick, 0.45)
			end
		end, "entusiasmo inchino")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				toss(ps, item)
			end, "entusiasmo")
		end,
	}
end
