-- BOCCIA (stella L, throw): la boccia che rotola e bocciata resta. In piu' parte una PARTITA LAMPO: lanci
-- il pallino ai piedi del nemico, una prima boccia ci rotola vicino piano piano ("ACCOSTO...") e attorno
-- si accende il cerchio. Poi la seconda vola altissima e ricade sul mucchio: "BOCCIATA!", tutto schizza
-- via. Alla fine si srotola il METRO fino al nemico, "MISURA... PUNTO!", e torna indietro con una frustata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local JACK = Color3.fromRGB(250, 200, 40)
	local TAPE = Color3.fromRGB(250, 220, 30)
	local CASE = Color3.fromRGB(40, 40, 45)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(200, 205, 215)
			local cB = item.colors[2] or Color3.fromRGB(150, 155, 165)
			local c = G.fxColor(item.fx, JACK)
			local s = math.clamp(item.size or 1, 0.8, 1.4)
			local R = 3.5 * s
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local jack = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = JACK, life = L })
				local b1 = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * s, color = cA, mat = "Metal", life = L })
				local b2 = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4) * s, color = cB, mat = "Metal", life = L })
				b1.CFrame = CFrame.new(O + UP * -5)
				b2.CFrame = CFrame.new(O + UP * -5)
				S.fly(jack, O + UP * 2, P + side * 1.2 + UP * 0.4, 0.4, 3)
				S.say(u.model, "PALLINO!", JACK, 0.6)
				S.warn(P, R, 1.6, c)
				S.seq({
					{ 0.4, function()
						-- prima boccia: accosto lento
						local from = O + d * 2 + UP * s
						local to = P - d * 1.8 + side * 1.2 + UP * s
						S.say(b1, "ACCOSTO...", cA, 0.8)
						S.anim(0.9, function(a)
							if b1.Parent then
								local p = from:Lerp(to, S.ease.out(a))
								b1.CFrame = CFrame.new(p) * CFrame.Angles(a * 12, 0, 0)
							end
						end)
					end },
					{ 0.7, function()
						S.say(b2, "A VOLO!", cB, 0.8)
						S.fly(b2, O + UP * 3, P + UP * 1.2 * s, 0.9, 16, nil, 2)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "BOCCIATA!", c = c, size = 1.3 })
						S.fx("thud", { pos = P, r = R })
						S.shake(P, 0.8)
						S.hit(u, P, R, 9 * k, { knock = 28, up = 8, fx = item.fx, bag = rec })
						-- schizza via tutto
						S.fly(jack, jack.Position, P + side * 9 + UP * 0.4, 0.5, 4, nil, 3)
						S.fly(b1, b1.Position, P - side * 8 + d * 3 + UP * s, 0.6, 3, nil, 2)
					end },
					-- il metro misura chi e' piu' vicino
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground(e and e.alive and G.pos(e) or (P + d * 6))
						local A0 = S.ground(b2.Position)
						local case = S.part({ size = Vector3.new(1.2, 1.2, 0.6), color = CASE, life = 2 })
						local tape = S.part({ size = Vector3.new(0.6, 0.1, 0.2), color = TAPE, life = 2 })
						case.CFrame = CFrame.lookAt(A0 + UP * 0.6, Q + UP * 0.6)
						S.warn(Q, 2.5, 0.75, TAPE)
						S.say(case, "MISURA...", TAPE, 0.7)
						local len = (Q - A0).Magnitude
						local function lay(f)
							if tape.Parent then
								local b = A0:Lerp(Q, f)
								tape.Size = Vector3.new(0.6, 0.1, math.max(0.2, len * f))
								tape.CFrame = CFrame.lookAt((A0 + b) / 2 + UP * 0.15, b + UP * 0.15)
							end
						end
						S.anim(0.6, function(a)
							lay(a)
						end)
						G.after(0.75, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Q + UP * 5, { tx = "PUNTO!", c = TAPE, size = 1.1 })
							S.hit(u, Q, 2.5, 5 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
							S.anim(0.2, function(a)
								lay(1 - a)
							end, function()
								S.fade(case, 0.3)
								S.remove(tape)
							end)
						end, "bocce metro")
					end },
					{ 3.2, function()
						S.fade(jack, 0.3)
						S.fade(b1, 0.3)
						S.fade(b2, 0.3)
					end },
				})
			end, "bocce")
		end,
	}
end
