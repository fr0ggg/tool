-- PIOVE A CATINELLE (stella M, strike): sopra il nemico si gonfia un nuvolone grigio, "PIOVE..."... ma invece
-- delle gocce cadono SECCHI veri! Tre secchi pieni d'acqua piombano giu' uno dopo l'altro facendo capriole
-- (ognuno col suo cerchio): "CLONK!", e lui si inzuppa e rallenta. Poi la nuvola annuncia "...A CATINELLE!" e
-- molla una CATINELLA gigante che si rovescia su di lui: "SPLAAASH!", un'onda ad anello spazza via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(110, 115, 130)
	local METAL = Color3.fromRGB(170, 175, 185)
	local WATER = Color3.fromRGB(70, 160, 255)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cM = item.colors[2] or METAL
			local cW = G.fxColor(item.fx, item.colors[1] or WATER)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.6
				local C = E + UP * 13
				local puffs = {}
				for i = 1, 4 do
					local off = Vector3.new(math.cos(i * 1.6) * 2.6, (i % 2) * 0.8, math.sin(i * 1.6) * 2.6)
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = GREY, mat = "SmoothPlastic", life = L, cf = CFrame.new(C + off) })
					puffs[i].Name = tostring(i)
				end
				S.anim(0.35, function(a)
					for i = 1, 4 do
						local s = 1 + 4.5 * S.ease.back(a)
						puffs[i].Size = Vector3.new(s, s * 0.8, s)
					end
				end)
				S.say(C + UP * 3, "PIOVE...", Color3.fromRGB(220, 230, 245), 0.8)
				local function target()
					return S.ground(e and e.alive and G.pos(e) or E)
				end
				-- un secchio che cade facendo una capriola
				local function bucket(P, big, dmg)
					local sz = big and Vector3.new(3, 10, 10) or Vector3.new(2.4, 2.2, 2.2)
					local b = S.part({ shape = "Cylinder", size = sz, color = cM, mat = "Metal", life = 1.8 })
					local w = S.part({ shape = "Cylinder", size = Vector3.new(0.2, sz.Y - 0.3, sz.Z - 0.3), color = cW, neon = true, transp = 0.2, life = 1.8 })
					local from = C - UP * 1.5
					local to = P + UP * (sz.X / 2)
					S.anim(0.5, function(a)
						local p = from:Lerp(to, a * a)
						local turn = big and (math.pi * a) or (math.pi * 2 * a)
						local cf = CFrame.new(p) * CFrame.Angles(turn, 0, 0) * VERT
						b.CFrame = cf
						w.CFrame = cf * CFrame.new(sz.X / 2 - 0.2, 0, 0)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fade(w, 0.15)
						S.fade(b, 0.6)
						if big then
							S.show("label", P + UP * 8, { tx = "SPLAAASH!", c = cW, size = 1.4 })
							S.show("ring", P + UP * 0.5, { c = cW, r = 9 })
							S.fx("geyser", { c = cW, pos = P, r = 6 })
							S.shake(P, 0.6)
							S.hit(u, P, 6.5, dmg * k, { knock = 34, up = 8, slow = 1.5, fx = item.fx, bag = rec })
						else
							S.show("label", P + UP * 5, { tx = "CLONK!", c = cM, size = 0.8 })
							S.fx("pop", { c = cW, pos = P + UP, r = 3 })
							S.hit(u, P, 3.5, dmg * k, { knock = 6, slow = 1, stun = 0.2, fx = item.fx, bag = rec })
						end
					end)
				end
				for i = 1, 3 do
					G.after(0.25 + (i - 1) * 0.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local P = target()
						S.warn(P, 3.5, 0.6, cW)
						G.after(0.1, function()
							bucket(P, false, 4)
						end, "catinelle secchio")
					end, "catinelle avviso")
				end
				G.after(1.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local P = target()
					S.say(C + UP * 3, "...A CATINELLE!", cW, 1)
					S.warn(P, 6.5, 0.8, cW)
					G.after(0.3, function()
						bucket(P, true, 8)
					end, "catinelle catinella")
				end, "catinelle finale")
				G.after(3, function()
					for i = 1, 4 do
						S.fade(puffs[i], 0.5)
					end
				end, "catinelle via")
			end, "piove_a_catinelle")
		end,
	}
end
