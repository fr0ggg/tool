-- CANNONE D'ARIA (stella M, shoot): i colpi d'aria compressa che scaraventano restano. Al primo colpo e
-- poi ogni tre il cannone fa "PUFF!" e sputa un grosso ANELLO DI FUMO che vola piano verso il nemico
-- allargandosi. Arrivato sopra di lui si piega in orizzontale e gli scende attorno come un LAZO (il cerchio
-- e' l'avviso): "STRIZZ!", si stringe in vita e lo tiene fermo. Poi "TIRA!": il lazo di fumo lo strattona
-- in aria e verso di te, e si sfa in tanti sbuffi: "POF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(225, 235, 245)
	local N = 10

	local function lasso(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.lassoBusy = G.now() + 2.6
		local k = S.mul(item)
		local cS = item.colors[1] or SMOKE
		local c = G.fxColor(item.fx, cS)
		G.after(0.1, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local A = G.pos(u) + UP * 2.5 + d * 2
			local L = 2.2
			local puffs = {}
			for i = 1, N do
				puffs[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cS, transp = 0.2, life = L, cf = CFrame.new(A) })
			end
			-- st.flat: 0 = anello in piedi (vola), 1 = anello disteso (lazo)
			local st = { pos = A, r = 0.8, flat = 0, spin = 0 }
			S.loop(function(dt)
				if not puffs[1].Parent then
					return false
				end
				st.spin = st.spin + dt * 4
				local base = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(-math.pi / 2 * st.flat, 0, 0)
				for i = 1, N do
					local a = st.spin + i * math.pi * 2 / N
					puffs[i].CFrame = base * CFrame.new(math.cos(a) * st.r, math.sin(a) * st.r, 0)
				end
				return u.alive
			end, L)
			S.show("label", A + UP * 2, { tx = "PUFF!", c = cS, size = 1 })
			S.fx("muzzle", { c = cS, pos = A })
			S.warn(P, 3.5, 1.0, c)
			S.anim(0.65, function(a)
				st.pos = A:Lerp(P + UP * 6, a)
				st.r = 0.8 + 2.7 * a
			end, function()
				S.anim(0.3, function(a)
					st.flat = a
					st.pos = (P + UP * 6):Lerp(P + UP * 2.5, a)
				end)
			end)
			S.seq({
				{ 0.95, function()
					if not u.alive then
						return
					end
					S.say(P + UP * 6, "STRIZZ!", c, 0.6)
					S.anim(0.2, function(a)
						st.r = 3.5 - 2.3 * a
					end)
					local _, list = S.hit(u, P, 3.5, 4 * k, { knock = 0, fx = item.fx, bag = w })
					for i = 1, #list do
						S.status(list[i].u, "glue", 0.6, 1, u)
					end
					S.warn(P, 3, 0.55, c)
				end },
				{ 1.5, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TIRA!", c = c, size = 1.3 })
					local _, list = S.hit(u, P, 3, 8 * k, { knock = 0, up = 22, fx = item.fx, bag = w })
					for i = 1, #list do
						local tg = list[i].u
						if tg.alive then
							G.knock(tg, G.flatDir(G.pos(tg), G.pos(u)) * 26)
						end
					end
					S.anim(0.3, function(a)
						st.pos = (P + UP * 2.5):Lerp(P + UP * 9, a)
					end)
				end },
				{ 1.85, function()
					S.show("label", st.pos + UP, { tx = "POF!", c = cS, size = 0.9 })
					S.show("smoke", st.pos, { c = cS, n = 8, r = 3 })
					for i = 1, N do
						S.fade(puffs[i], 0.3)
					end
				end },
			})
		end, "cannone lazo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.lassoBusy or 0) then
				return
			end
			lasso(ps, item, w)
		end,
	}
end
