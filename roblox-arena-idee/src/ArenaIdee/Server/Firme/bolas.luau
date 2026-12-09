-- BOLAS (stella H, throw): i lanci che legano le gambe restano. Al primo lancio e poi ogni quarto fai
-- roteare sopra la testa delle BOLAS GIGANTI a tre sassi ("GIRA... GIRA...") mentre per terra si accende
-- la corsia. Le lanci: girano piatte come un'elica e se prendono il nemico gli si avvolgono attorno,
-- "AVVOLTO!", sempre piu' strette. Poi i tre sassi gli sbattono addosso uno dopo l'altro, "TOC! TOC! TOC!",
-- e la corda si srotola di colpo facendolo girare come una trottola, tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(150, 105, 60)
	local STONE = Color3.fromRGB(120, 115, 110)

	local function throw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local goal = e and G.pos(e) or S.aim(u, ps.aim, 36)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or STONE)
		local d = G.flatDir(G.pos(u), goal)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local RANGE, SPEED = 36, 48
		local knot = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = ROPE, mat = "Fabric", life = 3.4 })
		local stones, ropes = {}, {}
		for i = 1, 3 do
			stones[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, mat = "Slate", life = 3.4 })
			ropes[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, mat = "Fabric", life = 3.4 })
		end
		local function draw(center, r, ang)
			knot.CFrame = CFrame.new(center)
			for i = 1, 3 do
				local a = ang + i * math.pi * 2 / 3
				local p = center + Vector3.new(math.cos(a), 0, math.sin(a)) * r
				stones[i].CFrame = CFrame.new(p)
				ropes[i].Size = Vector3.new(0.15, 0.15, math.max(0.1, r))
				ropes[i].CFrame = CFrame.lookAt((center + p) / 2, p)
			end
		end
		local from = S.ground(G.pos(u))
		S.part({ size = Vector3.new(2.5, 0.1, RANGE), cf = S.face(from + d * (RANGE / 2) + UP * 0.07, d), color = ROPE, neon = true, transp = 0.5, life = 0.7 })
		S.say(u.model, "GIRA... GIRA...", ROPE, 0.6)
		local st = { pos = nil, ang = 0, seen = {} }
		local function cleanup()
			S.remove(knot)
			for i = 1, 3 do
				S.remove(stones[i])
				S.remove(ropes[i])
			end
		end
		S.loop(function(dt, t)
			if not (knot.Parent and u.alive and u.root) then
				cleanup()
				return false
			end
			st.ang = st.ang + dt * 14
			if t < 0.65 then
				-- rotea sopra la testa
				draw(u.root.Position + UP * 4, 2.6, st.ang)
				return true
			end
			if not st.pos then
				st.pos = u.root.Position + UP * 0.5 + d * 2
				st.start = st.pos
			end
			if not st.v then
				local nxt = st.pos + d * SPEED * dt
				local hits = S.sweep(u, st.pos, nxt, 2.6, 4 * k, { knock = 0, fx = item.fx, bag = w }, st.seen)
				st.pos = nxt
				draw(st.pos, 2.6, st.ang)
				if hits[1] then
					st.v = hits[1]
					st.tv = t
					S.status(st.v, "glue", 1.8, 1, u)
					S.show("label", G.pos(st.v) + UP * 5, { tx = "AVVOLTO!", c = ROPE, size = 1 })
					S.warn(S.ground(G.pos(st.v)), 2.5, 0.6, c)
				elseif (st.pos - st.start).Magnitude > RANGE then
					S.fx("poof", { c = ROPE, pos = st.pos, r = 2 })
					cleanup()
					return false
				end
				return true
			end
			-- avvolto: i sassi girano sempre piu' stretti, poi sbattono
			if not st.v.alive then
				cleanup()
				return false
			end
			local dt2 = t - st.tv
			local tp = G.pos(st.v)
			draw(tp, math.max(1.2, 2.6 - dt2 * 2.2), st.ang)
			for n = 1, 3 do
				local at = 0.6 + (n - 1) * 0.25
				if dt2 >= at and (st.toc or 0) < n then
					st.toc = n
					S.show("label", tp + UP * (4 + n), { tx = "TOC!", c = c, size = 0.8 })
					S.hitOne(u, st.v, 3 * k, { knock = 2, fx = item.fx, bag = w })
				end
			end
			if dt2 >= 1.4 then
				-- si srotola: i sassi volano via e lui gira confuso
				S.show("label", tp + UP * 5, { tx = "SROTOLA!", c = ROPE, size = 1 })
				S.status(st.v, "confuse", 1.5, 1, u)
				S.hitOne(u, st.v, 3 * k, { knock = 14, up = 8, fx = item.fx, bag = w })
				for i = 1, 3 do
					local p0 = stones[i].Position
					local out = p0 - tp
					out = Vector3.new(out.X, 0, out.Z)
					if out.Magnitude < 0.1 then
						out = d
					end
					S.fly(stones[i], p0, S.ground(p0 + out.Unit * 6) + UP * 0.7, 0.5, 3)
					S.fade(ropes[i], 0.3)
				end
				S.remove(knot)
				return false
			end
			return true
		end, 3.4)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			throw(ps, item, w)
		end,
	}
end
