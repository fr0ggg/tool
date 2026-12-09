-- BORSA DEGLI ATTREZZI (stella Q, summon): gli attrezzi che scappano fuori ad attaccare da soli restano.
-- In piu' accanto a te si spalanca il borsone e non finisce piu' di sputare roba: martello, chiave inglese,
-- pennello, livella, rotolo di nastro... che piovono tutti attorno al nemico come un recinto, "CLANG!
-- CLONG! CLING!". In fondo alla borsa c'era ancora una cosa: il MANUALE DI ISTRUZIONI gigante, "E QUESTO
-- CHI LO LEGGE?", che gli cade addosso di piatto (il cerchio e' l'avviso): "TONF!". Poi tutto torna dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 45, 40)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local BLUE = Color3.fromRGB(60, 110, 220)
	local PAPER = Color3.fromRGB(245, 240, 225)

	local function spill(rec)
		local u = S.owner(rec)
		if not (u and u.alive and u.root and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(G.pos(u) + side * 4 + d * 2)
		local L = 3.8
		local body = S.part({ size = Vector3.new(3.6, 2, 2), cf = S.face(B + UP * 1, side), color = cR, mat = "Fabric", life = L })
		local flapA = S.part({ size = Vector3.new(3.6, 0.3, 1.1), color = cR, mat = "Fabric", life = L })
		local flapB = S.part({ size = Vector3.new(3.6, 0.3, 1.1), color = cR, mat = "Fabric", life = L })
		local handle = S.part({ size = Vector3.new(2.4, 0.3, 0.3), color = Color3.fromRGB(30, 30, 30), life = L })
		local st = { open = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local top = body.CFrame * CFrame.new(0, 1.1, 0)
			local ang = st.open * 1.9
			flapA.CFrame = top * CFrame.new(0, 0, -1) * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0, 0.55)
			flapB.CFrame = top * CFrame.new(0, 0, 1) * CFrame.Angles(-ang, 0, 0) * CFrame.new(0, 0, -0.55)
			handle.CFrame = top * CFrame.new(0, 0.9 + st.open * 0.6, 0)
			return S.alive(rec)
		end, L)
		S.say(body, "ZIIIP!", cR, 0.5)
		S.anim(0.3, function(a)
			st.open = S.ease.back(a)
		end)
		-- gli attrezzi escono uno dopo l'altro e cadono in cerchio attorno al nemico
		local kit = {
			{ size = Vector3.new(0.5, 0.5, 2.6), color = WOOD, word = "CLANG!" },
			{ size = Vector3.new(0.4, 0.3, 2.4), color = cS, mat = "Metal", word = "CLONG!" },
			{ size = Vector3.new(1.2, 0.4, 2), color = BLUE, word = "FLAP!" },
			{ size = Vector3.new(0.5, 0.6, 3.2), color = Color3.fromRGB(250, 200, 40), word = "CLING!" },
			{ shape = "Cylinder", size = Vector3.new(0.7, 1.4, 1.4), color = Color3.fromRGB(150, 150, 155), word = "BOING!" },
			{ size = Vector3.new(0.4, 0.4, 2.2), color = cR, word = "TAC!" },
		}
		local tools = {}
		for i = 1, #kit do
			local spec = kit[i]
			spec.life = L
			spec.cf = CFrame.new(B + UP * 1.5)
			spec.transp = 1
			local p = S.part(spec)
			tools[i] = p
			local a = i / #kit * math.pi * 2
			local land = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5.5 + UP * 0.4
			G.after(0.25 + i * 0.12, function()
				if not p.Parent then
					return
				end
				p.Transparency = 0
				S.fly(p, B + UP * 2, land, 0.45, 7, function()
					S.show("label", land + UP * 2.5, { tx = spec.word, c = cS, size = 0.6 })
				end, 1)
			end, "borsa attrezzo")
		end
		local book = S.part({ size = Vector3.new(5, 0.6, 3.6), color = BLUE, transp = 1, life = L })
		local pages = S.part({ size = Vector3.new(4.7, 0.5, 3.4), color = PAPER, transp = 1, life = L })
		S.seq({
			{ 1.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				P = S.ground(e and e.alive and G.pos(e) or P)
				S.say(body, "E QUESTO CHI LO LEGGE?", cR, 0.8)
				S.show("label", P + UP * 9, { tx = "ISTRUZIONI", c = PAPER, size = 0.8 })
				S.warn(P, 3.8, 0.9, c)
				book.Transparency = 0
				pages.Transparency = 0
				S.anim(0.75, function(a)
					local q = (B + UP * 2):Lerp(P + UP * 10, S.ease.out(a))
					local cf = CFrame.new(q) * CFrame.Angles(0, a * 6, 0)
					book.CFrame = cf
					pages.CFrame = cf * CFrame.new(0.15, 0.1, 0)
				end)
			end },
			{ 1.95, function()
				S.anim(0.12, function(a)
					local cf = CFrame.new(P + UP * (10 - 9.6 * a * a)) * CFrame.Angles(0, 4.5, 0)
					book.CFrame = cf
					pages.CFrame = cf * CFrame.new(0.15, 0.1, 0)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "TONF!", c = BLUE, size = 1.4 })
					S.show("props", P + UP, { mode = "wedge", c = PAPER, n = 8, size = 0.5 })
					S.fx("thud", { pos = P, r = 4 })
					S.hit(u, P, 3.8, 9 * k, { knock = 14, stun = 0.8, fx = item.fx, bag = rec })
				end)
			end },
			{ 2.6, function()
				S.say(body, "TUTTI A CUCCIA!", cR, 0.6)
				for i = 1, #tools do
					local p = tools[i]
					if p.Parent then
						S.fly(p, p.Position, B + UP * 1.5, 0.4 + i * 0.04, 5, function()
							S.remove(p)
						end, 1)
					end
				end
				S.fly(book, book.Position, B + UP * 1.5, 0.5, 6, function()
					S.remove(book)
				end)
				S.remove(pages)
			end },
			{ 3.2, function()
				S.anim(0.25, function(a)
					st.open = 1 - a
				end)
				S.fade(body, 0.35)
				S.fade(flapA, 0.35)
				S.fade(flapB, 0.35)
				S.fade(handle, 0.35)
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.2, function()
				spill(rec)
			end, "borsa_attrezzi")
		end,
	}
end
