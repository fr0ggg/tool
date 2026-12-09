-- DANGO (stella P, throw): lo spiedino che si pianta dritto resta. In piu' uno SPIEDINO GIGANTE di tre
-- palline (rosa, bianca e verde) si mette in piedi e avanza saltellando sullo stecco come un trampolo a
-- molla: a ogni salto le palline morbide si schiacciano una sull'altra, "TOING!". Vicino al nemico fa una
-- capriola e gli si spiaccica addosso di traverso (il cerchio e' l'avviso): "PLOF!". Poi, come un
-- mattarello con tre ruote morbide, "ROTOLA!" lungo la corsia e lo stende. Alla fine: "TUTTO MORBIDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(250, 160, 190)
	local WHITE = Color3.fromRGB(250, 248, 240)
	local GREEN = Color3.fromRGB(150, 200, 110)
	local WOOD = Color3.fromRGB(205, 170, 115)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or PINK, item.colors[2] or WHITE, item.colors[3] or GREEN }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(G.pos(u) + d * 3)
				local Q = P - d * 3.5
				local L = 3.4
				local stick = S.part({ shape = "Cylinder", size = Vector3.new(8, 0.35, 0.35), color = WOOD, mat = "Wood", life = L })
				local balls = {}
				for i = 1, 3 do
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cols[i], mat = "SmoothPlastic", life = L })
				end
				local st = { base = A, y = 0, ang = 0, gap = 2.2 }
				S.loop(function(dt, t)
					if not stick.Parent then
						return false
					end
					local axis = UP * math.cos(st.ang) + side * math.sin(st.ang)
					local b = st.base + UP * (st.y + 1.1 * math.sin(st.ang))
					local mid = b + axis * 4
					stick.CFrame = CFrame.lookAt(mid, mid + axis * 2 + d * 0.001) * CFrame.Angles(0, math.pi / 2, 0)
					for i = 1, 3 do
						balls[i].CFrame = CFrame.new(b + axis * (7.4 - (i - 1) * st.gap))
					end
					return S.alive(rec)
				end, L)
				S.fx("spawn", { c = cols[1], pos = A, r = 2 })
				local hops = { { 0.1, A, A:Lerp(Q, 0.33) }, { 0.5, A:Lerp(Q, 0.33), A:Lerp(Q, 0.66) }, { 0.9, A:Lerp(Q, 0.66), Q } }
				for h = 1, 3 do
					local hp = hops[h]
					S.seq({ { hp[1], function()
						S.show("label", hp[3] + UP * 9, { tx = "TOING!", c = cols[h], size = 0.6 })
						S.anim(0.35, function(a)
							st.base = hp[2]:Lerp(hp[3], a)
							st.y = 3 * math.sin(a * math.pi)
							st.gap = 2.2 - 0.6 * math.abs(math.cos(a * math.pi))
						end)
					end } })
				end
				local B = P - side * 4
				S.seq({
					{ 0.9, function()
						S.warn(P, 3.6, 0.85, c)
					end },
					{ 1.3, function()
						S.anim(0.45, function(a)
							st.base = Q:Lerp(B, a)
							st.ang = math.pi / 2 * S.ease.inOut(a)
							st.y = 6 * math.sin(a * math.pi)
							st.gap = 2.2
						end)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PLOF!", c = cols[2], size = 1.2 })
						S.fx("thud", { pos = P, r = 3.6 })
						S.hit(u, P, 3.6, 7 * k, { stun = 0.5, fx = item.fx, bag = rec })
						S.anim(0.3, function(a)
							st.gap = 2.2 - 0.5 * math.sin(a * math.pi)
						end)
					end },
					{ 1.85, function()
						local Z = P + d * 8
						S.part({ size = Vector3.new(8, 0.12, 8), cf = CFrame.lookAt((P + Z) / 2 + UP * 0.1, Z + UP * 0.1), color = c, neon = true, transp = 0.6, life = 0.6 })
						S.say(P + UP * 7, "ROTOLA!", cols[3], 0.5)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local seen = {}
						local prev = P
						S.anim(0.45, function(a)
							st.base = B + d * (8 * a)
							local cur = P + d * (8 * a)
							S.sweep(u, prev + UP, cur + UP, 4, 5 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
							prev = cur
						end)
					end },
					{ 3.0, function()
						S.say(stick, "TUTTO MORBIDO!", cols[1], 0.5)
						S.fade(stick, 0.35)
						for i = 1, 3 do
							S.fade(balls[i], 0.35)
						end
					end },
				})
			end, "dango")
		end,
	}
end
