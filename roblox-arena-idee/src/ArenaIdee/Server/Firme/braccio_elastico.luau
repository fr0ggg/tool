-- BRACCIO ELASTICO (stella Q, throw): la mano che vola, acchiappa e ti riporta il nemico resta. In piu' dal
-- tuo fianco si apre un braccio a FISARMONICA di stecche incrociate, "ZIG-ZAG-ZIG!", che si allunga fino al
-- nemico con in mano una piuma (il cerchio e' l'avviso): "SOLLETICO!", e lui ride a crepapelle, "AH-AH-AH!".
-- Poi la fisarmonica si richiude un pochino, "CRIC...", e si riapre di scatto: la manona aperta lo spinge
-- via, "SPINTA!". Alla fine si ripiega tutta con un "CLIC-CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 190, 150)
	local BLUE = Color3.fromRGB(50, 100, 220)
	local N = 5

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SKIN
			local cB = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 80))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.4
				local bars = {}
				for i = 1, N * 2 do
					bars[i] = S.part({ size = Vector3.new(0.25, 0.25, 3), color = cB, mat = "Metal", life = L })
				end
				local hand = S.model(item, { height = 1.8 })
				S.remove(hand, L)
				local feather = S.part({ size = Vector3.new(0.15, 0.4, 2), color = Color3.fromRGB(250, 250, 250), life = L })
				local st = { x = 1.5, wig = 0, xmax = 10 }
				local function geo()
					local B = G.pos(u) + UP * 0.5
					local T = P + UP * 3
					local dv = T - B
					if dv.Magnitude < 1 then
						dv = dir
					end
					return B, dv.Unit, (T - B).Magnitude
				end
				local _, _, dist = geo()
				st.xmax = math.max(3, dist - 1.5)
				local blen = math.max(3.2, st.xmax / N + 0.4)
				for i = 1, N * 2 do
					bars[i].Size = Vector3.new(0.25, 0.25, blen)
				end
				S.loop(function(dt, t)
					if not (bars[1].Parent and S.alive(rec) and u.alive) then
						return false
					end
					local B, dv = geo()
					local side = Vector3.new(-dv.Z, 0, dv.X)
					local up = side:Cross(dv)
					if up.Magnitude < 0.1 then
						up = UP
					end
					up = up.Unit
					local cell = st.x / N
					local h = math.sqrt(math.max(0.01, blen * blen - cell * cell))
					for j = 0, N - 1 do
						local a0 = B + dv * (j * cell)
						local a1 = B + dv * ((j + 1) * cell)
						local p1, p2 = a0 - up * (h / 2), a1 + up * (h / 2)
						local q1, q2 = a0 + up * (h / 2), a1 - up * (h / 2)
						bars[j * 2 + 1].CFrame = CFrame.lookAt((p1 + p2) / 2, p2)
						bars[j * 2 + 2].CFrame = CFrame.lookAt((q1 + q2) / 2, q2)
					end
					local tip = B + dv * (st.x + 0.6) + side * math.sin(t * 30) * st.wig
					S.place(hand, CFrame.lookAt(tip, tip + dv))
					feather.CFrame = CFrame.lookAt(tip + dv * 1.4, tip + dv * 3) * CFrame.Angles(0, 0, math.sin(t * 25) * st.wig)
					return true
				end, L)
				S.say(G.pos(u) + UP * 5, "ZIG-ZAG-ZIG!", cB, 0.6)
				S.anim(0.5, function(a)
					st.x = 1.5 + (st.xmax - 1.5) * S.ease.out(a)
				end)
				S.warn(P, 3.5, 1.6, c)
				S.seq({
					{ 0.5, function()
						if hand.Parent then
							S.say(hand, "SOLLETICO!", cS, 0.7)
							st.wig = 0.6
						end
					end },
				})
				for i = 1, 3 do
					S.seq({ { 0.7 + i * 0.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 3.5, 2 * k, { knock = 0, stun = 0.35, fx = item.fx, bag = rec })
						S.show("glyphs", P + UP * 4, { tx = "HA", c = c, mode = "burst", n = 3 })
						if i == 1 then
							S.say(P + UP * 6, "AH-AH-AH!", c, 0.9)
						end
					end } })
				end
				S.seq({
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wig = 0
						S.say(G.pos(u) + UP * 5, "CRIC...", cB, 0.5)
						S.warn(P, 4, 0.7, Color3.fromRGB(255, 110, 50))
						S.anim(0.4, function(a)
							st.x = st.xmax - 3 * a
						end)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.x = st.xmax - 3 + 4 * a
						end)
						S.show("label", P + UP * 7, { tx = "SPINTA!", c = cS, size = 1.3 })
						S.fx("pulse", { c = c, pos = P + UP * 2, r = 4 })
						S.hit(u, P, 4, 8 * k, { knock = 55, up = 10, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						if not bars[1].Parent then
							return
						end
						S.say(G.pos(u) + UP * 5, "CLIC-CLAC!", cB, 0.5)
						local x0 = st.x
						S.anim(0.4, function(a)
							st.x = x0 + (1.2 - x0) * a
						end, function()
							for i = 1, N * 2 do
								S.remove(bars[i])
							end
							S.remove(hand)
							S.remove(feather)
						end)
					end },
				})
			end, "braccio elastico")
		end,
	}
end
