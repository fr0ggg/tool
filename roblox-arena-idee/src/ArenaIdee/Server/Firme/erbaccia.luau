-- ERBACCIA (stella Q, trap): le erbacce che invadono tutto e ti bloccano restano. In piu' ai piedi del
-- nemico spunta un ciuffetto d'erbaccia, "EHI!". Arriva il GUANTO DA GIARDINO e lo strappa: "VIA!"... ma
-- lei torna su subito, proprio sotto il nemico e piu' grossa (il cerchio e' l'avviso): "SONO TORNATA!".
-- Il guanto la strappa ancora, "E VIA!", e lei rispunta GIGANTE con le foglie che frustano tutt'attorno:
-- "NON MI ARRENDO MAI!". Il guanto si arrende e se ne va.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WEED = Color3.fromRGB(110, 130, 40)
	local GLOVE = Color3.fromRGB(235, 140, 40)
	local NB = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WEED
			local cD = item.colors[2] or Color3.fromRGB(50, 90, 35)
			local c = G.fxColor(item.fx, cW)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local function aim()
					return S.ground((e and e.alive) and G.pos(e) or spot)
				end
				local L = 3.9
				local blades = {}
				for i = 1, NB do
					blades[i] = S.part({ size = Vector3.new(0.45, 3, 0.15), color = (i % 2 == 0) and cD or cW, mat = "Grass", life = L })
				end
				local palm = S.part({ size = Vector3.new(1.8, 0.9, 2.2), color = GLOVE, mat = "Fabric", transp = 1, life = L })
				local cuff = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2, 2), color = Color3.fromRGB(80, 140, 60), mat = "Fabric", transp = 1, life = L })
				local st = { W = aim(), s = 0.6, y = -3, lift = 0, whip = 0, g = 8, glove = false }
				S.loop(function(dt, t)
					if not palm.Parent then
						return false
					end
					local base = st.W + UP * (st.y + st.lift)
					for i = 1, NB do
						local s = st.s
						blades[i].Size = Vector3.new(0.45 * s, 3 * s, 0.15 * s)
						local sway = math.sin(t * 5 + i) * 0.15 + st.whip * math.sin(t * 30 + i)
						blades[i].CFrame = CFrame.new(base) * CFrame.Angles(0, i * 2 * math.pi / NB, 0) * CFrame.Angles(0.35 + sway, 0, 0) * CFrame.new(0, 1.5 * s, 0)
					end
					if st.glove then
						local top = base + UP * (3 * st.s + st.g)
						palm.CFrame = CFrame.new(top) * CFrame.Angles(0, t * 0.5, 0)
						cuff.CFrame = CFrame.new(top + UP * 1.4) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return S.alive(rec)
				end, L)
				local function pop(size, time)
					st.lift = 0
					st.s = size
					S.anim(time, function(a)
						st.y = -3 * size * (1 - S.ease.back(a))
					end)
					S.fx("uproot", { pos = st.W, r = 1.5 * size })
				end
				local function pull(txt)
					st.glove = true
					palm.Transparency = 0
					cuff.Transparency = 0
					S.anim(0.3, function(a)
						st.g = 8 * (1 - a) + 0.2
					end, function()
						S.say(palm, txt, GLOVE, 0.5)
						S.show("label", st.W + UP * 4, { tx = "POP!", c = cW, size = 0.8 })
						S.anim(0.3, function(a)
							st.lift = 9 * S.ease.out(a)
						end, function()
							st.y = -8
						end)
					end)
				end
				pop(0.6, 0.25)
				S.say(st.W + UP * 3, "EHI!", cW, 0.5)
				-- strappo 1, poi torna sotto il nemico piu' grossa
				G.after(0.3, function()
					pull("VIA!")
				end, "erbaccia strappo")
				local P2
				G.after(0.85, function()
					P2 = aim()
					S.warn(P2, 3, 0.65, c)
				end, "erbaccia avviso")
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.glove = false
					palm.Transparency = 1
					cuff.Transparency = 1
					st.W = P2
					pop(1.3, 0.2)
					S.say(P2 + UP * 6, "SONO TORNATA!", cW, 0.6)
					S.hit(u, P2, 3, 5 * k, { up = 10, stun = 0.4, fx = item.fx, bag = rec })
				end, "erbaccia torna")
				-- strappo 2, poi rispunta gigante
				G.after(1.9, function()
					pull("E VIA!")
				end, "erbaccia strappo 2")
				local P3
				G.after(2.4, function()
					P3 = aim()
					S.warn(P3, 5, 0.75, c)
					S.say(P3 + UP * 5, "...", cW, 0.4)
				end, "erbaccia avviso 2")
				G.after(3.15, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.glove = false
					S.fade(palm, 0.3)
					S.fade(cuff, 0.3)
					st.W = P3
					pop(2.6, 0.25)
					st.whip = 0.35
					S.say(P3 + UP * 10, "NON MI ARRENDO MAI!", cW, 0.8)
					S.show("label", P3 + UP * 7, { tx = "FRUSH!", c = cD, size = 1.2 })
					S.hit(u, P3, 5, 9 * k, { knock = 18, up = 10, fx = item.fx, bag = rec })
				end, "erbaccia gigante")
				G.after(3.7, function()
					for i = 1, NB do
						S.fade(blades[i], 0.3)
					end
				end, "erbaccia via")
			end, "erbaccia")
		end,
	}
end
