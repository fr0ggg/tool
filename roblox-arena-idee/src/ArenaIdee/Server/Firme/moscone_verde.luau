-- MOSCONE VERDE (stella N, strike): dietro al nemico spunta una FINESTRA chiusa e dall'altra parte un
-- moscone verde ci sbatte contro come fanno sempre i mosconi: "TOC!" "TOC!" "TOC!", sempre piu'
-- arrabbiato, mentre il vetro trema e a terra si accende il cerchio. Alla fine la finestra si spalanca di
-- colpo, "SBAAAM!", e l'anta sbatte addosso al nemico. Il moscone esce felice, "LIBEROOO!", e gli fa
-- piovere attorno una ronzata di moschini (cerchio d'avviso): "BZZZ!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(245, 245, 240)
	local GLASS = Color3.fromRGB(190, 225, 245)
	local KNOB = Color3.fromRGB(230, 180, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cF = item.colors[1] or Color3.fromRGB(60, 190, 170)
			local cF2 = item.colors[2] or Color3.fromRGB(50, 90, 200)
			local c = G.fxColor(item.fx, cF)
			local W, H = 4.4, 5
			local E, d, side, hinge
			local st = { ang = 0, wob = 0 }
			local bars, pane, knob
			local fly = S.prop("bug", "fly", { cF, cF2 }, 1.6)
			S.remove(fly, 4.2)
			S.place(fly, S.face(spot + UP * 3, dir))
			S.say(fly, "BZZZ?", cF, 0.5)
			local function basis()
				return CFrame.fromMatrix(hinge, side, UP)
			end
			S.seq({
				-- la finestra compare dietro al nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					E = S.ground(e and G.pos(e) or (spot + dir * 10))
					d = G.flatDir(G.pos(u), E)
					side = Vector3.new(-d.Z, 0, d.X)
					hinge = E + d * 2.4 - side * (W / 2)
					local R = basis()
					bars = {
						S.part({ size = Vector3.new(0.35, H, 0.35), color = FRAME, life = 3.6, cf = R * CFrame.new(0, H / 2 + 0.5, 0) }),
						S.part({ size = Vector3.new(0.35, H, 0.35), color = FRAME, life = 3.6, cf = R * CFrame.new(W, H / 2 + 0.5, 0) }),
						S.part({ size = Vector3.new(W + 0.35, 0.35, 0.35), color = FRAME, life = 3.6, cf = R * CFrame.new(W / 2, H + 0.5, 0) }),
						S.part({ size = Vector3.new(W + 0.35, 0.35, 0.6), color = FRAME, life = 3.6, cf = R * CFrame.new(W / 2, 0.5, 0) }),
					}
					pane = S.part({ size = Vector3.new(W, H, 0.15), color = GLASS, mat = "Glass", transp = 0.5, life = 3.6 })
					knob = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = KNOB, life = 3.6 })
					S.loop(function(dt, tt)
						if not pane.Parent then
							return false
						end
						local a = st.ang + math.sin(tt * 40) * st.wob
						st.wob = st.wob * 0.9
						local cf = basis() * CFrame.Angles(0, a, 0)
						pane.CFrame = cf * CFrame.new(W / 2, H / 2 + 0.5, 0)
						knob.CFrame = cf * CFrame.new(W - 0.4, H / 2 + 0.5, 0.2)
						return true
					end, 3.6)
					S.fx("spawn", { c = FRAME, pos = E + d * 2.4, r = 2 })
					S.warn(E, 3.4, 1.95, c)
				end },
				-- TOC! TOC! TOC! contro il vetro
				{ 0.45, function()
					if not (E and S.alive(rec)) then
						return
					end
					local far = E + d * 6 + UP * 3.2
					local glass = E + d * 2.8 + UP * 3.2
					S.fly(fly, S.cf(fly).Position, far, 0.3, 2)
					for i = 1, 3 do
						G.after(0.35 + (i - 1) * 0.42, function()
							if not (fly.Parent and S.alive(rec)) then
								return
							end
							S.fly(fly, far, glass, 0.14, 0, function()
								st.wob = 0.05 * i
								S.show("label", glass + UP * (1.5 + i * 0.4), { tx = "TOC!", c = cF, size = 0.6 + i * 0.15 })
								S.fly(fly, glass, far, 0.2, 0.5)
							end)
						end, "moscone toc")
					end
				end },
				-- SBAAAM! l'anta si spalanca addosso al nemico
				{ 2.0, function()
					if not (E and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.15, function(a)
						st.ang = -1.9 * a
					end, function()
						S.show("label", E + UP * 6, { tx = "SBAAAM!", c = FRAME, size = 1.3 })
						S.shake(E, 0.5)
						S.hit(u, E, 3.4, 8 * k, { knock = 36, up = 6, stun = 0.4, fx = item.fx, bag = rec })
					end)
				end },
				{ 2.25, function()
					if not (E and fly.Parent and S.alive(rec)) then
						return
					end
					S.say(fly, "LIBEROOO!", cF, 0.7)
					S.fly(fly, S.cf(fly).Position, E + UP * 7, 0.4, 2)
					local e = S.enemy(u, 50)
					local Q = S.ground((e and (G.pos(e) - E).Magnitude < 14) and G.pos(e) or E)
					S.warn(Q, 3.4, 0.65, cF2)
					local dots = {}
					for i = 1, 6 do
						local off = Vector3.new(math.random(-25, 25) / 10, 0, math.random(-25, 25) / 10)
						dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = i % 2 == 0 and cF or cF2, life = 1.2, pos = Q + off + UP * 9 })
						S.fly(dots[i], dots[i].Position, Q + off + UP * 0.6, 0.5 + i * 0.03, 0)
					end
					G.after(0.65, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", Q + UP * 4, { tx = "BZZZ!", c = cF2 })
						S.hit(u, Q, 3.4, 3 * k, { knock = 8, slow = 1.2, fx = item.fx, bag = rec })
					end, "moscone pioggia")
				end },
				{ 3.5, function()
					if fly.Parent then
						S.fade(fly, 0.6)
					end
				end },
			})
		end,
	}
end
