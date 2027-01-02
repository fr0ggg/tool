-- LAPPOLA (stella N, throw): le palline che si attaccano ai calzini restano. In piu' attorno al nemico
-- spuntano dal prato otto lappole grosse come meloni, tutte uncini: "PRONTE... ATTACCATE!". Rotolano verso
-- di lui una dopo l'altra e gli si appiccicano addosso, "TAC! TAC! TAC!", rallentandolo sempre di piu'.
-- Quando e' tutto ricoperto le lappole tremano (il cerchio avvisa)... e si staccano tutte insieme in
-- una raffica di uncini che lo sbalza: "SFRAPP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(125, 90, 50)
	local OLIVE = Color3.fromRGB(120, 125, 55)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cB = item.colors[1] or BROWN
			local cO = item.colors[2] or OLIVE
			local c = G.fxColor(item.fx, cO)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.4
				local R = 3.2 * sz
				local burrs = {}
				for i = 1, N do
					local a = i * math.pi * 2 / N
					local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7
					local s = 1.3 * sz
					burrs[i] = {
						p = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = (i % 2 == 0) and cO or cB, mat = "Grass", life = L }),
						ring = ring,
						-- dove si attacca sul nemico
						off = Vector3.new(math.cos(a * 3) * 1.1, -1.4 + (i % 4) * 0.9, math.sin(a * 3) * 1.1),
						mode = "wait",
						a = 0,
						out = nil,
					}
				end
				local st = { shake = 0 }
				S.loop(function(dt, t)
					if not burrs[1].p.Parent then
						return false
					end
					local body = (e and e.alive) and G.pos(e) or (P + UP * 2.5)
					for i = 1, N do
						local b = burrs[i]
						local pos
						if b.mode == "wait" then
							pos = b.ring + UP * (0.65 * sz + math.abs(math.sin(t * 6 + i)) * 0.3)
						elseif b.mode == "roll" then
							pos = b.ring:Lerp(body + b.off, b.a) + UP * (0.65 * sz * (1 - b.a))
						elseif b.mode == "stick" then
							local jig = Vector3.new(math.sin(t * 40 + i), 0, math.cos(t * 37 + i)) * 0.2 * st.shake
							pos = body + b.off + jig
						else
							pos = b.out
						end
						if b.p.Parent then
							b.p.CFrame = CFrame.new(pos) * CFrame.Angles(t * 5 + i, i, 0)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(P + UP * 6, "PRONTE... ATTACCATE!", cO, 0.7)
				S.warn(P, R, 0.75, c)
				-- rotolano una dopo l'altra e si attaccano
				for i = 1, N do
					G.after(0.5 + (i - 1) * 0.12, function()
						local b = burrs[i]
						if not (S.alive(rec) and b.p.Parent) then
							return
						end
						b.mode = "roll"
						S.anim(0.25, function(a)
							b.a = a
						end, function()
							b.mode = "stick"
							if not (S.alive(rec) and u.alive) then
								return
							end
							if i % 2 == 1 then
								S.show("label", P + UP * (4 + i * 0.2), { tx = "TAC!", c = cO, size = 0.8 })
							end
							if e and e.alive then
								S.hitOne(u, e, 1 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
							end
						end)
					end, "lappola rotola")
				end
				S.seq({
					{ 1.6, function()
						-- tutte attaccate: tremano (bersaglio bloccato qui)
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						st.shake = 1
						S.warn(P, R, 0.65, c)
						S.say(P + UP * 6, "TUTTO APPICCICATO!", cB, 0.6)
					end },
					{ 2.25, function()
						st.shake = 0
						for i = 1, N do
							local b = burrs[i]
							if b.p.Parent then
								local from = b.p.Position
								local a = i * math.pi * 2 / N
								b.out = from
								b.mode = "fly"
								S.anim(0.35, function(x)
									b.out = from:Lerp(S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6) + UP * 0.5, x) + UP * (2 * math.sin(x * math.pi))
								end)
							end
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SFRAPP!", c = c, size = 1.4 })
						S.show("props", P + UP * 2, { c = cO, c2 = cB, n = 8, mode = "ball" })
						S.hit(u, P, R, 9 * k, { knock = 24, up = 12, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						for i = 1, N do
							S.fade(burrs[i].p, 0.4)
						end
					end },
				})
			end, "lappola")
		end,
	}
end
