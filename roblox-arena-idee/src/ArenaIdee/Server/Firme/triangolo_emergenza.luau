-- TRIANGOLO DI EMERGENZA (stella Q, throw): il triangolo che si pianta e segnala resta. In piu' attorno al
-- nemico piovono tre triangoli giganti che si piantano in piedi a recinto (il cerchio e' l'avviso):
-- "ATTENZIONE!". Poi si chiudono come una tenda in una piramide che lampeggia rossa e bianca, "SEGNALATO!",
-- e lui resta li' fermo a farsi vedere da tutti. Infine si riaprono di scatto come un fiore e lo sbalzano
-- fuori: "VIA LIBERA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(235, 40, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[1] or RED
				local cW = item.colors[2] or WHITE
				local c = G.fxColor(item.fx, cR)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.2
				local side = 9
				local ri = side / (2 * math.sqrt(3)) -- distanza dal centro a ogni lato
				local hT = side * math.sqrt(3) / 2 -- altezza di un triangolo
				local close = math.asin(ri / hT) -- inclinazione per toccarsi in cima
				local panels = {}
				for i = 1, 3 do
					local a = (i - 1) * 2 * math.pi / 3
					local n = -Vector3.new(math.cos(a), 0, math.sin(a)) -- verso il centro
					local pan = { n = n, e = Vector3.new(-n.Z, 0, n.X), M = P - n * ri, bars = {} }
					for j = 1, 3 do
						pan.bars[j] = S.part({ size = Vector3.new(0.6, 0.6, 1), color = cR, neon = true, life = L })
					end
					panels[i] = pan
				end
				local st = { y = 14, ang = 0, blink = false }
				local function bar(p, A, B)
					p.Size = Vector3.new(0.6, 0.6, (B - A).Magnitude + 0.6)
					p.CFrame = CFrame.lookAt((A + B) / 2, B)
				end
				S.loop(function(dt, t)
					if not panels[1].bars[1].Parent then
						return false
					end
					local col = cR
					if st.blink and math.floor(t * 7) % 2 == 0 then
						col = cW
					end
					for i = 1, 3 do
						local pan = panels[i]
						local w = UP * math.cos(st.ang) + pan.n * math.sin(st.ang)
						local base = pan.M + UP * (0.3 + st.y)
						local A = base + pan.e * side / 2
						local B = base - pan.e * side / 2
						local C = base + w * hT
						bar(pan.bars[1], A, B)
						bar(pan.bars[2], B, C)
						bar(pan.bars[3], C, A)
						for j = 1, 3 do
							pan.bars[j].Color = col
						end
					end
					return S.alive(rec)
				end, L)
				S.warn(P, ri + 1.5, 1.3, c)
				S.anim(0.4, function(a)
					st.y = 14 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P, r = 4 })
					S.show("label", P + UP * (hT + 2), { tx = "ATTENZIONE!", c = cR, size = 1 })
				end)
				S.seq({
					{ 0.75, function()
						S.anim(0.3, function(a)
							st.ang = close * S.ease.out(a)
						end)
					end },
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.blink = true
						S.show("label", P + UP * (hT + 2), { tx = "SEGNALATO!", c = cW, size = 1.2 })
						S.show("spot", P, { c = cR, r = 3 })
						S.hit(u, P, ri + 0.5, 5 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
					end },
					{ 1.55, function()
						S.warn(P, side * 0.6, 0.7, c)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.blink = false
						S.anim(0.25, function(a)
							st.ang = close - (close + math.rad(80)) * S.ease.back(a)
						end)
						S.show("label", P + UP * 7, { tx = "VIA LIBERA!", c = Color3.fromRGB(90, 230, 90), size = 1.2 })
						S.hit(u, P, side * 0.6, 9 * k, { knock = 24, up = 8, fx = item.fx, bag = rec })
					end },
					{ 2.75, function()
						for i = 1, 3 do
							for j = 1, 3 do
								S.fade(panels[i].bars[j], 0.4)
							end
						end
					end },
				})
			end, "triangolo_emergenza")
		end,
	}
end
