-- FOTO DI GRUPPO (stella S, strike): "tutti in posa" e il flash lascia i nemici immobili, come sempre. In
-- piu' attorno al nemico arrivano saltellando cinque AMICI tondi e sorridenti: "STRINGETEVI!", e lo
-- schiacciano in mezzo alla fila. Poi la macchinetta conta "UNO... DUE..." e al "TRE!" fanno tutti la FOTO
-- SALTATA: saltano in aria insieme e lo portano su con loro (il cerchio e' l'avviso). FLASH! restano tutti
-- fermi a mezz'aria dentro la cornice, come nella foto... poi giu' di colpo: "TUNF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PALS = {
		Color3.fromRGB(255, 140, 90),
		Color3.fromRGB(120, 200, 255),
		Color3.fromRGB(255, 120, 180),
		Color3.fromRGB(150, 230, 120),
		Color3.fromRGB(200, 150, 255),
	}
	local INK = Color3.fromRGB(25, 25, 30)
	local WHITE = Color3.fromRGB(255, 255, 250)
	-- posto in fila (lato) e quanto sta indietro: il quinto sta dietro, piu' in alto
	local SLOT = { { -4.4, 0 }, { -2.2, 0 }, { 2.2, 0 }, { 4.4, 0 }, { 0, 1.8 } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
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
				local cB = item.colors[1] or INK
				local cS = item.colors[2] or Color3.fromRGB(200, 205, 215)
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 240, 150))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local pals = {}
				for i = 1, 5 do
					local p = { body = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = PALS[i], life = L }) }
					p.eyeL = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = INK, life = L })
					p.eyeR = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = INK, life = L })
					p.smile = S.part({ size = Vector3.new(0.9, 0.15, 0.15), color = INK, life = L })
					pals[i] = p
				end
				local cam = S.part({ size = Vector3.new(1.8, 1.2, 0.8), color = cB, life = L })
				local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.8, 0.8), color = cS, mat = "Metal", life = L })
				-- sq: quanto si stringono (0 lontani, 1 schiacciati), y: salto di tutti, x: arrivo dai lati
				local st = { sq = 0, y = 0, x = 1, hop = 1 }
				local C = G.pos(u) + d * 3 + UP * 4
				S.loop(function(dt, t)
					if not pals[1].body.Parent then
						return false
					end
					for i = 1, 5 do
						local s = SLOT[i]
						local lat = s[1] * (1 - 0.38 * st.sq) * (1 + st.x * 1.4)
						local hop = math.abs(math.sin(t * 8 + i)) * 0.8 * st.hop
						local pos = P + side * lat + d * s[2] + UP * (1 + s[2] * 0.9 + hop + st.y)
						local cf = CFrame.lookAt(pos, pos - d)
						local pp = pals[i]
						pp.body.CFrame = cf
						pp.eyeL.CFrame = cf * CFrame.new(-0.4, 0.35, -0.9)
						pp.eyeR.CFrame = cf * CFrame.new(0.4, 0.35, -0.9)
						pp.smile.CFrame = cf * CFrame.new(0, -0.3, -0.95)
					end
					local cc = CFrame.lookAt(C, P + UP * 3)
					cam.CFrame = cc
					lens.CFrame = cc * CFrame.new(0, 0, -0.6) * CFrame.Angles(0, math.pi / 2, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.5, function(a)
					st.x = 1 - S.ease.out(a)
				end)
				S.seq({
					{ 0.5, function()
						S.say(P + UP * 7, "STRINGETEVI!", PALS[1], 0.7)
						S.warn(P, 2.6, 0.55, c)
					end },
					{ 0.85, function()
						st.hop = 0
						S.anim(0.2, function(a)
							st.sq = S.ease.back(a)
						end)
					end },
					{ 1.05, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5, { tx = "SQUISH!", c = PALS[3], size = 0.9 })
						S.hit(u, P, 2.6, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					end },
					{ 1.15, function()
						S.say(cam, "UNO...", WHITE, 0.4)
						S.warn(P, 3, 0.8, c)
					end },
					{ 1.55, function()
						S.say(cam, "DUE...", WHITE, 0.4)
					end },
					{ 1.95, function()
						if not u.alive then
							return
						end
						S.say(cam, "TRE!", WHITE, 0.5)
						S.anim(0.3, function(a)
							st.y = 4.5 * S.ease.out(a)
						end)
						S.hit(u, P, 3, 4 * k, { knock = 0, up = 16, fx = item.fx, bag = rec })
					end },
					{ 2.25, function()
						if not u.alive then
							return
						end
						S.flash(C, WHITE, 30)
						S.show("label", P + UP * 9, { tx = "CLIC!", c = WHITE, size = 1.2 })
						-- la cornice della foto attorno al gruppo fermo a mezz'aria
						local mid = P + UP * 5.5
						local face = CFrame.lookAt(mid, mid - d)
						local W, H = 12, 6.5
						local bars = { { 0, H / 2, W, 0.4 }, { 0, -H / 2, W, 0.4 }, { W / 2, 0, 0.4, H }, { -W / 2, 0, 0.4, H } }
						for i = 1, 4 do
							local b = bars[i]
							local fr = S.part({ size = Vector3.new(b[3], b[4], 0.3), color = WHITE, neon = true, life = 0.9 })
							fr.CFrame = face * CFrame.new(b[1], b[2], -1)
							S.fade(fr, 0.8)
						end
						local _, list = S.hit(u, P, 4, 2 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "lift", 0.6)
						end
						S.warn(P, 3.4, 0.6, c)
					end },
					{ 2.85, function()
						S.anim(0.15, function(a)
							st.y = 4.5 * (1 - a * a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "TUNF!", c = PALS[4], size = 1.3 })
							S.fx("thud", { pos = P, r = 4 })
							S.shake(P, 0.4)
							S.hit(u, P, 3.4, 6 * k, { knock = 12, fx = item.fx, bag = rec })
						end)
					end },
					{ 3.3, function()
						for i = 1, 5 do
							local pp = pals[i]
							for _, p in ipairs({ pp.body, pp.eyeL, pp.eyeR, pp.smile }) do
								S.fade(p, 0.3)
							end
						end
						S.fade(cam, 0.3)
						S.fade(lens, 0.3)
					end },
				})
			end, "foto di gruppo")
		end,
	}
end
