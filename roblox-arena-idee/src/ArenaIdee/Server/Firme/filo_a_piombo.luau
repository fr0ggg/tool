-- FILO A PIOMBO (stella T, strike): il piombino che cade perfettamente in verticale resta. In piu' sopra
-- il nemico resta appeso un PIOMBINO gigante con il filo elastico: "DOV'E' LA TESTA GIUSTA?". Cade a picco
-- e rimbalza su come un elastico, ma sbaglia di un passo: "QUASI...". Si sposta, riprova, sbaglia di
-- poco: "QUASI!". Al terzo tentativo prende la mira (cerchio d'avviso ogni volta) e cade dritto
-- dritto nel mezzo: "CENTRO!", e per terra resta la crocetta del muratore.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 165, 70)
	local LINE = Color3.fromRGB(240, 235, 215)
	local H = 16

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
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BRASS
				local cL = item.colors[2] or LINE
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
				local e = S.enemy(u, 55)
				local function aimAt()
					local t = e and e.alive and G.pos(e) or spot
					return S.ground(t)
				end
				local P = aimAt()
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				local bob = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cB, mat = "Metal", life = L })
				local tip = S.part({ shape = "Wedge", size = Vector3.new(1, 1.2, 1), color = cB, mat = "Metal", life = L })
				local rope = S.part({ size = Vector3.new(0.14, 0.14, 1), color = cL, mat = "Fabric", life = L })
				-- top = punto d'aggancio in cielo; len = lunghezza del filo
				local st = { top = P + UP * H, len = 0.5 }
				S.loop(function(dt, t)
					if not bob.Parent then
						return false
					end
					local p = st.top - UP * st.len
					bob.CFrame = CFrame.new(p)
					tip.CFrame = CFrame.new(p - UP * 1.2) * CFrame.Angles(math.pi, 0, 0)
					rope.Size = Vector3.new(0.14, 0.14, math.max(0.2, st.len - 1))
					rope.CFrame = CFrame.new(st.top - UP * (st.len - 1) / 2) * CFrame.Angles(math.pi / 2, 0, 0)
					return S.alive(rec)
				end, L)
				S.say(st.top - UP * 2, "DOV'E' LA TESTA GIUSTA?", cB, 0.8)
				S.anim(0.25, function(a)
					st.len = 0.5 + 4 * S.ease.out(a)
				end)
				-- un tentativo: si sposta sopra "at", avviso, cade, colpisce e rimbalza su
				local function try(t0, off, r, dmg, tx, opts)
					local at = P
					S.seq({
						{ t0, function()
							if not S.alive(rec) then
								return
							end
							at = aimAt() + side * off
							local from = st.top
							S.anim(0.2, function(a)
								st.top = from:Lerp(at + UP * H, S.ease.out(a))
							end)
							S.warn(at, r, 0.6, c)
						end },
						{ t0 + 0.42, function()
							S.anim(0.18, function(a)
								st.len = 4.5 + (H - 2.4 - 4.5) * a * a
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", at + UP * 5, { tx = tx, c = cB, size = 0.8 + dmg * 0.04 })
								S.fx("thud", { pos = at, r = r })
								S.hit(u, at, r, dmg * k, opts)
								S.anim(0.3, function(a)
									st.len = (H - 2.4) + (4.5 - (H - 2.4)) * S.ease.out(a)
								end)
							end)
						end },
					})
				end
				try(0.25, 3.6, 2.2, 3, "QUASI...", { knock = 6, fx = item.fx, bag = rec })
				try(1.1, -1.6, 2.4, 3, "QUASI!", { knock = 6, fx = item.fx, bag = rec })
				try(1.95, 0, 3.2, 12, "CENTRO!", { knock = 10, up = 8, stun = 1, fx = item.fx, bag = rec })
				S.seq({
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local at = st.top - UP * H
						S.shake(at, 0.6)
						S.show("ring", at + UP * 0.3, { c = c, r = 4 })
						-- la crocetta del muratore per terra
						S.part({ size = Vector3.new(5, 0.08, 0.35), color = c, neon = true, life = 0.9, cf = S.face(at + UP * 0.06, d) })
						S.part({ size = Vector3.new(0.35, 0.08, 5), color = c, neon = true, life = 0.9, cf = S.face(at + UP * 0.06, d) })
					end },
					{ 3.0, function()
						S.fade(bob, 0.3)
						S.fade(tip, 0.3)
						S.fade(rope, 0.3)
					end },
				})
			end, "filo a piombo")
		end,
	}
end
