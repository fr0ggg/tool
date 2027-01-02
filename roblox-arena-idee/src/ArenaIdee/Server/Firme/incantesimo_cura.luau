-- INCANTESIMO DI CURA (stella J, aura): il cerchio di luce verde cura come sempre. In piu' accanto a te
-- compare un MORTAIO magico che fluttua: dall'alto ci cadono tre foglioline e il pestello pesta da solo
-- ("CRUNCH CRUNCH!"), e a ogni pestata ti arriva una ventata di cura. Poi il pestello si stufa: vola sopra
-- il nemico (cerchio verde) e gli da' due pestate in testa, "TOC!" e "TOC TOC!". Torna nel mortaio, che
-- si rovescia sopra di te con l'ultima cura: "AAAH, CHE SOLLIEVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 145, 140)
	local MINT = Color3.fromRGB(140, 255, 160)

	local function brew(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local glow = item.colors[1] or MINT
		local c = G.fxColor(item.fx, glow)
		local mortar = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.2, 2.2), color = STONE, mat = "Slate", life = 3.6 })
		local paste = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.8, 1.8), color = glow, neon = true, life = 3.6 })
		local pestle = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.55, 0.55), color = STONE:Lerp(Color3.new(1, 1, 1), 0.3), mat = "Slate", life = 3.6 })
		local st = { tip = 0, pest = "grind", at = nil }
		local function mPos()
			if not u.root then
				return nil
			end
			local side = u.root.CFrame.RightVector
			return u.root.Position + side * 2.6 + UP * 1.8
		end
		S.loop(function(dt, tt)
			if not (mortar.Parent and u.alive and u.root) then
				return false
			end
			local m = mPos()
			local base = CFrame.new(m + UP * math.sin(tt * 3) * 0.2) * CFrame.Angles(0, 0, st.tip)
			mortar.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			paste.CFrame = base * CFrame.new(0, 0.76, 0) * CFrame.Angles(0, 0, math.pi / 2)
			if st.pest == "grind" then
				local a = tt * 9
				pestle.CFrame = base * CFrame.new(math.cos(a) * 0.35, 1.2 + math.abs(math.sin(a)) * 0.3, math.sin(a) * 0.35) * CFrame.Angles(0, 0, math.pi / 2 + 0.25)
			elseif st.at then
				pestle.CFrame = CFrame.new(st.at) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, 3.6)
		S.say(mortar, "CRUNCH CRUNCH!", c, 0.9)
		local m0 = mPos()
		for i = 1, 3 do
			local lf = S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.4, 0.7), color = glow, life = 0.6 })
			S.fly(lf, m0 + UP * 6 + Vector3.new(i - 2, 0, 0), m0 + UP * 1, 0.5, 0, nil, 1)
		end
		local function heal(n)
			if u.alive then
				G.heal(u, n * k, u)
				S.show("sparkle", u.model, { c = c, n = 5 })
			end
		end
		local P
		local function bonk(at, dmg, knock, up, label)
			S.seq({
				{ at, function()
					if not (u.alive and u.root and pestle.Parent) then
						return
					end
					local e = S.enemy(u, 40)
					if not e then
						return
					end
					P = S.ground(G.pos(e))
					S.warn(P, 3, 0.6, c)
					st.pest = "fly"
					local from = pestle.Position
					S.anim(0.35, function(a)
						st.at = from:Lerp(P + UP * 7, S.ease.out(a))
					end)
				end },
				{ at + 0.6, function()
					if not (P and u.alive and pestle.Parent) then
						return
					end
					local top = P + UP * 7
					S.anim(0.1, function(a)
						st.at = top:Lerp(P + UP * 3.5, a)
					end, function()
						S.show("label", P + UP * 6, { tx = label, c = c, size = 1.1 })
						S.hit(u, P, 3, dmg * k, { knock = knock, up = up, stun = 0.4, fx = item.fx, bag = bag })
						S.anim(0.2, function(a)
							st.at = (P + UP * 3.5):Lerp(top, a)
						end)
					end)
				end },
			})
		end
		S.seq({
			{ 0.5, function()
				heal(4)
			end },
			{ 1, function()
				heal(4)
			end },
		})
		bonk(0.9, 5, 8, 0, "TOC!")
		bonk(1.8, 5, 24, 10, "TOC TOC!")
		-- torna nel mortaio, che si rovescia su di te
		S.seq({ { 2.75, function()
			if not (u.alive and pestle.Parent) then
				return
			end
			st.pest = "grind"
			S.anim(0.3, function(a)
				st.tip = -2.2 * S.ease.out(a)
			end)
			S.show("glyphs", u.model, { tx = "+", c = c, n = 6, mode = "rain" })
			S.say(u.model, "AAAH, CHE SOLLIEVO!", c, 0.9)
			heal(6)
			S.seq({ { 0.5, function()
				S.fade(mortar, 0.3)
				S.fade(paste, 0.3)
				S.fade(pestle, 0.3)
			end } })
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			brew(ps, item)
		end,
	}
end
