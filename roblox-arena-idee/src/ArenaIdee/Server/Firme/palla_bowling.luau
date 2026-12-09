-- PALLA DA BOWLING (stella D): "TUTTI IN PISTA!" Davanti a te si stende una corsia lucida verso il
-- nemico (e' l'avviso) e attorno a chi ci sta sopra spuntano birilli bianchi e rossi: per un attimo
-- sono birilli anche loro. La palla rotola lungo la corsia: chi prende vola via e i birilli
-- schizzano girando. Se ha preso tutti quelli sulla corsia: "STRIKE!", coriandoli e i birilli in fondo
-- si alzano a fare un girotondo in aria prima di ricadere. Se non prende nessuno: "CANALE..."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PIN = Color3.fromRGB(250, 250, 245)
	local STRIPE = Color3.fromRGB(220, 30, 40)
	local LANE = Color3.fromRGB(230, 190, 120)
	local UPRIGHT = CFrame.Angles(0, 0, math.pi / 2)

	local function makePin(pos)
		local body = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 0.8, 0.8), color = PIN, life = 5 })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.86, 0.86), color = STRIPE, life = 5 })
		local pin = { body = body, ring = ring, pos = pos }
		function pin.set(cf)
			if body.Parent then
				body.CFrame = cf * UPRIGHT
				ring.CFrame = cf * CFrame.new(0, 0.55, 0) * UPRIGHT
			end
		end
		pin.set(CFrame.new(pos + UP * 1.1))
		return pin
	end

	local function knockPin(pin, from)
		pin.flown = true
		local p0 = pin.pos
		local away = G.flatDir(from, p0)
		local goal = S.ground(p0 + away * 6 + Vector3.new(math.random() * 4 - 2, 0, math.random() * 4 - 2))
		S.anim(0.7, function(a)
			pin.set(CFrame.new(p0:Lerp(goal, a) + UP * (1.1 + 7 * a * (1 - a))) * CFrame.Angles(a * 9, 0, a * 5))
		end, function()
			S.fade(pin.body, 0.6)
			S.fade(pin.ring, 0.6)
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			local D = 2.2 * math.clamp(item.size or 1, 0.8, 1.6)
			local ball = S.model(item, { height = D })
			local start = S.ground(spot) + UP * (D / 2)
			S.place(ball, CFrame.new(start))
			S.remove(ball, 5)
			S.say(ball, "TUTTI IN PISTA!", item.colors[1], 1)
			local pins, inLane, lane = {}, {}, nil
			local a0, b0
			S.seq({
				-- la corsia e i birilli
				{ 0.25, function()
					if not (S.alive(rec) and u and u.alive) then
						return
					end
					local e = S.enemy(u, 45)
					if e then
						dir = G.flatDir(start, G.pos(e))
					end
					local L = e and math.clamp((G.pos(e) - start).Magnitude + 8, 18, 42) or 26
					a0 = S.ground(start)
					b0 = S.ground(start + dir * L)
					lane = S.part({ size = Vector3.new(D * 1.8, 0.1, L), cf = S.face((a0 + b0) / 2 + UP * 0.06, dir), color = LANE, mat = "Glass", transp = 0.35, life = 3 })
					for i = 1, 3 do
						S.warn(a0:Lerp(b0, i / 3), D * 1.4, 0.8, STRIPE)
					end
					local list = S.targets(u.team, (a0 + b0) / 2, L / 2 + 4)
					for i = 1, #list do
						local t = list[i].u
						if #inLane < 2 and G.hitDist(t, a0, b0) <= D + 2 then
							inLane[#inLane + 1] = t
							S.show("tint", t, { c = PIN, dur = 1.6 })
							local tp = S.ground(G.pos(t))
							for j = 1, 3 do
								local ang = j * math.pi * 2 / 3
								pins[#pins + 1] = makePin(tp + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.8)
							end
						end
					end
					-- triangolo di birilli in fondo
					local side = Vector3.new(-dir.Z, 0, dir.X)
					local row = { { 0, 0 }, { 1, -0.5 }, { 1, 0.5 }, { 2, -1 }, { 2, 0 }, { 2, 1 } }
					for i = 1, #row do
						pins[#pins + 1] = makePin(S.ground(b0 + dir * (row[i][1] * 1.4) + side * (row[i][2] * 1.5)))
					end
				end },
				-- la palla rotola
				{ 1.05, function()
					if not (a0 and S.alive(rec) and u.alive and ball.Parent) then
						return
					end
					local seen, hits = {}, 0
					local prev = start
					local L = (b0 - a0).Magnitude + 3
					S.anim(0.9, function(a)
						if not ball.Parent then
							return
						end
						local p = S.ground(a0 + dir * (L * a)) + UP * (D / 2)
						S.place(ball, S.face(p, dir) * CFrame.Angles(-a * L / D * 2, 0, 0))
						local got = S.sweep(u, prev, p, D * 0.8, 14 * k, { knock = 60, fx = item.fx, bag = rec }, seen)
						hits = hits + #got
						prev = p
						for i = 1, #pins do
							if not pins[i].flown and (pins[i].pos - S.ground(p)).Magnitude < D + 1.2 then
								knockPin(pins[i], p)
							end
						end
					end, function()
						local endp = S.ground(prev)
						if hits > 0 and hits >= #inLane then
							S.show("label", endp + UP * 6, { tx = "STRIKE!", c = STRIPE, size = 1.4 })
							S.show("confetti", endp, { c = PIN, c2 = STRIPE, n = 30 })
							-- girotondo dei birilli rimasti in aria
							local dancers = {}
							for i = 1, #pins do
								if pins[i].body.Parent and not pins[i].flown then
									pins[i].flown = true
									dancers[#dancers + 1] = pins[i]
								end
							end
							S.anim(1.2, function(a)
								for i = 1, #dancers do
									local ang = i * math.pi * 2 / #dancers + a * 8
									local h = 1.1 + 6 * math.sin(a * math.pi)
									dancers[i].set(CFrame.new(endp + Vector3.new(math.cos(ang) * 3, h, math.sin(ang) * 3)) * CFrame.Angles(0, -ang, math.sin(a * 20) * 0.4))
								end
							end, function()
								for i = 1, #dancers do
									S.fade(dancers[i].body, 0.4)
									S.fade(dancers[i].ring, 0.4)
								end
							end)
						elseif hits > 0 then
							S.show("label", endp + UP * 6, { tx = "QUASI!", c = PIN })
						else
							S.show("label", endp + UP * 6, { tx = "CANALE...", c = PIN })
						end
						S.fade(ball, 0.6)
					end)
				end },
			})
		end,
	}
end
