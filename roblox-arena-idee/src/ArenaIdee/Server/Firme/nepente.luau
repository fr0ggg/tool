-- NEPENTE (stella N, trap): la brocca vegetale in cui si scivola resta. In piu' sotto il nemico si sente un
-- profumino dolce (cuoricini e cerchio rosa: l'avviso) e accanto a lui spunta una NEPENTE GIGANTE con gli
-- occhioni, che inclina verso di lui il suo bordo a strisce, lucido e scivolosissimo: "BORDO SCIVOLOSO!".
-- Il nemico ci scivola sopra e gira tutto attorno alla brocca come su una pista, "WHEEE!", sempre piu'
-- veloce, finche' viene sparato fuori dalla curva: "FIUUU!". La nepente lo guarda volare: "TROPPO GROSSO...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(110, 170, 60)
	local WINE = Color3.fromRGB(130, 30, 55)
	local PINK = Color3.fromRGB(255, 140, 190)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cW = item.colors[2] or WINE
			local c = G.fxColor(item.fx, PINK)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local R, H = 2.6 * sz, 6 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local Q = S.ground(P + Vector3.new(-d.Z, 0, d.X) * (R + 2))
				local toE = G.flatDir(Q, P)
				local L = 3.2
				local st = { y = -H - 1, spin = 0 }
				local body = S.part({ shape = "Cylinder", size = Vector3.new(H, R * 2, R * 2), color = cG, mat = "Grass", life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, R * 2 + 1.4, R * 2 + 1.4), color = cW, life = L })
				local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = cG, life = L })
				local stripes = {}
				for i = 1, 2 do
					stripes[i] = S.part({ size = Vector3.new(0.3, 0.12, R * 2 + 1.2), color = PINK, neon = true, transp = 0.3, life = L })
				end
				local eyes = {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = Color3.new(1, 1, 1), life = L })
				end
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local cf = CFrame.lookAt(Q + UP * st.y, Q + UP * st.y + toE)
					body.CFrame = cf * CFrame.new(0, H / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					local top = cf * CFrame.new(0, H + 0.2, 0) * CFrame.Angles(-0.45, 0, 0)
					rim.CFrame = top * CFrame.Angles(0, 0, math.pi / 2)
					lid.CFrame = cf * CFrame.new(0, H + 1.4, R + 0.6) * CFrame.Angles(1.1, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
					st.spin = st.spin + dt * 3
					for i = 1, 2 do
						stripes[i].CFrame = top * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, st.spin + i * math.pi / 2, 0)
					end
					for i = 1, 2 do
						eyes[i].CFrame = cf * CFrame.new((i == 1) and -0.9 or 0.9, H * 0.7, -R - 0.1)
					end
					return S.alive(rec)
				end, L)
				-- il profumino: l'avviso
				S.warn(P, 3.5, 0.8, c)
				S.say(P + UP * 6, "MMH... CHE PROFUMINO...", PINK, 0.8)
				S.show("glyphs", P + UP * 3, { tx = "♥", c = PINK, n = 6, mode = "spin", dur = 0.8 })
				G.after(0.55, function()
					S.anim(0.25, function(a)
						st.y = (-H - 1) * (1 - S.ease.out(a))
					end)
					S.fx("uproot", { pos = Q, r = R + 1 })
				end, "nepente spunta")
				-- il giro sul bordo scivoloso
				local orbit = { on = false, E = nil, ang = 0, rad = R + 2 }
				G.after(0.85, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(body, "BORDO SCIVOLOSO!", cW, 0.8)
					local _, list = S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
					if list and list[1] then
						orbit.E = list[1].u
						local v = G.pos(orbit.E) - Q
						orbit.ang = math.atan2(v.Z, v.X)
						orbit.on = true
					end
					S.loop(function(dt, t)
						local E = orbit.E
						if not (orbit.on and E and E.alive and S.alive(rec)) then
							return false
						end
						orbit.ang = orbit.ang + dt * (5 + t * 6)
						local want = Q + Vector3.new(math.cos(orbit.ang), 0, math.sin(orbit.ang)) * orbit.rad
						local now = G.pos(E)
						G.pull(E, Vector3.new(want.X - now.X, 0, want.Z - now.Z) * math.min(1, dt * 14))
						return t < 1.1
					end, 1.2)
					S.warn(Q, R + 3.5, 1, c)
				end, "nepente giro")
				G.after(1.3, function()
					if orbit.on and u.alive then
						S.show("label", Q + UP * (H + 3), { tx = "WHEEE!", c = PINK, size = 0.9 })
						S.hit(u, Q, R + 3.5, 2 * k, { knock = 0, fx = item.fx, bag = rec })
					end
				end, "nepente whee")
				G.after(1.9, function()
					orbit.on = false
					if not (S.alive(rec) and u.alive) then
						return
					end
					local E = orbit.E
					local at = (E and E.alive) and G.pos(E) or P
					local tan = Vector3.new(-math.sin(orbit.ang), 0, math.cos(orbit.ang))
					S.show("label", at + UP * 6, { tx = "FIUUU!", c = cG, size = 1.3 })
					S.fx("pulse", { c = PINK, pos = S.ground(at), r = 3 })
					S.hit(u, S.ground(at) - tan * 2, 3.5, 8 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
					S.say(body, "TROPPO GROSSO...", cG, 0.8)
				end, "nepente fiuuu")
				G.after(2.6, function()
					S.anim(0.4, function(a)
						st.y = -(H + 1) * a
					end)
				end, "nepente giu")
			end, "nepente")
		end,
	}
end
