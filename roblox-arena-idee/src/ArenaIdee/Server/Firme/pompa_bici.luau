-- POMPA DELLA BICI (stella Q, transform): ti gonfi come un pallone come sempre. In piu' attorno al nemico si
-- stende una CAMERA D'ARIA sgonfia, attaccata col tubicino a una pompa che spunta li' accanto. "PUMP! PUMP!
-- PUMP!": a ogni pompata la ciambella nera si gonfia, sempre piu' grassa, e lo stringe da tutti i lati (il
-- cerchio e' l'avviso)... finche' "PSSS..." e "BANG!": scoppia e lo sbalza via. Resta solo un "FORATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUBBER = Color3.fromRGB(35, 35, 38)

	local function tube(ps, item)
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
		local cB = item.colors[1] or RUBBER
		local cR = item.colors[2] or Color3.fromRGB(220, 50, 50)
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local N = 10
		local balls = {}
		for i = 1, N do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = RUBBER, mat = "SmoothPlastic", life = L })
		end
		local Q = S.ground(P + side * 7.5)
		local barrel = S.part({ shape = "Cylinder", size = Vector3.new(4, 1, 1), color = cR, cf = CFrame.new(Q + UP * 2.2) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local foot = S.part({ size = Vector3.new(2.4, 0.3, 0.8), color = cB, cf = S.face(Q + UP * 0.15, d), life = L })
		local rod = S.part({ size = Vector3.new(0.25, 2, 0.25), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = L })
		local handle = S.part({ size = Vector3.new(2.2, 0.4, 0.4), color = cB, life = L })
		local hose = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cB, life = L })
		local st = { fat = 0.8, r = 4.6, push = 0, wob = 0, gone = false }
		S.loop(function(dt, t)
			if st.gone or not handle.Parent then
				return false
			end
			local f = st.fat * (1 + math.sin(t * 40) * st.wob)
			for i = 1, N do
				local a = (i - 1) / N * 2 * math.pi
				balls[i].Size = Vector3.new(f, f, f)
				balls[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (f / 2))
			end
			local top = Q + UP * (5.2 - st.push * 1.6)
			rod.CFrame = CFrame.new(top - UP * 1)
			handle.CFrame = S.face(top, side)
			local h0, h1 = Q + UP * 0.6, P + side * st.r + UP * (f / 2)
			hose.Size = Vector3.new(0.25, 0.25, (h1 - h0).Magnitude)
			hose.CFrame = CFrame.lookAt((h0 + h1) / 2, h1)
			return u.alive
		end, L)
		S.warn(P, 4.6, 1.3, c)
		local function pump(t0, n)
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.push = a
				end, function()
					S.anim(0.15, function(a)
						st.push = 1 - a
					end)
				end)
				local f0, r0 = st.fat, st.r
				S.anim(0.25, function(a)
					st.fat = f0 + 0.8 * S.ease.back(a)
					st.r = r0 - 0.35 * a
				end)
				S.show("label", Q + UP * 7, { tx = "PUMP!", c = cR, size = 0.7 + n * 0.15 })
				if n == 3 then
					S.hit(u, P, 3.6, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
				end
			end, "pompa pump")
		end
		pump(0.3, 1)
		pump(0.75, 2)
		pump(1.3, 3)
		S.seq({
			{ 1.55, function()
				st.wob = 0.08
				S.say(P + UP * 5, "PSSS...", cB, 0.5)
				S.warn(P, 5.5, 0.6, c)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				st.gone = true
				S.show("label", P + UP * 6, { tx = "BANG!", c = c, size = 1.4 })
				S.show("ring", P + UP, { c = cB, r = 6 })
				S.show("props", P + UP, { mode = "ball", c = cB, n = 8 })
				S.shake(P, 0.5)
				S.hit(u, P, 5.5, 10 * k, { knock = 26, up = 6, fx = item.fx, bag = bag })
				for i = 1, N do
					local a = (i - 1) / N * 2 * math.pi
					local b = balls[i]
					S.fly(b, b.Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 10) + UP * 0.4, 0.35, 2, function()
						S.fade(b, 0.3)
					end)
				end
				S.fade(hose, 0.3)
			end },
			{ 2.5, function()
				S.say(Q + UP * 4, "FORATA!", cR, 0.5)
				S.fade(barrel, 0.3)
				S.fade(foot, 0.3)
				S.fade(rod, 0.3)
				S.fade(handle, 0.3)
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
				tube(ps, item)
			end, "pompa_bici")
		end,
	}
end
