-- BURRASCA (stella K, forza): la burrasca forza otto che spazza via resta. Al primo colpo e poi ogni terzo
-- "FORZA OTTO!": nel vento VOLA DI TUTTO, una cosa dopo l'altra, sempre col cerchio d'avviso sul nemico.
-- Prima un gabbiano che sbatte le ali ma vola all'indietro, "SQUAAAK!", poi uno stivale di gomma giallo
-- che rotola in aria, "STOMP!", e per finire un pesce enorme che arriva di traverso e lo stende con una
-- pescesberla: "SCIAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GULL = Color3.fromRGB(245, 245, 245)
	local WING = Color3.fromRGB(170, 175, 185)
	local BEAK = Color3.fromRGB(255, 170, 40)
	local BOOT = Color3.fromRGB(255, 215, 40)
	local FISH = Color3.fromRGB(120, 170, 200)

	local function gale(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[2] or Color3.fromRGB(90, 170, 210)
		local c = G.fxColor(item.fx, cW)
		local d = G.flatDir(G.pos(u), G.pos(e))
		local side = Vector3.new(-d.Z, 0, d.X)
		S.say(u.model, "FORZA OTTO!", c, 0.8)
		S.show("smoke", G.pos(u) + d * 6, { c = Color3.fromRGB(150, 160, 175), n = 6, r = 4 })
		-- una cosa che vola nel vento: parti con le loro posizioni rispetto al centro
		local function fling(at, pieces, arc, dmg, opts, tx, pose)
			S.seq({ { at, function()
				if not (u.alive and e.alive) then
					return
				end
				local P = S.ground(G.pos(e))
				S.warn(P, 3.2, 0.6, c)
				local from = G.pos(u) - d * 4 + side * 2 + UP * 5
				local to = P + UP * 2.6
				local seen, prev = {}, from
				S.seq({ { 0.15, function()
					S.anim(0.45, function(a)
						local p = from:Lerp(to + d * 2, a) + UP * (arc * 4 * a * (1 - a))
						local cf = CFrame.lookAt(p, p + d) * pose(a)
						for i = 1, #pieces do
							local pc = pieces[i]
							if pc[1].Parent then
								pc[1].Transparency = 0
								pc[1].CFrame = cf * pc[2]
							end
						end
						if u.alive and a > 0.75 then
							local hit = S.sweep(u, prev, p, 2.6, dmg, opts, seen)
							if #hit > 0 then
								S.show("label", p + UP * 4, { tx = tx, c = c, size = 1.1 })
							end
						end
						prev = p
					end, function()
						for i = 1, #pieces do
							local pc = pieces[i][1]
							if pc.Parent then
								S.fly(pc, pc.Position, S.ground(pc.Position + d * 6 + side * (i - 2)) + UP * 0.4, 0.5, 3, function()
									S.fade(pc, 0.3)
								end, 1)
							end
						end
					end)
				end } })
			end } })
		end
		local function hide(list)
			for i = 1, #list do
				list[i][1].Transparency = 1
				list[i][1].CFrame = CFrame.new(G.pos(u) - d * 4 + UP * 5)
			end
		end
		-- il gabbiano: corpo, testa, becco e due ali che sbattono; vola col sedere in avanti
		local gull = {
			{ S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = GULL, life = 2.4 }), CFrame.new() },
			{ S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = GULL, life = 2.4 }), CFrame.new(0, 0.4, 0.9) },
			{ S.part({ size = Vector3.new(0.3, 0.3, 0.7), color = BEAK, life = 2.4 }), CFrame.new(0, 0.35, 1.55) },
		}
		local wingL = S.part({ size = Vector3.new(2.4, 0.15, 0.9), color = WING, life = 2.4 })
		local wingR = S.part({ size = Vector3.new(2.4, 0.15, 0.9), color = WING, life = 2.4 })
		gull[4] = { wingL, CFrame.new(-1.5, 0.2, 0) }
		gull[5] = { wingR, CFrame.new(1.5, 0.2, 0) }
		hide(gull)
		fling(0.2, gull, 2, 4 * k, { knock = 16, fx = item.fx, bag = w }, "SQUAAAK!", function(a)
			local fl = math.sin(a * 40) * 0.7
			gull[4][2] = CFrame.new(-1.3, 0.2, 0) * CFrame.Angles(0, 0, fl) * CFrame.new(-0.4, 0, 0)
			gull[5][2] = CFrame.new(1.3, 0.2, 0) * CFrame.Angles(0, 0, -fl) * CFrame.new(0.4, 0, 0)
			return CFrame.Angles(0, 0, math.sin(a * 9) * 0.3)
		end)
		G.after(0.35, function()
			if gull[1][1].Parent then
				S.say(gull[1][1], "SQUAAAK!", GULL, 0.7)
			end
		end, "burrasca gabbiano")
		-- lo stivale di gomma che rotola
		local boot = {
			{ S.part({ size = Vector3.new(1.2, 2.2, 1.2), color = BOOT, mat = "Rubber", life = 3.2 }), CFrame.new(0, 0.6, 0) },
			{ S.part({ size = Vector3.new(1.2, 0.9, 2), color = BOOT, mat = "Rubber", life = 3.2 }), CFrame.new(0, -0.6, -0.5) },
		}
		hide(boot)
		fling(0.95, boot, 3, 4 * k, { knock = 18, fx = item.fx, bag = w }, "STOMP!", function(a)
			return CFrame.Angles(a * 12, 0, 0)
		end)
		-- il pesce enorme che arriva di traverso
		local fish = {
			{ S.part({ size = Vector3.new(1, 1.6, 3.6), color = FISH, mat = "Foil", life = 4 }), CFrame.new() },
			{ S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.8, 1.4), color = FISH, mat = "Foil", life = 4 }), CFrame.new(0, 0, 2.4) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(20, 20, 20), life = 4 }), CFrame.new(0.5, 0.3, -1.2) },
		}
		hide(fish)
		fling(1.75, fish, 1.5, 7 * k, { knock = 34, up = 10, stun = 0.6, fx = item.fx, bag = w }, "SCIAF!", function(a)
			return CFrame.Angles(0, math.pi / 2 * a + math.sin(a * 20) * 0.2, 0)
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.galeBusy or 0) then
				return
			end
			w.galeBusy = G.now() + 2.8
			gale(ps, item, w)
		end,
	}
end
