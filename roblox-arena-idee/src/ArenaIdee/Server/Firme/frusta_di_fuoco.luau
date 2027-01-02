-- FRUSTA DI FUOCO (stella G, melee): gli schiocchi luminosi restano. Al primo colpo e poi ogni quattro la punta
-- della frusta si aggroviglia in un grosso NODO luminoso: "UN NODO!". Tu non ti scomponi: la fai roteare sopra
-- la testa come un lanciatore del martello, "VUH! VUH! VUH!", sempre piu' veloce, e la molli: il nodo vola ad arco
-- sul nemico (il cerchio e' l'avviso), lo centra e si scioglie di colpo in un anello di stelline colorate: "SNODATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local DEEP = Color3.fromRGB(230, 50, 20)
	local N = 6

	local function knot(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.nodoT = G.now() + 2.2
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or FIRE)
		local c2 = item.colors[2] or DEEP
		local P = S.ground(G.pos(e))
		local beads = {}
		for i = 1, N do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = (i % 2 == 0) and c or c2, neon = true, life = 2 })
		end
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = c, neon = true, life = 2 })
		local loopA = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = c2, neon = true, life = 2 })
		-- ang/spin: rotazione sopra la testa; free: posizione del nodo quando e' stato mollato
		local st = { ang = 0, spin = 8, free = nil }
		local seen = {}
		local prev = nil
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			local hand = (u.root and u.root.Position or P) + UP * 2.5
			local kp
			if st.free then
				kp = st.free
			else
				st.spin = st.spin + dt * 22
				st.ang = st.ang + st.spin * dt
				kp = hand + UP * 2 + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * 4
				for i = 1, N do
					beads[i].CFrame = CFrame.new(hand:Lerp(kp, i / (N + 1)))
				end
				-- chi ti sta appiccicato prende il nodo che gira
				if prev and u.alive then
					S.sweep(u, prev, kp, 1.2, 2 * k, { knock = 8, fx = item.fx, bag = w }, seen)
				end
				prev = kp
			end
			ball.CFrame = CFrame.new(kp) * CFrame.Angles(t * 7, t * 5, 0)
			loopA.CFrame = ball.CFrame * CFrame.new(0.5, 0.4, 0)
			return true
		end, 2)
		S.say(u.model, "UN NODO!", c, 0.5)
		S.warn(P, 3.2, 1.35, c)
		for i = 1, 3 do
			G.after(0.2 + (i - 1) * 0.28, function()
				if ball.Parent and not st.free then
					S.show("label", ball.Position + UP * 2, { tx = "VUH!", c = c, size = 0.6 + i * 0.15 })
				end
			end, "frusta vuh")
		end
		S.seq({
			{ 1, function()
				if not (u.alive and ball.Parent) then
					return
				end
				local from = ball.Position
				st.free = from
				for i = 1, N do
					S.fade(beads[i], 0.2)
				end
				S.anim(0.35, function(a)
					st.free = from:Lerp(P + UP * 0.8, a) + UP * math.sin(a * math.pi) * 5
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "SNODATO!", c = c, size = 1.2 })
					S.show("ring", P + UP * 0.5, { r = 4.5, c = c2 })
					S.show("sparkle", P + UP * 1.5, { c = c, c2 = c2, n = 8 })
					S.fx("pop", { c = c, pos = P + UP, r = 3 })
					S.hit(u, P, 3.2, 8 * k, { knock = 20, up = 8, fx = item.fx, bag = w })
					S.anim(0.2, function(a)
						local s = 1.6 + a * 3
						ball.Size = Vector3.new(s, s, s)
						ball.Transparency = a
						loopA.Transparency = a
					end, function()
						S.remove(ball)
						S.remove(loopA)
					end)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.nodoT or 0) then
				return
			end
			knot(ps, item, w)
		end,
	}
end
