-- CHIAVI DELLA MACCHINA (stella Q, summon): bip bip, la tua auto arriva da sola come sempre. In piu' sopra il
-- nemico scende il PORTACHIAVI gigante: l'anello gli cala attorno (e' l'avviso) e le chiavi ci girano dentro
-- come una giostra, "CLING! CLING!". Poi il telecomando si illumina, "BIP BIP!", e l'anello scatta in alto
-- tirandolo su con se': "TROVATE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local GOLD = Color3.fromRGB(230, 190, 80)
	local BLACK = Color3.fromRGB(30, 30, 35)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local item = rec.item
				local k = S.mul(item)
				local cB = item.colors[1] or Color3.fromRGB(50, 90, 220)
				local cS = item.colors[2] or STEEL
				local c = G.fxColor(item.fx, cB)
				local e = S.enemy(u, 60)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local L = 3.2
				local R = 5
				local N = 10
				local ring = {}
				for i = 1, N do
					ring[i] = S.part({ size = Vector3.new(0.6, 0.6, R * 2 * math.pi / N + 0.3), color = cS, mat = "Metal", life = L })
				end
				-- due chiavi (testa tonda + lama) e il telecomando col bottone
				local keys = {}
				for j = 1, 2 do
					local col = (j == 1) and GOLD or cS
					keys[j] = {
						head = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.8, 1.8), color = col, mat = "Metal", life = L }),
						blade = S.part({ size = Vector3.new(0.3, 3, 0.7), color = col, mat = "Metal", life = L }),
					}
				end
				local fob = S.part({ size = Vector3.new(1.4, 2.4, 0.7), color = BLACK, life = L })
				local btn = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cB, life = L })
				local st = { y = 14, psi = 0 }
				local function at(a, y, inward)
					return P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R - inward) + UP * y
				end
				S.loop(function()
					if not fob.Parent then
						return false
					end
					local Y = 1.5 + st.y
					for i = 1, N do
						local a0 = (i - 1) / N * 2 * math.pi
						local a1 = i / N * 2 * math.pi
						local p0, p1 = at(a0, Y, 0), at(a1, Y, 0)
						ring[i].CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
					end
					for j = 1, 2 do
						local a = st.psi + j * 2.1
						local top = at(a, Y, 0.3)
						local look = P + UP * Y
						keys[j].head.CFrame = CFrame.lookAt(top - UP * 1, look) * CFrame.Angles(0, math.pi / 2, 0)
						keys[j].blade.CFrame = CFrame.lookAt(top - UP * 3, look)
					end
					local fa = st.psi
					local fp = at(fa, Y, 0.3) - UP * 1.6
					fob.CFrame = CFrame.lookAt(fp, P + UP * Y)
					btn.CFrame = fob.CFrame * CFrame.new(0, 0.4, -0.4)
					return S.alive(rec)
				end, L)
				S.warn(P, R, 1.3, c)
				S.anim(0.5, function(a)
					st.y = 14 * (1 - S.ease.out(a))
				end)
				-- la giostra delle chiavi
				S.anim(1.4, function(a, dt)
					st.psi = st.psi + (2 + 8 * a) * (dt or 0.03)
				end)
				local function cling(t0, word)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = word, c = cS, size = 0.9 })
						S.show("sparkle", P + UP * 2, { c = GOLD, n = 6 })
						S.hit(u, P, R, 3 * k, { knock = 4, slow = 1, fx = item.fx, bag = rec })
					end, "chiavi cling")
				end
				cling(0.9, "CLING!")
				cling(1.3, "CLING!")
				S.seq({
					{ 1.45, function()
						btn.Material = Enum.Material.Neon
						S.say(fob, "BIP BIP!", cB, 0.6)
						S.warn(P, R, 0.65, c)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.35, function(a)
							st.y = 12 * S.ease.out(a)
						end)
						S.show("label", P + UP * 7, { tx = "TROVATE!", c = c, size = 1.3 })
						S.show("ring", P + UP, { c = cB, r = R })
						S.hit(u, P, R, 8 * k, { knock = 6, up = 14, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						for i = 1, N do
							S.fade(ring[i], 0.4)
						end
						for j = 1, 2 do
							S.fade(keys[j].head, 0.4)
							S.fade(keys[j].blade, 0.4)
						end
						S.fade(fob, 0.4)
						S.fade(btn, 0.4)
					end },
				})
			end, "chiavi_macchina")
		end,
	}
end
