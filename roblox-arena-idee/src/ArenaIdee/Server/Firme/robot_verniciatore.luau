-- ROBOT VERNICIATORE (stella S, shoot): la spruzzata che acceca e incolla resta. Al primo colpo e poi ogni
-- tre accanto a te si alza il braccio verniciatore con l'ugello e fa un lavoro A REGOLA D'ARTE sul nemico:
-- "PRIMA MANO!" (gialla), "SECONDA MANO!" (fucsia), "TERZA MANO!": a ogni passata il nemico si ritrova
-- dentro un guscio di vernice sempre piu' spesso, sempre piu' lento e alla fine incollato (ogni passata ha
-- il suo cerchio). Poi il robot ci soffia sopra per farla asciugare, "FFFUUU!": la crosta salta in scaglie.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 215, 40)
	local FUX = Color3.fromRGB(240, 60, 170)
	local STEEL = Color3.fromRGB(190, 195, 205)

	local function coats(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.anT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or YEL
		local cB = item.colors[2] or FUX
		local cC = G.fxColor(item.fx, cA:Lerp(cB, 0.5))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local B = S.ground(G.pos(u) + sd * 3)
		local f = S.face(B, d)
		local base = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2, 2), color = STEEL, mat = "Metal", cf = f * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local arm1 = S.part({ size = Vector3.new(0.5, 3, 0.5), color = cA, mat = "Metal", cf = f * CFrame.new(0, 2, 0), life = L })
		local nozzle = S.part({ size = Vector3.new(0.7, 0.7, 1.4), color = STEEL, mat = "Metal", life = L })
		local jet = S.part({ size = Vector3.new(0.6, 0.6, 1), color = cA, neon = true, transp = 1, life = L })
		local shell = S.part({ shape = "Cylinder", size = Vector3.new(6, 3.6, 3.6), color = cA, mat = "Glass", transp = 1, cf = CFrame.new(P + UP * 3) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local tip = (f * CFrame.new(0, 3.6, -0.6)).Position
		nozzle.CFrame = CFrame.lookAt(tip, P + UP * 3)
		S.say(nozzle, "LAVORO A REGOLA D'ARTE!", cB, 0.7)
		local function pass(t0, tx, col, transp, dmg, slow, glue)
			S.seq({
				{ t0 - 0.6, function()
					if u.alive and w.item == item then
						S.warn(P, 3, 0.6, col)
					end
				end },
				{ t0 - 0.2, function()
					if not (u.alive and w.item == item) then
						return
					end
					jet.Color = col
					jet.Transparency = 0.3
					local len = (P + UP * 3 - tip).Magnitude
					S.anim(0.3, function(a)
						local sw = sd * math.sin(a * math.pi * 2) * 1.5
						local to = P + UP * 3 + sw
						jet.Size = Vector3.new(0.6, 0.6, len * a)
						jet.CFrame = CFrame.lookAt(tip:Lerp(to, a / 2), to)
					end, function()
						jet.Transparency = 1
					end)
				end },
				{ t0, function()
					if not (u.alive and w.item == item) then
						return
					end
					shell.Color = col
					shell.Transparency = transp
					S.show("label", P + UP * 6.5, { tx = tx, c = col, size = 0.9 })
					local _, list = S.hit(u, P, 3, dmg * k, { knock = 0, slow = slow, fx = item.fx, bag = bag })
					if glue and list then
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.2)
						end
					end
				end },
			})
		end
		pass(0.75, "PRIMA MANO!", cA, 0.6, 2, 1)
		pass(1.35, "SECONDA MANO!", cB, 0.4, 2, 1.5)
		pass(1.95, "TERZA MANO!", cC, 0.2, 3, 2, true)
		S.seq({
			{ 2.15, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.say(nozzle, "ORA SI ASCIUGA... FFFUUU!", cC, 0.7)
				S.warn(P, 4, 0.7, Color3.new(1, 1, 1))
				S.show("smoke", tip, { c = Color3.new(1, 1, 1), n = 5 })
			end },
			{ 2.85, function()
				if not (u.alive and w.item == item) then
					return
				end
				shell.Transparency = 1
				S.show("props", P + UP * 3, { c = cA, c2 = cB, n = 14, mode = "wedge" })
				S.show("label", P + UP * 7, { tx = "CRAC! ASCIUTTO!", c = cC, size = 1.2 })
				S.hit(u, P, 4, 6 * k, { knock = 28, up = 8, fx = item.fx, bag = bag })
				for _, p in ipairs({ base, arm1, nozzle, jet }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.anT or 0) then
				return
			end
			coats(ps, item, w)
		end,
	}
end
