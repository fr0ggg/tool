-- CAVALLETTA (stella F, potere): salti come una cavalletta, come sempre. In piu' sulla tua spalla si
-- siede un grillo verde che sfrega la zampa come un archetto di violino: "CRI CRI CRI!". La musichetta
-- e' contagiosa: sotto il nemico vicino si accende un cerchio verde e lui comincia a saltellare da solo,
-- tre salti sempre piu' alti; all'ultimo ricade di pancia ("SPLAT!") e resta stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 210, 70)
	local BOW = Color3.fromRGB(90, 60, 30)

	local function concert(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, GREEN)
		local bug = S.prop("bug", "grasshopper", { item.colors[1] or GREEN, item.colors[2] or GREEN }, 1.2)
		local bow = S.part({ size = Vector3.new(0.12, 0.12, 1.3), color = BOW, life = 3.8 })
		S.remove(bug, 3.8)
		-- il grillo sta sulla spalla e suona
		S.loop(function(dt, t)
			if t > 3.6 or not (bug.Parent and u.alive and u.root) then
				S.remove(bug)
				S.remove(bow)
				return false
			end
			local cf = u.root.CFrame * CFrame.new(1.1, 1.9, 0)
			S.place(bug, cf)
			bow.CFrame = cf * CFrame.new(0.4, 0.5, 0) * CFrame.Angles(math.sin(t * 22) * 0.6, 0, 0.5)
			return true
		end, 3.7)
		S.say(bug, "CRI CRI CRI!", c, 1)
		S.show("glyphs", u, { tx = "cri", c = c, n = 6 })

		local target
		-- tre salti obbligati, sempre piu' alti
		local function hop(i)
			if not (u.alive and target and target.alive) then
				return
			end
			local p = S.ground(G.pos(target))
			S.warn(p, 4, 0.55, c)
			S.show("glyphs", p + UP, { tx = "cri", c = c, n = 4 })
			G.after(0.55, function()
				if not (u.alive and target and target.alive) then
					return
				end
				S.show("label", p + UP * 4, { tx = (i < 3) and "HOP!" or "HOOOP!", c = c, size = 0.7 + i * 0.2 })
				S.fx("jump", { c = c, pos = p })
				S.hit(u, p, 4, (2 + i) * k, { knock = 0, up = 20 + i * 18, fx = item.fx, bag = bag })
				if i == 3 then
					-- ricade di pancia: il cerchio resta finche' non tocca terra
					S.warn(p, 4.5, 0.8, BOW)
					G.after(0.8, function()
						if not u.alive then
							return
						end
						S.show("label", p + UP * 3, { tx = "SPLAT!", c = BOW, size = 1.2 })
						S.fx("thud", { pos = p, r = 4 })
						S.hit(u, p, 4.5, 7 * k, { knock = 10, stun = 1, fx = item.fx, bag = bag })
					end, "cavalletta splat")
				end
			end, "cavalletta salto")
		end

		S.seq({
			{ 0.2, function()
				if u.alive then
					target = S.enemy(u, 30)
					if target then
						S.show("bubble", target, { tx = "NON RIESCO A FERMARMI!", c = c })
					end
				end
			end },
			{ 0.3, function()
				hop(1)
			end },
			{ 1.1, function()
				hop(2)
			end },
			{ 1.9, function()
				hop(3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			concert(ps, item)
		end,
	}
end
