-- INVISIBILITA' (stella C, potere): sparisci (l'invisibilita' normale) e di te restano solo le
-- impronte luminose che compaiono dove cammini e svaniscono piano. I nemici vicini si guardano
-- attorno spaesati: "?" sopra la testa e passi a vuoto (confusi). Finale: attorno a te si gonfia una
-- bolla di sapone che trema ("PLOP...", cerchio d'avviso; i cerchietti sotto i nemici vicini dicono
-- dove cadranno gli schizzi) e scoppia: "ECCOMI!", e gli schizzi di sapone volano sui nemici.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 235, 255)

	local function vanish(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or GLASS)
		local time = math.clamp((item.p and item.p.time) or 7, 4, 8)
		local popAt = time - 1.4
		local r = 14 * math.clamp(item.size or 1, 0.8, 1.5)

		-- 1) impronte (max 12) e nemici spaesati
		local prints = {}
		local last = G.pos(u)
		local left = false
		local puzzled = false
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > popAt then
				return false
			end
			local p = G.pos(u)
			local d = Vector3.new(p.X - last.X, 0, p.Z - last.Z)
			if d.Magnitude > 2.2 and #prints < 12 then
				left = not left
				local f = d.Unit
				local off = Vector3.new(-f.Z, 0, f.X) * (left and 0.5 or -0.5)
				local g = S.ground(p + off)
				local fp = S.part({ size = Vector3.new(0.7, 0.1, 1.2), cf = S.face(g + UP * 0.06, f), color = c, neon = true, transp = 0.3, life = 2.5 })
				S.fade(fp, 2.4)
				prints[#prints + 1] = fp
				last = p
			end
			if not puzzled and t > 0.6 then
				puzzled = true
				local list = G.targets(u.team, p, 22)
				for i = 1, math.min(#list, 4) do
					local o = list[i].u
					S.show("label", G.pos(o) + UP * 3, { tx = "?", c = Color3.fromRGB(255, 240, 120) })
					S.status(o, "confuse", 1.6, 1, u)
				end
			end
			return true
		end, time)

		-- 2) la bolla che trema e scoppia
		S.seq({
			{ popAt, function()
				if not (u.alive and u.root) then
					return
				end
				local bubble = S.part({ size = Vector3.new(5, 5, 5), shape = "Ball", color = c, mat = "Glass", transp = 0.6, life = 1.2 })
				S.say(u.model, "PLOP...", c, 0.8)
				S.warn(S.ground(G.pos(u)), r, 0.8, c)
				-- gli schizzi andranno sui nemici vicini: i cerchi si vedono gia' adesso
				local spots = {}
				local list = G.targets(u.team, G.pos(u), 28)
				for i = 1, math.min(#list, 3) do
					spots[i] = S.ground(G.pos(list[i].u))
					S.warn(spots[i], 3, 1.1, c)
				end
				S.anim(0.8, function(a)
					if bubble.Parent and u.alive and u.root then
						local s = 5 + a * 2 + math.sin(a * 40) * 0.4
						bubble.Size = Vector3.new(s, s * (1 + math.sin(a * 25) * 0.08), s)
						bubble.CFrame = CFrame.new(G.pos(u))
					end
				end, function()
					local at = bubble.Position
					S.remove(bubble)
					if not u.alive then
						return
					end
					S.fx("pop", { pos = at, r = r * 0.6, c = c })
					S.show("props", at, { c = c, n = 10, mode = "ball" })
					S.show("label", at + UP * 4, { tx = "ECCOMI!", c = c })
					S.hit(u, S.ground(at), r, 6 * k, { knock = 50, fx = item.fx, bag = bag })
					for i = 1, #spots do
						local drop = S.part({ size = Vector3.new(1.2, 1.2, 1.2), shape = "Ball", color = c, mat = "Glass", transp = 0.3, life = 1 })
						S.fly(drop, at, spots[i] + UP * 0.5, 0.3, 4, function()
							S.remove(drop)
							S.fx("pop", { pos = spots[i], r = 2.5, c = c })
							if u.alive then
								S.hit(u, spots[i], 3, 6 * k, { knock = 25, fx = item.fx, bag = bag })
							end
						end)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			vanish(ps, item)
		end,
	}
end
