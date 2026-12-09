-- NASTRO DA CANTIERE (stella Q, trap): le zone col nastro dove si resta impigliati restano. In piu' accanto
-- al nemico spuntano due paletti col nastro bianco e rosso teso all'altezza della pancia: "ZONA DELIMITATA!".
-- Poi i paletti avanzano a passetti come un cordone di sicurezza, "INDIETRO! INDIETRO!": il nastro si gonfia
-- contro di lui e lo spinge via a ogni passo (il cerchio avvisa). Al terzo passo prendono la rincorsa e fanno
-- un passone: "ZONA SGOMBERATA!", e lui vola fuori dal cantiere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local N = 10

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cA = item.colors[1] or RED
				local cB = item.colors[2] or WHITE
				local c = G.fxColor(item.fx, cA)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local posts = {}
				for i = 1, 2 do
					posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.6, 0.6), color = (i == 1) and cA or cB, life = L })
				end
				local segs = {}
				for i = 1, N do
					segs[i] = S.part({ size = Vector3.new(0.12, 0.7, 1), color = (i % 2 == 0) and cA or cB, neon = (i % 2 == 1), life = L })
				end
				-- f = quanto sono avanzati i paletti, hop = saltello del passo, bulge = pancia del nastro, rise = spuntano da terra
				local st = { f = 0, hop = 0, bulge = 0, rise = 0 }
				local function base(i)
					local s = (i == 1) and -1 or 1
					return P - d * 2.5 + side * (4.2 * s) + d * st.f
				end
				S.loop(function(dt, t)
					if not segs[1].Parent then
						return false
					end
					local A = base(1)
					local B = base(2)
					for i = 1, 2 do
						local b = (i == 1) and A or B
						posts[i].CFrame = CFrame.new(b + UP * (3.4 * st.rise - 1.7 + st.hop)) * CFrame.Angles(0, 0, math.pi / 2)
					end
					local h = UP * (2.6 * st.rise + st.hop)
					local last = A + h
					for i = 1, N do
						local s = i / N
						local q = A:Lerp(B, s) + h + d * (st.bulge * 4 * s * (1 - s)) + UP * (math.sin(t * 20 + i) * 0.05)
						local len = (q - last).Magnitude
						segs[i].Size = Vector3.new(0.12, 0.7, math.max(0.05, len + 0.05))
						segs[i].CFrame = CFrame.lookAt((q + last) / 2, q)
						last = q
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(P + UP * 6, "ZONA DELIMITATA!", cA, 0.7)
				-- un passo del cordone: avviso, poi i paletti avanzano e il nastro si gonfia contro di lui
				local function step(t0, dist, dmg, knock, up, text, big)
					S.seq({
						{ t0, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.say(posts[1], text, cA, 0.55)
							S.warn(P + d * st.f, big and 4 or 3.4, 0.6, c)
						end },
						{ t0 + 0.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local f0 = st.f
							S.anim(big and 0.3 or 0.22, function(a)
								st.f = f0 + dist * S.ease.out(a)
								st.hop = math.sin(a * math.pi) * (big and 1.6 or 0.7)
								st.bulge = math.sin(a * math.pi) * (big and 2.2 or 1.2)
							end)
							local mid = P - d * 2.5 + d * (f0 + dist)
							S.fx("thud", { pos = mid, r = 2 })
							S.hit(u, mid - d * 1.5, big and 5.5 or 5, dmg, { knock = knock, up = up, slow = 1, fx = item.fx, bag = rec })
						end },
					})
				end
				step(0.35, 2, 3 * k, 10, 2, "INDIETRO!", false)
				step(1.15, 2, 3 * k, 10, 2, "INDIETRO, PREGO!", false)
				step(1.95, 4.5, 9 * k, 32, 10, "RINCORSAAA...", true)
				S.seq({
					{ 2.6, function()
						S.show("label", P + d * 6 + UP * 7, { tx = "ZONA SGOMBERATA!", c = cA, size = 1.2 })
						S.show("props", P + d * 6 + UP * 2, { mode = "ball", c = cA, c2 = cB, n = 6, size = 0.4 })
					end },
					{ 3.1, function()
						for i = 1, N do
							S.fade(segs[i], 0.3)
						end
						S.fade(posts[1], 0.3)
						S.fade(posts[2], 0.3)
					end },
				})
			end, "nastro_cantiere")
		end,
	}
end
