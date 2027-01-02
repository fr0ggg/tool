-- BUBBLE TEA (stella E, sparo): perle normali dalla cannuccia. Al primo sorso e poi ogni 5 il bicchierone
-- ti compare accanto e fa "SLURRRP!": la cannuccia sputa cinque perle di tapioca che rimbalzano a terra
-- come palline gommose (ogni punto di rimbalzo e' segnato) e restano li': chi ne pesta una resta
-- incollato un attimo ("CIAK!"). L'ultima perla e' GIGANTE e rotola dritta lungo la corsia accesa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PEARL = Color3.fromRGB(60, 35, 25)
	local MILK = Color3.fromRGB(225, 200, 160)

	local function slurp(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, (item.colors or {})[1] or MILK)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local cup = S.model(item, { height = 2.6 })
		local function straw()
			return G.pos(u) + side * 2 + UP * 3
		end
		S.place(cup, S.face(G.pos(u) + side * 2 + UP * 1.2, dir))
		S.say(cup, "SLURRRP!", c, 0.9)
		S.remove(cup, 2.6)
		-- 1) cinque perle che rimbalzano e restano a terra
		local pearls = {}
		local base = S.ground(G.pos(u))
		for i = 1, 5 do
			local spread = (i - 3) * 2.2
			local p1 = S.ground(base + dir * (6 + i * 1.5) + side * spread)
			local p2 = S.ground(p1 + dir * 4)
			S.warn(p1, 2, 0.6, c)
			S.warn(p2, 2, 0.9, c)
			G.after((i - 1) * 0.08, function()
				if not u.alive then
					return
				end
				local b = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = PEARL, mat = "Glass", life = 4 })
				S.fly(b, straw(), p1 + UP * 0.45, 0.55, 4, function()
					S.hit(u, p1, 2, 2 * k, { knock = 8, fx = item.fx, bag = w })
					S.fly(b, p1 + UP * 0.45, p2 + UP * 0.45, 0.3, 2, function()
						pearls[#pearls + 1] = { part = b, pos = p2 }
					end)
				end)
			end, "perle")
		end
		S.loop(function(dt, t)
			if t > 3.8 or not u.alive then
				for i = 1, #pearls do
					S.remove(pearls[i].part)
				end
				return false
			end
			for i = 1, #pearls do
				local pl = pearls[i]
				if pl.part.Parent then
					local o = S.targets(u.team, pl.pos, 1.6)[1]
					if o then
						S.status(o.u, "glue", 0.8, 1, u)
						S.show("label", o.u, { tx = "CIAK!", c = MILK, size = 0.7 })
						S.fx("pop", { pos = pl.pos, r = 1.2, c = PEARL })
						S.remove(pl.part)
					end
				end
			end
			return true
		end, 4)
		-- 2) la perla gigante rotola lungo la corsia
		local A = base + dir * 2
		local B = S.ground(base + dir * 28)
		G.after(0.7, function()
			if not u.alive then
				return
			end
			S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = 3 })
			for i = 1, 3 do
				S.warn(S.ground(A:Lerp(B, i / 3)), 3, 0.7, PEARL)
			end
			if cup.Parent then
				S.say(cup, "PLOP!", c, 0.6)
			end
		end, "corsia")
		G.after(1.4, function()
			if not u.alive then
				return
			end
			local R = 3 * math.clamp(item.size or 1, 0.8, 1.5)
			local big = S.part({ shape = "Ball", size = Vector3.new(R, R, R), color = PEARL, mat = "Glass", life = 1.2 })
			local seen, last = {}, A + UP * R / 2
			S.anim(0.7, function(a)
				if not (big.Parent and u.alive) then
					return
				end
				local p = A:Lerp(B, a) + UP * R / 2
				big.CFrame = CFrame.new(p) * CFrame.Angles(-a * 20, 0, 0)
				local hits = S.sweep(u, last, p, R / 2 + 0.5, 9 * k, { knock = 55, up = 10, fx = item.fx, bag = w }, seen)
				for j = 1, #hits do
					S.show("label", hits[j], { tx = "BLOMP!", c = MILK })
				end
				last = p
			end, function()
				S.fx("poof", { pos = B + UP, r = 2.5, c = MILK })
				S.remove(big)
			end)
		end, "perlona")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return slurp(ps, item, w)
		end,
	}
end
