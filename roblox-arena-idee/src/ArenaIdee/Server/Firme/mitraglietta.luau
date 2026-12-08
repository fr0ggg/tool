-- MITRAGLIETTA (stella C, arma): le raffiche normali restano. Ogni 20 colpi il caricatore e' vuoto:
-- "VUOTO!", il caricatore vola via girando e tu fai una capriola di lato. Mentre rotoli il nuovo
-- caricatore entra con un "CLAK!" e attorno a te si accende un anello (0,6 s, l'avviso): appena ti
-- rialzi spari una raffica a girandola, 12 colpi tutt'intorno, con una pioggia di bossoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(220, 180, 70)
	local TRACER = Color3.fromRGB(255, 230, 140)

	local function rollReload(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, TRACER)
		local look = u.root.CFrame.LookVector
		local side = Vector3.new(-look.Z, 0, look.X)
		if math.random() < 0.5 then
			side = -side
		end
		S.say(u.model, "VUOTO!", BRASS, 0.7)
		-- il caricatore vuoto vola via girando
		local mag = S.part({ size = Vector3.new(0.4, 1.2, 0.6), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = 2 })
		local p0 = u.root.Position + UP
		local p1 = S.ground(p0 - side * 4 - look * 2) + UP * 0.3
		S.fly(mag, p0, p1, 0.6, 3, function()
			S.say(p1 + UP, "TONK", BRASS, 0.5)
			S.fade(mag, 0.6)
		end, 3)
		-- capriola di lato
		G.motion(u, "dash", side * 60, 0.35)
		S.show("smoke", u, { c = Color3.fromRGB(200, 190, 170), n = 6 })
		local ringR = 10 * math.max(1, math.sqrt(item.size or 1))
		S.seq({
			{ 0.3, function()
				if u.alive and u.model then
					S.say(u.model, "CLAK!", Color3.new(1, 1, 1), 0.5)
					S.warn(S.ground(G.pos(u)), ringR, 0.6, c)
				end
			end },
			{ 0.9, function()
				if not (u.alive and u.root) then
					return
				end
				local at = G.pos(u)
				local from = at + UP * 1.2
				-- 12 scie a girandola, in due giri sfasati
				for i = 0, 11 do
					G.after((i % 2) * 0.08, function()
						if u.alive then
							local a = (i / 12) * math.pi * 2
							local d = Vector3.new(math.cos(a), 0, math.sin(a))
							S.fx("line", { from = from, to = from + d * ringR, c = c, w = 0.12 })
						end
					end, "girandola")
				end
				S.hit(u, at, ringR, 9 * k, { knock = 30, fx = item.fx, bag = w })
				G.after(0.2, function()
					if u.alive then
						S.hit(u, G.pos(u), ringR, 5 * k, { knock = 20, bag = w })
					end
				end, "girandola 2")
				S.show("props", at + UP * 2, { mode = "cyl", c = BRASS, n = 14, size = 0.3 })
				S.show("label", at + UP * 4, { tx = "RATATATA!", c = TRACER })
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 20 ~= 0 then
				return false
			end
			return rollReload(ps, item, w)
		end,
	}
end
