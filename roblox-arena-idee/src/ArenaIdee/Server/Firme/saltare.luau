-- SALTARE (stella R, buff): salti il doppio piu' in alto, come sempre. In piu' accanto a te atterra uno
-- STIVALE A MOLLA gigante che grida "SALTA!" e parte verso il nemico a balzi sempre piu' alti (a ogni balzo
-- un cerchio dice dove ricade, e il secondo gia' lo fa sobbalzare: "BOING!"). Al terzo la molla si schiaccia
-- fino in fondo, "SALTAAA!", lo stivale piomba proprio su di lui e "SPROING!": lo spara in aria come un
-- canguro. Poi fa una capriola all'indietro: "ORA SALTI ANCHE TU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 180, 80)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local NC = 5

	local function hop(ps, item)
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
		local cG = item.colors[1] or GREEN
		local cW = item.colors[2] or Color3.fromRGB(245, 245, 245)
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local boot = S.model(item, { height = 3 })
		S.remove(boot, L)
		local coils = {}
		for i = 1, NC do
			coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = STEEL, mat = "Metal", life = L })
		end
		-- pos: punto a terra sotto la molla; sq: schiacciamento della molla (0..1); rot: capriola
		local st = { pos = S.ground(G.pos(u) + side * 4), sq = 0, rot = 0 }
		S.loop(function(dt, t)
			if not coils[1].Parent then
				return false
			end
			local h = 2.6 * (1 - 0.7 * st.sq)
			local base = S.face(st.pos + UP * 2, d) * CFrame.Angles(st.rot, 0, 0) * CFrame.new(0, -2, 0)
			for i = 1, NC do
				local zig = (i % 2 == 0) and 0.18 or -0.18
				coils[i].CFrame = base * CFrame.new(zig, h * (i - 0.5) / NC, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			if boot.Parent then
				S.place(boot, base * CFrame.new(0, h, 0))
			end
			return u.alive
		end, L)
		S.fx("poof", { pos = st.pos, r = 2, c = c })
		S.say(boot, "SALTA!", cG, 0.6)
		-- un balzo: la molla si schiaccia, poi vola ad arco fino a "to"
		local function jump(to, hgt, sqT, t, done)
			S.anim(sqT, function(a)
				st.sq = a
			end, function()
				local from = st.pos
				S.anim(t, function(a)
					st.sq = math.max(0, 1 - a * 4)
					st.pos = from:Lerp(to, a) + UP * (hgt * 4 * a * (1 - a))
				end, function()
					st.pos = to
					S.fx("jump", { pos = to, c = c })
					if done and u.alive then
						done()
					end
				end)
			end)
		end
		local A1 = S.ground(P - d * 7)
		local A2 = S.ground(P - d * 2.5)
		S.seq({
			{ 0.05, function()
				S.warn(A1, 2.5, 0.6, c)
				jump(A1, 4, 0.15, 0.45)
			end },
			{ 0.65, function()
				if not u.alive then
					return
				end
				S.say(boot, "SALTA!!", cG, 0.5)
				S.warn(A2, 3.5, 0.6, c)
				jump(A2, 6, 0.15, 0.45, function()
					S.show("label", A2 + UP * 5, { tx = "BOING!", c = cW, size = 0.9 })
					S.hit(u, A2, 3.5, 4 * k, { knock = 6, up = 16, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.say(boot, "SALTAAA!", cG, 0.7)
				S.warn(P, 3.5, 0.9, c)
				jump(P, 10, 0.35, 0.55, function()
					S.show("label", P + UP * 6, { tx = "SPROING!", c = c, size = 1.4 })
					S.show("ring", P + UP * 0.3, { c = c, r = 6 })
					S.shake(P, 0.6)
					S.hit(u, P, 3.5, 9 * k, { knock = 4, up = 45, stun = 0.4, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.say(boot, "ORA SALTI ANCHE TU!", cW, 0.9)
				local from = st.pos
				local to = S.ground(P - d * 3)
				S.anim(0.6, function(a)
					st.rot = 2 * math.pi * a
					st.pos = from:Lerp(to, a) + UP * (6 * 4 * a * (1 - a))
				end)
			end },
			{ 3.05, function()
				S.fade(boot, 0.4)
				for i = 1, NC do
					S.fade(coils[i], 0.4)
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
				hop(ps, item)
			end, "saltare")
		end,
	}
end
