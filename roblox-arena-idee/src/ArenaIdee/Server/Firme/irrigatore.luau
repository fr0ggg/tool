-- IRRIGATORE (stella J, build): la torretta che spruzza resta. In piu' da te parte una canna da giardino
-- verde che serpeggia per terra fino ai piedi del nemico, dove spunta da terra un irrigatore a scomparsa
-- che fa "TIC-TIC-TIC" (il cerchio e' l'avviso). Lungo la canna corre un bozzo d'acqua, "GLU... GLU...":
-- quando arriva in fondo la testina schizza in cielo su un getto enorme, "SPLOSH!", e lancia il nemico.
-- Poi ricade giu' con una pioggerella e un piccolo arcobaleno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 170, 70)
	local WATER = Color3.fromRGB(110, 190, 255)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cH = item.colors[1] or GREEN
			local cY = item.colors[2] or Color3.fromRGB(240, 210, 60)
			local c = G.fxColor(item.fx, WATER)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(G.pos(u) + side * 2)
				-- i punti della canna: una serpentina da te al nemico
				local pts = {}
				for i = 0, N do
					local a = i / N
					local wig = math.sin(a * math.pi * 3) * 1.6 * (1 - a)
					pts[i] = A:Lerp(P, a) + side * wig + UP * 0.3
				end
				local segs = {}
				for i = 1, N do
					local a, b = pts[i - 1], pts[i]
					segs[i] = S.part({ size = Vector3.new(0.5, 0.5, (b - a).Magnitude + 0.3), cf = CFrame.lookAt((a + b) / 2, b), color = cH, life = 3.4 })
				end
				local head = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.4, 1.4), cf = CFrame.new(P - UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2), color = cY, life = 3.4 })
				local nozzle = S.part({ size = Vector3.new(0.4, 0.4, 1.4), cf = CFrame.new(P + UP * 0.2), color = cH, life = 3.4 })
				local bulge = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, transp = 0.2, life = 1.6 })
				S.fx("build", { c = cH, pos = P, r = 3 })
				S.warn(P, 4, 1.3, c)
				S.say(head, "TIC-TIC-TIC", cY, 1)
				-- la testina sale e gira a scatti
				local st = { h = 0, spin = 0, fly = nil }
				S.loop(function(dt, t)
					if not head.Parent then
						return false
					end
					st.spin = st.spin + dt * 6
					local snap = math.floor(st.spin) * 0.5
					local hp = st.fly or (P + UP * (-0.8 + st.h * 1.4))
					head.CFrame = CFrame.new(hp) * CFrame.Angles(0, snap, math.pi / 2)
					nozzle.CFrame = CFrame.new(hp + UP * 0.9) * CFrame.Angles(0, snap, 0) * CFrame.Angles(0.5, 0, 0)
					return t < 3.3
				end, 3.4)
				S.anim(0.3, function(a)
					st.h = S.ease.back(a)
				end)
				-- il bozzo d'acqua corre lungo la canna
				S.anim(1.1, function(a)
					local f = a * N
					local i = math.min(N, math.floor(f) + 1)
					local p = pts[i - 1]:Lerp(pts[i], f - (i - 1))
					if bulge.Parent then
						bulge.CFrame = CFrame.new(p + UP * 0.2)
					end
					for j = 1, N do
						local s = (j == i) and 1.2 or 0.5
						segs[j].Size = Vector3.new(s, s, segs[j].Size.Z)
					end
				end, function()
					S.remove(bulge)
				end)
				S.say(pts[math.floor(N / 2)] + UP * 2, "GLU... GLU...", c, 0.8)
				G.after(0.55, function()
					if S.alive(rec) and u.alive then
						S.show("sparkle", P + UP * 2, { c = c, n = 6, r = 3 })
						S.hit(u, P, 4, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
					end
				end, "irrigatore tic")
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "SPLOSH!", c = c, size = 1.3 })
					S.fx("geyser", { c = c, pos = P, r = 3.5 })
					S.hit(u, P, 4, 9 * k, { knock = 6, up = 24, fx = item.fx, bag = rec })
					local top = P + UP * 14
					S.anim(0.4, function(a)
						st.fly = P:Lerp(top, S.ease.out(a))
					end)
					S.warn(P, 6, 0.6, cY)
				end, "irrigatore getto")
				G.after(1.9, function()
					S.anim(0.4, function(a)
						st.fly = (P + UP * 14):Lerp(P + UP * 0.6, a * a)
					end)
					S.show("rainbow", P + UP * 3, { r = 6, dur = 1.2 })
					if S.alive(rec) and u.alive then
						S.show("smoke", P + UP * 5, { c = c, n = 8 })
						S.hit(u, P, 6, 3 * k, { knock = 8, slow = 1.5, fx = item.fx, bag = rec })
					end
				end, "irrigatore pioggia")
				G.after(2.8, function()
					for i = 1, N do
						S.fade(segs[i], 0.4)
					end
					S.fade(head, 0.4)
					S.fade(nozzle, 0.4)
				end, "irrigatore via")
			end, "irrigatore")
		end,
	}
end
