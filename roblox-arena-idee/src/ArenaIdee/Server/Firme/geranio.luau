-- GERANIO (stella Q, strike): il vaso di gerani cade dal balcone come sempre. In piu' accanto al nemico
-- spunta un cespo di gerani rossi e dal centro cresce il suo frutto, lungo e appuntito come il becco di
-- un uccello: "BECCO DI GRU!" (si chiama proprio cosi'). Il becco si china e lo becca due volte, "TOC!
-- TOC!", ognuna col suo cerchio. Poi fa come il geranio vero: le cinque linguette del frutto si
-- arricciano di colpo come molle, "SBOING!", e catapultano semi e nemico lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 45, 50)
	local LEAF = Color3.fromRGB(70, 150, 60)
	local POD = Color3.fromRGB(120, 170, 80)
	local SEED = Color3.fromRGB(110, 70, 40)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local c = G.fxColor(item.fx, cR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local B = P - d * 4.5
				local L = 3.4
				local st = { grow = 0, bow = 0, curl = 0, on = true, aim = P }
				local bush = S.part({ shape = "Ball", size = Vector3.new(3.4, 2, 3.4), color = LEAF, mat = "Grass", life = L, pos = B + UP * 0.8 })
				local flower = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.4, 1.8), color = cR, mat = "Pebble", life = L, pos = B + UP * 2 })
				local pod = S.part({ size = Vector3.new(0.5, 0.5, 1), color = POD, life = L })
				local awns = {}
				for i = 1, 5 do
					awns[i] = S.part({ size = Vector3.new(0.18, 0.18, 1.6), color = POD, transp = 1, life = L })
				end
				S.loop(function(dt, t)
					if not (st.on and pod.Parent) then
						return false
					end
					local len = 0.5 + 4.5 * st.grow
					local base = B + UP * 2.4
					local dd = G.flatDir(B, st.aim)
					if dd.Magnitude < 0.1 then
						dd = d
					end
					-- il becco: dritto in su, poi si china verso il nemico
					local F = CFrame.lookAt(base, base + dd) * CFrame.Angles(math.pi / 2 - st.bow * 1.75, 0, 0)
					pod.Size = Vector3.new(0.5, 0.5, len)
					pod.CFrame = F * CFrame.new(0, 0, -len / 2)
					for i = 1, 5 do
						awns[i].Transparency = st.curl > 0 and 0 or 1
						awns[i].CFrame = CFrame.new(base) * CFrame.Angles(0, i * math.pi * 2 / 5 + t, 0) * CFrame.Angles(-1.4 * st.curl, 0, 0) * CFrame.new(0, 0.3, -0.8)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.grow = S.ease.back(a)
				end)
				S.say(B + UP * 8, "BECCO DI GRU!", cR, 0.9)
				local function peck(t0, n)
					G.after(t0, function()
						local Q = S.ground(e and e.alive and G.pos(e) or P)
						if (Q - B).Magnitude > 7 then
							Q = B + G.flatDir(B, Q) * 6.5
						end
						st.aim = Q
						S.warn(Q, 2.8, 0.5, c)
						G.after(0.4, function()
							S.anim(0.1, function(a)
								st.bow = a
							end)
						end, "geranio china")
						G.after(0.5, function()
							S.anim(0.25, function(a)
								st.bow = 1 - a
							end)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Q + UP * 5, { tx = "TOC!", c = POD, size = 0.8 + n * 0.2 })
							S.hit(u, Q, 2.8, 4 * k, { knock = 6, fx = item.fx, bag = rec })
						end, "geranio becca")
					end, "geranio mira")
				end
				peck(0.45, 1)
				peck(1.05, 2)
				S.seq({
					{ 1.7, function()
						st.lock = S.ground(st.aim)
						S.warn(st.lock, 4, 0.7, c)
						S.say(pod, "CRIC... CRIC...", POD, 0.6)
					end },
					{ 2.4, function()
						S.anim(0.15, function(a)
							st.curl = S.ease.back(a)
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = st.lock
						S.show("label", Q + UP * 7, { tx = "SBOING!", c = cR, size = 1.3 })
						for i = 1, 5 do
							local s = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = SEED, life = 1.2, pos = B + UP * 2.6 })
							local a = i * math.pi * 2 / 5
							S.fly(s, s.Position, S.ground(Q + Vector3.new(math.cos(a), 0, math.sin(a)) * 3), 0.5, 5)
						end
						S.hit(u, Q, 4, 8 * k, { knock = 20, up = 26, fx = item.fx, bag = rec })
					end },
					{ 3, function()
						st.on = false
						S.fade(pod, 0.3)
						S.fade(bush, 0.3)
						S.fade(flower, 0.3)
						for i = 1, 5 do
							S.fade(awns[i], 0.3)
						end
					end },
				})
			end, "geranio")
		end,
	}
end
