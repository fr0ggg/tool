-- SPADA GONFIABILE (stella M, melee): i colpi morbidi che fanno volare via con un BOING restano. Al primo
-- colpo e poi ogni quarto, gonfi la spada con due soffi ("FFFSSS... FFFSSS!") e diventa uno SPADONE di
-- plastica lungo fino al nemico. E parte la cerimonia da cavaliere: la punta gli tocca piano una spalla,
-- "TI NOMINO...", poi l'altra, "...CAVALIERE...". La spada si alza tutta tremolante (il cerchio e'
-- l'avviso) e cala a tutta forza: "...DEL GONFIABILE! BOOOING!", e lui rimbalza via tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HILT = Color3.fromRGB(60, 60, 70)

	local function knight(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 32)
		if not e then
			return
		end
		local T = 3.4
		w.gonfBusy = G.now() + T
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(250, 220, 40)
		local c2 = item.colors[2] or Color3.fromRGB(90, 200, 255)
		local c = G.fxColor(item.fx, c2)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local piv = O + d * 1.5 + UP * 2.5
		local len = math.clamp(Vector3.new(P.X - piv.X, 0, P.Z - piv.Z).Magnitude, 6, 22)
		local blade = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = c1, mat = "SmoothPlastic", life = T })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c1, life = T })
		local guard = S.part({ size = Vector3.new(4, 0.8, 0.8), color = c2, life = T })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.6, 0.6), color = HILT, life = T })
		-- g = gonfiaggio, ang = 0 dritta in su / pi/2 orizzontale, yaw = di lato (spalle), wob = tremolio
		local st = { g = 0.15, ang = 0, yaw = 0, wob = 1 }
		S.loop(function(dt, t)
			if not blade.Parent then
				return false
			end
			local L = len * st.g
			local th = 1.6 * st.g + 0.3
			local wob = math.sin(t * 16) * 0.06 * st.wob
			local fwd = (d * math.cos(st.yaw) + side * math.sin(st.yaw)).Unit
			local base = CFrame.lookAt(piv, piv + fwd) * CFrame.Angles(math.pi / 2 - st.ang + wob, 0, 0)
			blade.Size = Vector3.new(L, th, th)
			blade.CFrame = base * CFrame.new(0, 0, -L / 2 - 0.5) * CFrame.Angles(0, math.pi / 2, 0)
			tip.Size = Vector3.new(th, th, th) * 1.05
			tip.CFrame = base * CFrame.new(0, 0, -L - 0.5)
			guard.CFrame = base * CFrame.new(0, 0, -0.3)
			grip.CFrame = base * CFrame.new(0, 0, 0.5) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, T)
		S.say(u.root, "FFFSSS...", c2, 0.4)
		S.anim(0.4, function(a)
			st.g = 0.15 + 0.35 * S.ease.elastic(a)
		end)
		G.after(0.45, function()
			S.say(u.root, "FFFSSS!", c2, 0.4)
			S.anim(0.4, function(a)
				st.g = 0.5 + 0.5 * S.ease.elastic(a)
			end)
		end, "gonfiabile soffio")
		S.warn(P, 3.2, 1.9, c)
		-- l'altezza della spalla: la punta scende quasi in orizzontale, un po' di lato
		local sh = math.atan(1.4 / len)
		local function tap(t0, yaw, tx)
			S.seq({
				{ t0, function()
					local a0, y0 = st.ang, st.yaw
					S.anim(0.3, function(a)
						st.ang = a0 + (math.pi / 2 - 0.08 - a0) * S.ease.out(a)
						st.yaw = y0 + (yaw - y0) * a
					end)
				end },
				{ t0 + 0.3, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5.5, { tx = tx, c = c1, size = 0.9 })
					S.hit(u, P, 3.2, 2 * k, { knock = 2, fx = item.fx, bag = w })
					local a0 = st.ang
					S.anim(0.15, function(a)
						st.ang = a0 - 0.25 * math.sin(a * math.pi)
					end)
				end },
			})
		end
		tap(0.95, sh, "TI NOMINO...")
		tap(1.45, -sh, "...CAVALIERE...")
		S.seq({
			{ 1.9, function()
				st.wob = 3
				S.warn(P, 4.2, 0.8, c)
				local mid = piv:Lerp(P, 0.5)
				mid = Vector3.new(mid.X, P.Y + 0.1, mid.Z)
				S.part({ size = Vector3.new(2.5, 0.1, len), color = c, neon = true, transp = 0.65, life = 0.8, cf = CFrame.lookAt(mid, mid + d) })
				local a0, y0 = st.ang, st.yaw
				S.anim(0.35, function(a)
					st.ang = a0 * (1 - S.ease.out(a))
					st.yaw = y0 * (1 - a)
				end)
				S.say(tip, "...DEL GONFIABILE!", c1, 0.7)
			end },
			{ 2.5, function()
				st.wob = 1
				S.anim(0.2, function(a)
					st.ang = a * a * math.pi / 2
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "BOOOING!", c = c1, size = 1.4 })
					S.show("ring", P + UP * 0.5, { c = c2, r = 5, n = 2 })
					S.show("confetti", P + UP * 3, { c = c1, c2 = c2, n = 14 })
					S.shake(P, 0.5)
					S.hit(u, P, 4.2, 8 * k, { knock = 20, up = 26, fx = item.fx, bag = w })
					S.anim(0.5, function(a)
						st.ang = (math.pi / 2) * (1 - S.ease.elastic(a) * 0.8)
					end)
				end)
			end },
			{ 3.0, function()
				for _, p in ipairs({ blade, tip, guard, grip }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.gonfBusy or 0) then
				return
			end
			knight(ps, item, w)
		end,
	}
end
