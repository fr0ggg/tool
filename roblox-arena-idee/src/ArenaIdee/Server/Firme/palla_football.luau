-- PALLA DA FOOTBALL (stella R, throw): il lancio a spirale che trapassa resta. In piu' per terra compare lo
-- SCHEMA dell'allenatore disegnato col gesso: due crocette e una freccia a zig-zag da te fino al nemico,
-- che viene cerchiato (l'avviso). "HUT... HUT... VIA!": una seconda palla corre a spirale lungo lo schema,
-- curva dopo curva, e chi sta sulle linee viene sbalzato. In fondo si pianta nel cerchio: "META!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(245, 245, 240)
	local BOARD = Color3.fromRGB(40, 90, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and u.root) then
					return
				end
				local k = S.mul(item)
				local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(150, 90, 50))
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local A = S.ground(G.pos(u))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local len = math.max(8, (P - A).Magnitude)
				local pts = { A + d * 3, A + d * (len * 0.38) + side * 5, A + d * (len * 0.7) - side * 5, P }
				local L = 3.3
				-- lo schema col gesso: tre tratti che si disegnano uno dopo l'altro
				for i = 1, 3 do
					local a, b = pts[i], pts[i + 1]
					local seg = S.part({ size = Vector3.new(0.45, 0.1, (b - a).Magnitude), color = CHALK, neon = true, transp = 1,
						cf = CFrame.lookAt((a + b) / 2 + UP * 0.1, b + UP * 0.1), life = L })
					G.after(0.12 * i, function()
						seg.Transparency = 0.15
					end, "football gesso")
				end
				for i = 2, 3 do
					for j = -1, 1, 2 do
						S.part({ size = Vector3.new(0.4, 0.1, 2.4), color = BOARD, neon = true, life = L,
							cf = CFrame.new(pts[i] + UP * 0.12) * CFrame.Angles(0, math.rad(45 * j), 0) })
					end
				end
				S.warn(P, 3.5, 1.9, c)
				S.show("ring", P + UP * 0.3, { c = CHALK, n = 2, r = 4 })
				S.say(u.model, "HUT... HUT...", c, 0.8)
				local ball = S.model(item, { height = 1.8 })
				S.remove(ball, L)
				S.place(ball, CFrame.new(A + UP * 3))
				local seen = {}
				local prev = pts[1] + UP * 2
				G.after(0.85, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(u.model, "VIA!", c, 0.5)
					S.anim(1, function(a)
						if not ball.Parent then
							return
						end
						local f = a * 3
						local i = math.min(3, math.floor(f) + 1)
						local pa, pb = pts[i], pts[i + 1]
						local pos = pa:Lerp(pb, f - (i - 1)) + UP * (2 + math.sin(a * math.pi) * 1.5)
						S.place(ball, CFrame.lookAt(pos, pos + (pb - pa)) * CFrame.Angles(0, 0, a * 40))
						S.sweep(u, prev, pos, 2, 5 * k, { knock = 12, up = 6, fx = item.fx, bag = rec }, seen)
						prev = pos
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.place(ball, S.face(P + UP * 1, d) * CFrame.Angles(math.rad(-70), 0, 0))
						S.show("label", P + UP * 6, { tx = "META!", c = c, size = 1.3 })
						S.show("confetti", P + UP * 2, { c = CHALK, c2 = c, n = 24 })
						S.shake(P, 0.3)
						S.hit(u, P, 3.5, 9 * k, { knock = 20, up = 10, stun = 0.4, fx = item.fx, bag = rec })
						G.after(0.8, function()
							S.fade(ball, 0.4)
						end, "football via")
					end)
				end, "football corsa")
			end, "palla_football")
		end,
	}
end
