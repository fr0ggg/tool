-- CHIAVE MAGNETICA (stella P, move): bip, luce verde e sei gia' dall'altra parte, come sempre. In piu' per
-- terra accanto al nemico si apre una lunga FESSURA da lettore di tessere con la lucina in cima, e una
-- tessera gigante ci si infila di taglio. Come sempre la prima volta non va: la tessera sfreccia lungo la
-- fessura, "BIP... ROSSO", torna indietro, "BIP... ROSSO!", e a ogni passata lo spintona. "CON CALMA...":
-- terza passata lenta lenta e poi di scatto, "BIP! VERDE!", e chi e' sulla fessura vola via. (I cerchi avvisano.)
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local GOLD = Color3.fromRGB(230, 185, 70)
	local DARK = Color3.fromRGB(40, 42, 50)
	local RED = Color3.fromRGB(255, 50, 50)
	local GREEN = Color3.fromRGB(60, 255, 110)

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local L = 3.8
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q1 = P - side * 7
				local Q2 = P + side * 7
				local slot = S.part({ size = Vector3.new(1, 0.25, 15), cf = CFrame.lookAt(P + UP * 0.1, P + UP * 0.1 + side), color = DARK, life = L })
				local post = S.part({ size = Vector3.new(1.4, 4, 1.4), cf = CFrame.new(Q2 + side * 1.2 + UP * 2), color = DARK, life = L })
				local lamp = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), cf = CFrame.new(Q2 + side * 1.2 + UP * 4.5), color = RED, neon = true, life = L })
				local card = S.part({ size = Vector3.new(0.35, 3.4, 5.4), color = cW, life = L })
				local stripe = S.part({ size = Vector3.new(0.4, 0.6, 5.45), color = cG, neon = true, life = L })
				local st = { p = Q1 }
				S.loop(function()
					if not card.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.p + UP * 1.7, st.p + UP * 1.7 + side)
					card.CFrame = cf
					stripe.CFrame = cf * CFrame.new(0, 0.9, 0)
					return true
				end, L)
				S.say(post, "INSERIRE TESSERA", cG, 0.7)
				local function lane(t)
					for i = -1, 1 do
						S.warn(P + side * (i * 4.5), 2.6, t, c)
					end
				end
				lane(0.6)
				local function swipe(at, a0, b0, dur, ok, word)
					G.after(at, function()
						if not u.alive then
							return
						end
						local seen = {}
						local last = a0
						S.anim(dur, function(a)
							local q = ok and (a * a * a) or a
							st.p = a0:Lerp(b0, q)
							if ok then
								S.sweep(u, last + UP * 2.5, st.p + UP * 2.5, 2.6, 9 * k, { knock = 20, up = 10, stun = 0.4, fx = item.fx, bag = bag }, seen)
							else
								S.sweep(u, last + UP * 2.5, st.p + UP * 2.5, 2.6, 2 * k, { knock = 8, fx = item.fx, bag = bag }, seen)
							end
							last = st.p
						end, function()
							lamp.Color = ok and GREEN or RED
							S.show("label", lamp.Position + UP * 1.5, { tx = word, c = ok and GREEN or RED, size = ok and 1.3 or 0.8 })
							if ok then
								S.flash(P, GREEN, 6)
								S.show("ring", P + UP, { c = GREEN, r = 7 })
							end
						end)
					end, "chiave passata")
				end
				swipe(0.6, Q1, Q2, 0.35, false, "BIP... ROSSO")
				G.after(0.65, function()
					lane(0.55)
				end, "chiave avviso")
				swipe(1.2, Q2, Q1, 0.35, false, "BIP... ROSSO!")
				G.after(1.25, function()
					S.say(post, "CON CALMA...", cG, 0.8)
					lane(0.9)
				end, "chiave avviso")
				swipe(1.75, Q1, Q2, 0.5, true, "BIP! VERDE!")
				G.after(2.9, function()
					S.fade(slot, 0.4)
					S.fade(post, 0.4)
					S.fade(lamp, 0.4)
					S.fade(card, 0.4)
					S.fade(stripe, 0.4)
				end, "chiave fine")
			end, "chiave_magnetica")
		end,
	}
end
