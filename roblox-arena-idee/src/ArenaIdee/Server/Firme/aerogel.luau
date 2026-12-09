-- AEROGEL (stella I, scudo): la bolla di fumo solido che ferma i colpi resta. In piu' dallo scudo si
-- stacca uno sbuffo celeste che vola sul nemico (cerchio celeste = avviso) e lo INCARTA in un cubo di
-- aerogel: "LEGGERISSIMO!". Il cubo pesa meno dell'aria e sale in cielo col nemico dentro, ondeggiando
-- come un palloncino, finche' "PUF!" si sbriciola in fumo e lui ricade giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(170, 215, 255)
	local WHITE = Color3.fromRGB(245, 250, 255)

	local function wrap(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[1] or SKY)
		local A = G.pos(u) + UP * 2
		local P = S.ground(G.pos(e))
		local sz = 5 * math.clamp(item.size or 1, 0.8, 1.4)
		S.say(u.model, "LEGGERISSIMO!", SKY, 0.9)
		S.warn(P, sz * 0.6, 0.9, c)
		-- lo sbuffo vola sul nemico
		local puff = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = WHITE, transp = 0.3, life = 1.2, cf = CFrame.new(A) })
		S.fly(puff, A, P + UP * 2, 0.8, 5, function()
			S.fade(puff, 0.2)
		end)
		local cube = S.part({ size = Vector3.new(0.2, 0.2, 0.2), color = c, mat = "Glass", transp = 0.55, life = 3.4, cf = CFrame.new(P + UP * 2.5) })
		local core = S.part({ size = Vector3.new(0.2, 0.2, 0.2), color = WHITE, transp = 0.8, neon = true, life = 3.4, cf = CFrame.new(P + UP * 2.5) })
		-- il cubo si chiude: incartato
		G.after(0.9, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "INCARTATO!", c = c, size = 1.1 })
			S.anim(0.25, function(a)
				local s = sz * S.ease.back(a)
				if cube.Parent then
					cube.Size = Vector3.new(s, s, s)
					core.Size = Vector3.new(s * 0.7, s * 0.7, s * 0.7)
				end
			end)
			local _, list = S.hit(u, P, sz * 0.6, 4 * k, { knock = 0, up = 14, slow = 2, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "lift", 1, 1, u)
			end
			-- sale come un palloncino
			S.anim(1, function(a)
				local p = P + UP * (2.5 + 5 * S.ease.out(a)) + Vector3.new(math.sin(a * 9) * 0.5, 0, math.cos(a * 7) * 0.4)
				if cube.Parent then
					local cf = CFrame.new(p) * CFrame.Angles(math.sin(a * 6) * 0.15, a * 1.2, math.cos(a * 5) * 0.15)
					cube.CFrame = cf
					core.CFrame = cf
				end
			end)
			S.warn(P, sz * 0.7, 1, WHITE)
		end, "aerogel incarta")
		-- PUF: si sbriciola
		G.after(2, function()
			if not u.alive then
				return
			end
			local p = cube.Parent and cube.Position or (P + UP * 7)
			S.show("smoke", p, { c = WHITE, n = 10 })
			S.show("props", p, { c = c, n = 8, mode = "cube" })
			S.show("label", p + UP * 3, { tx = "PUF!", c = WHITE, size = 1.2 })
			S.fx("poof", { c = SKY, pos = p, r = sz })
			S.hit(u, P, sz * 0.7, 6 * k, { knock = 30, fx = item.fx, bag = bag })
			S.remove(cube)
			S.remove(core)
		end, "aerogel puf")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			wrap(ps, item)
		end,
	}
end
