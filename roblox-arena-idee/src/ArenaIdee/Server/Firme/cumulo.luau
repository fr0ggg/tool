-- CUMULO (stella K, trappola): le nuvole morbide a terra che fanno rimbalzare restano. In piu' un cumulo con
-- due occhietti rotola fino al nemico lungo una scia celeste e gli chiede: "COSA VEDI?". Come quando si
-- guardano le nuvole, cambia forma: prima un CONIGLIETTO che gli salta addosso (cerchio d'avviso), poi una
-- BALENA che fa un tuffo di pancia proprio accanto a lui, "SPLASH!", con lo spruzzo. Poi si sfilaccia: "PUFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(252, 252, 255)
	local CREAM = Color3.fromRGB(255, 245, 220)
	local EYE = Color3.fromRGB(40, 40, 60)
	local SKY = Color3.fromRGB(140, 200, 255)
	local SIZES = { 3.4, 2.6, 2.6, 2.4, 2.4, 2.2 }
	-- forme: 6 batuffoli + 2 occhi + 2 pezzi extra (orecchie o coda), in (destra, su, avanti)
	local SHAPES = {
		cloud = { { 0, 1.5, 0 }, { 1.6, 1, 0.3 }, { -1.6, 1, -0.3 }, { 0.6, 1.2, 1.5 }, { -0.5, 1, -1.5 }, { 0, 2.6, 0 }, eye = { 0.6, 1.9, 1.7 }, x = 0 },
		bunny = { { 0, 1.4, 0 }, { 0, 2.9, 0.9 }, { 0.6, 0.8, 1 }, { -0.6, 0.8, 1 }, { 0, 1.6, -1.5 }, { 0, 2.5, 0.2 }, eye = { 0.4, 3.1, 1.8 }, x = 1 },
		whale = { { 0, 1.6, 2 }, { 0, 1.8, 0.6 }, { 0, 1.8, -0.8 }, { 0, 1.6, -2.2 }, { 0, 1.4, -3.4 }, { 0, 2.3, 0.2 }, eye = { 1.3, 1.9, 2.4 }, x = 2 },
	}

	local function lerp3(a, b, t)
		return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or WHITE
			local c2 = item.colors[2] or CREAM
			local c = G.fxColor(item.fx, SKY)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local A = S.ground(spot)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = P - d * 4
				local L = 3.8
				local balls = {}
				for i = 1, 6 do
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(SIZES[i], SIZES[i], SIZES[i]), color = (i % 2 == 0) and c2 or c1, mat = "SmoothPlastic", life = L })
				end
				local eyes = { S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = EYE, life = L }), S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = EYE, life = L }) }
				local ears = { S.part({ shape = "Cylinder", size = Vector3.new(2, 0.7, 0.7), color = c1, transp = 1, life = L }), S.part({ shape = "Cylinder", size = Vector3.new(2, 0.7, 0.7), color = c1, transp = 1, life = L }) }
				local flukes = { S.part({ shape = "Wedge", size = Vector3.new(0.4, 1.2, 1.8), color = c1, transp = 1, life = L }), S.part({ shape = "Wedge", size = Vector3.new(0.4, 1.2, 1.8), color = c1, transp = 1, life = L }) }
				local st = { pos = A, face = d, from = SHAPES.cloud, to = SHAPES.cloud, mix = 1, roll = 0, sq = 1 }
				S.loop(function()
					if not balls[1].Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos + st.face)
					for i = 1, 6 do
						local o = lerp3(st.from[i], st.to[i], st.mix)
						local wob = (st.to.x == 0) and math.sin(st.roll + i) * 0.3 or 0
						balls[i].CFrame = cf * CFrame.new(o[1] + wob, o[2] * st.sq, -o[3])
					end
					local eo = lerp3(st.from.eye, st.to.eye, st.mix)
					eyes[1].CFrame = cf * CFrame.new(eo[1], eo[2] * st.sq, -eo[3])
					eyes[2].CFrame = cf * CFrame.new(-eo[1], eo[2] * st.sq, -eo[3])
					for s = 1, 2 do
						local sg = (s == 1) and 1 or -1
						ears[s].CFrame = cf * CFrame.new(0.4 * sg, 4 * st.sq, -0.9) * CFrame.Angles(0, 0, math.pi / 2 + 0.2 * sg)
						flukes[s].CFrame = cf * CFrame.new(0.9 * sg, 1.8 * st.sq, 4.4) * CFrame.Angles(0, math.pi / 2 * sg, 0)
					end
					return true
				end, L)
				local function morph(shape, dur)
					st.from = { st.to[1], st.to[2], st.to[3], st.to[4], st.to[5], st.to[6], eye = st.to.eye, x = st.to.x }
					st.to = shape
					st.mix = 0
					S.anim(dur, function(a)
						st.mix = S.ease.out(a)
					end)
					for s = 1, 2 do
						ears[s].Transparency = (shape.x == 1) and 0 or 1
						flukes[s].Transparency = (shape.x == 2) and 0 or 1
					end
					S.fx("poof", { c = c1, pos = st.pos + UP * 2, r = 2.5 })
				end
				-- rotola lungo la scia (l'avviso della corsa)
				S.part({ size = Vector3.new(2.4, 0.1, math.max(1, (Q - A).Magnitude)), color = c, neon = true, transp = 0.6, cf = CFrame.lookAt((A + Q) / 2 + UP * 0.08, Q + UP * 0.08), life = 1 })
				S.say(A + UP * 4, "ROTOLO!", c1, 0.5)
				S.anim(0.7, function(a)
					st.pos = A:Lerp(Q, a)
					st.roll = a * 12
				end)
				S.seq({
					{ 0.75, function()
						st.face = G.flatDir(Q, P)
						S.say(Q + UP * 5, "COSA VEDI?", c, 0.7)
						S.warn(P, 3, 0.75, c)
					end },
					{ 0.95, function()
						morph(SHAPES.bunny, 0.3)
						S.show("label", Q + UP * 6, { tx = "UN CONIGLIETTO!", c = c1, size = 0.9 })
					end },
					{ 1.3, function()
						-- il coniglietto salta addosso al nemico
						local from = st.pos
						S.anim(0.4, function(a)
							st.pos = from:Lerp(P, a) + UP * (4 * 4 * a * (1 - a))
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.anim(0.2, function(a)
								st.sq = 1 - 0.4 * math.sin(a * math.pi)
							end)
							S.show("label", P + UP * 5, { tx = "BOING!", c = c1, size = 1 })
							S.hit(u, P, 3, 5 * k, { knock = 10, up = 8, fx = item.fx, bag = rec })
						end)
					end },
					{ 1.95, function()
						-- diventa una balena accanto a lui
						local W = P + side * 3
						local from = st.pos
						morph(SHAPES.whale, 0.35)
						st.face = d
						S.anim(0.3, function(a)
							st.pos = from:Lerp(W, a)
						end)
						S.show("label", W + UP * 6, { tx = "UNA BALENA!", c = c, size = 1 })
						S.warn(P + side * 1.5, 5.5, 0.85, c)
					end },
					{ 2.3, function()
						local W = P + side * 3
						S.anim(0.5, function(a)
							st.pos = W + UP * (6 * 4 * a * (1 - a))
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.anim(0.25, function(a)
								st.sq = 1 - 0.5 * math.sin(a * math.pi)
							end)
							S.show("label", W + UP * 6, { tx = "SPLASH!", c = SKY, size = 1.3 })
							S.fx("geyser", { c = SKY, pos = W, r = 3 })
							S.shake(W, 0.4)
							S.hit(u, P + side * 1.5, 5.5, 8 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
						end)
					end },
					{ 3.35, function()
						S.show("label", st.pos + UP * 5, { tx = "PUFF!", c = c1, size = 1 })
						for i = 1, 6 do
							S.fade(balls[i], 0.35)
						end
						for s = 1, 2 do
							S.fade(eyes[s], 0.2)
							S.fade(ears[s], 0.2)
							S.fade(flukes[s], 0.2)
						end
					end },
				})
			end, "cumulo")
		end,
	}
end
