-- FUOCO BLU (stella M, shoot): le tre fiammelle blu che inseguono i nemici restano. Al primo colpo e poi ogni
-- quattro sotto il nemico cade una COPPETTA gigante di crema, "PLOF!", che gli incolla i piedi. Sopra arriva un
-- cannello da cucina che ci passa sopra la sua fiamma blu avanti e indietro: "CARAMELLO!", e scotta. Poi un
-- cucchiaione picchietta la crosticina, "TOC... TOC...", e "CRACK!": la crosta si rompe e il nemico salta via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 140, 255)
	local CREAM = Color3.fromRGB(250, 225, 140)
	local BURNT = Color3.fromRGB(170, 95, 30)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local STEEL = Color3.fromRGB(180, 185, 195)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function brulee(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		w.bluBusy = G.now() + 3.2
		local k = S.mul(item)
		local cB = G.fxColor(item.fx, item.colors[1] or BLUE)
		local T = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), T)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local R = 3.6
		S.warn(T, R, 0.6, CREAM)
		S.say(T + UP * 7, "DOLCE IN ARRIVO!", CREAM, 0.7)
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2 * R, 2 * R), color = WHITE, mat = "Ceramic", life = L })
		local cream = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2 * R - 0.6, 2 * R - 0.6), color = CREAM, life = L })
		local top = T + UP * 14
		S.anim(0.5, function(a)
			local p = top:Lerp(T, a * a)
			cup.CFrame = CFrame.new(p + UP * 0.7) * VERT
			cream.CFrame = CFrame.new(p + UP * 1.35) * VERT
		end, function()
			if not u.alive then
				return
			end
			S.show("label", T + UP * 5, { tx = "PLOF!", c = CREAM, size = 1 })
			local n, list = S.hit(u, T, R, 3 * k, { knock = 2, fx = item.fx, bag = w })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "glue", 1.2)
			end
		end)
		-- il cannello passa la fiamma blu sopra la crema
		local body = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.9, 0.9), color = Color3.fromRGB(220, 60, 60), life = 1.6 })
		local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.35, 0.35), color = STEEL, mat = "Metal", life = 1.6 })
		local flame = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 0.5, 0.5), color = cB, neon = true, transp = 0.2, life = 1.6 })
		local st = { x = -1 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local H = T + UP * 4.6 + side * (st.x * (R - 1))
			local down = CFrame.lookAt(H, H - UP + d * 0.3)
			body.CFrame = down * CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			nozzle.CFrame = down * CFrame.new(0, 0, -1.4) * CFrame.Angles(0, math.pi / 2, 0)
			flame.Size = Vector3.new(2 + 0.4 * math.sin(t * 25), 0.5, 0.5)
			flame.CFrame = down * CFrame.new(0, 0, -3) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, 1.6)
		S.warn(T, R, 0.6, cB)
		S.say(body, "CARAMELLO!", cB, 0.8)
		S.anim(1.1, function(a)
			st.x = math.sin(a * math.pi * 3)
			if cream.Parent then
				cream.Color = CREAM:Lerp(BURNT, a)
			end
		end)
		G.after(1.15, function()
			if not u.alive then
				return
			end
			S.show("sparkle", T + UP * 2, { c = cB, n = 8 })
			S.hit(u, T, R, 5 * k, { knock = 3, burn = 1.5, fx = item.fx, bag = w })
		end, "fuoco_blu caramello")
		G.after(1.3, function()
			S.fade(body, 0.2)
			S.fade(nozzle, 0.2)
			S.fade(flame, 0.15)
		end, "fuoco_blu cannello via")
		-- il cucchiaione rompe la crosta
		G.after(1.4, function()
			if not u.alive then
				return
			end
			local handle = S.part({ size = Vector3.new(0.5, 0.25, 6), color = STEEL, mat = "Metal", life = 1.4 })
			local bowl = S.part({ shape = "Ball", size = Vector3.new(2.2, 0.6, 2.8), color = STEEL, mat = "Metal", life = 1.4 })
			local sp = { h = 6 }
			S.loop(function()
				if not handle.Parent then
					return false
				end
				local B = T + UP * (1.6 + sp.h)
				bowl.CFrame = S.face(B, d)
				handle.CFrame = S.face(B - d * 3.4 + UP * 1.2, d) * CFrame.Angles(-0.35, 0, 0)
				return true
			end, 1.4)
			S.warn(T, R, 0.75, BURNT)
			S.say(T + UP * 8, "TOC... TOC...", STEEL, 0.7)
			S.anim(0.75, function(a)
				if a < 0.5 then
					sp.h = 0.4 + 2 * math.abs(math.sin(a * math.pi * 4))
				else
					sp.h = 0.4 + 5 * math.sin((a - 0.5) * math.pi)
				end
			end, function()
				S.anim(0.12, function(a)
					sp.h = 2.4 * (1 - a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", T + UP * 6, { tx = "CRACK!", c = BURNT, size = 1.3 })
					S.show("props", T + UP * 1.5, { mode = "wedge", c = BURNT, c2 = CREAM, n = 10, size = 0.6 })
					S.hit(u, T, R, 8 * k, { knock = 16, up = 18, fx = item.fx, bag = w })
					S.fade(cream, 0.2)
					S.fade(cup, 0.4)
					S.fade(handle, 0.3)
					S.fade(bowl, 0.3)
				end)
			end)
		end, "fuoco_blu cucchiaio")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.bluBusy or 0) then
				return
			end
			brulee(ps, item, w)
		end,
	}
end
