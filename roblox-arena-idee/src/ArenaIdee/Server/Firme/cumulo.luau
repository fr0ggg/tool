-- CUMULO (stella K, trappola): le nuvole morbide a terra che fanno rimbalzare restano. In piu' un cumulo
-- di panna con due occhietti si stacca e parte ROTOLANDO verso il nemico lungo una scia celeste (l'avviso),
-- gonfiandosi a ogni giro: "ROTOLO!". Quando lo raggiunge "GLOMP!", se lo ingoia nel batuffolo e si mette
-- a saltellare sul posto, "BOING! BOING!", sempre piu' in alto. Al terzo salto non ce la fa piu': "PUFF!",
-- scoppia in tanti sbuffi e lo sputa lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(252, 252, 255)
	local CREAM = Color3.fromRGB(255, 245, 220)
	local EYE = Color3.fromRGB(40, 40, 60)
	local SKY = Color3.fromRGB(140, 200, 255)
	local OFFS = {
		Vector3.new(0, 0, 0), Vector3.new(1.6, 0.4, 0), Vector3.new(-1.6, 0.3, 0.2),
		Vector3.new(0, 0.5, 1.5), Vector3.new(0.2, 0.3, -1.5), Vector3.new(0, 1.6, 0),
	}
	local SIZES = { 3.6, 2.6, 2.6, 2.5, 2.5, 2.4 }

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
					A = P - d * 8
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local puffs = {}
				for i = 1, #OFFS do
					local s = SIZES[i]
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = (i % 2 == 0) and c2 or c1, life = 3.9 })
				end
				local eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = EYE, life = 3.9 }),
					S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = EYE, life = 3.9 }),
				}
				-- pos = centro, roll = giro del rotolamento, g = grandezza, burst = scoppio
				local st = { pos = A + UP * 2, roll = 0, g = 0.6, burst = 0, squash = 1 }
				S.loop(function()
					if not puffs[1].Parent then
						return false
					end
					local base = CFrame.lookAt(st.pos, st.pos + d) * CFrame.fromAxisAngle(Vector3.new(1, 0, 0), -st.roll)
					for i = 1, #OFFS do
						local o = OFFS[i] * st.g * (1 + st.burst * 4)
						local p = (base * CFrame.new(o.X, o.Y * st.squash, o.Z)).Position
						local s = SIZES[i] * st.g * (1 - st.burst * 0.7)
						puffs[i].Size = Vector3.new(s, s, s)
						puffs[i].CFrame = CFrame.new(p)
					end
					for i = 1, 2 do
						local ep = (base * CFrame.new((i - 1.5) * 1.1 * st.g, 0.5 * st.g, -1.75 * st.g)).Position
						eyes[i].CFrame = CFrame.new(ep)
					end
					return true
				end, 3.9)
				S.say(puffs[6], "ROTOLO!", c, 0.8)
				for i = 1, 3 do
					S.warn(S.ground(A:Lerp(P, i / 3)), 3, 0.95, c)
				end
				local seen, prev = {}, st.pos
				local from = A + UP * 2
				local dist = (Vector3.new(P.X, 0, P.Z) - Vector3.new(A.X, 0, A.Z)).Magnitude
				S.seq({ { 0.55, function()
					S.anim(0.6, function(a)
						st.pos = from:Lerp(P + UP * 2.6, a)
						st.roll = dist / 2.2 * a
						st.g = 0.6 + 0.5 * a
						if u.alive then
							local hit = S.sweep(u, prev, st.pos, 2.6, 4 * k, { knock = 0, fx = item.fx, bag = rec }, seen)
							for j = 1, #hit do
								S.status(hit[j], "glue", 2, 1, u)
								S.show("label", G.pos(hit[j]) + UP * 5, { tx = "GLOMP!", c = c, size = 1 })
							end
						end
						prev = st.pos
					end)
				end } })
				-- due saltelli: il batuffolo va su e ricade sul cerchio
				local hops = { { 1.25, 3, "BOING!" }, { 1.85, 5, "BOING!!" } }
				for i = 1, #hops do
					local hp = hops[i]
					S.seq({ { hp[1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 3.8, 0.55, c)
						local base = P + UP * 2.6
						S.anim(0.55, function(a)
							st.pos = base + UP * (hp[2] * 4 * a * (1 - a))
							st.squash = 1 - 0.35 * math.max(0, 1 - a * 6)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = hp[3], c = c1, size = 0.9 + i * 0.2 })
							S.hit(u, P, 3.8, 3 * k, { knock = 0, up = 10 + i * 6, fx = item.fx, bag = rec })
						end)
					end } })
				end
				S.seq({
					{ 2.15, function()
						if S.alive(rec) then
							S.warn(P, 5, 0.65, c)
							S.say(puffs[6], "NON CE LA FACCIO...", c1, 0.6)
						end
					end },
					{ 2.45, function()
						S.anim(0.35, function(a)
							st.g = 1.1 + 0.3 * math.sin(a * math.pi * 4)
						end)
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PUFF!", c = c1, size = 1.4 })
						S.fx("poof", { c = c1, pos = P + UP * 2, r = 6 })
						S.hit(u, P, 5, 5 * k, { knock = 30, up = 30, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							st.burst = a
						end, function()
							for i = 1, #puffs do
								S.fade(puffs[i], 0.3)
							end
							S.remove(eyes[1])
							S.remove(eyes[2])
						end)
					end },
				})
			end, "cumulo")
		end,
	}
end
