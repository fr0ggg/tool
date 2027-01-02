-- GROTTA (stella F, costruzione): la grotta di roccia dove ripararti sale come sempre. Appena e' su
-- gridi dentro "EHI!"... e la grotta risponde con l'ECO, sempre piu' forte: tre onde di suono escono
-- dalla caverna verso il nemico (a terra il cerchio dove arriveranno), fanno tremare i sassi e lo
-- colpiscono "ehi...", "EHI!", "EHI!!!", l'ultima cosi' forte che lo spinge lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(110, 105, 100)
	local SOUND = Color3.fromRGB(200, 220, 255)
	local WORDS = { "ehi...", "EHI!", "EHI!!!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.5
			rec.expires = G.now() + 3.5
			if not (u and u.alive and u.root) then
				return
			end
			-- la grotta normale (riparo con la sua vita)
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local c = G.fxColor(item.fx, SOUND)
			local look = u.root.CFrame.LookVector
			local F = S.ground(G.pos(u) + Vector3.new(look.X, 0, look.Z) * 3)
			S.say(u.model, "EHI!", Color3.new(1, 1, 1), 0.6)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local d = S.dir(u, rec.ps.aim)
				local P = S.ground(e and G.pos(e) or (F + d * 14))
				local from = F + UP * 3 * sz
				-- il cerchio dove arrivera' l'eco piu' forte, acceso fino all'ultima onda
				S.warn(P, 7 * sz, 1.6, c)
				for i = 1, 3 do
					local r = (3.5 + 1.5 * i) * sz
					G.after(0.5 * (i - 1), function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, r, 0.6, c)
						S.show("props", from + UP * 2, { mode = "ball", c = ROCK, n = 3 + i, size = 0.4 + 0.15 * i })
						-- l'onda di suono: un anello che vola dalla grotta al cerchio e si allarga
						local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = c, neon = true, transp = 0.4, life = 0.75 })
						local to = P + UP * 2
						local face = G.flatDir(from, to)
						if face.Magnitude < 0.1 then
							face = d
						end
						S.anim(0.6, function(a)
							if ring.Parent then
								local p = from:Lerp(to, a)
								local s = 2 + (r * 2 - 2) * a
								ring.Size = Vector3.new(0.3, s, s)
								ring.CFrame = CFrame.lookAt(p, p + face) * CFrame.Angles(0, math.pi / 2, 0)
								ring.Transparency = 0.4 + 0.4 * a
							end
						end, function()
							S.remove(ring)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (4 + i), { tx = WORDS[i], c = c, size = 0.5 + 0.35 * i })
							S.show("ring", P + UP, { c = c, r = r, n = 1 })
							S.shake(P, 0.4 * i)
							local _, list = S.hit(u, P, r, (2 + 2 * i) * k, { knock = 10 + 25 * (i - 1), fx = item.fx, bag = rec })
							if i == 3 then
								for j = 1, #(list or {}) do
									S.status(list[j].u, "stun", 0.5, 1, u)
								end
							end
						end)
					end, "grotta")
				end
			end, "grotta")
		end,
	}
end
