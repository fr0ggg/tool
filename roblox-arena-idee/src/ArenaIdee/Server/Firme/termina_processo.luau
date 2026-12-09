-- TERMINA PROCESSO (stella O, strike): il colpo secco dove miri resta. In piu' dietro il nemico si alza un
-- enorme INDICATORE della CPU, mezzo quadrante dal verde al rosso con la lancetta: "CPU 40%"... "80%"...
-- "100%!", la lancetta sbatte a fondo scala, il quadrante fuma e il nemico lampeggia di rosso: e' lui il
-- programma che si mangia tutto! Poi "TERMINA!": due sbarre rosse arrivano di taglio da destra e da sinistra
-- e si incrociano su di lui a forma di X (il cerchio e' l'avviso), "PROCESSO TERMINATO", e la lancetta
-- ricade a zero con un sospiro di sollievo: "fiuu...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(90, 95, 105)
	local RED = Color3.fromRGB(230, 40, 40)
	local WHITE = Color3.fromRGB(240, 240, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREY
			local c = G.fxColor(item.fx, item.colors[2] or RED)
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
				local L = 3.4
				local st = { rise = -8, ang = -90, xs = 13 }
				-- quadrante: 7 tacche sull'arco, dal verde al rosso
				local segs = {}
				for i = 1, 7 do
					local a = (i - 1) / 6
					local col = Color3.fromRGB(math.floor(60 + 180 * a), math.floor(200 - 160 * a), 60)
					segs[i] = S.part({ size = Vector3.new(1.7, 0.8, 0.5), color = col, neon = true, life = L })
				end
				local hub = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cG, mat = "Metal", life = L })
				local needle = S.part({ size = Vector3.new(0.3, 3.8, 0.25), color = WHITE, life = L })
				local barA = S.part({ size = Vector3.new(10, 1, 1), color = c, neon = true, transp = 1, life = L })
				local barB = S.part({ size = Vector3.new(10, 1, 1), color = c, neon = true, transp = 1, life = L })
				local G0 = P + d * 5
				S.loop(function(dt, t)
					if not hub.Parent then
						return false
					end
					local base = S.face(G0 + UP * st.rise, -d)
					for i = 1, 7 do
						local th = math.rad(-90 + (i - 1) * 30)
						segs[i].CFrame = base * CFrame.new(math.sin(th) * 4.5, math.cos(th) * 4.5, 0) * CFrame.Angles(0, 0, -th)
					end
					hub.CFrame = base
					local th = math.rad(st.ang + ((st.ang >= 85) and math.sin(t * 50) * 4 or 0))
					needle.CFrame = base * CFrame.Angles(0, 0, -th) * CFrame.new(0, 1.9, -0.4)
					local xc = S.face(P + UP * 3, d)
					barA.CFrame = xc * CFrame.new(st.xs, 0, 0) * CFrame.Angles(0, 0, math.rad(45))
					barB.CFrame = xc * CFrame.new(-st.xs, 0, 0) * CFrame.Angles(0, 0, math.rad(-45))
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.rise = -8 + 9 * S.ease.back(a)
				end)
				local function swing(to, tx, col)
					if not S.alive(rec) then
						return
					end
					local from = st.ang
					S.anim(0.25, function(a)
						st.ang = from + (to - from) * S.ease.out(a)
					end)
					S.show("label", G0 + UP * 8, { tx = tx, c = col, size = 0.9 })
				end
				S.seq({
					{ 0.35, function() swing(-18, "CPU 40%", Color3.fromRGB(120, 200, 60)) end },
					{ 0.7, function() swing(54, "CPU 80%", Color3.fromRGB(240, 170, 40)) end },
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						swing(90, "CPU 100%!", c)
						S.show("smoke", G0 + UP * 5, { c = GREY, n = 6 })
						if e and e.alive then
							S.show("tint", e, { c = c, dur = 1 })
						end
						S.warn(P, 4, 0.85, c)
						S.say(u.model, "TERMINA!", c, 0.7)
					end },
					{ 1.35, function()
						barA.Transparency = 0
						barB.Transparency = 0
						S.anim(0.5, function(a)
							st.xs = 13 * (1 - S.ease.inOut(a))
						end)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("blast", { c = c, pos = P + UP * 2, r = 4 })
						S.shake(P, 0.6)
						S.hit(u, P, 4, 12 * k, { knock = 14, up = 6, stun = 1, fx = item.fx, bag = rec })
						S.show("label", P + UP * 8, { tx = "PROCESSO TERMINATO", c = c, size = 1.2 })
					end },
					{ 2.4, function()
						swing(-90, "fiuu...", WHITE)
						S.fade(barA, 0.4)
						S.fade(barB, 0.4)
					end },
					{ 2.9, function()
						for i = 1, 7 do
							S.fade(segs[i], 0.3)
						end
						S.fade(hub, 0.3)
						S.fade(needle, 0.3)
					end },
				})
			end, "termina_processo")
		end,
	}
end
