-- PANINO (stella D, potere): la cura normale resta (il morso che rimette in pista). In piu' accanto al nemico
-- piomba un panino gigante TROPPO IMBOTTITO, tenuto chiuso a fatica da uno stuzzicadenti con la bandierina.
-- Trema tutto: "TROPPO PIENO!", una fetta di pomodoro schizza fuori e scivola sotto i piedi del nemico
-- ("PLOP!"). Poi "PING!": la bandierina salta via e il ripieno esplode di lato, insalata, pomodori e
-- formaggio addosso al nemico (il cerchio e' l'avviso). Resta solo il pane vuoto: "...ERA LA MIA MERENDA".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(225, 175, 105)
	local SALAD = Color3.fromRGB(110, 210, 80)
	local TOMATO = Color3.fromRGB(230, 60, 50)
	local CHEESE = Color3.fromRGB(255, 210, 60)
	local FLAG = Color3.fromRGB(240, 60, 60)

	local function stuffed(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cb = item.colors[1] or BREAD
		local cs = item.colors[2] or SALAD
		local t = S.enemy(u, 35)
		local P = S.ground(t and G.pos(t) or S.front(u, 12, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local C = P - d * 3
		local face = S.face(C, d)
		local L = 3
		local low = S.part({ size = Vector3.new(6, 1, 6), color = cb, mat = "Sand", life = L })
		local top = S.part({ size = Vector3.new(6, 1.3, 6), color = cb, mat = "Sand", life = L })
		local fill = {
			S.part({ size = Vector3.new(6.8, 0.35, 6.8), color = cs, life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3, 3), color = TOMATO, life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3, 3), color = TOMATO, life = L }),
			S.part({ size = Vector3.new(5.6, 0.35, 5.6), color = CHEESE, life = L }),
		}
		local pick = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.25, 0.25), color = Color3.fromRGB(230, 200, 150), mat = "Wood", life = L })
		local flag = S.part({ size = Vector3.new(0.1, 1, 1.6), color = FLAG, life = L })
		-- y = quota del panino (cade dal cielo), puff = quanto si gonfia, shake = tremolio, loose = parti sciolte
		local st = { y = 16, puff = 0, shake = 0, loose = false, pin = true }
		S.loop(function(dt, tt)
			if not low.Parent then
				return false
			end
			local j = Vector3.new(math.sin(tt * 40), 0, math.cos(tt * 33)) * 0.15 * st.shake
			local B = face + UP * st.y + j
			low.CFrame = B + UP * 0.5
			if not st.loose then
				local gap = 1 + st.puff
				fill[1].CFrame = B + UP * (1 + 0.3 * gap)
				fill[2].CFrame = (B + UP * (1 + 0.7 * gap)) * CFrame.new(-1.3, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
				fill[3].CFrame = (B + UP * (1 + 0.7 * gap)) * CFrame.new(1.3, 0, 0.6) * CFrame.Angles(0, 0, math.pi / 2)
				fill[4].CFrame = (B + UP * (1 + 1.1 * gap)) * CFrame.Angles(0, 0.78, 0)
				top.CFrame = B + UP * (1.8 + 1.4 * gap)
			end
			if st.pin then
				pick.CFrame = (B + UP * (2.5 + st.puff)) * CFrame.Angles(0, 0, math.pi / 2)
				flag.CFrame = B + UP * (6.2 + st.puff * 1.5) + B.LookVector * 0.8
			end
			return u.alive
		end, L)
		S.say(u.model, "MERENDA!", cb, 0.7)
		S.anim(0.25, function(a)
			st.y = 16 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = C, r = 3 })
		end)
		S.seq({
			{ 0.3, function()
				S.say(C + UP * 9, "TROPPO PIENO!", cb, 0.7)
				S.warn(P, 3, 0.6, TOMATO)
				S.anim(1.4, function(a)
					st.puff = 0.9 * a
					st.shake = a
				end)
			end },
			{ 0.9, function()
				local sl = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6), color = TOMATO, life = 1 })
				local from = C + UP * 2.5
				S.anim(0.25, function(a)
					if sl.Parent then
						sl.CFrame = CFrame.new(from:Lerp(P + UP * 0.25, a)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
				S.fade(sl, 0.9)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "PLOP!", c = TOMATO, size = 0.9 })
				S.hit(u, P, 3, 3 * k, { knock = 2, slow = 1.2, fx = item.fx, bag = bag })
			end },
			{ 1.0, function()
				S.warn(C, 6, 0.8, CHEESE)
				S.say(C + UP * 8, "NON REGGE...", cb, 0.6)
			end },
			{ 1.8, function()
				st.pin = false
				st.loose = true
				S.show("label", C + UP * 9, { tx = "PING!", c = FLAG, size = 1 })
				S.fly(flag, flag.Position, flag.Position + UP * 4 - d * 4, 0.5, 4, nil, 2)
				S.fly(pick, pick.Position, pick.Position + UP * 3 - d * 5, 0.5, 4, nil, 2)
				S.fade(flag, 0.6)
				S.fade(pick, 0.6)
				local side = Vector3.new(-d.Z, 0, d.X)
				local outs = { side, d, -side, d + side }
				for i = 1, 4 do
					local p = fill[i]
					S.fly(p, p.Position, S.ground(C + outs[i].Unit * 7) + UP * 0.4, 0.35, 3, nil, 1)
					S.fade(p, 0.8)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "RIPIENO OVUNQUE!", c = cs, size = 1.2 })
				S.show("props", C + UP * 2, { c = cs, c2 = TOMATO, n = 10, mode = "cube", size = 0.4 })
				S.hit(u, C, 6, 8 * k, { knock = 24, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				S.anim(0.15, function()
					top.CFrame = face + UP * 1.6
				end)
				S.say(C + UP * 4, "...ERA LA MIA MERENDA", cb, 0.6)
			end },
			{ 2.6, function()
				S.fade(low, 0.35)
				S.fade(top, 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- breve attesa: il tempo di trovare il nemico davanti
			G.after(0.2, function()
				stuffed(ps, item)
			end, "panino")
		end,
	}
end
