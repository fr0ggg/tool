-- SPACCATA (stella K, strike): la crepa dritta normale resta. In piu' sotto il nemico spuntano due SCARPE
-- DA GINNASTICA giganti tallone contro tallone: "SPACCATAAA!". A terra si accende la riga (l'avviso) e le
-- scarpe scivolano via ai due lati come in una spaccata perfetta, travolgendo chi c'e'. "RRRIP!": vola via
-- una toppa dei pantaloni! Poi "...E RITORNO!": le scarpe si richiudono di scatto al centro: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local CRACK = Color3.fromRGB(45, 35, 30)
	local PATCH = Color3.fromRGB(90, 130, 220)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local red = item.colors[2] or Color3.fromRGB(230, 50, 50)
			local c = G.fxColor(item.fx, red)
			local W = 8 * sz
			local st = { gap = 0 }
			local shoes = {}
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					st.P, st.side = P, Vector3.new(-d.Z, 0, d.X)
					for i = 1, 2 do
						shoes[i] = {
							sole = S.part({ size = Vector3.new(1.3, 0.4, 3.2) * sz, color = WHITE, life = 2.9 }),
							top = S.part({ size = Vector3.new(1.2, 1.1, 2) * sz, color = red, life = 2.9 }),
							s = (i == 1) and 1 or -1,
						}
					end
					st.crack = S.part({ size = Vector3.new(0.2, 0.12, 1.2 * sz), color = CRACK, life = 2.9 })
					local lane = S.part({ size = Vector3.new(0.2, 0.1, 2.4 * sz), color = c, neon = true, transp = 0.5, life = 0.8, shadow = false })
					lane.Size = Vector3.new(W * 2 + 2, 0.1, 2.4 * sz)
					lane.CFrame = S.face(P + UP * 0.06, d)
					S.fade(lane, 0.7)
					S.warn(P, 3.2 * sz, 0.7, c)
					S.warn(P + st.side * W * 0.6, 3.2 * sz, 0.7, c)
					S.warn(P - st.side * W * 0.6, 3.2 * sz, 0.7, c)
					S.say(P + UP * 6, "SPACCATAAA!", red, 0.8)
					S.loop(function(dt, t)
						if st.done or not shoes[1].sole.Parent then
							return false
						end
						for j = 1, 2 do
							local sh = shoes[j]
							local pos = P + st.side * sh.s * (1.7 * sz + st.gap) + UP * 0.2 * sz
							local F = S.face(pos, st.side * sh.s)
							sh.sole.CFrame = F
							sh.top.CFrame = F * CFrame.new(0, 0.7 * sz, 0.5 * sz)
							sh.pos = pos
						end
						if st.crack.Parent then
							st.crack.Size = Vector3.new(st.gap * 2 + 0.2, 0.12, 1.2 * sz)
							st.crack.CFrame = S.face(P + UP * 0.07, Vector3.new(-st.side.Z, 0, st.side.X))
						end
						return t < 2.7
					end, 2.8)
				end },
				{ 0.9, function()
					local P = st.P
					if not (P and S.alive(rec) and u.alive and shoes[1]) then
						return
					end
					local seen = {}
					local prev = { shoes[1].pos, shoes[2].pos }
					S.anim(0.25, function(a)
						st.gap = (W - 1.7 * sz) * S.ease.out(a)
						for j = 1, 2 do
							local now = P + st.side * shoes[j].s * (1.7 * sz + st.gap)
							if u.alive and prev[j] then
								S.sweep(u, prev[j], now, 2 * sz, 8 * k, { knock = 25, fx = item.fx, bag = rec }, seen)
							end
							prev[j] = now
						end
					end)
					S.show("label", P + UP * 5, { tx = "RRRIP!", c = red, size = 1.3 })
					S.shake(P, 0.6)
					local patch = S.part({ size = Vector3.new(1.4, 1.4, 0.15) * sz, color = PATCH, mat = "Fabric", life = 1.2 })
					S.fly(patch, P + UP, P + UP * 2 + st.side * 3, 1, 6, nil, 3)
					S.fade(patch, 1.1)
				end },
				{ 1.4, function()
					local P = st.P
					if not (P and S.alive(rec)) then
						return
					end
					S.warn(P, 3.6 * sz, 0.6, c)
					S.say(P + UP * 6, "...E RITORNO!", red, 0.6)
				end },
				{ 2.0, function()
					local P = st.P
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					local g0 = st.gap
					S.anim(0.12, function(a)
						st.gap = g0 * (1 - a)
					end)
					S.show("label", P + UP * 6, { tx = "CLAC!", c = WHITE, size = 1.4 })
					S.show("sparkle", P + UP * 2, { c = WHITE, c2 = red, n = 10 })
					local _, list = S.hit(u, P, 3.6 * sz, 8 * k, { knock = 12, up = 14, fx = item.fx, bag = rec })
					for n = 1, #(list or {}) do
						S.status(list[n].u, "stun", 0.6, 1, u)
					end
				end },
				{ 2.6, function()
					st.done = true
					for j = 1, 2 do
						if shoes[j] then
							S.fade(shoes[j].sole, 0.3)
							S.fade(shoes[j].top, 0.3)
						end
					end
					if st.crack then
						S.fade(st.crack, 0.3)
					end
				end },
			})
		end,
	}
end
