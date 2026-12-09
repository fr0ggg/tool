-- PETALI (stella S, strike): la pioggia romantica che rallenta resta. In piu' sei PETALI giganti arrivano
-- planando da sei parti diverse, come aeroplanini di carta, e si posano a terra uno alla volta attorno al
-- nemico: "1... 2... 3..." finche' il FIORE e' completo, con lui al posto del bottone giallo (il cerchio e'
-- l'avviso): "UN FIORE PERFETTO!". Poi il fiore si mette a girare come una giostra, sempre piu' forte, i
-- petali si alzano a coppa... e "VIA!": la giostra lo scaglia lontano e i petali volano via girando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 80)
	local PINK = Color3.fromRGB(255, 150, 180)
	local GOLD = Color3.fromRGB(255, 210, 70)
	local NP = 6
	local RAD = 3.4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[1] or RED
				local cP = item.colors[2] or PINK
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.6
				local petals = {}
				for i = 1, NP do
					petals[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 0.35, 4.4), color = (i % 2 == 0) and cP or cR, mat = "Fabric", life = L })
				end
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6, 2.6), color = GOLD, transp = 1, life = L, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				-- f[i] = 0..1 volo del petalo, spin = giro della giostra, cupv = petali alzati, fling = volo via
				local st = { f = {}, spin = 0, ang = 0, cupv = 0, fling = 0 }
				local starts = {}
				for i = 1, NP do
					local a = i * math.pi * 2 / NP + 0.6
					starts[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 18 + UP * (9 + (i % 3) * 2)
					st.f[i] = 0
				end
				S.loop(function(dt, t)
					if not petals[1].Parent then
						return false
					end
					st.ang = st.ang + dt * st.spin * 12
					for i = 1, NP do
						local a = i * math.pi * 2 / NP + st.ang
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						local home = CFrame.lookAt(P + out * (RAD + st.fling * 14) + UP * (0.3 + st.cupv * 1.2 + st.fling * 4), P + out * 20) * CFrame.Angles(0.7 * st.cupv + st.fling * 3, 0, 0)
						local f = st.f[i]
						if f < 1 then
							-- volo planato: ondeggia di lato mentre scende
							local p = starts[i]:Lerp(home.Position, f) + Vector3.new(math.sin(f * 9 + i), 0, math.cos(f * 7 + i)) * (1 - f) * 2
							petals[i].CFrame = CFrame.new(p) * CFrame.Angles(math.sin(f * 12) * 0.5, a, math.cos(f * 10) * 0.4)
						else
							petals[i].CFrame = home
						end
						petals[i].Transparency = (f <= 0) and 1 or st.fling
					end
					return S.alive(rec) and u.alive
				end, L)
				S.warn(P, 4.5, 1.5, c)
				for i = 1, NP do
					local t0 = 0.05 + (i - 1) * 0.16
					S.seq({
						{ t0, function()
							S.anim(0.5, function(a)
								st.f[i] = math.max(0.01, a)
							end, function()
								S.show("label", P + UP * (4 + i * 0.3), { tx = tostring(i), c = cP, size = 0.6 })
							end)
						end },
					})
				end
				S.seq({
					{ 1.35, function()
						ring.Transparency = 0
						S.say(P + UP * 7, "UN FIORE PERFETTO!", cR, 0.9)
						S.show("sparkle", P + UP * 2, { c = GOLD, n = 8 })
						if u.alive then
							local _, list = S.hit(u, P, 4.5, 3 * k, { knock = 1, fx = item.fx, bag = rec })
							for i = 1, #(list or {}) do
								S.status(list[i].u, "slow", 1.2)
							end
						end
						S.anim(1.1, function(a)
							st.spin = a * a
							st.cupv = S.ease.out(a)
						end)
					end },
					{ 1.85, function()
						S.say(P + UP * 5, "GIRA, GIRA...", cP, 0.6)
						S.warn(P, 4.5, 0.65, c)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "VIA!", c = cR, size = 1.3 })
						S.show("ring", P + UP, { c = cP, r = 7 })
						S.hit(u, P - d * 1.2, 5, 8 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
						S.fade(ring, 0.3)
						S.anim(0.6, function(a)
							st.fling = a
						end)
					end },
				})
			end, "petali")
		end,
	}
end
