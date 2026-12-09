-- CIOCCOLATA CALDA (stella G, potere): la cioccolata ti rimette in sesto come sempre. In piu' accanto a te
-- galleggia la tazzona fumante con un cucchiaino dentro: "GIRA, GIRA..." il cucchiaino mescola veloce.
-- Poi si piega all'indietro come una catapulta mentre sul nemico si accende il cerchio marrone e...
-- "FLIC!": una cucchiaiata bollente gli arriva in testa ("SCOTTA!"), lo rallenta e lascia una pozza fumante.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COCOA = Color3.fromRGB(110, 60, 30)
	local CREAM = Color3.fromRGB(250, 235, 210)
	local STEEL = Color3.fromRGB(200, 205, 215)

	local function stir(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or COCOA)
		local mug = S.model(item, { height = 2.4 })
		S.remove(mug, 2.8)
		local spoon = S.part({ size = Vector3.new(0.25, 3, 0.25), color = STEEL, mat = "Metal", life = 2.8 })
		local bowl = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.4, 1.1), color = STEEL, mat = "Metal", life = 2.8 })
		local mode, tilt, side = "stir", 0, Vector3.new(1, 0, 0)
		local function cup()
			return G.pos(u) + side * 3 + UP * 2.5
		end
		S.say(mug, "GIRA, GIRA...", CREAM, 0.9)
		S.show("smoke", cup() + UP * 2, { c = CREAM, n = 5, r = 1 })
		S.loop(function(dt, t)
			if not (u.alive and u.root and spoon.Parent) or t > 2.7 then
				S.remove(spoon)
				S.remove(bowl)
				return false
			end
			local d = S.dir(u, ps.aim)
			side = Vector3.new(-d.Z, 0, d.X)
			local top = cup()
			S.place(mug, S.face(top - UP * 1.2, d))
			local cf
			if mode == "stir" then
				cf = CFrame.new(top + Vector3.new(math.cos(t * 14), 0, math.sin(t * 14)) * 0.5) * CFrame.Angles(0.3, t * 14, 0)
			else
				cf = S.face(top, d) * CFrame.Angles(-tilt, 0, 0)
			end
			spoon.CFrame = cf * CFrame.new(0, 1.2, 0)
			bowl.CFrame = cf * CFrame.new(0, 2.8, 0)
			return true
		end, 3)
		G.after(0.8, function()
			if not (u.alive and spoon.Parent) then
				return
			end
			local e = S.enemy(u, 45)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			mode = "aim"
			S.warn(P, 4, 0.8, c)
			S.say(mug, "CARICA...", c, 0.6)
			S.anim(0.6, function(a)
				tilt = -1.1 * S.ease.out(a)
			end)
			G.after(0.8, function()
				if not (u.alive and spoon.Parent) then
					return
				end
				S.anim(0.12, function(a)
					tilt = -1.1 + 2.2 * a
				end)
				S.say(mug, "FLIC!", CREAM, 0.5)
				local blob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = c, mat = "Glass", life = 1 })
				S.fly(blob, cup() + UP * 2, P + UP * 1, 0.4, 6, function()
					S.remove(blob)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "SCOTTA!", c = Color3.fromRGB(255, 120, 60), size = 1.2 })
					S.show("props", P + UP, { mode = "ball", c = c, c2 = CREAM, n = 8, size = 0.5 })
					S.hit(u, P, 4, 9 * k, { knock = 20, slow = 2, fx = item.fx, bag = bag })
					local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 7, 7), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, life = 2.4 })
					S.show("smoke", P, { c = CREAM, n = 6, r = 3 })
					G.after(1.6, function()
						S.fade(pool, 0.6)
					end, "cioccolata pozza")
				end)
			end, "cioccolata flic")
		end, "cioccolata mira")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			stir(ps, item)
		end,
	}
end
