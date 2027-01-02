-- MATTONE (stella I, lancio): il mattone vola ai piedi del nemico, "TOC!". Dal cielo scende una pressa
-- d'officina: "PROVA DI RESISTENZA!". Pesta tre volte sul mattone ("TUNC!", "TUNC!") e ogni colpo manda
-- un'onda tutt'intorno (cerchio d'avviso prima), ma il mattone non fa una piega: "NIENTE!". Al terzo colpo
-- e' la pressa a scoppiare in pezzi, "SBRANG!", e sul mattone intatto brilla la scritta "INDISTRUTTIBILE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(110, 120, 135)
	local YELLOW = Color3.fromRGB(245, 200, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cb = item.colors[1] or Color3.fromRGB(180, 75, 50)
			local c = G.fxColor(item.fx, YELLOW)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local brick = S.part({ size = Vector3.new(2.2, 1, 1.1) * sz, color = cb, mat = "Brick", life = 3.9 })
			local plate, rod
			local P
			local function ok()
				return S.alive(rec) and u.alive and P ~= nil
			end
			local function press(y)
				if plate and plate.Parent then
					plate.CFrame = CFrame.new(P + UP * y)
					rod.CFrame = CFrame.new(P + UP * (y + 6.5))
				end
			end
			-- una pestata: giu' di colpo, onda, poi su
			local function stomp(n)
				if not ok() then
					return
				end
				S.anim(0.1, function(a)
					press(6 - (6 - 1.6 * sz) * a)
				end, function()
					S.shake(P, 0.6 + n * 0.2)
					S.show("ring", P, { c = c, r = 6 })
					if n < 3 then
						S.show("label", P + UP * 5, { tx = "TUNC!", c = STEEL, size = 1 })
						S.say(brick, "NIENTE!", cb, 0.5)
						S.hit(u, P, 6, 4 * k, { knock = 15, fx = item.fx, bag = rec })
						S.anim(0.35, function(a)
							press(1.6 * sz + (6 - 1.6 * sz) * S.ease.out(a))
						end)
					else
						S.show("label", P + UP * 6, { tx = "SBRANG!", c = c, size = 1.3 })
						S.fx("blast", { c = c, pos = P + UP * 2, r = 7 })
						S.hit(u, P, 7, 6 * k, { knock = 35, up = 15, fx = item.fx, bag = rec })
						-- la pressa si sfascia in pezzi che volano via
						for i = 1, 4 do
							local ang = (i - 0.5) * math.pi / 2
							local dd = Vector3.new(math.cos(ang), 0, math.sin(ang))
							local bit = S.part({ size = Vector3.new(2.4, 0.8, 2.4), color = STEEL, mat = "Metal", life = 1.3 })
							S.fly(bit, P + UP * 2 + dd, S.ground(P + dd * 9), 0.7, 6, nil, 1)
						end
						S.remove(plate)
						S.fade(rod, 0.2)
						S.show("sparkle", brick, { c = YELLOW, n = 10 })
						S.say(brick, "INDISTRUTTIBILE!", YELLOW, 1)
					end
				end)
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 16))
					S.warn(P, 3, 0.6, cb)
					S.fly(brick, G.pos(u) + UP * 3, P + UP * 0.5 * sz, 0.55, 6, nil, 2)
				end },
				{ 0.8, function()
					if not ok() then
						return
					end
					S.fx("thud", { pos = P, r = 3 })
					S.show("label", P + UP * 4, { tx = "TOC!", c = cb, size = 0.9 })
					S.hit(u, P, 3, 5 * k, { knock = 10, stun = 0.3, fx = item.fx, bag = rec })
					plate = S.part({ size = Vector3.new(5, 1.2, 5), color = STEEL, mat = "Metal", life = 3.2 })
					rod = S.part({ size = Vector3.new(1.4, 12, 1.4), color = YELLOW, mat = "Metal", life = 3.2 })
					S.anim(0.4, function(a)
						press(16 - 10 * S.ease.out(a))
					end)
					S.say(P + UP * 9, "PROVA DI RESISTENZA!", Color3.new(1, 1, 1), 0.9)
					S.warn(P, 6, 0.7, c)
				end },
				{ 1.5, function()
					stomp(1)
				end },
				{ 1.55, function()
					if ok() then
						S.warn(P, 6, 0.5, c)
					end
				end },
				{ 2.05, function()
					stomp(2)
				end },
				{ 2.1, function()
					if ok() then
						S.warn(P, 7, 0.55, c)
					end
				end },
				{ 2.65, function()
					stomp(3)
				end },
				{ 3.5, function()
					S.fade(brick, 0.35)
				end },
			})
		end,
	}
end
