-- FIATONE (stella I, potenziamento): ti fermi col fiatone e ti riprendi in fretta come sempre. In piu' a
-- ogni "UFF!" dalla fronte ti schizza via una gocciolona di sudore dei cartoni, che vola ad arco fino al
-- nemico (cerchietto azzurro) e fa "PLIC!", lasciandolo scivoloso e lento. Alla terza goccia tiri fuori
-- l'asciugamano, lo fai roteare e lo schiocchi dritto verso di lui: "SCIAF!". E poi: "RIPRESO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DROP = Color3.fromRGB(120, 200, 255)
	local TOWEL = Color3.fromRGB(250, 250, 250)

	local function pant(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local drop = item.colors[2] or DROP
		local c = G.fxColor(item.fx, drop)
		local stripe = item.colors[1] or Color3.fromRGB(255, 120, 120)
		local function enemyPos(n)
			local e = S.enemy(u, 50)
			return S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * (12 + n)))
		end
		S.show("smoke", u.model, { c = Color3.fromRGB(235, 245, 255), n = 4 })
		local words = { "UFF!", "PUFF!", "UFFA..." }
		-- tre gocce di sudore, una per sbuffo
		for n = 1, 3 do
			local t0 = 0.05 + (n - 1) * 0.45
			S.seq({
				{ t0, function()
					if not u.alive then
						return
					end
					local P = enemyPos(n)
					S.say(u.model, words[n], TOWEL, 0.4)
					S.warn(P, 3, 0.6, c)
					local ball = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = drop, mat = "Glass", transp = 0.15, life = 1 })
					local tip = S.part({ shape = "Wedge", size = Vector3.new(0.9, 1, 0.9), color = drop, mat = "Glass", transp = 0.15, life = 1 })
					local from = G.pos(u) + UP * 2.5
					S.anim(0.6, function(a)
						if not ball.Parent then
							return
						end
						local p = from:Lerp(P + UP * 0.7, a) + UP * (6 * 4 * a * (1 - a))
						ball.CFrame = CFrame.new(p)
						tip.CFrame = CFrame.new(p + UP * 0.8)
					end, function()
						S.remove(ball)
						S.remove(tip)
						if not u.alive then
							return
						end
						S.show("label", P + UP * 4, { tx = "PLIC!", c = drop, size = 0.7 + n * 0.1 })
						S.show("props", P + UP, { c = drop, n = 5, mode = "ball" })
						S.hit(u, P, 3, 3 * k, { knock = 6, slow = 1, fx = item.fx, bag = bag })
					end)
				end },
			})
		end
		-- l'asciugamano che schiocca
		local st = {}
		S.seq({
			{ 1.45, function()
				if not u.alive then
					return
				end
				local P = enemyPos(4)
				local A = G.pos(u)
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.5 then
					d = S.dir(u, ps.aim)
				end
				local len = math.clamp((S.ground(A) - P).Magnitude + 2, 6, 24)
				st.d, st.len = d, len
				S.say(u.model, "ASCIUGAMANO!", stripe, 0.6)
				S.warn(P, 3.5, 0.65, c)
				S.part({ size = Vector3.new(1.8, 0.1, len), color = c, neon = true, transp = 0.5, life = 0.65,
					cf = S.face(S.ground(A) + d * (len / 2) + UP * 0.1, d) })
				st.towel = S.part({ size = Vector3.new(1.4, 0.15, 2), color = TOWEL, mat = "Fabric", life = 1.4 })
				st.band = S.part({ size = Vector3.new(1.45, 0.17, 0.4), color = stripe, mat = "Fabric", life = 1.4 })
				S.anim(0.6, function(a)
					if not st.towel.Parent then
						return
					end
					local cf = S.face(G.pos(u) + UP * 2.5, d) * CFrame.Angles(0, a * 14, 0) * CFrame.new(0, 0, -1.4)
					st.towel.CFrame = cf
					st.band.CFrame = cf * CFrame.new(0, 0, -0.7)
				end)
			end },
			{ 2.1, function()
				if not (st.towel and st.towel.Parent and u.alive) then
					return
				end
				local d, len = st.d, st.len
				local seen = {}
				local prev = G.pos(u)
				S.show("label", G.pos(u) + d * len + UP * 4, { tx = "SCIAF!", c = stripe, size = 1.2 })
				S.anim(0.3, function(a)
					if not st.towel.Parent then
						return
					end
					local f = (a < 0.5) and S.ease.out(a / 0.5) or (1 - (a - 0.5) / 0.5)
					local L = math.max(2, len * f)
					local A = G.pos(u) + UP * 0.5
					local cf = S.face(A + d * (L / 2), d)
					st.towel.Size = Vector3.new(1.4, 0.15, L)
					st.towel.CFrame = cf
					st.band.CFrame = cf * CFrame.new(0, 0, -L / 2 + 0.3)
					local tipP = A + d * L
					if a < 0.5 then
						S.sweep(u, prev, tipP, 1.8, 7 * k, { knock = 26, up = 8, fx = item.fx, bag = bag }, seen)
					end
					prev = tipP
				end, function()
					S.fade(st.towel, 0.3)
					S.fade(st.band, 0.3)
					if u.alive then
						S.say(u.model, "RIPRESO!", TOWEL, 0.7)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			pant(ps, item)
		end,
	}
end
