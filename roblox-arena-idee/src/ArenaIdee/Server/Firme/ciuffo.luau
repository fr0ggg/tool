-- CIUFFO (stella K, shoot): i capelli duri come chiodi partono come sempre. Al primo colpo e poi ogni quattro
-- arriva un PETTINE gigante che vuole metterti in ordine: "PETTINATA!", striscia per terra lungo la riga
-- accesa e pettina via il nemico. Ma un ciuffo ribelle non si arrende: la terra sotto il nemico si arruffa
-- (nuovo cerchio) e "SPROING!" ne sbuca un CIUFFONE eroico a ricciolo che lo spara in aria: "RIBELLE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COMB = Color3.fromRGB(80, 200, 230)

	local function comb(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cH = item.colors[1] or Color3.fromRGB(120, 70, 35)
		local cY = item.colors[2] or Color3.fromRGB(250, 210, 60)
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = P - d * 9
		local B = P + d * 6
		local cfL = CFrame.lookAt(A, B)
		local st = { x = 0, y = 10, quiff = 0, Q = P, wave = 0 }
		local T = 3
		local spine = S.part({ size = Vector3.new(9, 1.2, 1.2), color = COMB, life = 1.6 })
		local teeth = {}
		for i = 1, 8 do
			teeth[i] = S.part({ size = Vector3.new(0.4, 2.4, 0.5), color = COMB, life = 1.6 })
		end
		local curl = {}
		for i = 1, 3 do
			curl[i] = S.part({ size = Vector3.new(2.2, 3, 1.2), color = cH, transp = 1, life = T })
		end
		S.loop(function(dt, t)
			if not curl[1].Parent then
				return false
			end
			if spine.Parent then
				local pos = A:Lerp(B, st.x) + UP * (st.y + 2.6)
				local cs = CFrame.lookAt(pos, pos + d)
				spine.CFrame = cs
				for i = 1, 8 do
					if teeth[i].Parent then
						teeth[i].CFrame = cs * CFrame.new(-4 + (i - 0.5), -1.6, 0)
					end
				end
			end
			if st.quiff > 0 then
				local g = st.quiff
				local sway = math.sin(t * 8) * 0.12 * st.wave
				local cc = CFrame.lookAt(st.Q, st.Q + d) * CFrame.Angles(-0.15 * g + sway, 0, 0)
				for i = 1, 3 do
					curl[i].Transparency = 0
					curl[i].Size = Vector3.new(2.2 - 0.4 * i, 3 * g, 1.2)
					curl[i].CFrame = cc * CFrame.new(0, 1.5 * g, 0)
					cc = cc * CFrame.new(0, 3 * g, 0) * CFrame.Angles(-0.75 * g + sway, 0, 0)
				end
			end
			return t < T - 0.05
		end, T)
		S.fx("line", { c = c, from = A + UP * 0.2, to = B + UP * 0.2, w = 2 })
		S.warn(P, 3, 0.8, c)
		S.show("label", P + UP * 6, { tx = "PETTINATA!", c = COMB, size = 1.1 })
		S.anim(0.3, function(a)
			st.y = 10 - 10 * S.ease.out(a)
		end)
		local seen = {}
		S.seq({
			{ 0.8, function()
				local last = A
				S.anim(0.35, function(a)
					st.x = a
					local p = A:Lerp(B, a)
					if u.alive then
						S.sweep(u, last, p, 2.4, 4 * k, { knock = 14, slow = 1.2, fx = item.fx, bag = w }, seen)
					end
					last = p
				end)
			end },
			{ 1.2, function()
				S.anim(0.3, function(a)
					st.y = 8 * a
				end, function()
					S.fade(spine, 0.2)
					for i = 1, 8 do
						S.fade(teeth[i], 0.2)
					end
				end)
				if not u.alive then
					return
				end
				st.Q = S.ground(e.alive and G.pos(e) or P)
				S.warn(st.Q, 3.2, 0.7, cY)
				S.show("props", st.Q + UP, { c = cH, n = 6, mode = "wedge", dur = 0.6 })
				S.say(st.Q + UP * 3, "NO, NO, NO...", cH, 0.6)
				S.anim(0.6, function(a)
					st.quiff = 0.15 + 0.1 * math.sin(a * 25)
				end)
			end },
			{ 1.9, function()
				st.wave = 1
				S.anim(0.25, function(a)
					st.quiff = 0.2 + 0.8 * S.ease.back(a)
				end)
				if not u.alive then
					return
				end
				S.show("label", st.Q + UP * 10, { tx = "SPROING!", c = cY, size = 1.3 })
				S.say(st.Q + UP * 7, "RIBELLE!", cY, 0.8)
				S.show("sparkle", st.Q + UP * 6, { c = cY, n = 8 })
				S.hit(u, st.Q, 3.4, 7 * k, { knock = 8, up = 30, fx = item.fx, bag = w })
			end },
			{ 2.5, function()
				for i = 1, 3 do
					S.fade(curl[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.15, function()
				comb(ps, item, w)
			end, "ciuffo")
		end,
	}
end
