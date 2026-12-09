-- DOMINO (stella E, colpo): pianti una fila di tessere a serpentina fino al nemico (ogni tessera spunta
-- da terra col suo cerchietto). Poi la prima cade e TAC-TAC-TAC l'onda si avvicina: ogni tessera che crolla
-- colpisce chi c'e' sopra. L'ultima e' un DOPPIO SEI gigante: cade sul nemico con un TOOONK e i suoi dodici
-- puntini schizzano via come palline, ricadendo attorno e stordendo chi resta nel cerchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local body = item.colors[1] or WHITE
			local dot = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 80, 60))
			local sz = math.clamp(item.size or 1, 0.7, 1.6)
			S.seq({ { 0.2, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				local from = S.ground(G.pos(u) + S.dir(u, rec.ps.aim) * 3)
				local e = S.enemy(u, 45)
				local tp = e and S.ground(G.pos(e)) or S.ground(spot + dir * 14)
				local fwd = G.flatDir(from, tp)
				if fwd.Magnitude < 0.5 then
					fwd = dir
				end
				local side = Vector3.new(-fwd.Z, 0, fwd.X)
				local tiles = {}
				local seen = {}
				for i = 1, N + 1 do
					local a = i / (N + 1)
					local big = i == N + 1
					local p = big and tp - fwd * 1.5 or S.ground(from:Lerp(tp, a) + side * math.sin(a * math.pi * 2) * 2.5)
					local h = (big and 5 or 2.6) * sz
					local nxt = (i <= N) and from:Lerp(tp, (i + 1) / (N + 1)) + side * math.sin((i + 1) / (N + 1) * math.pi * 2) * 2.5 or tp
					local f = G.flatDir(p, nxt)
					if f.Magnitude < 0.5 then
						f = fwd
					end
					local tile = S.part({ size = Vector3.new((big and 2.6 or 1.4) * sz, h, 0.5 * sz), color = body, mat = "SmoothPlastic", life = 4.5 })
					local base = CFrame.lookAt(p, p + f)
					local fallAt = 0.8 + i * 0.13
					tiles[i] = { part = tile, base = base, h = h, p = p, big = big }
					S.anim(0.25, function(x)
						if tile.Parent then
							tile.CFrame = base * CFrame.new(0, h / 2 - h * (1 - S.ease.back(x)), 0)
						end
					end)
					S.warn(p, big and 5 or 2.2, fallAt, big and c or body)
					G.after(fallAt, function()
						if not (tile.Parent and S.alive(rec) and u.alive) then
							return
						end
						-- la tessera cade in avanti (cardine sullo spigolo davanti, in basso)
						local pivot = base * CFrame.new(0, 0, -0.25 * sz)
						S.anim(big and 0.25 or 0.12, function(x)
							if tile.Parent then
								tile.CFrame = pivot * CFrame.Angles(-x * math.pi / 2, 0, 0) * CFrame.new(0, h / 2, 0.25 * sz)
							end
						end)
						if big then
							G.after(0.25, function()
								if not (u.alive and S.alive(rec)) then
									return
								end
								S.show("label", tp + UP * 5, { tx = "TOOONK!", c = c })
								S.shake(tp, 1.2)
								S.hit(u, tp, 5, 7 * k, { knock = 30, fx = item.fx, bag = rec })
								-- i dodici puntini schizzano via
								S.warn(tp, 7, 0.6, c)
								for j = 1, 12 do
									local ang = j / 12 * math.pi * 2
									local pip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = dot, mat = "SmoothPlastic", life = 1.5 })
									local to = S.ground(tp + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (3 + (j % 3) * 1.6))
									S.fly(pip, tp + UP * 1.5, to + UP * 0.35, 0.55, 3 + (j % 2) * 2)
								end
								G.after(0.6, function()
									if u.alive and S.alive(rec) then
										S.show("glyphs", tp + UP * 2, { tx = "*", c = c, n = 8, mode = "swirl", dur = 0.6 })
										S.hit(u, tp, 7, 3 * k, { knock = 12, stun = 0.8, fx = item.fx, bag = rec })
									end
								end, "firma")
							end, "firma")
						else
							if i % 2 == 1 then
								S.say(p + UP * 3, "TAC!", body, 0.4)
							end
							S.sweep(u, p, p + f * h, 1.6, 2 * k, { knock = 14, fx = item.fx, bag = rec }, seen)
						end
					end, "firma")
				end
				-- i puntini disegnati sul doppio sei
				local bt = tiles[N + 1]
				local pips = {}
				for j = 1, 12 do
					local col = (j - 1) % 2
					local row = math.floor((j - 1) / 2) % 3
					local y = bt.h * (j <= 6 and 0.85 or 0.4) - row * 0.6 * sz
					pips[j] = { part = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45) * sz, color = dot, life = 2.2 }),
						off = CFrame.new((col - 0.5) * sz, y, 0.27 * sz) }
				end
				S.loop(function()
					if not bt.part.Parent then
						return false
					end
					local cf = bt.part.CFrame * CFrame.new(0, -bt.h / 2, 0)
					local any = false
					for j = 1, #pips do
						if pips[j].part.Parent then
							any = true
							pips[j].part.CFrame = cf * pips[j].off
						end
					end
					return any
				end, 2.2)
			end } })
		end,
	}
end
