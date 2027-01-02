-- FILO DI SETA (stella N, shoot): il filo appiccicoso che tira il nemico verso di te resta. Al primo colpo
-- e poi ogni quattro, ai lati del nemico spuntano due paletti e un ragnetto ci tende un filo di seta,
-- come la corda di una fionda (il cerchio e' l'avviso). Si aggrappa al centro e tira, tira, "TIRA..."
-- finche' il filo e' tutto teso... poi molla: "TWANG!", il filo scatta e il nemico vola via, mentre il
-- ragnetto ci dondola sopra felice: "WHEEE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILK = Color3.fromRGB(240, 240, 250)
	local DARK = Color3.fromRGB(45, 40, 50)

	local function seg(p, a, b)
		local d = (b - a).Magnitude
		if d > 0.05 and p.Parent then
			p.Size = Vector3.new(0.18, 0.18, d)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	local function sling(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not e then
			return
		end
		w.setaT = G.now() + 2.6
		local k = S.mul(item)
		local cS = item.colors[1] or SILK
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.5
		local H = UP * 2.2
		local A, B = P + side * 6 + H, P - side * 6 + H
		local poles = {}
		for i = 1, 2 do
			local at = (i == 1) and A or B
			poles[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.4, 0.4), color = item.colors[2] or Color3.fromRGB(200, 200, 215), life = L, cf = CFrame.new(at - UP * 1.1) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		local s1 = S.part({ size = Vector3.new(0.18, 0.18, 1), color = cS, neon = true, life = L })
		local s2 = S.part({ size = Vector3.new(0.18, 0.18, 1), color = cS, neon = true, life = L })
		local body = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = DARK, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = DARK, life = L })
		local st = { M = A, draw = 0 }
		S.loop(function(dt, t)
			if not s1.Parent then
				return false
			end
			local tip = A:Lerp(B, st.draw)
			if st.draw < 1 then
				seg(s1, A, tip)
				s2.Transparency = 1
				st.M = tip
			else
				seg(s1, A, st.M)
				seg(s2, st.M, B)
				s2.Transparency = 0
			end
			local look = (st.M - G.pos(u))
			look = Vector3.new(look.X, 0, look.Z)
			local cf = S.face(st.M + UP * 0.5, look.Magnitude > 0.1 and look.Unit or d)
			body.CFrame = cf * CFrame.new(0, 0, 0.3)
			head.CFrame = cf * CFrame.new(0, 0, -0.5)
			return true
		end, L)
		S.say(A + UP * 2, "TESSO...", cS, 0.5)
		S.warn(P, 3.5, 1.1, c)
		S.anim(0.4, function(a)
			st.draw = a * 0.999
		end, function()
			st.draw = 1
			st.M = (A + B) / 2
		end)
		G.after(0.45, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "TIRA...", c = cS, size = 0.8 })
			local m0 = (A + B) / 2
			S.anim(0.6, function(a)
				st.M = m0 - d * 5 * S.ease.out(a) + side * math.sin(a * 40) * 0.08
			end)
		end, "seta tira")
		G.after(1.15, function()
			if not u.alive then
				return
			end
			local m0 = st.M
			local mid = (A + B) / 2
			S.show("label", P + UP * 7, { tx = "TWANG!", c = c, size = 1.3 })
			S.shake(P, 0.4)
			S.hit(u, P - d * 2.5, 5, 7 * k, { knock = 30, up = 10, fx = item.fx, bag = w })
			S.show("glyphs", P + UP * 2, { tx = "~", c = cS, n = 5 })
			S.anim(0.6, function(a)
				local wob = math.cos(a * 18) * (1 - a)
				st.M = mid + (m0 - mid) * wob
			end)
			S.say(body, "WHEEE!", c, 0.5)
		end, "seta twang")
		G.after(2.1, function()
			S.fade(s1, 0.3)
			S.fade(s2, 0.3)
			S.fade(poles[1], 0.3)
			S.fade(poles[2], 0.3)
			S.fade(body, 0.3)
			S.fade(head, 0.3)
		end, "seta fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.setaT or 0) then
				return
			end
			sling(ps, item, w)
		end,
	}
end
