-- ASFALTO (stella I, colpo): un'onda di asfalto bollente parte da te e scivola fino al nemico lasciando
-- una striscia nera fumante (chi e' sulla strada si scotta e rallenta). Arrivata sotto di lui, la pozza
-- comincia a BOLLIRE: tre bolle nere si gonfiano (cerchi d'avviso) e scoppiano "PLOP! PLOP! PLOP!",
-- poi in mezzo cresce una bolla enorme che fa "PLOOOOP!" e lancia in aria chi ci sta sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEAM = Color3.fromRGB(200, 200, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local tar = item.colors[1] or Color3.fromRGB(25, 25, 28)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 40))
			local W = 7
			local P, d, side
			local function ok()
				return S.alive(rec) and u.alive and P ~= nil
			end
			-- una bolla che si gonfia e scoppia
			local function bubble(at, r, grow, dmg, opts, txt)
				local b = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = tar, mat = "Glass", life = grow + 0.3 })
				S.warn(at, r, grow, c)
				S.anim(grow, function(a)
					if b.Parent then
						local s = 0.5 + r * 1.3 * S.ease.out(a) + math.sin(a * 30) * 0.15
						b.Size = Vector3.new(s, s * 0.8, s)
						b.CFrame = CFrame.new(at + UP * (s * 0.25))
					end
				end, function()
					S.remove(b)
					if not ok() then
						return
					end
					S.show("label", at + UP * (2 + r), { tx = txt, c = tar, size = 0.6 + r * 0.12 })
					S.show("smoke", at, { c = STEAM, n = 4 })
					S.fx("pop", { c = tar, pos = at, r = r })
					S.hit(u, at, r, dmg, opts)
				end)
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					side = Vector3.new(-d.Z, 0, d.X)
					local A = S.ground(G.pos(u) + d * 3)
					local B = P + d * 3
					local wave = S.part({ shape = "Wedge", size = Vector3.new(W, 2.2, 2.5), color = tar, mat = "Slate", life = 1.7 })
					local strip = S.part({ size = Vector3.new(W, 0.2, 0.1), color = tar, mat = "Slate", life = 3.6 })
					S.warn(P, 4, 1.4, c)
					S.warn(A + d * 2, 3, 0.5, c)
					S.say(wave, "SSSSSH!", c, 0.8)
					local seen, prev = {}, A
					S.anim(1.4, function(a)
						local cur = A:Lerp(B, math.max(0, (a * 1.4 - 0.5) / 0.9))
						if wave.Parent then
							wave.CFrame = S.face(cur + UP * 1.1, d)
							strip.Size = Vector3.new(W, 0.2, (cur - A).Magnitude + 0.1)
							strip.CFrame = S.face((A + cur) / 2 + UP * 0.1, d)
						end
						S.sweep(u, cur - side * (W / 2), cur + side * (W / 2), 1.5 + (cur - prev).Magnitude, 5 * k,
							{ knock = 12, slow = 1.2, burn = 1, fx = item.fx, bag = rec }, seen)
						prev = cur
					end, function()
						S.fade(wave, 0.2)
					end)
					G.after(3.0, function()
						S.fade(strip, 0.4)
					end, "asfalto")
				end },
				{ 1.5, function()
					if not ok() then
						return
					end
					local e = S.enemy(u, 50)
					local Q = S.ground(e and G.pos(e) or P)
					S.say(Q + UP * 5, "BOLLE... BOLLE...", c, 0.8)
					local spots = { Q + side * 3, Q - side * 3 + d * 1.5, Q - d * 2.5 }
					for i = 1, 3 do
						G.after((i - 1) * 0.3, function()
							if ok() then
								bubble(spots[i], 2.5, 0.6, 3 * k, { knock = 6, fx = item.fx, bag = rec }, "PLOP!")
							end
						end, "asfalto bolla")
					end
					G.after(0.9, function()
						if ok() then
							bubble(Q, 5, 0.8, 7 * k, { knock = 25, up = 30, burn = 1.5, fx = item.fx, bag = rec }, "PLOOOOP!")
						end
					end, "asfalto bollona")
				end },
			})
		end,
	}
end
