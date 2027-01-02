-- UNGHIE SULLA LAVAGNA (stella P, aura): l'aura che fa tappare le orecchie resta. In piu' accanto a te
-- spunta una lavagnetta con tre unghie giganti pronte a grattare. Ogni grattata fa uscire il SUONO VERO E
-- PROPRIO: un'onda a zig-zag luminosa che corre fino al nemico. "iik...", "IIIIK!", "IIIIIIIIK!!!": a ogni
-- grattata l'onda e' piu' alta e appuntita (il cerchio e' l'avviso). All'ultima l'onda si tende come un
-- elastico e si spezza, "TWANG!", e il nemico gira su se stesso tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOARD = Color3.fromRGB(40, 80, 55)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local NAIL = Color3.fromRGB(255, 190, 200)
	local N = 12
	local STAGES = {
		{ at = 0.3, amp = 0.6, tx = "iik...", dmg = 2, r = 3 },
		{ at = 0.95, amp = 1.5, tx = "IIIIK!", dmg = 3, r = 3.5 },
		{ at = 1.6, amp = 2.8, tx = "IIIIIIIIK!!!", dmg = 8, r = 4.5 },
	}

	local function screech(ps, item)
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
		local cB = item.colors[1] or BOARD
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 240, 90))
		local L = 3
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B0 = S.ground(G.pos(u)) + side * 3.5 + UP * 3
		local frame = S.part({ size = Vector3.new(5.4, 3.9, 0.3), cf = S.face(B0 - d * 0.1, d), color = item.colors[2] or WOOD, mat = "Wood", life = L })
		local board = S.part({ size = Vector3.new(5, 3.5, 0.3), cf = S.face(B0, d), color = cB, life = L })
		local nails = {}
		for i = 1, 3 do
			nails[i] = S.part({ size = Vector3.new(0.7, 1.1, 0.3), color = NAIL, life = L })
		end
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = c, neon = true, transp = 1, life = L })
		end
		local st = { nailY = 1.2, front = 0, amp = 0.6, lock = S.ground(G.pos(e)), snap = false }
		S.loop(function(dt, t)
			if not board.Parent then
				return false
			end
			for i = 1, 3 do
				nails[i].CFrame = S.face(B0 + d * 0.3 + side * ((i - 2) * 0.9) + UP * st.nailY, d)
			end
			if st.snap then
				return true
			end
			local A = B0 + d * 0.4
			local Bp = st.lock + UP * 2.5
			local pts = {}
			for j = 0, N do
				local w = (j == 0 or j == N) and 0 or st.amp * ((j % 2 == 0) and 1 or -1) * (0.8 + math.sin(t * 40 + j) * 0.2)
				pts[j] = A:Lerp(Bp, j / N) + UP * w
			end
			for i = 1, N do
				local a, b = pts[i - 1], pts[i]
				local s = segs[i]
				if (i - 1) / N < st.front then
					s.Transparency = 0
					s.Size = Vector3.new(0.25, 0.25, (b - a).Magnitude)
					s.CFrame = CFrame.lookAt((a + b) / 2, b)
				else
					s.Transparency = 1
				end
			end
			return true
		end, L)
		S.say(board, "PRONTI A GRATTARE?", cB, 0.5)
		for n = 1, #STAGES do
			local sg = STAGES[n]
			G.after(sg.at, function()
				if not (u.alive and board.Parent) then
					return
				end
				if e.alive then
					st.lock = S.ground(G.pos(e))
				end
				local P = st.lock
				S.warn(P, sg.r, 0.6, c)
				st.amp = sg.amp
				st.front = 0
				S.say(board, sg.tx, c, 0.5)
				S.anim(0.4, function(a)
					st.nailY = 1.2 - 2.2 * a
					st.front = a
				end, function()
					st.nailY = 1.2
				end)
				G.after(0.6, function()
					if not u.alive then
						return
					end
					if n < #STAGES then
						S.hit(u, P, sg.r, sg.dmg * k, { knock = 3, slow = 1, fx = item.fx, bag = bag })
						return
					end
					-- l'onda si tende e si spezza
					st.snap = true
					for i = 1, N do
						local s = segs[i]
						if s.Parent then
							S.fly(s, s.Position, s.Position + UP * 5 + side * math.random(-4, 4), 0.4, 3)
							S.fade(s, 0.5)
						end
					end
					S.show("label", P + UP * 6, { tx = "TWANG!", c = c, size = 1.4 })
					S.show("shake", P, { r = 12, size = 0.6 })
					local _, list = S.hit(u, P, sg.r, sg.dmg * k, { knock = 26, up = 10, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.5, 1, u)
					end
				end, "lavagna colpo")
			end, "lavagna grattata")
		end
		G.after(2.6, function()
			S.fade(board, 0.3)
			S.fade(frame, 0.3)
			for i = 1, 3 do
				S.fade(nails[i], 0.3)
			end
		end, "lavagna fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				screech(ps, item)
			end, "unghie_lavagna")
		end,
	}
end
