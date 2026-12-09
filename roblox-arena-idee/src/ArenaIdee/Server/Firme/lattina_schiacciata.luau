-- LATTINA SCHIACCIATA (stella N, throw): il calcio alla lattina che rotola tra le gambe resta. In piu'
-- parte una LATTINA GIGANTE accartocciata che rimbalza sul terreno come un sasso piatto sull'acqua:
-- "TIN!", "TON!" e ogni rimbalzo e' segnato a terra. All'ultimo salto si incastra in testa al nemico
-- come un cappello, "CAPPELLO DI LATTA!", lui resta fermo... finche' la lattina si gonfia di colpo
-- tornando tonda, "POP!", e lo spara in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(200, 205, 215)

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
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(220, 40, 45)
			local cS = item.colors[2] or TIN
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 16))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.5
				-- lattina: corpo accartocciato (schiacciato in altezza) + due bordi d'argento
				local body = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 3, 3), color = cR, mat = "Metal", life = L })
				local rimA = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.1, 3.1), color = cS, mat = "Metal", life = L })
				local rimB = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.1, 3.1), color = cS, mat = "Metal", life = L })
				local st = { pos = O + UP * 2, spin = 0, h = 1.6, upright = 0 }
				S.loop(function(dt)
					if not body.Parent then
						return false
					end
					st.spin = st.spin + dt * 14 * (1 - st.upright)
					local cf = CFrame.new(st.pos) * CFrame.Angles(0, 0, math.pi / 2 * st.upright) * CFrame.Angles(st.spin, 0, 0)
					body.Size = Vector3.new(st.h, 3, 3)
					body.CFrame = cf
					rimA.CFrame = cf * CFrame.new(st.h / 2, 0, 0)
					rimB.CFrame = cf * CFrame.new(-st.h / 2, 0, 0)
					return S.alive(rec)
				end, L)
				-- tre rimbalzi: il terzo finisce sul nemico
				local hops = { { 0.35, "TIN!" }, { 0.7, "TON!" }, { 1, "TUNK!" } }
				local t0, from = 0, st.pos
				for i = 1, 3 do
					local h = hops[i]
					local to = S.ground(O:Lerp(P, h[1])) + UP * 1.5
					local a0, start = from, t0
					S.seq({ { start, function()
						if not S.alive(rec) then
							return
						end
						S.warn(to, (i == 3) and 3.5 or 2.5, 0.55, c)
						S.anim(0.55, function(a)
							st.pos = a0:Lerp(to, a) + UP * math.sin(a * math.pi) * (7 - i * 1.5)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", to + UP * 4, { tx = h[2], c = cS, size = 0.9 + i * 0.15 })
							S.fx("thud", { pos = to, r = 2 })
							if i < 3 then
								S.hit(u, to, 2.5, 3 * k, { knock = 6, fx = item.fx, bag = rec })
							end
						end)
					end } })
					from, t0 = to, t0 + 0.55
				end
				S.seq({
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.upright = 1
						st.pos = P + UP * 5.5
						S.show("label", P + UP * 8, { tx = "CAPPELLO DI LATTA!", c = cR, size = 1.1 })
						S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = rec })
						S.warn(P, 4.5, 0.8, c)
						S.anim(0.8, function(a)
							st.h = 1.6 + math.sin(a * 40) * 0.15 * a
						end)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.h = 1.6 + 2.6 * S.ease.back(a)
						end)
						S.show("label", P + UP * 9, { tx = "POP!", c = cS, size = 1.5 })
						S.fx("pop", { c = cR, pos = P + UP * 5, r = 4 })
						S.hit(u, P, 4.5, 9 * k, { knock = 8, up = 32, fx = item.fx, bag = rec })
						local p0 = st.pos
						S.anim(0.7, function(a)
							st.pos = p0 + UP * 14 * S.ease.out(a) - d * 6 * a
							st.upright = 1 - a
						end)
						S.fade(body, 0.8)
						S.fade(rimA, 0.3)
						S.fade(rimB, 0.3)
					end },
				})
			end, "lattina calcio")
		end,
	}
end
