-- MOLECOLA (stella L, throw): le palline che rimbalzano come un flipper restano. Al primo lancio e poi ogni
-- quattro, sopra il nemico si monta una MOLECOLA gigante pezzo per pezzo: "O!", "H!", "H!", e i bastoncini
-- si incastrano. Poi la molecola si scalda e vibra sempre di piu' (il cerchio e' l'avviso) finche'
-- "LEGAME ROTTO!": le tre palle si staccano e piombano giu' una dopo l'altra, BOING BOING... BOOONG!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 50)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local STICK = Color3.fromRGB(150, 150, 160)
	local ROT = CFrame.Angles(0, math.pi / 2, 0)

	local function build(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.molBusy = G.now() + 3
		local k = S.mul(item)
		local cO = item.colors[1] or RED
		local cH = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cO)
		G.after(0.15, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local C = P + UP * 7
			local L = 2.7
			local balls = {
				S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cO, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = cH, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = cH, life = L }),
			}
			local sticks = {
				S.part({ shape = "Cylinder", size = Vector3.new(2, 0.4, 0.4), color = STICK, life = L }),
				S.part({ shape = "Cylinder", size = Vector3.new(2, 0.4, 0.4), color = STICK, life = L }),
			}
			-- posto di ogni atomo nella molecola (a V, come l'acqua) e dove cadra'
			local HOME = { Vector3.new(0, 0, 0), side * 2.2 - UP * 1.7, -side * 2.2 - UP * 1.7 }
			local LAND = { P, P + side * 1.5 - d * 0.8, P - side * 1.5 + d * 0.8 }
			local st = { pos = {}, set = { false, false, false }, free = { false, false, false }, wob = 0, spin = 0 }
			for i = 1, 3 do
				st.pos[i] = G.pos(u) + UP * 2
				balls[i].Transparency = 1
			end
			S.loop(function(dt, t)
				if not balls[1].Parent then
					return false
				end
				st.spin = st.spin + dt * (0.6 + st.wob * 3)
				local rot = CFrame.Angles(0, st.spin, 0)
				for i = 1, 3 do
					if st.set[i] and not st.free[i] then
						local j = Vector3.new(math.sin(t * 47 + i), math.sin(t * 53 + i * 2), math.cos(t * 41 + i)) * st.wob * 0.5
						st.pos[i] = C + rot:VectorToWorldSpace(HOME[i]) + j
					end
					balls[i].CFrame = CFrame.new(st.pos[i])
				end
				for s = 1, 2 do
					local a, b = st.pos[1], st.pos[s + 1]
					local ok = st.set[1] and st.set[s + 1] and not (st.free[1] or st.free[s + 1])
					sticks[s].Transparency = ok and 0 or 1
					if ok then
						sticks[s].Size = Vector3.new((b - a).Magnitude, 0.4, 0.4)
						sticks[s].CFrame = CFrame.lookAt((a + b) / 2, b) * ROT
					end
				end
				return t < L
			end, L)
			local NAMES = { "O!", "H!", "H!" }
			for i = 1, 3 do
				G.after(0.2 * (i - 1), function()
					local from = G.pos(u) + UP * 2
					balls[i].Transparency = 0
					S.anim(0.25, function(a)
						st.pos[i] = from:Lerp(C + HOME[i], a) + UP * 3 * a * (1 - a)
					end, function()
						st.set[i] = true
						S.say(balls[i], NAMES[i], i == 1 and cO or cH, 0.3)
					end)
				end, "molecola")
			end
			S.warn(P, 4, 1.25, c)
			S.anim(1.2, function(a)
				st.wob = a * a * 1.4
			end)
			G.after(0.75, function()
				S.say(C + UP * 3, "SI SCALDA...", c, 0.5)
			end, "molecola")
			G.after(1.25, function()
				if not u.alive then
					return
				end
				S.show("label", C + UP * 3, { tx = "LEGAME ROTTO!", c = c, size = 1.3 })
				S.show("sparkle", C, { c = c, n = 6 })
				local ORDER = { 2, 3, 1 }
				for n = 1, 3 do
					local i = ORDER[n]
					G.after(0.12 * (n - 1), function()
						st.free[i] = true
						local from = st.pos[i]
						S.anim(0.3, function(a)
							st.pos[i] = from:Lerp(LAND[i] + UP * 0.9, a * a)
						end, function()
							if not u.alive then
								return
							end
							local big = (i == 1)
							S.show("label", LAND[i] + UP * 4, { tx = big and "BOOONG!" or "BOING!", c = big and cO or cH, size = big and 1.3 or 0.9 })
							S.fx("pop", { c = big and cO or cH, pos = LAND[i], r = big and 3.5 or 2.5 })
							S.hit(u, LAND[i], big and 3.5 or 3, (big and 7 or 4) * k, { knock = big and 16 or 6, up = big and 14 or 4, fx = item.fx, bag = w })
							S.fade(balls[i], 0.5)
						end)
					end, "molecola")
				end
				S.fade(sticks[1], 0.2)
				S.fade(sticks[2], 0.2)
			end, "molecola")
		end, "molecola")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.molBusy or 0) then
				return
			end
			build(ps, item, w)
		end,
	}
end
