-- CARTA REGALO (stella M, beam): il nastro che impacchetta resta. In piu' un rotolone di carta regalo cade
-- a terra e parte rotolando verso il nemico, srotolandosi: dietro di lui resta un tappeto a righe dorate
-- e il rotolo si fa sempre piu' sottile ("ROTOLONE!"), finche' lo travolge. Alla fine resta solo il TUBO
-- DI CARTONE vuoto: salta su, si gira verso il nemico come una trombetta e suona fortissimo,
-- "TUUU-TUUUT!", in un'esplosione di coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(190, 145, 95)
	local GOLD = Color3.fromRGB(245, 200, 60)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(220, 40, 60)
			local c2 = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, c1)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.2
				local A = S.ground(P - d * 9)
				local Z = S.ground(P + d * 2.5)
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(4.6, 2.6, 2.6), color = c1, life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.7, 2.7), color = c2, life = L })
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(4.8, 0.9, 0.9), color = CARD, mat = "Cardboard", life = L })
				local sheet = S.part({ size = Vector3.new(4.4, 0.08, 0.2), color = c1, life = L })
				local stripes = { S.part({ size = Vector3.new(0.3, 0.1, 0.2), color = c2, neon = true, life = L }), S.part({ size = Vector3.new(0.3, 0.1, 0.2), color = c2, neon = true, life = L }) }
				local st = { pos = A, f = 0, spin = 0, dia = 2.6, tubeCf = nil }
				local seen = {}
				S.loop(function(dt)
					if not roll.Parent then
						return false
					end
					local cur = st.pos
					local r = st.dia / 2
					local cf = CFrame.lookAt(cur + UP * r, cur + UP * r + d) * CFrame.Angles(st.spin, 0, 0)
					if st.dia > 0.95 then
						roll.Size = Vector3.new(4.6, st.dia, st.dia)
						band.Size = Vector3.new(0.5, st.dia + 0.1, st.dia + 0.1)
						roll.CFrame = cf
						band.CFrame = cf
					end
					tube.CFrame = st.tubeCf or cf
					local len = math.max(0.2, (cur - A).Magnitude)
					local mid = (A + cur) / 2 + UP * 0.05
					local scf = CFrame.lookAt(mid, mid + d)
					sheet.Size = Vector3.new(4.4, 0.08, len)
					sheet.CFrame = scf
					for i = 1, 2 do
						stripes[i].Size = Vector3.new(0.3, 0.1, len)
						stripes[i].CFrame = scf * CFrame.new((i == 1) and 1.3 or -1.3, 0.02, 0)
					end
					return S.alive(rec)
				end, L)
				S.fx("drop", { c = c1, pos = A })
				S.say(A + UP * 5, "ROTOLONE!", c1, 0.8)
				S.warn(P, 3, 1.0, c)
				local last = A + UP * 1.3
				S.anim(1.1, function(a)
					st.pos = A:Lerp(Z, a)
					st.spin = -a * 14
					st.dia = 2.6 - 1.7 * a
					local now = st.pos + UP * 1.3
					if a > 0.05 and S.alive(rec) and u.alive then
						S.sweep(u, last, now, 1.6, 6 * k, { knock = 14, slow = 1.5, fx = item.fx, bag = rec }, seen)
					end
					last = now
				end, function()
					roll.Transparency = 1
					band.Transparency = 1
					S.fx("poof", { c = c2, pos = Z + UP, r = 1.5 })
				end)
				S.seq({
					{ 1.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(tube, "...E ORA LA MUSICA!", CARD, 0.7)
						S.warn(P, 3.6, 0.7, c2)
						local from = Z + UP * 0.5
						S.anim(0.35, function(a)
							local p = from + UP * (2.6 * S.ease.out(a))
							-- il tubo si alza e punta l'apertura verso il nemico
							local aim = CFrame.lookAt(p, P + UP * 2.5)
							st.tubeCf = aim * CFrame.Angles(0, (math.pi / 2) * a, 0)
						end)
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "TUUU-TUUUT!", c = c2, size = 1.4 })
						S.show("ring", P + UP * 2.5, { c = c2, r = 3.6, n = 3 })
						S.show("confetti", P + UP * 4, { c = c1, c2 = c2, n = 18 })
						S.shake(P, 0.5)
						S.hit(u, P, 3.6, 7 * k, { knock = 16, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						for _, p in ipairs({ roll, band, tube, sheet, stripes[1], stripes[2] }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "carta regalo")
		end,
	}
end
