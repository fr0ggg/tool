-- BAOBAB (stella H, costruzione): davanti a te spunta un baobab panciuto, l'albero bottiglia, con un tappo
-- di sughero in cima. Comincia a gorgogliare e a tremare tutto ("GLU GLU... SHAKE SHAKE!") mentre sotto il
-- nemico si accende un cerchio. "POP!": il tappo salta come quello di una bottiglia agitata, piomba in
-- testa al nemico e dietro arriva uno spruzzo di schiuma che lascia chi e' preso tutto lento e appiccicoso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(80, 140, 60)
	local TRUNK = Color3.fromRGB(200, 180, 140)
	local CORK = Color3.fromRGB(190, 140, 90)
	local FOAM = Color3.fromRGB(250, 250, 240)
	local H = 12

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local foam = G.fxColor(item.fx, FOAM)
		local base = S.ground(spot)
		local tree = S.prop("tree", "baobab", { item.colors[1] or LEAF, item.colors[2] or TRUNK }, H)
		local cf0 = S.face(base, dir)
		S.place(tree, cf0)
		S.remove(tree, 6.5)
		S.fx("build", { pos = base, r = 4, c = item.colors[2] or TRUNK })
		S.grow(tree, 0.2, 1, 0.5)
		local top = base + UP * (H + 0.6)
		local cork = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.2, 2.2), cf = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2), color = CORK, mat = "Wood", transp = 1, life = 4 })
		G.after(0.4, function()
			if cork.Parent then
				cork.Transparency = 0
			end
		end, "tappo")
		local P = S.ground(base + dir * 14)
		S.seq({
			{ 0.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				if e then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 4.5, 1.1, foam)
				S.say(top + UP * 2, "GLU GLU...", foam, 0.6)
				-- trema tutto, sempre piu' forte
				S.anim(1.1, function(a)
					if tree.Parent then
						local w = math.sin(a * 40) * 0.06 * a
						S.place(tree, cf0 * CFrame.Angles(w, 0, w * 0.7))
					end
				end, function()
					if tree.Parent then
						S.place(tree, cf0)
					end
				end)
			end },
			{ 1.1, function()
				S.say(top + UP * 3, "SHAKE SHAKE!", foam, 0.5)
				S.show("sparkle", top, { c = foam, n = 6 })
			end },
			{ 1.6, function()
				if not (S.alive(rec) and u.alive and cork.Parent) then
					return
				end
				S.show("label", top + UP * 3, { tx = "POP!", c = CORK, size = 1.3 })
				S.fx("geyser", { pos = top, r = 2, c = foam })
				S.warn(P, 5, 0.6, foam)
				S.fly(cork, top, P + UP * 1, 0.5, 10, function()
					if not S.alive(rec) then
						return
					end
					S.show("label", P + UP * 5, { tx = "TOC!", c = CORK, size = 1 })
					S.hit(u, P, 4.5, 11 * k, { knock = 18, up = 20, stun = 0.6, fx = item.fx, bag = rec })
					S.fly(cork, P + UP, S.ground(P + dir * 4) + UP * 0.6, 0.4, 3, function()
						S.fade(cork, 0.6)
					end, 1)
				end, 2)
			end },
			{ 2.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				-- lo spruzzo di schiuma arriva dietro al tappo
				S.fx("line", { from = top, to = P + UP, c = foam, w = 1.2, big = true })
				S.fx("cloud", { pos = P, r = 5, c = foam, time = 2 })
				S.show("label", P + UP * 7, { tx = "FSSSHH!", c = foam, size = 0.9 })
				S.hit(u, P, 5, 3 * k, { knock = 4, slow = 2.5, fx = item.fx, bag = rec })
				local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 9, 9), cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = foam, transp = 0.3, life = 3 })
				S.fade(puddle, 2.8)
			end },
			{ 5.2, function()
				if tree.Parent then
					S.say(top, "AAAH, CHE SOLLIEVO", LEAF, 0.6)
					S.grow(tree, 1, 0.05, 0.6, function()
						S.remove(tree)
					end)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7
			rec.expires = G.now() + 7
			local u = S.owner(rec)
			local d = dir or S.dir(u)
			local at = spot or S.front(u, 6)
			S.seq({ { 0.2, function()
				if S.alive(rec) then
					run(rec, at, d)
				end
			end } })
		end,
	}
end
