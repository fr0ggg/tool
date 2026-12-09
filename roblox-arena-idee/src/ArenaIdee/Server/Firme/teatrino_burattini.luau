-- TEATRINO DEI BURATTINI (stella M, build): il teatrino che lancia burattini resta. In piu' proprio
-- davanti al nemico spunta un TEATRINO IN MINIATURA: le tendine si aprono e salta su un burattino col
-- cappello a punta e un martelletto di legno. "CHI C'E'?": guarda a destra, guarda a sinistra (il
-- cerchio e' l'avviso)... "TOC!", e poi ancora "TOC TOC!". Alla fine il pubblico invisibile applaude e
-- l'intero teatrino fa l'INCHINO: si piega in avanti e gli cade addosso. "GRAZIE, GRAZIE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 90, 50)
	local SKIN = Color3.fromRGB(250, 205, 170)
	local HAT = Color3.fromRGB(60, 120, 220)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(200, 30, 40)
			local cO = item.colors[2] or Color3.fromRGB(240, 190, 50)
			local c = G.fxColor(item.fx, cO)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local T = P + d * 4
				local L = 4
				local look = S.face(T, -d)
				local box = S.part({ size = Vector3.new(5, 4, 2), color = cR, mat = "Wood", life = L })
				local top = S.part({ size = Vector3.new(5.6, 1, 2.2), color = cO, mat = "Wood", life = L })
				local curL = S.part({ size = Vector3.new(1.4, 2.4, 0.2), color = cR, mat = "Fabric", life = L })
				local curR = S.part({ size = Vector3.new(1.4, 2.4, 0.2), color = cR, mat = "Fabric", life = L })
				local body = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.2, 1.2), color = HAT, life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = SKIN, life = L })
				local hat = S.part({ shape = "Wedge", size = Vector3.new(0.9, 1.1, 1), color = HAT, life = L })
				local stick = S.part({ size = Vector3.new(0.2, 1.8, 0.2), color = WOOD, mat = "Wood", life = L })
				local mallet = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.8, 0.8), color = WOOD, mat = "Wood", life = L })
				local st = { rise = 0, open = 0, pup = 0, turn = 0, swing = 0, bow = 0 }
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					-- l'inchino: tutto ruota in avanti attorno al bordo in basso
					local base = look * CFrame.new(0, -6 + st.rise * 6, 0) * CFrame.Angles(-st.bow * 1.4, 0, 0)
					box.CFrame = base * CFrame.new(0, 2, 0)
					top.CFrame = base * CFrame.new(0, 7.5, 0)
					curL.CFrame = base * CFrame.new(-1.8 + 1.1 * (1 - st.open), 5.2, -0.9)
					curR.CFrame = base * CFrame.new(1.8 - 1.1 * (1 - st.open), 5.2, -0.9)
					local pb = base * CFrame.new(0, 3.2 + st.pup * 1.8, -0.3) * CFrame.Angles(0, st.turn, 0)
					body.CFrame = pb * CFrame.Angles(0, 0, math.pi / 2)
					head.CFrame = pb * CFrame.new(0, 1.3, 0)
					hat.CFrame = pb * CFrame.new(0, 2.3, 0)
					local arm = pb * CFrame.new(0.9, 0.6, 0) * CFrame.Angles(-st.swing * 1.6, 0, 0)
					stick.CFrame = arm * CFrame.new(0, 0.9, 0)
					mallet.CFrame = arm * CFrame.new(0, 1.9, 0)
					return true
				end, L)
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
				S.fx("build", { c = cO, pos = T, r = 3 })
				local function bonk(at, tx, dmg)
					G.after(at, function()
						S.warn(P, 3.5, 0.6, c)
					end, "teatrino avviso")
					G.after(at + 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.swing = a
						end, function()
							S.anim(0.2, function(a)
								st.swing = 1 - a
							end)
						end)
						S.show("label", P + UP * 6, { tx = tx, c = cO, size = 1.1 })
						S.hit(u, P, 3.5, dmg * k, { knock = 10, stun = 0.5, fx = item.fx, bag = rec })
					end, "teatrino toc")
				end
				S.seq({
					{ 0.35, function()
						S.anim(0.3, function(a)
							st.open = a
						end)
						S.anim(0.3, function(a)
							st.pup = S.ease.back(a)
						end)
						S.say(head, "CHI C'E'?", HAT, 0.8)
					end },
					{ 0.75, function()
						S.anim(0.5, function(a)
							st.turn = math.sin(a * math.pi * 2) * 0.8
						end)
					end },
				})
				bonk(0.75, "TOC!", 6)
				bonk(1.6, "TOC TOC!", 6)
				G.after(2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(top, "APPLAUSI!", cO, 0.7)
					S.show("glyphs", T + UP * 9, { tx = "♥", c = cR, n = 4 })
					S.warn(P, 4, 0.7, c)
					G.after(0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.3, function(a)
							st.bow = S.ease.out(a)
						end)
						S.show("label", P + UP * 6, { tx = "INCHINO!", c = cR, size = 1.3 })
						S.say(head, "GRAZIE, GRAZIE!", HAT, 0.8)
						S.shake(P, 0.6)
						S.hit(u, P, 4, 8 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
					end, "teatrino inchino")
				end, "teatrino applausi")
				G.after(3.6, function()
					for _, p in ipairs({ box, top, curL, curR, body, head, hat, stick, mallet }) do
						S.fade(p, 0.35)
					end
				end, "teatrino via")
			end, "teatrino burattini")
		end,
	}
end
