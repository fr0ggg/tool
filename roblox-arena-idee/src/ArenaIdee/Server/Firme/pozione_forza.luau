-- POZIONE DI FORZA (stella H, potere): bevi e colpisci molto piu' forte, come sempre. In piu' lanci un
-- grosso cappio di corda sul nemico (cerchio d'avviso): "PRESO!". Poi tiri alla fune da solo contro di
-- lui: "OH... ISSA!" e "ISSA!!", e a ogni strattone lo trascini verso di te. All'ultimo tiro lo sollevi
-- con la corda e lo sbatti a terra: "SBADABAM!", e la corda si spezza in un nuvolone di polvere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(190, 150, 90)

	local function tug(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 140, 40))
		local rope = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.35, 0.35), color = ROPE, mat = "Fabric", transp = 1, life = 3 })
		local loop = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3, 3), color = ROPE, mat = "Fabric", cf = CFrame.new(G.pos(u) + UP * 2), life = 3 })
		local st = {}
		S.say(u.model, "GLU! ...MUSCOLI!", c, 0.7)
		-- la corda va sempre dalla tua mano al cappio
		S.loop(function()
			if not (u.alive and u.root and rope.Parent and loop.Parent) then
				return false
			end
			if st.E and st.E.alive then
				loop.CFrame = CFrame.new(G.pos(st.E) + UP * 0.5) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local a = u.root.Position + UP * 0.8
			local b = loop.Position
			local len = (b - a).Magnitude
			if st.tied and len > 0.5 then
				rope.Transparency = 0
				rope.Size = Vector3.new(len, 0.35, 0.35)
				rope.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, 2.9)
		local function yank(word, dmg)
			local E = st.E
			if not (u.alive and E and E.alive and st.tied) then
				return
			end
			S.say(u.model, word, c, 0.5)
			S.show("label", G.pos(E) + UP * 5, { tx = word, c = c, size = 0.8 })
			local d = G.flatDir(G.pos(E), G.pos(u))
			S.anim(0.2, function(a, dt)
				if E.alive then
					G.pull(E, d * 25 * dt)
				end
			end)
			S.hitOne(u, E, dmg * k, { knock = 0, fx = item.fx, bag = bag })
		end
		S.seq({
			-- il cappio vola sul nemico
			{ 0.15, function()
				if not (u.alive and loop.Parent) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				st.P = P
				S.warn(P, 3, 0.6, c)
				S.fly(loop, loop.Position, P + UP * 0.5, 0.55, 5)
			end },
			{ 0.75, function()
				if not (u.alive and st.P) then
					return
				end
				local n, list = S.hit(u, st.P, 3, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				if list and list[1] then
					st.E, st.tied = list[1].u, true
					S.status(st.E, "glue", 1.6)
					S.say(loop, "PRESO!", c, 0.6)
				else
					S.say(loop, "MANCATO!", ROPE, 0.6)
					S.fade(loop, 0.5)
				end
			end },
			{ 1.05, function() if st.tied then S.say(u.model, "OH...", c, 0.3) end end },
			{ 1.35, function() yank("ISSA!", 3) end },
			{ 1.6, function()
				if st.tied and st.E and st.E.alive then
					S.warn(S.ground(G.pos(st.E)), 3.5, 0.55, c)
				end
			end },
			{ 1.75, function() yank("ISSA!!", 3) end },
			-- lo sollevi e lo sbatti a terra
			{ 2.15, function()
				local E = st.E
				if not (u.alive and st.tied and E and E.alive) then
					return
				end
				local P = S.ground(G.pos(E))
				S.show("label", P + UP * 6, { tx = "SBADABAM!", c = c, size = 1.3 })
				S.fx("thud", { pos = P, r = 4 })
				S.show("smoke", P, { c = ROPE, n = 10, r = 3 })
				S.shake(P, 0.7)
				S.hit(u, P, 3.5, 8 * k, { knock = 15, up = 28, stun = 0.8, fx = item.fx, bag = bag })
				st.tied = false
				S.fade(rope, 0.3)
				S.fade(loop, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			tug(ps, item)
		end,
	}
end
