-- SALTO CON L'ASTA (stella R, move): la rincorsa e il volo sopra tutti restano. Ma l'asta che lasci a terra
-- non vuole stare ferma: "TOCCA A ME!", e parte a fare il salto da sola, ribaltandosi di punta in punta
-- come una ruota verso il nemico. Dove ricadra' si accende un cerchio (l'avviso): "TOC!" a meta' strada e
-- "TOC!" addosso a lui, che viene sbalzato in aria. Poi accanto spunta la bandierina del giudice: "VALIDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LP = 9

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(240, 210, 40)
		local c2 = item.colors[2] or Color3.fromRGB(30, 30, 30)
		local c = G.fxColor(item.fx, c1)
		local O = S.ground(G.pos(u))
		local L = 3.2
		local pole = S.part({ size = Vector3.new(0.45, LP, 0.45), color = c1, life = L })
		local band = S.part({ size = Vector3.new(0.55, 1.2, 0.55), color = c2, life = L })
		local st = { pos = O + UP * (LP / 2), ang = 0, d = S.dir(u, ps.aim) }
		local side = Vector3.new(-st.d.Z, 0, st.d.X)
		S.loop(function()
			if not pole.Parent then
				return false
			end
			local dv = UP * math.cos(st.ang) + st.d * math.sin(st.ang)
			local cf = CFrame.fromMatrix(st.pos, side, dv)
			pole.CFrame = cf
			band.CFrame = cf * CFrame.new(0, LP / 2 - 0.6, 0)
			return true
		end, L)
		S.say(pole, "TOCCA A ME!", c1, 0.6)
		G.after(0.2, function()
			local e = S.enemy(u, 55)
			if not (e and u.alive) then
				S.fade(pole, 0.3)
				S.fade(band, 0.3)
				return
			end
			local P = S.ground(G.pos(e))
			local d = G.flatDir(O, P)
			if d.Magnitude < 0.1 then
				d = st.d
			end
			st.d = d
			side = Vector3.new(-d.Z, 0, d.X)
			local X = { O, O:Lerp(P, 0.5), P }
			local dmg = { 4, 8 }
			S.warn(X[2], 3, 0.7, c)
			local function flip(i)
				S.anim(0.6, function(a)
					st.pos = X[i]:Lerp(X[i + 1], a) + UP * (LP / 2 + 6 * 4 * a * (1 - a))
					st.ang = (i - 1 + a) * math.pi
				end, function()
					if not u.alive then
						return
					end
					local T = X[i + 1]
					S.show("label", T + UP * 7, { tx = "TOC!", c = c1, size = 0.9 + i * 0.2 })
					S.fx("thud", { pos = T, r = 3 })
					S.hit(u, T, 3.2, dmg[i] * k, { knock = 8 + 8 * i, up = 4 + 6 * i, stun = 0.2 * i, fx = item.fx, bag = bag })
					if i == 1 then
						S.warn(P, 3.2, 0.7, c)
						flip(2)
					else
						S.shake(T, 0.3)
					end
				end)
			end
			G.after(0.3, function()
				flip(1)
			end, "asta salto")
			G.after(1.9, function()
				local F = P + side * 3.5
				local stick = S.part({ size = Vector3.new(0.2, 4, 0.2), color = Color3.fromRGB(90, 70, 50), cf = CFrame.new(F + UP * 2), life = 1.3 })
				local flag = S.part({ size = Vector3.new(0.1, 1.1, 1.6), color = Color3.new(1, 1, 1), cf = S.face(F + UP * 3.4, d) * CFrame.new(0, 0, -0.8), life = 1.3 })
				S.say(flag, "VALIDO!", Color3.new(1, 1, 1), 0.8)
				S.show("sparkle", F + UP * 3, { c = c1, n = 6 })
				G.after(0.9, function()
					for _, p in ipairs({ stick, flag, pole, band }) do
						S.fade(p, 0.35)
					end
				end, "asta via")
			end, "asta bandierina")
		end, "asta mira")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			go(ps, item)
		end,
	}
end
