-- PIATTAFORMA AEREA (stella Q, move): il cestello che ti spara in alto resta. In piu' accanto al nemico
-- arriva il camioncino col braccio telescopico e il lampeggiante: "BIP... BIP... BIP...". Il braccio si
-- allunga a scatti, "CLAC! CLAC! CLAC!", finche' il cestello e' proprio sopra di lui (il cerchio e'
-- l'avviso), poi "PSSSHH!": il pistone idraulico lo fa scendere di colpo. Il cestello risale, si porta di
-- lato e fa la "PULIZIA DEL CANTIERE": spazza la corsia accesa e spedisce via chi trova.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local GREY = Color3.fromRGB(150, 155, 165)
	local DARK = Color3.fromRGB(35, 35, 40)
	local YEL = Color3.fromRGB(255, 215, 40)

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cO = item.colors[1] or ORANGE
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, YEL)
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P - side * 9
				local Pv = B + UP * 3.2
				local L = 3.6
				local truck = S.part({ size = Vector3.new(3.4, 2, 5), cf = S.face(B + UP * 1.2, d), color = cO, life = L })
				local w1 = S.part({ shape = "Cylinder", size = Vector3.new(3.8, 1.2, 1.2), cf = S.face(B + UP * 0.5 + d * 1.6, d), color = DARK, life = L })
				local w2 = S.part({ shape = "Cylinder", size = Vector3.new(3.8, 1.2, 1.2), cf = S.face(B + UP * 0.5 - d * 1.6, d), color = DARK, life = L })
				local lamp = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), cf = CFrame.new(B + UP * 2.6 + d * 1.8), color = YEL, neon = true, life = L })
				local segs = {
					S.part({ color = cG, mat = "Metal", life = L }),
					S.part({ color = cG, mat = "Metal", life = L }),
					S.part({ color = cG, mat = "Metal", life = L }),
				}
				local basket = S.part({ size = Vector3.new(3, 1.4, 3), color = cO, life = L })
				local rail = S.part({ size = Vector3.new(3.3, 0.25, 3.3), color = YEL, neon = true, life = L })
				-- tip = dove sta il cestello; ext = quanto e' lungo il braccio (0..1 del tratto)
				local st = { tip = Pv + UP * 1, ext = 0 }
				S.loop(function(dt, t)
					if not basket.Parent then
						return false
					end
					lamp.Transparency = (math.floor(t * 5) % 2 == 0) and 0 or 0.7
					local tip = Pv:Lerp(st.tip, st.ext)
					local len = math.max(0.6, (tip - Pv).Magnitude)
					local f = ((tip - Pv).Magnitude > 0.05) and (tip - Pv).Unit or UP
					for i = 1, 3 do
						local a0 = (i - 1) / 3 * len
						local a1 = i / 3 * len + 0.3
						local th = 1.1 - i * 0.2
						segs[i].Size = Vector3.new(th, th, a1 - a0)
						segs[i].CFrame = CFrame.lookAt(Pv + f * ((a0 + a1) / 2), Pv + f * (a1 + 1))
					end
					local bc = S.face(tip - UP * 0.4, d)
					basket.CFrame = bc
					rail.CFrame = bc * CFrame.new(0, 0.8, 0)
					return u.alive
				end, L)
				S.say(truck, "BIP... BIP... BIP...", YEL, 0.8)
				local over = P + UP * 9
				st.tip = over
				local function stage(at, to, word)
					G.after(at, function()
						local from = st.ext
						S.anim(0.15, function(a)
							st.ext = from + (to - from) * S.ease.back(a)
						end)
						S.show("label", Pv:Lerp(over, to) + UP * 2, { tx = word, c = cG, size = 0.7 })
					end, "piattaforma scatto")
				end
				stage(0.2, 0.34, "CLAC!")
				stage(0.45, 0.67, "CLAC!")
				stage(0.7, 1, "CLAC!")
				local A1 = P - d * 7 + UP * 2.2
				local A2 = P + d * 7 + UP * 2.2
				S.seq({
					{ 0.75, function()
						S.say(basket, "CESTELLO IN DISCESA!", cO, 0.7)
						S.warn(P, 3.6, 0.7, c)
					end },
					{ 1.45, function()
						if not u.alive then
							return
						end
						S.anim(0.12, function(a)
							st.tip = over:Lerp(P + UP * 1.6, a * a)
						end, function()
							S.show("label", P + UP * 6, { tx = "PSSSHH!", c = c, size = 1.2 })
							S.show("smoke", P + UP, { c = Color3.fromRGB(235, 235, 235), n = 6 })
							S.hit(u, P, 3.6, 7 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = bag })
						end)
					end },
					{ 1.8, function()
						S.say(truck, "PULIZIA DEL CANTIERE!", YEL, 0.7)
						local from = st.tip
						S.anim(0.4, function(a)
							st.tip = from:Lerp(A1, S.ease.inOut(a))
						end)
						local mid = P + UP * 0.08
						S.part({ size = Vector3.new(3, 0.1, 14), cf = CFrame.lookAt(mid, mid + d), color = c, neon = true, transp = 0.6, life = 0.7 })
						S.warn(P, 3, 0.7, c)
					end },
					{ 2.5, function()
						if not u.alive then
							return
						end
						local seen = {}
						local prev = A1
						S.anim(0.3, function(a)
							st.tip = A1:Lerp(A2, a)
							S.sweep(u, prev, st.tip, 2.6, 5 * k, { knock = 26, up = 10, fx = item.fx, bag = bag }, seen)
							prev = st.tip
						end)
						S.show("label", P + UP * 5, { tx = "SPAZZATA!", c = cO, size = 1 })
					end },
					{ 2.9, function()
						S.anim(0.35, function(a)
							st.ext = 1 - a
						end)
					end },
					{ 3.25, function()
						for _, p in ipairs({ truck, w1, w2, lamp, segs[1], segs[2], segs[3], basket, rail }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "piattaforma_aerea")
		end,
	}
end
