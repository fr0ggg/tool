-- TARGA (stella K, lancio): la targa-frisbee che rimbalza da un nemico all'altro resta. Al primo lancio e
-- poi ogni quarto le targhe diventano DUE, come quella davanti e quella dietro di una macchina: una dice
-- "ZIP!" e l'altra "ZAP!". Volano girando ai due lati del nemico e si avvicinano piano piano (il cerchio
-- e' l'avviso)... poi "CLANG!": lo prendono in mezzo come un panino e lo fanno saltare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local BLUE = Color3.fromRGB(40, 70, 190)
	local BOLT = Color3.fromRGB(190, 190, 200)

	local function pair(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.6
		local plates = {}
		for i = 1, 2 do
			local pl = {}
			pl.body = S.part({ size = Vector3.new(3.4 * sz, 1.2 * sz, 0.2), color = cW, mat = "Metal", life = L })
			pl.band = S.part({ size = Vector3.new(0.5 * sz, 1.2 * sz, 0.24), color = cB, life = L })
			pl.bolt = S.part({ shape = "Ball", size = Vector3.new(0.25, 0.25, 0.25), color = BOLT, mat = "Metal", life = L })
			pl.sgn = (i == 1) and 1 or -1
			plates[i] = pl
		end
		-- st.r = distanza delle targhe dal nemico, st.fly = 0..1 volo dalla tua mano, st.spin = rotazione in volo
		local st = { r = 5, fly = 0, spin = 0, y = 3 }
		local H0 = G.pos(u) + UP * 2
		S.loop(function(dt)
			if st.done then
				return false
			end
			for i = 1, 2 do
				local pl = plates[i]
				local goal = P + side * (st.r * pl.sgn) + UP * st.y
				local p = H0:Lerp(goal, st.fly) + UP * 4 * math.sin(st.fly * math.pi)
				local cf = CFrame.lookAt(p, p - side * pl.sgn) * CFrame.Angles(0, 0, st.spin * pl.sgn)
				pl.body.CFrame = cf
				pl.band.CFrame = cf * CFrame.new(-1.45 * sz, 0, 0)
				pl.bolt.CFrame = cf * CFrame.new(0.6 * sz, 0.4 * sz, -0.12)
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.fly = S.ease.out(a)
			st.spin = (1 - a) * 12
		end, function()
			if u.alive then
				S.say(plates[1].body, "ZIP!", cB, 0.6)
				S.say(plates[2].body, "ZAP!", cB, 0.6)
			end
		end)
		S.warn(P, 3, 1.3, c)
		S.seq({
			{ 0.6, function()
				S.anim(0.7, function(a)
					st.r = 5 - 1.6 * a
				end)
				S.show("label", P + UP * 6, { tx = "...", c = cW, size = 0.8 })
			end },
			{ 1.3, function()
				S.anim(0.1, function(a)
					st.r = 3.4 - 2.8 * a
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLANG!", c = cB, size = 1.4 })
				S.show("sparkle", P + UP * 3, { c = cW, n = 10 })
				S.hit(u, P, 3, 9 * k, { knock = 4, up = 18, stun = 0.6, fx = item.fx, bag = w })
			end },
			{ 1.5, function()
				S.anim(0.5, function(a)
					st.r = 0.6 + 4 * S.ease.out(a)
					st.y = 3 - 2.6 * a * a
					st.spin = a * 2.5
				end)
			end },
			{ 2.1, function()
				st.done = true
				for i = 1, 2 do
					S.fade(plates[i].body, 0.3)
					S.fade(plates[i].band, 0.3)
					S.fade(plates[i].bolt, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.zipzapT or -10) < 3 then
				return
			end
			w.zipzapT = G.now()
			pair(ps, item, w)
		end,
	}
end
