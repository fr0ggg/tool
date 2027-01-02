-- VERNICE FRESCA (stella Q, trap): le pozze che incollano i piedi restano. In piu' accanto al nemico
-- spunta il cartello "VERNICE FRESCA"... e nessuno lo legge. Allora salta e CRESCE: "VERNICE FRESCA!",
-- poi "VERNICE FRESCA!!!", sempre piu' grande. Alla fine perde la pazienza: "TE LO SCRIVO ADDOSSO!" e
-- lancia le sue lettere una per una, V-E-R-N-I-C-E, che gli si appiccicano sopra come macchie di pittura
-- (il cerchio avvisa). Per ultima spara la parola grossa: "FRESCA!", SPLAT, e lui resta incollato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local RED = Color3.fromRGB(220, 50, 50)
	local POLE = Color3.fromRGB(120, 90, 60)
	local SIZES = { 1, 1.5, 2.1 }
	local TEXTS = { "VERNICE FRESCA", "VERNICE FRESCA!", "VERNICE FRESCA!!!" }
	local WORD = { "V", "E", "R", "N", "I", "C", "E" }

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
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WHITE
				local cR = item.colors[2] or RED
				local c = G.fxColor(item.fx, cR)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- il cartello sta di lato, a qualche passo dal nemico
				local Q = P + side * 7
				local L = 3.8
				local pole = S.part({ size = Vector3.new(0.4, 3, 0.4), color = POLE, mat = "Wood", life = L })
				local border = S.part({ size = Vector3.new(3.6, 2.4, 0.2), color = cR, life = L })
				local board = S.part({ size = Vector3.new(3.2, 2, 0.3), color = cW, life = L })
				local st = { s = 0.1, hop = 0 }
				-- il pannello guarda verso il nemico
				local base = CFrame.lookAt(Q, Q - side)
				S.loop(function()
					if not board.Parent then
						return false
					end
					local s = st.s
					local cf = base * CFrame.new(0, st.hop, 0)
					pole.Size = Vector3.new(0.4 * s, 3 * s, 0.4 * s)
					pole.CFrame = cf * CFrame.new(0, 1.5 * s, 0)
					border.Size = Vector3.new(3.6 * s, 2.4 * s, 0.2 * s)
					border.CFrame = cf * CFrame.new(0, 4.4 * s, 0.1 * s)
					board.Size = Vector3.new(3.2 * s, 2 * s, 0.3 * s)
					board.CFrame = cf * CFrame.new(0, 4.4 * s, -0.05 * s)
					return S.alive(rec)
				end, L)
				local function grow(i, t)
					local from = st.s
					S.anim(t, function(a)
						st.s = from + (SIZES[i] - from) * S.ease.back(a)
						st.hop = math.sin(a * math.pi) * 1.5
					end)
					S.say(board, TEXTS[i], cR, 0.55)
				end
				grow(1, 0.25)
				S.seq({
					{ 0.55, function()
						grow(2, 0.25)
						S.warn(P, 4, 1.3, c)
						S.show("sparkle", board, { c = cR, n = 8 })
					end },
					{ 1.1, function()
						grow(3, 0.25)
						S.show("label", Q + UP * 9, { tx = "!!!", c = cR, size = 1.2 })
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive and board.Parent) then
							return
						end
						S.say(Q + UP * 10, "TE LO SCRIVO ADDOSSO!", cR, 0.8)
						S.warn(P, 4, 0.65, c)
						for i = 1, #WORD do
							G.after((i - 1) * 0.08, function()
								if not (S.alive(rec) and u.alive and board.Parent) then
									return
								end
								local a = i * 0.9
								local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.2 + UP * 2.5
								local from = board.Position
								local blk = S.part({ size = Vector3.new(1.2, 1.4, 0.3), color = cR, life = 1.6, cf = CFrame.new(from) })
								S.say(blk, WORD[i], cW, 0.8)
								S.fly(blk, from, to, 0.55, 4, function()
									S.fade(blk, 0.5)
									if not (S.alive(rec) and u.alive) then
										return
									end
									S.show("props", to, { mode = "cube", c = cR, c2 = cW, n = 2, size = 0.3 })
									S.hit(u, P, 2.6, 1.2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
								end, 1)
							end, "vernice lettera")
						end
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive and board.Parent) then
							return
						end
						S.warn(P, 4.2, 0.6, c)
						local from = board.Position
						local blob = S.part({ size = Vector3.new(3.4, 1.4, 0.4), color = cR, life = 1, cf = CFrame.new(from) })
						S.say(blob, "FRESCA!", cW, 0.7)
						S.fly(blob, from, P + UP * 2.5, 0.6, 5, function()
							S.remove(blob)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "SPLAT!", c = cR, size = 1.4 })
							S.show("props", P + UP, { mode = "cube", c = cW, c2 = cR, n = 10, size = 0.4 })
							S.shake(P, 0.5)
							local _, list = S.hit(u, P, 4.2, 8 * k, { knock = 6, stun = 0.6, slow = 2, fx = item.fx, bag = rec })
							for i = 1, #list do
								S.status(list[i].u, "glue", 1.5)
								S.show("tint", list[i].u, { c = cR, c2 = cW, dur = 1.6 })
							end
							S.say(Q + UP * 8, "TE L'AVEVO DETTO!", cR, 0.9)
						end)
					end },
					{ 3.3, function()
						S.fade(pole, 0.4)
						S.fade(border, 0.4)
						S.fade(board, 0.4)
					end },
				})
			end, "vernice_fresca")
		end,
	}
end
