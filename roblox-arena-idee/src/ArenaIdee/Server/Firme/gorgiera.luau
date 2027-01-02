-- GORGIERA (stella L, force): il colletto a ruota che respinge chi si avvicina resta. Al primo colpo e poi
-- ogni secondo, il colletto si stacca e si allunga come una FISARMONICA di pieghe bianche fino al nemico
-- ("SI ALLUNGA!"): l'ultima piega si allarga e gli si chiude attorno come un colletto, "PRESO!". La
-- fisarmonica prende fiato... e "FFFUMP!": si richiude di colpo e la folata d'aria lo spara in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 248)
	local CREAM = Color3.fromRGB(240, 225, 190)
	local N = 9

	local function bellows(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.gorBusy = G.now() + 2.6
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or WHITE
		local c2 = item.colors[2] or CREAM
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = O + d * 2 + UP * 3.5
		local B = P + UP * 3.5
		local st = { lo = 0, hi = 0, grab = 0, breath = 0 }
		local discs = {}
		for i = 1, N do
			discs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1, 1), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", life = 3 })
		end
		local turn = CFrame.lookAt(A, A + d)
		turn = (turn - turn.Position) * CFrame.Angles(0, math.pi / 2, 0)
		S.loop(function(dt, t)
			if not discs[1].Parent then
				return false
			end
			for i = 1, N do
				local f0 = (i - 1) / (N - 1)
				local f = st.lo + (st.hi - st.lo) * f0
				local D = ((i % 2 == 0) and 2.8 or 3.6) * sz * (1 + st.breath * 0.25 * math.sin(t * 9 + i))
				if i == N then
					D = (3.6 + 2.2 * st.grab) * sz
				end
				discs[i].Size = Vector3.new(0.35 * sz, D, D)
				discs[i].CFrame = CFrame.new(A:Lerp(B, f)) * turn * CFrame.Angles(math.sin(t * 6 + i) * 0.1, 0, 0)
			end
			return true
		end, 3)
		S.say(A + UP * 3, "SI ALLUNGA!", c1, 0.8)
		S.warn(P, 3.5 * sz, 0.9, c)
		S.anim(0.55, function(a)
			st.hi = S.ease.out(a)
		end)
		S.seq({
			{ 0.55, function()
				S.anim(0.3, function(a)
					st.grab = 1 - 0.55 * a
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", B + UP * 4, { tx = "PRESO!", c = c2, size = 1.1 })
				S.hit(u, P, 3.5 * sz, 4 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = bag })
				S.warn(P, 4.5 * sz, 0.95, c)
				S.show("glyphs", A:Lerp(B, 0.5) + UP * 3, { tx = "fff", c = c1, mode = "rise", n = 4 })
				S.anim(0.8, function(a)
					st.breath = math.sin(a * math.pi)
					st.lo = -0.05 * math.sin(a * math.pi)
				end)
			end },
			{ 1.7, function()
				S.anim(0.15, function(a)
					st.lo = 0.9 * a
				end)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.show("label", B + UP * 5, { tx = "FFFUMP!", c = c1, size = 1.4 })
				S.show("smoke", B, { c = c1, n = 8 })
				S.show("ring", P, { c = c2, r = 5 * sz })
				S.hit(u, P, 4.5 * sz, 8 * k, { knock = 30, up = 32, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				for i = 1, N do
					if discs[i].Parent then
						S.fade(discs[i], 0.35)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() < (w.gorBusy or 0) then
				return
			end
			bellows(ps, item, w)
		end,
	}
end
