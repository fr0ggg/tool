-- MURO DI ENERGIA (stella L, build): il muro luminoso che blocca e fulmina chi lo tocca resta. In piu' accanto
-- al nemico sale un secondo muro con la cornice e la lucina in cima: e' un VARCO DI CONTROLLO! "CONTROLLO DI
-- SICUREZZA!": per terra si accende la corsia, il varco scivola fino a lui e si ferma a scansionarlo, la riga
-- verde sale e scende, "BIP... BIP..." finche' la lucina diventa rossa: "BIIIP! SOSPETTO!" e la cornice lo
-- fulmina. Poi il varco torna indietro di corsa a "ricontrollare" e lo spazza via: "AVANTI IL PROSSIMO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(80, 230, 255)
	local FRAME = Color3.fromRGB(70, 75, 90)
	local GREEN = Color3.fromRGB(80, 255, 120)
	local RED = Color3.fromRGB(255, 60, 60)
	local W, H = 6, 7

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
			local k = S.mul(item)
			local cC = item.colors[1] or CYAN
			local c = G.fxColor(item.fx, cC)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A, B = P - side * 8, P + side * 8
				local L = 3.8
				local postL = S.part({ size = Vector3.new(0.6, H, 0.6), color = FRAME, mat = "Metal", life = L })
				local postR = S.part({ size = Vector3.new(0.6, H, 0.6), color = FRAME, mat = "Metal", life = L })
				local top = S.part({ size = Vector3.new(W + 0.6, 0.7, 0.7), color = FRAME, mat = "Metal", life = L })
				local panel = S.part({ size = Vector3.new(W - 0.6, H - 0.6, 0.2), color = cC, neon = true, transp = 0.7, life = L })
				local scan = S.part({ size = Vector3.new(W - 0.6, 0.25, 0.3), color = GREEN, neon = true, life = L })
				local lamp = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = GREEN, neon = true, life = L })
				local lane = S.part({ size = Vector3.new(16, 0.1, W), color = c, neon = true, transp = 0.65, cf = CFrame.lookAt(P + UP * 0.1, P + UP * 0.1 + side) * CFrame.Angles(0, math.pi / 2, 0), life = L })
				-- pos = centro a terra del varco, rise = quanto e' uscito, sy = riga dello scanner (0..1)
				local st = { pos = A, rise = 0, sy = 0, scanSpd = 2 }
				S.loop(function(dt, t)
					if not panel.Parent then
						return false
					end
					local base = st.pos - UP * H * (1 - st.rise)
					local cf = CFrame.lookAt(base, base + side)
					postL.CFrame = cf * CFrame.new(-W / 2, H / 2, 0)
					postR.CFrame = cf * CFrame.new(W / 2, H / 2, 0)
					top.CFrame = cf * CFrame.new(0, H, 0)
					panel.CFrame = cf * CFrame.new(0, H / 2, 0)
					st.sy = (math.sin(t * st.scanSpd * math.pi) + 1) / 2
					scan.CFrame = cf * CFrame.new(0, 0.5 + st.sy * (H - 1), 0)
					lamp.CFrame = cf * CFrame.new(0, H + 0.9, 0)
					return true
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(A + UP * (H + 3), "CONTROLLO DI SICUREZZA!", cC, 1)
				S.warn(P, 3.5, 1.4, c)
				local function slide(to, t, seen, dmg, knock)
					local from = st.pos
					S.anim(t, function(a)
						local prev = st.pos
						st.pos = from:Lerp(to, S.ease.inOut(a))
						if dmg and S.alive(rec) and u.alive then
							S.sweep(u, prev + UP * 3, st.pos + UP * 3, W / 2, dmg * k, { knock = knock, fx = item.fx, bag = rec }, seen)
						end
					end)
				end
				S.seq({
					{ 0.35, function()
						slide(P, 0.6)
					end },
					{ 0.95, function()
						st.scanSpd = 4
						S.show("label", P + UP * (H + 3), { tx = "BIP... BIP...", c = GREEN, size = 0.8 })
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						lamp.Color = RED
						scan.Color = RED
						S.show("label", P + UP * (H + 4), { tx = "BIIIP! SOSPETTO!", c = RED, size = 1.1 })
						S.fx("bolt", { c = c, from = P + UP * H - side * 0.1, to = P + UP * 1.5 })
						S.flash(P + UP * 3, c, 6)
						S.hit(u, P, 3.5, 7 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 1.7, function()
						slide(B, 0.4)
						lane.Transparency = 0.4
						S.warn(P, 4, 0.9, RED)
					end },
					{ 2.15, function()
						S.say(B + UP * (H + 3), "RICONTROLLO!", RED, 0.8)
					end },
					{ 2.6, function()
						slide(A, 0.5, {}, 5, 34)
					end },
					{ 3.15, function()
						S.say(A + UP * (H + 3), "AVANTI IL PROSSIMO!", cC, 0.9)
						S.anim(0.4, function(a)
							st.rise = 1 - a
						end)
						S.fade(lane, 0.4)
					end },
				})
			end, "muro varco")
		end,
	}
end
