-- LIMONE (stella D, arma): spruzzi normali di succo; ogni 5 strizzate il limone ti compare davanti,
-- si schiaccia "SPRIZZ!" e spara un getto acido sul punto mirato (cerchio d'avviso 0,6 s): chi lo prende
-- fa la faccia acida ("ACIDO!") e gira in tondo confuso. Poi il limone vola li' e si spacca in quattro
-- spicchi che restano a terra come mine aspre: chi ne pesta uno rallenta ("ASPRO!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 235, 60)

	local function mines(u, item, w, at, k, c)
		local list = {}
		for i = 1, 4 do
			local a = i * math.pi / 2 + 0.4
			local p = S.ground(at + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.5)
			local wedge = S.part({ shape = "Wedge", size = Vector3.new(0.9, 0.7, 1.4), color = YEL, life = 7 })
			list[i] = { pos = p, part = wedge }
			S.fly(wedge, at + UP * 2, p + UP * 0.35, 0.4, 3, function()
				if wedge.Parent then
					wedge.CFrame = CFrame.new(p + UP * 0.35) * CFrame.Angles(0, a, 0)
				end
			end)
			S.warn(p, 2.2, 0.6, YEL)
		end
		S.loop(function(dt, t)
			if t < 0.6 then
				return true
			end
			local any = false
			for i = 1, #list do
				local m = list[i]
				if m.part.Parent then
					any = true
					local hit = u.alive and S.targets(u.team, m.pos, 2.2)[1]
					if hit then
						S.hit(u, m.pos, 2.4, 4 * k, { knock = 6, slow = 2, fx = item.fx, bag = w })
						S.show("label", hit.u, { tx = "ASPRO!", c = YEL })
						S.fx("pop", { pos = m.pos, r = 2, c = c })
						S.remove(m.part)
					end
				end
			end
			return any
		end, 7)
	end

	local function squeeze(ps, item, w)
		local u = ps.unit
		local k = S.mul(item)
		local c = G.fxColor(item.fx, YEL)
		local from = G.pos(u) + S.dir(u, ps.aim) * 2 + UP * 1.5
		local aimP = (ps.aim and typeof(ps.aim.pos) == "Vector3") and ps.aim.pos or (G.pos(u) + S.dir(u) * 16)
		local at = S.ground(G.pos(u) + G.flatDir(G.pos(u), aimP) * math.clamp((aimP - G.pos(u)).Magnitude, 6, 26))
		local lemon = S.prop("food_round", "lemon", { item.colors[1] or YEL, item.colors[2] or Color3.fromRGB(90, 180, 60) }, 1.4)
		S.place(lemon, CFrame.new(from))
		S.say(lemon, "SPRIZZ!", YEL, 0.8)
		S.grow(lemon, 1, 0.6, 0.5)
		S.warn(at, 4, 0.6, c)
		S.fx("line", { from = from, to = at + UP, c = YEL, w = 0.2 })
		S.seq({
			{ 0.6, function()
				if not u.alive then
					S.remove(lemon)
					return
				end
				S.fx("line", { from = from, to = at + UP, c = YEL, w = 1, big = true })
				local _, list = S.hit(u, at, 4, 7 * k, { knock = 8, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, u)
					S.show("label", list[i].u, { tx = "ACIDO!", c = YEL })
					S.show("glyphs", list[i].u, { tx = "><", c = YEL, mode = "spin", dur = 1.2 })
				end
				S.fly(lemon, from, at + UP * 2, 0.45, 5, function()
					S.remove(lemon)
					S.fx("poof", { pos = at + UP, r = 3, c = YEL })
					if u.alive then
						mines(u, item, w, at, k, c)
					end
				end, 2)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not (w and ps.unit and ps.unit.alive) or w.n % 5 ~= 0 then
				return
			end
			if w.sourUntil and G.now() < w.sourUntil then
				return
			end
			w.sourUntil = G.now() + 6
			squeeze(ps, item, w)
		end,
	}
end
