-- PANINO (stella D, potere): la cura normale resta (il morso che rimette in pista). In piu' sotto il
-- nemico piu' vicino spunta la fetta di pane di sotto (cerchio = avviso): cadono insalata e formaggio
-- ("INSALATA!", "FORMAGGIO!"), poi la fetta di sopra si chiude di colpo "...E NEMICO!" e lo tiene
-- fermo. Il panino mastica "GNAM GNAM", dà un morso gigante "CRUNCH!" e infine lo sputa via "PTUI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(225, 175, 105)
	local SALAD = Color3.fromRGB(110, 210, 80)
	local CHEESE = Color3.fromRGB(255, 210, 60)

	local function sandwich(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cb = item.colors[1] or BREAD
		local w = 7 * math.clamp(item.size or 1, 0.8, 1.6)
		local r = w * 0.7
		local t = S.enemy(u, 30)
		local pos = S.ground(t and G.pos(t) or S.front(u, 10, ps.aim))
		local face = CFrame.new(pos) * CFrame.Angles(0, math.random() * 6, 0)
		S.say(u.model, "MERENDA!", cb, 1)
		S.warn(pos, r, 0.9, CHEESE)
		local low = S.part({ size = Vector3.new(w, 1, w), cf = face - UP * 1, color = cb, mat = "Sand", life = 3.2 })
		local top = S.part({ size = Vector3.new(w, 1.3, w), cf = face + UP * 9, color = cb, mat = "Sand", life = 3.2 })
		local salad = S.part({ size = Vector3.new(w + 0.8, 0.3, w + 0.8), cf = face + UP * 12, color = item.colors[2] or SALAD, life = 3.2 })
		local cheese = S.part({ size = Vector3.new(w * 0.9, 0.3, w * 0.9), cf = face * CFrame.Angles(0, 0.78, 0) + UP * 14, color = CHEESE, life = 3.2 })
		S.anim(0.3, function(a)
			if low.Parent then
				low.CFrame = face + UP * (-1 + 1.5 * S.ease.back(a))
			end
		end)
		local caught = {}
		S.seq({
			{ 0.25, function()
				S.fly(salad, salad.Position, pos + UP * 1.2, 0.3, 0)
				S.show("label", pos + UP * 5, { tx = "INSALATA!", c = SALAD, size = 0.6 })
			end },
			{ 0.55, function()
				S.fly(cheese, cheese.Position, pos + UP * 1.5, 0.3, 0)
				S.show("label", pos + UP * 6, { tx = "FORMAGGIO!", c = CHEESE, size = 0.6 })
			end },
			-- la fetta di sopra si chiude: chi c'e' dentro resta "imbottito"
			{ 0.9, function()
				if not (u.alive and top.Parent) then
					return
				end
				S.anim(0.12, function(a)
					if top.Parent then
						top.CFrame = face + UP * (9 - 5.5 * a)
					end
				end)
				local n, list = S.hit(u, pos, r, 6 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					caught[#caught + 1] = list[i].u
					S.status(list[i].u, "stun", 1.3, 1, u)
				end
				S.shake(pos, 1)
				S.show("label", pos + UP * 7, { tx = n > 0 and "...E NEMICO!" or "VUOTO?", c = cb })
			end },
			-- mastica
			{ 1.1, function()
				S.say(pos + UP * 4, "GNAM GNAM", cb, 1)
				S.anim(0.9, function(a)
					if top.Parent then
						top.CFrame = face + UP * (3.5 + math.abs(math.sin(a * math.pi * 3)) * 1.5)
					end
				end)
			end },
			-- morso e sputo
			{ 2.1, function()
				S.show("label", pos + UP * 6, { tx = "CRUNCH!", c = Color3.new(1, 1, 1) })
				S.show("props", pos + UP * 3, { c = cb, c2 = SALAD, n = 10, mode = "cube" })
				for i = 1, #caught do
					local o = caught[i]
					if o.alive and u.alive then
						S.hitOne(u, o, 8 * k, { knock = 70, up = 40, fx = item.fx, bag = bag })
						S.say(G.pos(o) + UP * 3, "PTUI!", SALAD, 0.8)
					end
				end
				local parts = { low, top, salad, cheese }
				for i = 1, #parts do
					if parts[i].Parent then
						local p = parts[i]
						S.fly(p, p.Position, p.Position + Vector3.new(math.random(-6, 6), 2, math.random(-6, 6)), 0.5, 4)
						S.fade(p, 0.6)
					end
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
			sandwich(ps, item)
		end,
	}
end
