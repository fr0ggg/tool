-- SCALA DEI POMPIERI (stella Q, strike): accanto al nemico spunta un albero di mele con in cima un gattino:
-- "MIAO! AIUTO!". Davanti a te la scala rossa dei pompieri si allunga, si allunga... fino alla cima. Il
-- gattino ci salta sopra e scivola giu' come su uno scivolo, "WHEEE!", e l'albero, tutto contento, si
-- scrolla: tre mele cadono sul nemico (cerchio d'avviso), "TOC! TOC! TOC!", e poi la mela d'oro: "TONK!".
-- Il gattino fa le fusa ai tuoi piedi: "GRAZIE!" e la scala si richiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 40, 40)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local BARK = Color3.fromRGB(120, 80, 45)
	local LEAF = Color3.fromRGB(70, 170, 70)
	local APPLE = Color3.fromRGB(230, 40, 40)
	local GOLD = Color3.fromRGB(255, 205, 50)
	local KIT = Color3.fromRGB(255, 170, 80)
	local RUNGS = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[1] or RED
				local cS = item.colors[2] or SILVER
				local c = G.fxColor(item.fx, GOLD)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local TR = S.ground(P + side * 2.5 + d * 1.5)
				local B = S.ground(G.pos(u) + d * 2.5)
				local L = 4.3
				local st = { tree = 0, len = 0, shake = 0 }
				local trunk = S.part({ shape = "Cylinder", size = Vector3.new(7, 1.4, 1.4), color = BARK, life = L })
				local leaf1 = S.part({ shape = "Ball", size = Vector3.new(5.5, 5.5, 5.5), color = LEAF, life = L })
				local leaf2 = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = LEAF, life = L })
				local apples = {}
				local aoffs = {}
				for i = 1, 4 do
					apples[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * ((i == 4) and 1.6 or 1), color = (i == 4) and GOLD or APPLE, mat = (i == 4) and "Metal" or nil, life = L })
					local a = i * 1.7
					aoffs[i] = Vector3.new(math.cos(a) * 2.4, 6.5 + (i % 2) * 1.2, math.sin(a) * 2.4)
				end
				local apFree = {}
				-- gattino: corpo, testa, due orecchie
				local kit = {
					S.part({ shape = "Ball", size = Vector3.new(1.2, 0.9, 1.5), color = KIT, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = KIT, life = L }),
					S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.4, 0.3), color = KIT, life = L }),
					S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.4, 0.3), color = KIT, life = L }),
				}
				local koffs = { CFrame.new(0, 0, 0), CFrame.new(0, 0.6, -0.7), CFrame.new(-0.25, 1.1, -0.7), CFrame.new(0.25, 1.1, -0.7) }
				local top = TR + UP * 9.3
				local ks = { pos = top, face = -d, tree = true }
				local base = S.part({ size = Vector3.new(2.6, 1, 2.6), color = cR, life = L })
				local railL = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cS, mat = "Metal", life = L })
				local railR = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cS, mat = "Metal", life = L })
				local rungs = {}
				for i = 1, RUNGS do
					rungs[i] = S.part({ size = Vector3.new(1.3, 0.18, 0.18), color = cS, mat = "Metal", life = L })
				end
				local B2 = B + UP * 1.2
				local K = top - d * 0.8
				local full = (K - B2).Magnitude
				local hide = CFrame.new(0, -500, 0)
				S.loop(function(dt, t)
					if not trunk.Parent then
						return false
					end
					local sy = -9 * (1 - st.tree)
					local sh = math.sin(t * 35) * 0.12 * st.shake
					local TF = CFrame.new(TR + UP * sy) * CFrame.Angles(sh, 0, sh)
					trunk.CFrame = TF * CFrame.new(0, 3.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
					leaf1.CFrame = TF * CFrame.new(0, 7.3, 0)
					leaf2.CFrame = TF * CFrame.new(1.4, 8.8, 0.6)
					for i = 1, 4 do
						if not apFree[i] then
							apples[i].CFrame = TF * CFrame.new(aoffs[i])
						end
					end
					local KF = S.face(ks.pos + UP * (ks.tree and sy or 0), ks.face)
					for i = 1, 4 do
						kit[i].CFrame = KF * koffs[i]
					end
					base.CFrame = S.face(B + UP * 0.5, d)
					local len = math.max(0.1, full * st.len)
					local LF = CFrame.lookAt(B2, K)
					railL.Size = Vector3.new(0.25, 0.25, len)
					railR.Size = Vector3.new(0.25, 0.25, len)
					railL.CFrame = LF * CFrame.new(-0.6, 0, -len / 2)
					railR.CFrame = LF * CFrame.new(0.6, 0, -len / 2)
					for i = 1, RUNGS do
						local f = (i - 0.5) / RUNGS * len
						if st.len > 0.02 then
							rungs[i].CFrame = LF * CFrame.new(0, 0, -f)
						else
							rungs[i].CFrame = hide
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.tree = S.ease.back(a)
				end)
				S.say(top + UP * 2, "MIAO! AIUTO!", KIT, 0.9)
				S.show("glyphs", top + UP * 1, { tx = "?", c = KIT, n = 3, mode = "rise" })
				S.seq({
					{ 0.3, function()
						S.say(base, "SI ALLUNGA... SI ALLUNGA...", cR, 0.9)
						S.anim(0.9, function(a)
							st.len = S.ease.out(a)
						end)
					end },
					{ 1.2, function()
						if not S.alive(rec) then
							return
						end
						S.warn(P, 4, 0.8, c)
						S.say(top + UP * 2, "MIAO!", KIT, 0.5)
						st.shake = 1
						-- il gattino salta sulla scala e scivola giu'
						local k0 = top
						ks.tree = false
						S.anim(0.2, function(a)
							ks.pos = k0:Lerp(K + UP * 0.6, a) + UP * math.sin(a * math.pi) * 1.2
						end, function()
							ks.face = -d
							S.say(kit[2], "WHEEE!", KIT, 0.6)
							S.anim(0.8, function(a)
								ks.pos = (K + UP * 0.6):Lerp(B2 + UP * 0.6, a * a)
							end)
						end)
					end },
				})
				local function drop(i, at, word, dmg, opts)
					G.after(at, function()
						if not S.alive(rec) then
							return
						end
						apFree[i] = true
						local ap = apples[i]
						local from = ap.Position
						local to = P + UP * (0.5 + i * 0.3)
						S.anim(0.25, function(a)
							if ap.Parent then
								ap.CFrame = CFrame.new(from:Lerp(to, a * a))
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (5 + i * 0.6), { tx = word, c = (i == 4) and GOLD or APPLE, size = 1.1 })
							S.hit(u, P, 4, dmg, opts)
							S.fly(ap, to, S.ground(to + side * 3), 0.4, 2, function()
								S.fade(ap, 0.3)
							end)
						end)
					end, "scala_pompieri")
				end
				drop(1, 1.75, "TOC!", 2.5 * k, { knock = 3, fx = item.fx, bag = rec })
				drop(2, 1.9, "TOC!", 2.5 * k, { knock = 3, fx = item.fx, bag = rec })
				drop(3, 2.05, "TOC!", 2.5 * k, { knock = 3, stun = 0.6, fx = item.fx, bag = rec })
				G.after(2.15, function()
					if S.alive(rec) then
						S.warn(P, 3.5, 0.75, c)
						S.say(top + UP * 3, "E LA MELA D'ORO!", GOLD, 0.6)
					end
				end, "scala_pompieri")
				drop(4, 2.65, "TONK!", 6 * k, { knock = 8, up = 18, fx = item.fx, bag = rec })
				S.seq({
					{ 2.9, function()
						st.shake = 0
						if not S.alive(rec) then
							return
						end
						S.say(kit[2], "GRAZIE! PRRR...", KIT, 0.9)
						S.show("glyphs", ks.pos + UP * 1.5, { tx = "♥", c = Color3.fromRGB(255, 120, 160), n = 5, mode = "rise" })
						S.anim(0.6, function(a)
							st.len = 1 - a
						end)
					end },
					{ 3.7, function()
						S.fade(trunk, 0.4)
						S.fade(leaf1, 0.4)
						S.fade(leaf2, 0.4)
						S.fade(base, 0.4)
						S.fade(railL, 0.4)
						S.fade(railR, 0.4)
						for i = 1, RUNGS do
							S.fade(rungs[i], 0.4)
						end
						for i = 1, 4 do
							S.fade(kit[i], 0.4)
						end
					end },
				})
			end, "scala_pompieri")
		end,
	}
end
