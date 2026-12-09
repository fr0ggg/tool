-- VESTITO DA PRINCIPESSA (stella R, aura): la giravolta col vestito da ballo che cura tutti attorno resta.
-- In piu' fai una RIVERENZA da gran ballo, "PRIMA RIVERENZA...": l'orlo della gonna si allarga per terra e
-- parte un'ONDA DI SETA che corre sul pavimento verso il nemico (la striscia accesa e' l'avviso) e lo fa
-- inciampare. "...E SECONDA RIVERENZA!": l'inchino piu' profondo manda una seconda onda, piu' alta e col
-- bordo dorato, che lo solleva e lo rovescia in uno scintillio. "INCANTATA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(200, 160, 235)
	local GOLD = Color3.fromRGB(240, 200, 90)
	local W = 9

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or LILAC
		local c2 = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, c1)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local len = math.min(40, (P - O).Magnitude + 5)
		local L = 3.2
		local hem = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = c1, mat = "Fabric", cf = CFrame.new(O + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local mid = O + d * (len / 2) + UP * 0.12
		local lane = S.part({ size = Vector3.new(W, 0.12, len), color = c1, neon = true, transp = 0.65, cf = CFrame.lookAt(mid, mid + d), life = L })
		S.anim(0.35, function(a)
			local r = 2 + 8 * S.ease.back(a)
			hem.Size = Vector3.new(0.3, r, r)
		end)
		S.say(u.root, "PRIMA RIVERENZA...", c1, 0.7)
		-- un'onda: cresta (rotolo di seta) + velo dietro, che corre da O fino a oltre il nemico
		local function wave(h, dmg, up, txt, gold)
			local crest = S.part({ shape = "Cylinder", size = Vector3.new(W, h, h), color = gold and c2 or c1, mat = "Fabric", life = 1.2 })
			local veil = S.part({ size = Vector3.new(W, 0.25, 1), color = c1, mat = "Fabric", transp = 0.3, life = 1.2 })
			local seen = {}
			local last = O
			S.anim(0.7, function(a)
				local C = O + d * (len * S.ease.inOut(a))
				local bump = h * 0.5 + math.sin(a * math.pi * 6) * 0.25
				crest.CFrame = CFrame.lookAt(C + UP * bump, C + UP * bump + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 12, 0, 0)
				local back = C - d * 3
				veil.Size = Vector3.new(W, 0.25, math.max(1, (C - O).Magnitude * 0.5))
				veil.CFrame = CFrame.lookAt((back + C) / 2 + UP * 0.3, C + UP * 0.3)
				if u.alive then
					local hits = S.sweep(u, last + UP * 1, C + UP * 1, W / 2, dmg, { knock = 8, up = up, fx = item.fx, bag = bag }, seen)
					for i = 1, #hits do
						S.show("label", G.pos(hits[i]) + UP * 5, { tx = txt, c = gold and c2 or c1, size = 1.1 })
						S.status(hits[i], "slow", 1)
					end
				end
				last = C
			end, function()
				S.fade(crest, 0.3)
				S.fade(veil, 0.3)
				S.show("sparkle", O + d * len, { c = c2, n = 12, r = 4 })
			end)
		end
		S.seq({
			{ 0.6, function()
				wave(2.2, 4 * k, 0, "INCIAMPO!", false)
			end },
			{ 1.35, function()
				S.say(u.root, "...E SECONDA RIVERENZA!", c2, 0.8)
				lane.Color = c2
				S.anim(0.25, function(a)
					local r = 10 + 4 * a
					hem.Size = Vector3.new(0.3, r, r)
				end)
			end },
			{ 1.9, function()
				wave(4, 8 * k, 30, "WHOOSH!", true)
			end },
			{ 2.7, function()
				S.say(P + UP * 8, "INCANTATA!", c1, 0.6)
				S.fade(lane, 0.4)
				S.fade(hem, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "abito_da_ballo")
		end,
	}
end
