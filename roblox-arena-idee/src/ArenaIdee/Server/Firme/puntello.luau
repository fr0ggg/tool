-- PUNTELLO (stella Q, build): tre puntelli e una tavola che bloccano il passaggio restano. In piu' sotto i
-- piedi del nemico si infila una tavola da cantiere con sotto un puntello arancione (il cerchio e'
-- l'avviso). La ghiera gira da sola, "CRIC... CRIC... CRIC...", e la tavola lo alza piano piano: "UN PO' PIU'
-- SU?". "ANCORA UN PO'..." Ma la spina salta, "PING!", e il tubo interno schizza fuori come una molla: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(240, 120, 30)
	local STEEL = Color3.fromRGB(175, 180, 186)
	local WOOD = Color3.fromRGB(200, 160, 95)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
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
				local cO = item.colors[1] or ORANGE
				local cS = item.colors[2] or STEEL
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local L = 3.3
				local plank = S.part({ size = Vector3.new(5, 0.4, 3), color = WOOD, mat = "Wood", life = L })
				local outer = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.8, 0.8), color = cO, mat = "Metal", life = L })
				local inner = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.5, 0.5), color = cS, mat = "Metal", life = L })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.3, 1.3), color = cO, mat = "Metal", life = L })
				local st = { y = -3.4, h = 0, rot = 0 }
				local face = S.face(P, d)
				S.loop(function()
					if not plank.Parent then
						return false
					end
					local b = face + UP * st.y
					local V = CFrame.Angles(0, 0, math.pi / 2)
					-- il puntello sta sotto terra: si vede solo la ghiera e il tubo che spinge su la tavola
					outer.CFrame = (b + UP * -1.3) * V
					inner.CFrame = (b + UP * (st.h - 1.45)) * V
					ring.CFrame = (b + UP * 0.2) * CFrame.Angles(0, st.rot, 0) * V
					plank.CFrame = b + UP * (0.25 + st.h)
					return true
				end, L)
				S.anim(0.35, function(a)
					st.y = -3.4 * (1 - S.ease.out(a))
				end)
				S.warn(P, 3.2, 0.9, c)
				S.say(P + UP * 7, "GIRA LA VITE!", cO, 0.6)
				for i = 1, 3 do
					S.seq({
						{ 0.35 + i * 0.2, function()
							S.show("label", P + UP * (5 + i * 0.6), { tx = "CRIC!", c = cS, size = 0.6 })
							S.anim(0.18, function(a)
								st.rot = st.rot + 0.12
								st.h = (i - 1 + a) * 0.45
							end)
						end },
					})
				end
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 8, "UN PO' PIU' SU?", cO, 0.6)
						S.hit(u, P, 3.2, 3 * k, { knock = 0, up = 10, stun = 0.4, fx = item.fx, bag = rec })
						S.warn(P, 3.4, 0.75, c)
					end },
					{ 1.25, function()
						S.say(P + UP * 8, "ANCORA UN PO'...", cO, 0.5)
						S.anim(0.35, function(a)
							st.h = 1.35 + 0.3 * a
							st.rot = st.rot + 0.2
						end)
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4, { tx = "PING!", c = cS, size = 0.8 })
						local pin = S.part({ size = Vector3.new(0.2, 0.2, 1.4), color = cS, mat = "Metal", life = 1 })
						S.fly(pin, P + UP * 3, S.ground(P + d * 5) + UP * 0.2, 0.5, 4, nil, 3)
						S.anim(0.15, function(a)
							st.h = 1.65 + 4 * S.ease.out(a)
						end)
						S.show("label", P + UP * 9, { tx = "BOING!", c = cO, size = 1.3 })
						S.hit(u, P, 3.4, 9 * k, { knock = 10, up = 24, fx = item.fx, bag = rec })
					end },
					{ 2.2, function()
						S.anim(0.4, function(a)
							st.h = 5.65 * (1 - a)
							st.y = -4 * a
						end)
					end },
					{ 2.6, function()
						S.fade(plank, 0.4)
						S.fade(outer, 0.4)
						S.fade(inner, 0.4)
						S.fade(ring, 0.4)
					end },
				})
			end, "puntello")
		end,
	}
end
