-- GRAFFIO (stella G, mischia): i tre graffi rapidi restano. Al primo colpo e poi ogni 4 dietro al nemico
-- sbuca da terra una lavagna verde (sotto di lui si accende il cerchio). Tre unghie giganti la grattano
-- dall'alto in basso: "SKRIIIIIK!", un rumore cosi' orribile che lo schermo trema e chi e' vicino resta
-- stordito. Poi i tre graffi si staccano dalla lavagna, volano in avanti e lo tagliano: "ZAC! ZAC! ZAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOARD = Color3.fromRGB(40, 85, 60)
	local WOOD = Color3.fromRGB(120, 80, 45)

	local function screech(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(230, 50, 50))
		local R = 4 * math.clamp(item.size or 1, 0.8, 1.5)
		local e = S.enemy(u, 40)
		local at = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 30))
		local d = G.flatDir(G.pos(u), at)
		local bp = at + d * 3.5
		local look = S.face(bp, -d)
		S.warn(at, R, 0.9, c)
		local frame = S.part({ size = Vector3.new(7.6, 5.6, 0.4), color = WOOD, mat = "Wood", life = 2.4 })
		local board = S.part({ size = Vector3.new(7, 5, 0.5), color = BOARD, mat = "Slate", life = 2.4 })
		local function boardCF(rise)
			return look * CFrame.new(0, 3.2 - (1 - rise) * 6, 0)
		end
		S.anim(0.35, function(a)
			local cf = boardCF(S.ease.out(a))
			frame.CFrame = cf * CFrame.new(0, 0, 0.1)
			board.CFrame = cf
		end)
		-- le tre unghie scendono grattando e lasciano i segni
		local claws, marks = {}, {}
		for i = 1, 3 do
			claws[i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 1.6, 0.7), color = c, neon = true, life = 2.4 })
			marks[i] = S.part({ size = Vector3.new(0.3, 0.1, 0.1), color = Color3.fromRGB(235, 235, 225), life = 2.4 })
		end
		local function xOf(i)
			return (i - 2) * 1.6
		end
		G.after(0.35, function()
			if not u.alive then
				return
			end
			S.anim(0.5, function(a)
				local cf = boardCF(1)
				for i = 1, 3 do
					local y = 2.2 - 4.2 * a
					claws[i].CFrame = cf * CFrame.new(xOf(i) + a * 0.6, y, -0.6) * CFrame.Angles(math.pi, 0, 0.3)
					marks[i].Size = Vector3.new(0.3, 0.1 + 4.2 * a, 0.1)
					marks[i].CFrame = cf * CFrame.new(xOf(i) + a * 0.3, 2.2 - 2.1 * a, -0.3) * CFrame.Angles(0, 0, -0.14)
				end
			end)
		end, "graffio")
		G.after(0.9, function()
			if not u.alive then
				return
			end
			S.show("label", bp + UP * 7, { tx = "SKRIIIIIK!", c = c, size = 1.3 })
			S.show("glitch", at, { c = c, r = R + 2, dur = 0.5 })
			S.shake(at, 1)
			S.warn(at, R, 0.5, c)
			S.hit(u, at, R, 4 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = w })
		end, "graffio")
		-- i segni si staccano e volano in avanti attraverso il cerchio
		G.after(1.3, function()
			if not u.alive then
				return
			end
			for i = 1, 3 do
				local m = marks[i]
				G.after((i - 1) * 0.12, function()
					if not (m.Parent and u.alive) then
						return
					end
					local from = m.Position
					local to = at - d * 5 + UP * 2 + (from - bp) * Vector3.new(1, 0, 1) * 0.3
					local seen, prev = {}, from
					m.Color = c
					m.Material = Enum.Material.Neon
					S.anim(0.22, function(a)
						local p = from:Lerp(to, a)
						if m.Parent then
							m.CFrame = CFrame.lookAt(p, to) * CFrame.Angles(0, 0, 0.8)
						end
						local got = S.sweep(u, prev, p, 1.6, 4 * k, { knock = 15, fx = item.fx, bag = w }, seen)
						if #got > 0 then
							S.show("label", G.pos(got[1]) + UP * (3 + i), { tx = "ZAC!", c = c, size = 0.8 })
						end
						prev = p
					end, function()
						S.fade(m, 0.2)
					end)
				end, "graffio")
			end
		end, "graffio")
		G.after(1.9, function()
			S.fade(board, 0.3)
			S.fade(frame, 0.3)
			for i = 1, 3 do
				S.fade(claws[i], 0.3)
			end
		end, "graffio")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 4 == 1 then
				screech(ps, item, w)
			end
		end,
	}
end
