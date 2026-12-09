-- FARMACIA (stella J, buff): una corsa in farmacia e ti rimetti in forma, come sempre. In piu' dal retro
-- dell'erboristeria arriva il MORTAIO DI PIETRA gigante: spunta da terra tutto attorno al nemico e ci
-- piovono dentro foglie e fiori di camomilla, "UN PIZZICO DI ERBE...". Il pestello cala due volte (il
-- cerchio e' l'avviso): "TUM!" "TUM!". Poi si inclina e gira lungo il bordo, "MACINA... MACINA...", e
-- l'ultimo giro fa schizzare via tutto in una nuvola verde: "MACINATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(200, 195, 185)
	local GREEN = Color3.fromRGB(70, 190, 90)
	local DAISY = Color3.fromRGB(250, 240, 200)

	local function mortar(ps, item)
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
		local cS = item.colors[2] or STONE
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local T = 3.2
		local R = 4.6
		-- il bordo del mortaio: otto blocchi di pietra in cerchio, piu' il fondo
		local wall = {}
		for i = 1, 8 do
			wall[i] = S.part({ size = Vector3.new(3.9, 1.8, 0.9), color = cS, mat = "Slate", life = T })
		end
		local floor = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = cS, mat = "Slate", life = T })
		local function setBowl(y)
			for i = 1, 8 do
				local a = i * math.pi / 4
				local at = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * (0.9 + y)
				wall[i].CFrame = CFrame.lookAt(at, P + UP * (0.9 + y))
			end
			floor.CFrame = CFrame.new(P + UP * (0.1 + y)) * CFrame.Angles(0, 0, math.pi / 2)
		end
		setBowl(-2)
		S.anim(0.3, function(a)
			setBowl(-2 + 2 * S.ease.back(a))
		end)
		-- il pestello: manico + testa tonda; st.pos = punta, st.tilt = inclinazione verso il bordo
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(6, 1, 1), color = cS, mat = "Slate", life = T })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9), color = cS, mat = "Slate", life = T })
		local st = { pos = P + UP * 10, ang = 0, tilt = 0 }
		S.loop(function()
			if not stick.Parent then
				return false
			end
			local out = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			local ax = (UP * math.cos(st.tilt) - out * math.sin(st.tilt)).Unit
			knob.CFrame = CFrame.new(st.pos)
			stick.CFrame = CFrame.lookAt(st.pos + ax * 3.4, st.pos + ax * 6) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, T)
		S.say(P + UP * 9, "UN PIZZICO DI ERBE...", cG, 0.8)
		S.show("props", P + UP * 8, { mode = "wedge", c = cG, c2 = DAISY, n = 8, size = 0.5 })
		S.warn(P, 3.6, 1.65, c)
		local function pound(at, n)
			S.seq({
				{ at, function()
					S.anim(0.25, function(a)
						st.pos = (P + UP * 10):Lerp(P + UP * 9, a)
					end)
				end },
				{ at + 0.25, function()
					S.anim(0.12, function(a)
						st.pos = (P + UP * 9):Lerp(P + UP * 1.2, a * a)
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = "TUM!", c = cS, size = 0.9 + n * 0.2 })
						S.fx("thud", { pos = P, r = 3 })
						S.show("props", P + UP * 1.5, { mode = "wedge", c = cG, n = 4, size = 0.4 })
						S.hit(u, P, 3.6, 4 * k, { knock = 4, stun = 0.3, fx = item.fx, bag = bag })
						S.anim(0.2, function(a)
							st.pos = (P + UP * 1.2):Lerp(P + UP * 10, S.ease.out(a))
						end)
					end)
				end },
			})
		end
		pound(0.5, 1)
		pound(1.0, 2)
		S.seq({
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.warn(P, R, 0.85, c)
				S.say(P + UP * 9, "MACINA... MACINA...", cG, 0.7)
				local p0 = st.pos
				-- si inclina e gira lungo il bordo del mortaio
				S.anim(0.85, function(a)
					st.ang = a * math.pi * 4
					st.tilt = 0.5 * math.min(1, a * 4)
					local out = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
					local goal = P + out * (R - 1.6) + UP * 1.2
					st.pos = p0:Lerp(goal, math.min(1, a * 4))
				end)
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "MACINATO!", c = cG, size = 1.4 })
				S.show("smoke", P + UP * 1.5, { c = cG, n = 10, r = R })
				S.show("props", P + UP * 2, { mode = "wedge", c = cG, c2 = DAISY, n = 10, size = 0.5 })
				S.shake(P, 0.6)
				S.hit(u, P, R, 9 * k, { knock = 22, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				S.fade(stick, 0.4)
				S.fade(knob, 0.4)
				S.fade(floor, 0.4)
				for i = 1, 8 do
					S.fade(wall[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			mortar(ps, item)
		end,
	}
end
