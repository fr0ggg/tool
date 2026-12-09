-- TESCHIO (stella D, arma): i lanci normali restano. Al primo lancio e poi ogni 3 il teschio si mette a
-- ridere, "AH... AH AH...", sempre piu' forte finche' la mascella gli salta via: "AH AH AH AH!". La mascella
-- a ferro di cavallo vola girando come un boomerang lungo la striscia scura, passa sul nemico e torna
-- indietro facendo una curva; poi si rimette a posto con un "CLIC!" e il teschio fa finta di niente.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(235, 228, 205)
	local DARK = Color3.fromRGB(90, 40, 130)

	local function laugh(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local cB = item.colors[1] or BONE
		local c = G.fxColor(item.fx, DARK)
		item.ready = math.max(item.ready or 0, G.now() + 1.8)
		local e = S.enemy(u, 35)
		local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u) + d * 3) + UP * 2.6
		local P = e and S.ground(G.pos(e)) or S.ground(A + d * 14)
		local F = P + d * 4 + UP * 1.6
		local L = 2.6
		local skull = S.prop("bone", "skull", { cB, item.colors[2] or Color3.fromRGB(30, 30, 30) }, 1.8)
		S.remove(skull, L)
		-- mascella a U: due bracci e il mento
		local jaw = {
			{ S.part({ size = Vector3.new(0.3, 0.3, 1.2), color = cB, life = L }), CFrame.new(-0.6, 0, 0.1) },
			{ S.part({ size = Vector3.new(0.3, 0.3, 1.2), color = cB, life = L }), CFrame.new(0.6, 0, 0.1) },
			{ S.part({ size = Vector3.new(1.5, 0.3, 0.35), color = cB, life = L }), CFrame.new(0, 0, -0.55) },
		}
		-- st.jp = dove sta la mascella, st.spin = rotazione, st.free = staccata, st.shake = risata
		local st = { jp = A - UP * 0.9, spin = 0, free = false, shake = 0 }
		S.loop(function(dt, t)
			if not jaw[1][1].Parent then
				return false
			end
			local wob = math.sin(t * 50) * 0.12 * st.shake
			local scf = S.face(A + UP * math.abs(wob), d) * CFrame.Angles(0, 0, wob)
			if skull.Parent then
				S.place(skull, scf * CFrame.new(0, -0.6, 0))
			end
			local jcf
			if st.free then
				st.spin = st.spin + dt * 18
				jcf = CFrame.new(st.jp) * CFrame.Angles(0, st.spin, 0)
			else
				jcf = scf * CFrame.new(0, -0.9 - math.abs(math.sin(t * 30)) * 0.3 * st.shake, -0.2)
			end
			for i = 1, 3 do
				jaw[i][1].CFrame = jcf * jaw[i][2]
			end
			return true
		end, L)
		S.say(A + UP * 2, "AH... AH AH...", cB, 0.6)
		S.anim(0.6, function(a)
			st.shake = a
		end)
		local mid = (A + F) / 2
		local strip = S.part({ size = Vector3.new(1.6, 0.1, (F - A).Magnitude), color = c, neon = true, transp = 0.5, shadow = false, life = 1.5,
			cf = CFrame.lookAt(S.ground(mid) + UP * 0.08, S.ground(mid) + UP * 0.08 + d) })
		S.fade(strip, 1.4)
		S.warn(P, 2.8, 0.7, c)
		local seen = {}
		local back = {}
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				st.free = true
				S.show("label", A + UP * 3, { tx = "AH AH AH AH!", c = cB, size = 1 })
				local from = st.jp
				S.anim(0.45, function(a)
					local p = from:Lerp(F, S.ease.out(a))
					S.sweep(u, st.jp, p, 2.4, 6 * k, { knock = 10, fx = item.fx, bag = w }, seen)
					st.jp = p
				end, function()
					for t in pairs(seen) do
						S.status(t, "confuse", 1.2, 1, u)
					end
				end)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				-- ritorno: curva di lato, come un boomerang
				S.anim(0.5, function(a)
					local p = F:Lerp(A - UP * 0.9, a) + side * math.sin(a * math.pi) * 3
					S.sweep(u, st.jp, p, 2.4, 3 * k, { knock = 8, fx = item.fx, bag = w }, back)
					st.jp = p
				end, function()
					st.free = false
					st.shake = 0
					S.show("label", A + UP * 2.5, { tx = "CLIC!", c = cB, size = 0.8 })
					S.say(A + UP * 3.5, "...EHM. DOVE ERAVAMO?", cB, 0.6)
				end)
			end },
			{ 2.2, function()
				for i = 1, 3 do
					S.fade(jaw[i][1], 0.3)
				end
				if skull.Parent then
					S.fade(skull, 0.3)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return laugh(ps, item, w)
		end,
	}
end
