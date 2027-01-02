-- CAMPANELLINI (stella S, aura): corri al ritmo e il suono stordisce chi ti sta attorno, come sempre. In piu'
-- dodici campanellini dorati ti volano attorno come uno stormo di passerotti tintinnanti, poi si posano in
-- aria sopra il nemico e si mettono in posa uno accanto all'altro: insieme formano una CAMPANONA tutta fatta
-- di campanellini, col batacchio rosso. Dondola: "DIN!", "DON!" (ogni volta il cerchio avvisa), poi prende
-- la rincorsa e "DAN!", la botta piu' forte. Alla fine lo stormo si sparpaglia di nuovo tintinnando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 60)
	local RED = Color3.fromRGB(215, 45, 50)
	local N = 12

	local function shape()
		local pts = { Vector3.new(0, -1, 0) }
		for i = 1, 4 do
			local a = i * math.pi / 2 + math.pi / 4
			pts[#pts + 1] = Vector3.new(math.cos(a) * 1.7, -2.7, math.sin(a) * 1.7)
		end
		for i = 1, 7 do
			local a = i * 2 * math.pi / 7
			pts[#pts + 1] = Vector3.new(math.cos(a) * 3, -5.2, math.sin(a) * 3)
		end
		return pts
	end
	local SHAPE = shape()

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
		local cG = item.colors[1] or GOLD
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + UP * 9
		local L = 3.3
		local bells = {}
		for i = 1, N do
			bells[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cG, mat = "Metal", life = L })
		end
		local clap = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cR, life = L })
		-- form = 0 stormo attorno a te, 1 campanona; ang = dondolio; burst = sparpagliati
		local st = { form = 0, ang = 0, burst = 0 }
		S.loop(function(dt, t)
			if not clap.Parent then
				return false
			end
			local me = u.root and u.root.Position or U
			local sw = CFrame.new(Q) * CFrame.fromAxisAngle(side, st.ang)
			for i = 1, N do
				local a = t * 5 + i * 0.52
				local flock = me + UP * (3 + math.sin(t * 7 + i) * 0.8) + Vector3.new(math.cos(a), 0, math.sin(a)) * (2.5 + (i % 3) * 0.6)
				local loc = SHAPE[i] * (1 + st.burst * 2.5)
				local bellp = (sw * CFrame.new(loc)).Position + Vector3.new(0, math.sin(t * 30 + i) * 0.05, 0)
				bells[i].CFrame = CFrame.new(flock:Lerp(bellp, st.form))
			end
			local cl = (sw * CFrame.new(0, -6.3 - st.burst * 3, 0)).Position
			local cf0 = me + UP * 3.5 + Vector3.new(math.cos(t * 5), 0, math.sin(t * 5)) * 1.2
			clap.CFrame = CFrame.new(cf0:Lerp(cl, st.form))
			return u.alive
		end, L)
		S.say(u.root, "DIN DIN DIN!", cG, 0.5)
		local function swing(at, amp, dur)
			G.after(at, function()
				S.anim(dur, function(a)
					st.ang = amp * math.sin(math.pi * a)
				end)
			end, "campanellini dondolo")
		end
		local function ring(at, r, dmg, tx, size, opts, stun)
			G.after(at, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = tx, c = cG, size = size })
				S.show("ring", P + UP * 2, { c = c, r = r + 1 })
				local _, list = S.hit(u, P, r, dmg, opts)
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", stun, 1, u)
				end
			end, "campanellini colpo")
		end
		S.seq({
			{ 0.5, function()
				S.warn(P, 4.5, 0.85, c)
				S.anim(0.45, function(a)
					st.form = S.ease.inOut(a)
				end)
			end },
			{ 1.3, function()
				S.warn(P, 4.5, 0.55, c)
			end },
			{ 1.85, function()
				S.warn(P, 5.5, 0.65, cR)
				S.say(Q + UP, "RINCORSA...", cR, 0.6)
			end },
		})
		swing(0.95, 0.5, 0.4)
		ring(1.35, 4.5, 3 * k, "DIN!", 0.9, { knock = 8, fx = item.fx, bag = bag }, 0.5)
		swing(1.35, -0.6, 0.5)
		ring(1.85, 4.5, 4 * k, "DON!", 1, { knock = 10, fx = item.fx, bag = bag }, 0.6)
		G.after(1.85, function()
			S.anim(0.45, function(a)
				st.ang = 1.1 * S.ease.out(a)
			end, function()
				S.anim(0.2, function(a)
					st.ang = 1.1 * (1 - a) - 0.4 * a
				end)
			end)
		end, "campanellini rincorsa")
		ring(2.5, 5.5, 9 * k, "DAN!", 1.4, { knock = 26, up = 8, stun = 0.6, fx = item.fx, bag = bag }, 1.2)
		S.seq({
			{ 2.7, function()
				S.anim(0.4, function(a)
					st.burst = a
					st.ang = -0.4 * (1 - a)
				end)
				for i = 1, N do
					S.fade(bells[i], 0.5)
				end
				S.fade(clap, 0.5)
				S.show("sparkle", Q - UP * 4, { c = cG, n = 10 })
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
				go(ps, item)
			end, "campanellini")
		end,
	}
end
