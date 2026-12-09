-- TASTO DI ACCENSIONE (stella O, buff): accendi e i tuoi colpi partono alla massima potenza, come sempre.
-- In piu' il simbolo dell'accensione si smonta nei suoi due pezzi: la "O" aperta rotola come una ruota
-- fino al nemico e gli cade attorno, piatta per terra ("O..."). Poi dal cielo piomba la stanghetta "I"
-- dritta nel buco, "...I! ON!", e il simbolo completo si accende di verde: "ACCESO!", un'onda di corrente
-- spinge via chi c'e' dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 10
	local R = 4

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cG = item.colors[1] or Color3.fromRGB(60, 255, 120)
			local c = G.fxColor(item.fx, cG)
			local L = 3
			local segs = {}
			for i = 1, N do
				segs[i] = S.part({ size = Vector3.new(0.7, 0.7, 2.6), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = L })
			end
			local bar = S.part({ size = Vector3.new(0.9, 6, 0.9), color = cG, neon = true, transp = 1, life = L })
			local A = S.ground(G.pos(u))
			local st = { C = A, d = S.dir(u, ps.aim), roll = 0, tilt = 0, done = false }
			S.loop(function()
				if st.done or not (bar.Parent and u.alive) then
					return false
				end
				local h = R * math.cos(st.tilt) + 0.35
				local cf = CFrame.lookAt(st.C + UP * h, st.C + UP * h + st.d) * CFrame.Angles(0, 0, st.tilt) * CFrame.Angles(st.roll, 0, 0)
				for i = 1, N do
					local a = (i + 0.5) / 12 * math.pi * 2
					local p = cf * Vector3.new(0, math.cos(a) * R, math.sin(a) * R)
					local tg = cf:VectorToWorldSpace(Vector3.new(0, -math.sin(a), math.cos(a)))
					segs[i].CFrame = CFrame.lookAt(p, p + tg)
				end
				return true
			end, L)
			local P
			-- la "O" rotola dal giocatore al nemico
			G.after(0.15, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(A, P)
				if d.Magnitude > 0.1 then
					st.d = d
				end
				local dist = (P - A).Magnitude
				S.say(A + UP * 6, "O...", cG, 0.5)
				S.anim(0.55, function(a)
					st.C = A:Lerp(P, a)
					st.roll = -a * dist / R
				end, function()
					S.anim(0.2, function(a)
						st.tilt = S.ease.out(a) * math.pi / 2
					end)
					S.fx("thud", { pos = P, r = 3 })
				end)
			end, "accensione rotola")
			G.after(0.9, function()
				if not (u.alive and P) then
					return
				end
				S.warn(P, 2.6, 0.7, c)
				bar.Transparency = 0
				bar.CFrame = CFrame.new(P + UP * 30)
				S.fly(bar, P + UP * 30, P + UP * 3, 0.7, 0)
			end, "accensione stanghetta")
			G.after(1.6, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 7, { tx = "...I! ON!", c = cG, size = 1.2 })
				S.shake(P, 0.5)
				S.hit(u, P, 2.6, 6 * k, { knock = 3, stun = 0.6, fx = item.fx, bag = bag })
				for i = 1, N do
					segs[i].Color = cG
					segs[i].Material = Enum.Material.Neon
				end
				S.warn(P, R + 1, 0.55, c)
			end, "accensione on")
			G.after(2.15, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 8.5, { tx = "ACCESO!", c = cG, size = 1 })
				S.show("ring", P + UP * 0.5, { c = cG, r = R + 2 })
				S.fx("nova", { c = c, pos = P + UP, r = R + 1 })
				S.hit(u, P, R + 1, 7 * k, { knock = 24, up = 8, fx = item.fx, bag = bag })
			end, "accensione onda")
			G.after(2.5, function()
				st.done = true
				for i = 1, N do
					S.fade(segs[i], 0.4)
				end
				S.fade(bar, 0.4)
			end, "accensione fine")
		end,
	}
end
