-- GANCIO DELLA GRU (stella Q, strike): il gancio che ammucchia tutti al centro resta. In piu' sopra il
-- nemico scorre il braccio di una gru... ma il gruista ha capito male: al gancio c'e' appeso un GUANTONE
-- da boxe! "GANCIO... DESTRO!": il guantone va indietro e torna a pendolo, "SDONG!". "E ORA IL MONTANTE!":
-- il gancio scende sotto di lui, lo aggancia per la cintura e lo tira su penzolante ("SU! SU!"), poi lo
-- molla dolcemente sul morbido: "PLOF! CONSEGNATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 200, 40)
	local STEEL = Color3.fromRGB(90, 95, 105)
	local RED = Color3.fromRGB(220, 40, 40)
	local H = 16

	local function bar(p, a, b, w)
		local len = math.max(0.2, (b - a).Magnitude)
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b + Vector3.new(0, 0, 0.001))
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cY = item.colors[1] or YEL
				local c = G.fxColor(item.fx, cY)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4.2
				local jib = S.part({ size = Vector3.new(1.2, 1.2, 18), color = cY, mat = "Metal", life = L })
				local cable = S.part({ color = STEEL, life = L })
				local block = S.part({ size = Vector3.new(1.6, 1.3, 1), color = cY, mat = "Metal", life = L })
				local hook = S.part({ size = Vector3.new(0.45, 1.8, 0.45), color = STEEL, mat = "Metal", life = L })
				local tip = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = STEEL, mat = "Metal", life = L })
				local strap = S.part({ color = Color3.fromRGB(40, 40, 40), life = L })
				local glove = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.4), color = RED, life = L })
				local thumb = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1.2), color = RED, life = L })
				-- slide = arrivo del braccio; sw = angolo del pendolo; drop = discesa del gancio; held = nemico appeso
				local st = { slide = 0, sw = 0, drop = 0, held = false, shake = 0 }
				S.loop(function(dt, t)
					if not jib.Parent then
						return false
					end
					local top = P + UP * H + side * (16 * (1 - st.slide))
					jib.CFrame = CFrame.lookAt(top - side * 8, top - side * 9)
					local hp
					if st.held and e and e.alive then
						hp = G.pos(e) + UP * 3.2 + side * (math.sin(t * 30) * 0.4 * st.shake)
					else
						local v = (-UP * math.cos(st.sw) - side * math.sin(st.sw)).Unit
						hp = top + v * (7 + st.drop)
					end
					bar(cable, top, hp + UP * 1.6, 0.2)
					block.CFrame = CFrame.new(hp + UP * 1.1)
					hook.CFrame = CFrame.new(hp)
					tip.CFrame = CFrame.new(hp - UP * 0.9 + d * 0.3)
					local gp = hp - UP * 3.4 + d * 0.4
					bar(strap, hp - UP * 0.9, gp, 0.15)
					glove.CFrame = CFrame.lookAt(gp, gp + side)
					thumb.CFrame = CFrame.new(gp + UP * 0.7 + d * 0.9)
					return S.alive(rec)
				end, L)
				S.anim(0.45, function(a)
					st.slide = S.ease.out(a)
				end)
				S.say(block, "GANCIO IN ARRIVO!", cY, 0.7)
				local function ok()
					return S.alive(rec) and u.alive
				end
				S.seq({
					{ 0.5, function()
						-- il guantone va indietro: corsia del pendolo + cerchio
						S.say(glove, "GANCIO... DESTRO!", RED, 0.8)
						S.anim(0.6, function(a)
							st.sw = -1.1 * S.ease.inOut(a)
						end)
						local mid = P + UP * 0.08
						S.part({ size = Vector3.new(2.5, 0.1, 14), cf = CFrame.lookAt(mid, mid + side), color = c, neon = true, transp = 0.6, life = 0.85 })
						S.warn(P, 3.4, 0.85, c)
					end },
					{ 1.2, function()
						S.anim(0.3, function(a)
							st.sw = -1.1 + 1.7 * a
						end, function()
							S.anim(0.6, function(a)
								st.sw = 0.6 * (1 - S.ease.out(a))
							end)
						end)
					end },
					{ 1.38, function()
						if not ok() then
							return
						end
						S.show("label", P + UP * 6, { tx = "SDONG!", c = RED, size = 1.3 })
						S.hit(u, P, 3.4, 5 * k, { knock = 18, stun = 0.5, fx = item.fx, bag = rec })
						S.show("glyphs", P + UP * 5, { tx = "*", c = YEL, mode = "spin", n = 4 })
					end },
					{ 1.9, function()
						if not ok() then
							return
						end
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						S.say(block, "E ORA IL MONTANTE!", cY, 0.8)
						S.warn(P, 3.2, 0.65, c)
						S.anim(0.5, function(a)
							st.drop = 6.5 * S.ease.out(a)
						end)
					end },
					{ 2.55, function()
						if not ok() then
							return
						end
						S.show("label", P + UP * 6, { tx = "AGGANCIATO!", c = cY, size = 1.1 })
						local n, list = S.hit(u, P, 3.2, 6 * k, { knock = 0, up = 40, fx = item.fx, bag = rec })
						if e and e.alive and list and #list > 0 then
							e = list[1].u
							st.held = true
							st.shake = 1
							S.status(e, "lift", 1.1)
							S.say(block, "SU! SU!", cY, 0.6)
						end
						st.drop = 0
					end },
					{ 3.5, function()
						if st.held and e and e.alive then
							S.show("label", G.pos(e) + UP * 4, { tx = "PLOF! CONSEGNATO!", c = cY, size = 1 })
							S.show("smoke", S.ground(G.pos(e)), { c = Color3.fromRGB(240, 240, 235), n = 5 })
						end
						st.held = false
						S.anim(0.4, function(a)
							st.slide = 1 - a
						end)
					end },
					{ 3.85, function()
						for _, p in ipairs({ jib, cable, block, hook, tip, strap, glove, thumb }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "gancio_gru")
		end,
	}
end
