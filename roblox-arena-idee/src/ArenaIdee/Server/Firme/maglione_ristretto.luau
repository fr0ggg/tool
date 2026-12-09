-- MAGLIONE RISTRETTO (stella N, throw): il maglione lavato a 90 gradi che fa restringere vola come sempre.
-- In piu' accanto al nemico spunta l'ETICHETTA gigante del maglione, con il termometro: "LAVARE A 30°".
-- Ma qualcuno gira la manopola... il termometro sale a 30, 60, 90 gradi (ogni scatto ha il suo cerchio) e
-- a ogni scatto il nemico si restringe un po' di piu': "STRETTINO...", "STRETTO!". A 90 gradi il vapore
-- fischia: "INFELTRITO!", e lui rimbalza via piccolo piccolo come una pallina di lana.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOT = Color3.fromRGB(240, 50, 40)
	local TAG = Color3.fromRGB(250, 248, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or Color3.fromRGB(200, 40, 50)
			local c = G.fxColor(item.fx, HOT)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local T = P + side * 4.5 + UP * 4
				local L = 3.6
				local F = CFrame.lookAt(T, T - d)
				local tag = S.part({ size = Vector3.new(3.4, 4.6, 0.15), color = TAG, mat = "Fabric", life = L, cf = F })
				local icon = S.part({ size = Vector3.new(2, 1.4, 0.2), color = cW, mat = "Fabric", life = L, cf = F * CFrame.new(0, 1.2, 0) })
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.5, 0.5), color = Color3.new(1, 1, 1), transp = 0.4, life = L, cf = F * CFrame.new(0, -0.9, -0.15) * CFrame.Angles(0, 0, math.pi / 2) })
				local bulb = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = HOT, neon = true, life = L, cf = F * CFrame.new(0, -2.2, -0.15) })
				local fill = S.part({ size = Vector3.new(0.3, 0.1, 0.3), color = HOT, neon = true, life = L })
				local st = { lvl = 0, shake = 0 }
				local parts = { tag, icon, tube, bulb, fill }
				S.loop(function(dt, t)
					if not fill.Parent then
						return false
					end
					local h = 0.1 + 2.4 * st.lvl
					local j = CFrame.new(math.sin(t * 50) * 0.08 * st.shake, 0, 0)
					fill.Size = Vector3.new(0.3, h, 0.3)
					fill.CFrame = F * j * CFrame.new(0, -2 + h / 2, -0.25)
					tag.CFrame = F * j * CFrame.Angles(0, 0, math.sin(t * 3) * 0.06)
					return S.alive(rec)
				end, L)
				S.say(T + UP * 3.5, "LAVARE A 30°", cW, 0.8)
				local function step(t0, deg, lvl, txt, dmg, shrink, last)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", T + UP * 3, { tx = deg, c = HOT, size = 1 })
						S.anim(0.3, function(a)
							st.lvl = st.lvl + (lvl - st.lvl) * a
						end)
						S.warn(P, last and 4 or 3.5, 0.65, c)
						if last then
							st.shake = 1
							S.show("smoke", T + UP * 2, { c = Color3.new(1, 1, 1), n = 6 })
							S.say(T + UP * 3.5, "FIIIIIIII!", HOT, 0.6)
						end
					end, "maglione gradi")
					G.after(t0 + 0.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = txt, c = cW, size = last and 1.3 or 0.9 })
						local _, got = S.hit(u, P, last and 4 or 3.5, dmg * k, { knock = last and 10 or 0, up = last and 18 or nil, fx = item.fx, bag = rec })
						for i = 1, #got do
							S.status(got[i].u, "shrink", shrink, 1, u)
						end
						if last then
							S.show("props", P + UP * 2, { mode = "ball", c = cW, c2 = TAG, n = 12, size = 0.4 })
							G.after(0.4, function()
								for i = 1, #parts do
									S.fade(parts[i], 0.3)
								end
							end, "maglione via")
						else
							S.show("glyphs", P + UP * 3, { tx = "><", c = cW, n = 4 })
						end
					end, "maglione restringe")
				end
				step(0.25, "30°", 0.33, "STRETTINO...", 3, 1.5, false)
				step(1.0, "60°", 0.66, "STRETTO!", 3, 2.2, false)
				step(1.75, "90°!!", 1, "INFELTRITO!", 6, 3.5, true)
			end, "maglione_ristretto")
		end,
	}
end
